# Daily Jackie frame: print and assembly guide

Files are in `stl/` and already in print orientation, so don't rotate them.

- **Source:** `daily_jackie_frame.scad`
- **Measurements:** `measurements.md`
- **Renders:** `previews/overview.png`

| File | What it is | On the bed |
|------|------------|------------|
| `frame.stl` | Front frame, 122.8 × 105.4 × 14 mm | Face down, so the smooth side shows |
| `plungers.stl` | 4 push-pins for the dial, sized for a dial that sticks out 2, 3, 4 or 5 mm. Each disc's notch count is its size: 3 notches means 3 mm. | Disc down |
| `back.stl` | Back piece: hidden battery pocket plus the stand foot | Flat plate down, block up |

## Print settings

**Bambu Studio presets:**

- Printer: Bambu Lab A1, 0.4 nozzle
- Process: 0.20mm Standard @BBL A1
- Filament: Bambu PLA Basic, white
- Plate: Textured PEI

**Change these:**

- Wall loops: 3
- Sparse infill density: 15%
- Supports: off
- Seam position: Back
- Brim: outer brim on the pins only

Print in two plates, so you can check the fit before the long print:

| Plate | Parts | Time | PLA |
|-------|-------|------|-----|
| 1 | Frame + 4 pins | about 57 min | about 36 g |
| 2 | Back piece | about 1 h 26 min | about 80 g |

These figures come from slicing in Bambu Studio 2.9 with the settings above, which gave no warnings. Everything on one plate takes about 2 h 23 min and 116 g.

## Fit check after plate 1 (5 minutes)

1. **Device in the frame.** Lay the frame face down and drop the device in face down, with its USB-C at the big side opening.
   - It should sit flat.
   - The white frame should hide the device's border on all four sides.
2. **Button.** Plug in USB-C. From inside, put the 3-notch pin through the small round hole, then set the device back in.
   - Press the pin: it should click the dial, and the next Jackie appears.
   - See "Choosing a pin" below if it doesn't.
3. **If anything is off, stop before plate 2.** That means the device is tight, it rocks, or no pin works. The fix is a quick change in the `.scad` file.

## Assembly

1. **Pin.** From inside the frame, push the pin's shaft out through the small round hole. That hole is in the wall opposite the big USB-C opening, and the disc stays inside.
2. **Device.** With the frame face down, set the device in face down:
   - its USB-C goes at the big opening and its dial at the pin;
   - keep the pin's disc flat against the wall while you lower it.
3. **Back piece.** Press it in flat side first, with the block facing out:
   - the long foot goes at the bottom, on the side with the wider frame border;
   - push until it's flush. Four springy clips cut into its edges (thin fingers with a bump at the tip) press against the frame walls and hold it in.
4. **Test.** Stand it up and press the pin: the next Jackie should appear. To keep the frame from sliding, steady it with a finger on the opposite side.

### Choosing a pin

- **Pressing does nothing:** the dial sticks out less than the pin assumes. Use the pin with **fewer** notches.
- **It clicks by itself, or keeps refreshing:** the dial sticks out more than the pin assumes. Use the pin with **more** notches.

## Adding the battery later

TinyCircuits ASR00012, 1000 mAh, 40 × 30 × 8 mm.

1. **Check polarity first.** The battery's red wire must match the **+** marking at the board's battery socket.
2. **Open it.** Grip the foot and pull the back piece straight back.
3. **Plug it in.** Plug the battery into the small socket next to the USB-C. The plug and the wire bend sit in the hidden gap on that side, where a small recess in the wall leaves room for the bend.
4. **Route and close.** Lay the wire in the groove on the back piece's flat face, which runs from the edge into the pocket.
   - Set the battery in the pocket, which is 46 × 34 × 10 mm. A square of foam tape stops rattling.
   - Press the back piece on.

## Fit notes

- **Back piece too tight:** shave a little off the bumps on the clip tips, or the small ribs on its edges.
- **Back piece too loose:** put a strip of tape on the clip bumps. If it's still loose, raise `SPR_INT` in the `.scad` file and reprint the back.
- **Pin sticks in its hole:** twist a 5 mm drill bit through the hole by hand, or sand the shaft.
- **USB-C cable:** the opening fits plugs up to about 14 × 8 mm.
- **Window:** it overlaps the photo by 0.7 mm on each side, so the device's own border never shows.
- **Still guesses:**
  - how far the dial sticks out (about 3 mm), which is why there are 4 pins;
  - where the dial sits across the device's thickness. The 7.4 mm disc covers nearly the whole thickness, so it hits the dial anyway.

Variables in the `.scad` file, if something needs changing:

| Variable | What it controls |
|----------|------------------|
| `DIAL_P` | How far the dial sticks out (sets the pin sizes) |
| `OV` | How far the window overlaps the photo |
| `c` | Pocket clearance |
| `FIT` | Back piece edge clearance |
| `CRUSH` | Rib press-fit |
| `SPR_INT` | How hard the back piece's spring clips grip |
| `LEAN` | Stand angle |
