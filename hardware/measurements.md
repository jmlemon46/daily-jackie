# Daily Jackie — enclosure measurements

Running log for the 3D-printed white frame/stand. All values in mm.
Landscape orientation, viewed from the front, unless noted.

## Observed from photos (Dec 20)

- Stack, front to back: white plastic front frame → PCB (gold edge visible) → flat white acrylic back plate.
- Back plate: 4 corner screws, 2 mid holes (possible mounting points), BOOT + RESET holes near top edge,
  a notch at top-left where a 2×10 pin header sits.
- Front: white bezel around the panel; non-image area includes the black-bordered strip and a gold FPC tab at bottom center.
- Top edge: 2×10 header opening (left of center).
- With the image UPRIGHT, the USB-C side is on the LEFT (user-confirmed). The two small buttons + dial are on the RIGHT edge (measured later, #9, #12, #13).
- Bottom edge: microSD slot.
- Battery input: SH1.0 2-pin socket on the LEFT (USB-C) edge, just above the USB-C (user-confirmed). Plug enters from the side.
- Long open window above the battery socket on the LEFT edge: purpose unknown, nothing needed → can be covered.

## Design decisions

- Layout: landscape, photos unchanged. Battery + wire hidden in a back block of the stand.
- Front bezel covers to the edge of the active image area (hides device border, black strip, gold FPC tab).
  The active area sits high on the device, so the bezel is deeper at the bottom (reads as a photo-mat chin).
- Keep reachable: USB-C (preferred) and at least one button (any button = next Jackie).
  microSD, BOOT, RESET can be covered.
- Measuring tool: digital calipers → design clearance ~0.3 mm per side.
- Color: white, to match the device/acrylic.

## Design (after the Dec 21 pre-print review)

- **Setup:** Bambu A1/P1/X1 (256 bed), white PLA, 15° lean.
- **Part A, frame** (122.8 × 105.4 × 14.0):
  - **Front:** 2.4 front plate. Window = photo area with 0.7 overlap on every side and a 1.2 front bevel.
  - **Borders:** about 19.7 top and sides, 23.5 bottom (photo-mat chin).
  - **Sides:** 2.0 skin plus a 5.5 hidden gap inside, for the battery plug and wire on the left and the dial and pin on the right.
  - **Pocket:** 0.3 clearance. The device rests on the bottom wall, so the window lines up when standing.
  - **Locating blocks:** 4 in the side gaps, 0.2 from the device. Left at device y 3–12 and 71–84; right at 3–14 and 72–84. They stay clear of the USB-C, battery socket, long window, buttons and dial.
  - **Top wall:** 1.0 relief for the 2×10 header (device x 54–92).
  - **Left wall:** USB-C opening 14.5 × 8.6, rounded (fits chunky plugs). 1.0 relief in the skin for the battery plug's wire bend.
  - **Right wall:** 4.9 push-pin hole in line with the dial.
  - **Bottom:** wall beveled 15° so the frame sits flat on the desk.
- **Part B, back + stand:**
  - **Plate:** 2.5 thick with 0.25 edge clearance. 8 crush ribs (0.15 interference) sit clear of the corner reliefs and the header relief.
  - **Corner reliefs:** 14 × 14 × 1.3, for the screw heads.
  - **Battery pocket:** 46 × 34 × 10 on the USB-C side next to the socket, open toward the device.
  - **Wire groove:** 4 × 1.6 from the left gap.
  - **USB notch:** 1.0.
  - **Stand block:** 102.8 wide; the foot reaches 60 back. A 45° undercut means no supports.
- **Push-pins:**
  - **Shape:** shaft 4.5, disc 7.4. The shaft stands 2.0 proud of the side.
  - **Sizes:** 4 sizes for dial protrusion 2/3/4/5; notch count = size. Together they cover a protrusion of about 0.6–5.3.
- **Checks run:**
  - **Collisions:** no overlap between the frame, back, device (with screw heads and dial), the SH1.0 plug, a 12.5 × 7 USB-C overmold, the 40 × 30 × 8 battery or the resting pin. The only overlap is the intended rib press-fit.
  - **Overhangs:** only short bridges.
  - **Stability:** desk contact runs 0–62 behind the front edge, with the centre of gravity about 29 behind it. It takes about a 60 g push at the top edge to tip it forward.
  - **Bambu Studio 2.9 slice:** frame + pins 57 min / 36 g; back 1 h 26 min / 80 g; no warnings.

## Measurements

| # | What | Value | Notes |
|---|------|-------|-------|
| 1 | Overall width (long side, case outer edges) | 107.24 | calipers |
| 2 | Overall height (short side, case outer edges) | 87.20 | calipers |
| 3 | Thickness, front face to back face (whole stack) | 8.90 | calipers |
| 4 | Left margin: case outer left edge → first photo pixels | ~11.23 | photo upright; approximate |
| 5 | Top margin: case outer top edge → first photo pixels | ~8.35 | approximate |
| 6 | Photo (active area) width | 85.07 | matches panel spec 84.8; use spec 84.8 × 63.6 |
| 7 | USB-C hole on LEFT edge (photo upright): bottom end of case → near end A / far end B | A 17.95, B ~27 | hole ≈ 9 long, center ≈ 22.5 from bottom |
| 8 | USB-C depth: screen face → center of hole | 5.36 | assume side buttons share this PCB plane |
| 9 | RIGHT edge (opposite USB-C) button+dial span from photo-bottom end: A near / B far | A 17.48, B 68.36 | one open slot ≈ 16–70 |
| 10 | Battery socket (LEFT edge) center from photo-bottom end | 42.81 | depth assumed ≈ USB-C plane (5.4 from screen face) |
| 11 | Thickness across a corner screw head | 9.70 | heads protrude ~0.8 → generous corner reliefs in back support |
| 12 | Lowest button opening (RIGHT edge) far end from photo-bottom end | 24.92 | opening 17.48–24.92 → center 21.20; actual actuator 2.95 wide, centered |
| 13 | Dial (black, RIGHT edge, between the two small buttons) length | 10.07 | ~38 from each end → spans ≈38.6–48.6, center ≈43.6. Easier to press than the tiny buttons → use as 'next Jackie'. Protrusion ≈3 (estimate); push-pins printed for 2/3/4/5 |

Derived: right margin ≈ 107.24 − 11.23 − 84.8 ≈ 11.2 (centered). Bottom margin ≈ 87.20 − 8.35 − 63.6 ≈ 15.25 (chin).

## Battery

- Planned: TinyCircuits ASR00012, 1000 mAh, 40 × 30 × 8, SH1.0 lead.

## Assumptions (no measurement taken)

- Case corner radius: pocket uses a small radius (safe if smaller than the device's).
- Top-edge 2×10 header sits within the case outline (flush), per side photo.
- Battery socket, buttons and dial share the USB-C depth plane (~5.4 from screen face). The 7.4 pin disc covers most of the thickness anyway.
- Dial protrusion ≈3 is a guess, so 4 pin sizes are printed.
- Long left-edge window and top-edge header positions are estimated from photos; the blocks and relief keep generous margins.
