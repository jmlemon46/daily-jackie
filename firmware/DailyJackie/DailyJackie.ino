/*
 * Daily Jackie — ELECROW CrowPanel ESP32-S3 4.2" E-Paper (400x300, SSD1683)
 *
 * Every morning: wake -> join Wi-Fi -> download the next Jackie frame -> show it -> deep sleep.
 * The picture stays on screen with no power. Press a side button any time for the next Jackie.
 *
 * First boot (or new Wi-Fi): the screen shows setup steps. Join the "Daily-Jackie-Setup"
 * Wi-Fi network from a phone, pick the home Wi-Fi, done.
 *
 * Arduino IDE setup:
 *   Board:   "ESP32S3 Dev Module"   (esp32 by Espressif, Boards Manager)
 *            PSRAM: "OPI PSRAM", Partition: "Huge APP (3MB No OTA)"
 *   Libraries (Library Manager): GxEPD2 (Jean-Marc Zingg), WiFiManager (tzapu)
 */

#include <WiFi.h>
#include <WiFiMulti.h>
#include <WiFiManager.h>
#include <HTTPClient.h>
#include <Preferences.h>
#include <WiFiClientSecure.h>
#include <SPI.h>
#include <GxEPD2_BW.h>
#include <Fonts/FreeSansBold12pt7b.h>
#include <Fonts/FreeSans9pt7b.h>
#include <time.h>
#include "driver/rtc_io.h"

// ======================= EDIT THESE =======================
// Raw URL of the frames/ folder in your GitHub repo (keep the trailing slash).
#define FRAMES_URL "https://raw.githubusercontent.com/jmlemon46/daily-jackie/main/frames/"
// Time zone (POSIX). Eastern: "EST5EDT,M3.2.0,M11.1.0"  Central: "CST6CDT,M3.2.0,M11.1.0"
#define TZ_INFO "EST5EDT,M3.2.0,M11.1.0"
#define WAKE_HOUR 7          // new Jackie every day at 7:00 local time
#define SCREEN_ROTATION 0    // set to 2 if the image shows upside down
// ==========================================================

// Known Wi-Fi networks (e.g. home + office) live in secrets.h next to this file.
// Copy secrets.example.h to secrets.h and fill it in. secrets.h is never committed.
// If none of them is in range, the phone setup portal takes over as before.
#if __has_include("secrets.h")
#include "secrets.h"
#define HAVE_KNOWN_WIFI 1
#endif

// CrowPanel 4.2" e-paper pins
#define EPD_PWR 7
#define EPD_MOSI 11
#define EPD_SCK 12
#define EPD_CS 45
#define EPD_DC 46
#define EPD_RST 47
#define EPD_BUSY 48

// Side buttons (active LOW): EXIT=1, MENU=2, dial down=4, dial press=5, dial up=6.
// Pressing any of them wakes the frame and shows the next Jackie.
static const gpio_num_t BUTTONS[] = {GPIO_NUM_1, GPIO_NUM_2, GPIO_NUM_4, GPIO_NUM_5, GPIO_NUM_6};

// SSD1683 400x300 panel. If the screen stays blank, try GxEPD2_420_GDEY042T81 instead.
GxEPD2_BW<GxEPD2_420_GYE042A87, GxEPD2_420_GYE042A87::HEIGHT>
    display(GxEPD2_420_GYE042A87(EPD_CS, EPD_DC, EPD_RST, EPD_BUSY));

static const int W = 400, H = 300, FRAME_BYTES = W * H / 8;
static uint8_t frame[FRAME_BYTES];
RTC_DATA_ATTR int lastIndex = -1;  // frame on screen; survives deep sleep, -1 after power-on or RESET

void displayOn() {
  pinMode(EPD_PWR, OUTPUT);
  digitalWrite(EPD_PWR, HIGH);
  delay(10);
  SPI.begin(EPD_SCK, -1, EPD_MOSI, EPD_CS);
  // initial=false: skip GxEPD2's extra clearing refresh; every draw here is a full refresh anyway
  display.init(115200, false, 2, false, SPI, SPISettings(4000000, MSBFIRST, SPI_MODE0));
  display.setRotation(SCREEN_ROTATION);
}

void displayOff() {
  display.hibernate();
  digitalWrite(EPD_PWR, LOW);
}

void showMessage(const char *title, const char *line1, const char *line2 = "",
                 const char *line3 = "") {
  display.setFullWindow();
  display.firstPage();
  do {
    display.fillScreen(GxEPD_WHITE);
    display.setTextColor(GxEPD_BLACK);
    display.setFont(&FreeSansBold12pt7b);
    display.setCursor(20, 60);
    display.print(title);
    display.setFont(&FreeSans9pt7b);
    display.setCursor(20, 120); display.print(line1);
    display.setCursor(20, 150); display.print(line2);
    display.setCursor(20, 180); display.print(line3);
  } while (display.nextPage());
}

void showFrame() {
  display.setFullWindow();
  display.firstPage();
  do {
    display.fillScreen(GxEPD_WHITE);
    display.drawBitmap(0, 0, frame, W, H, GxEPD_BLACK);
  } while (display.nextPage());
}

void sleepSeconds(uint64_t secs) {
  Serial.printf("Sleeping %llu s\n", secs);
  displayOff();
  WiFi.disconnect(true);
  WiFi.mode(WIFI_OFF);
  esp_sleep_enable_timer_wakeup(secs * 1000000ULL);

  // Wake on any side button. Wait (up to 3 s) for buttons to be released first,
  // so the press that woke us doesn't immediately wake us again.
  uint64_t mask = 0;
  for (gpio_num_t b : BUTTONS) {
    rtc_gpio_deinit(b);  // still RTC-routed if we woke from deep sleep
    pinMode(b, INPUT_PULLUP);
    mask |= 1ULL << b;
  }
  for (unsigned long t = millis(); millis() - t < 3000;) {
    bool anyDown = false;
    for (gpio_num_t b : BUTTONS) anyDown |= digitalRead(b) == LOW;
    if (!anyDown) break;
    delay(20);
  }
  for (gpio_num_t b : BUTTONS) {
    rtc_gpio_init(b);
    rtc_gpio_set_direction(b, RTC_GPIO_MODE_INPUT_ONLY);
    rtc_gpio_pullup_en(b);
    rtc_gpio_pulldown_dis(b);
  }
  esp_sleep_enable_ext1_wakeup(mask, ESP_EXT1_WAKEUP_ANY_LOW);
  esp_deep_sleep_start();
}

uint64_t secondsUntilWakeHour() {
  configTzTime(TZ_INFO, "pool.ntp.org", "time.nist.gov");
  struct tm now;
  if (!getLocalTime(&now, 15000)) return 24ULL * 3600;  // no clock? just wait a day
  struct tm target = now;
  target.tm_hour = WAKE_HOUR;
  target.tm_min = 0;
  target.tm_sec = 30;
  time_t nowT = mktime(&now);
  time_t targetT = mktime(&target);
  if (targetT <= nowT + 60) {
    target.tm_mday += 1;  // mktime normalizes month/year rollover
    target.tm_isdst = -1;
    targetT = mktime(&target);
  }
  return (uint64_t)(targetT - nowT);
}

// GET a URL; fills `out` up to maxLen bytes. Returns bytes read, or -1.
int httpGet(const String &url, uint8_t *out, int maxLen) {
  WiFiClientSecure client;
  client.setInsecure();  // it's a party gag, not a bank
  HTTPClient http;
  http.setTimeout(15000);
  if (!http.begin(client, url)) return -1;
  int code = http.GET();
  if (code != HTTP_CODE_OK) {
    Serial.printf("HTTP %d for %s\n", code, url.c_str());
    http.end();
    return -1;
  }
  int size = http.getSize();  // Content-Length; stop as soon as we have it all
  if (size > 0 && size < maxLen) maxLen = size;
  WiFiClient *stream = http.getStreamPtr();
  int got = 0;
  unsigned long start = millis();
  while (got < maxLen && millis() - start < 20000) {
    int avail = stream->available();
    if (avail > 0) {
      got += stream->readBytes(out + got, min(avail, maxLen - got));
    } else if (!http.connected()) {
      break;
    } else {
      delay(5);
    }
  }
  http.end();
  return got;
}

// Try every network in secrets.h; joins whichever one is in range (strongest wins).
bool connectKnownWifi() {
#ifdef HAVE_KNOWN_WIFI
  WiFiMulti multi;
  for (auto &net : KNOWN_WIFI) multi.addAP(net[0], net[1]);
  WiFi.mode(WIFI_STA);
  for (int attempt = 0; attempt < 3; attempt++) {
    if (multi.run(10000) == WL_CONNECTED) {
      Serial.printf("Joined known Wi-Fi: %s\n", WiFi.SSID().c_str());
      return true;
    }
  }
  Serial.println("No known Wi-Fi in range, falling back to setup portal");
#endif
  return false;
}

void onPortalStart(WiFiManager *) {
  showMessage("Daily Jackie: Wi-Fi setup",
              "1. Phone: join Wi-Fi Daily-Jackie-Setup",
              "2. Tap Configure WiFi, pick your network",
              "3. Jackie arrives right after!");
}

void setup() {
  Serial.begin(115200);
  displayOn();

  if (!connectKnownWifi()) {
    WiFiManager wm;
    wm.setAPCallback(onPortalStart);
    wm.setConfigPortalTimeout(600);  // 10 min to finish setup, then retry later
    wm.setConnectTimeout(30);
    if (!wm.autoConnect("Daily-Jackie-Setup")) {
      showMessage("Jackie can't reach Wi-Fi", "Will try again in an hour.",
                  "Press RESET to run setup again.");
      sleepSeconds(3600);
    }
  }

  // How many frames are there?
  uint8_t countBuf[16] = {0};
  int n = httpGet(String(FRAMES_URL) + "count.txt", countBuf, sizeof(countBuf) - 1);
  int count = n > 0 ? atoi((char *)countBuf) : 0;
  if (count <= 0) {
    if (lastIndex < 0) showMessage("Jackie is running late", "Couldn't download photos.",
                                   "Will try again in an hour.");
    sleepSeconds(3600);  // keep yesterday's Jackie on screen if we had one
  }

  // Go in order. Power-on or RESET shows frame 0 (the title design); every wake or button
  // press after that continues from the saved place, which survives losing power.
  Preferences prefs;
  prefs.begin("jackie", false);
  const bool freshStart = lastIndex < 0;
  int idx = freshStart ? 0 : (prefs.getInt("last", 0) + 1) % count;

  if (httpGet(String(FRAMES_URL) + idx + ".bin", frame, FRAME_BYTES) != FRAME_BYTES) {
    if (lastIndex < 0) showMessage("Jackie is running late", "Download failed.",
                                   "Will try again in an hour.");
    sleepSeconds(3600);
  }

  showFrame();
  lastIndex = idx;
  if (!freshStart) prefs.putInt("last", idx);
  prefs.end();
  Serial.printf("Showing frame %d of %d\n", idx, count);
  sleepSeconds(secondsUntilWakeHour());
}

void loop() {}
