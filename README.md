# Daily Jackie 🎄

A CrowPanel 4.2" e-ink frame that shows a fresh black & white Jackie photo every morning,
sometimes with a classic Jackie quote. The picture stays up with no power, and it runs for weeks on a USB power bank or indefinitely plugged in.

**Hardware:** ELECROW CrowPanel ESP32-S3 4.2" E-Paper HMI Display (400×300, black/white)

## How it works

```
photos/ + quotes.txt  --(GitHub Action)-->  frames/*.bin  --(daily Wi-Fi download)-->  CrowPanel
```

- Each photo becomes a full-screen "DAILY JACKIE #n" frame.
- Each quote becomes a frame with a Jackie photo beside it.
- Every day at 7:00 the frame wakes up and shows the next one, in order. Plugging it in or pressing RESET shows the title design first, then it carries on where it left off.
- Pressing any **side button** shows the next Jackie right away.

## One-time setup (you)

1. **Make a GitHub repo** named `daily-jackie` and push this folder to it.
   It must be **public** so the device can download frames without a password.
   Anyone with the URL could see the photos, so stick to party-appropriate pictures.
2. **Add photos and quotes**: put pictures in `photos/` and edit `quotes.txt`, then push.
   The GitHub Action builds `frames/` automatically. Check `previews/` to see exactly what will show.
   (Under repo **Settings → Actions → General**, set Workflow permissions to "Read and write".)
3. **Flash the CrowPanel**:
   - Arduino IDE → Boards Manager → install **esp32** by Espressif.
   - Library Manager → install **GxEPD2** and **WiFiManager** (by tzapu).
   - Open `firmware/DailyJackie/DailyJackie.ino`, and set `FRAMES_URL` to your GitHub username.
     Change `TZ_INFO` too if the recipient isn't on Eastern time.
   - Board: **ESP32S3 Dev Module**, PSRAM: **OPI PSRAM**, Partition: **Huge APP**. Plug in via USB-C and Upload.
4. Run through the Wi-Fi setup yourself to test it, then wrap it up.

## Recipient setup (them)

1. Plug it in (USB-C) and flip the power switch on.
2. The screen says: join Wi-Fi **Daily-Jackie-Setup** on your phone.
3. Pick your home Wi-Fi in the page that pops up. Jackie appears. That's it.

If they ever change Wi-Fi, the setup screen comes back on its own.

**Pre-loading known networks (e.g. home + office):** copy `firmware/DailyJackie/secrets.example.h` to `secrets.h`, fill in the names and passwords, and reflash. The frame joins whichever one is in range and only shows the setup screen if none are. `secrets.h` is git-ignored, so passwords never reach the public repo.

## Adding more Jackie later

Upload photos to `photos/`, finished 400×300 designs to `fullscreen/` (shown as-is, no quote), or edit `quotes.txt` on github.com (Add file → Upload files).
The Action rebuilds everything, and the frame picks up new ones on its next morning wake. The recipient doesn't have to do anything.

To test locally: `pip install pillow pillow-heif && python tools/build_frames.py`

## Troubleshooting

| Problem | Fix |
|---|---|
| Screen blank after flashing | In the `.ino`, swap `GxEPD2_420_GYE042A87` for `GxEPD2_420_GDEY042T81` (both lines). Some newer panels use a different controller. |
| Image upside down | Set `SCREEN_ROTATION` to `2`. |
| "Jackie is running late" | Check that `FRAMES_URL` opens `count.txt` in a browser, and that the repo is public. |
