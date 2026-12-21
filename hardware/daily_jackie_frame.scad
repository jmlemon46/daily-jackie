// Daily Jackie — white frame + stand for the CrowPanel 4.2" e-paper
// All dimensions in mm. Source measurements: measurements.md
//
// Coordinates (before the final mirror): FRONT VIEW, photo upright.
//   x → right, y → up, z → back (z = 0 is the front face of the frame).
// The final mirror makes the STL physically correct when viewed from the front.
//
// Export one part at a time:  openscad -D 'part="frame"' -o stl/frame.stl daily_jackie_frame.scad
// part = "frame" | "back" | "plungers" | "assembly"

part = "assembly";
$fn = 64;

// ---------- device (measured) ----------
DW = 107.24;   // width
DH = 87.20;    // height
DT = 8.90;     // thickness (screw heads add ~0.8 at the back corners)
PH_L = 11.23;  // case left edge -> first photo pixel
PH_T = 8.35;   // case top edge  -> first photo pixel
PH_W = 84.80;  // active area (panel spec; measured 85.07)
PH_H = 63.60;
USB_Y0 = 17.95; USB_Y1 = 27.0;   // LEFT edge, from the photo-bottom end
USB_Z  = 5.36;                   // screen face -> centre of the USB-C hole
BAT_Y  = 42.81;                  // LEFT edge battery socket centre
DIAL_Y = 43.6;                   // RIGHT edge dial centre (10.07 long, ~38.6–48.6)
DIAL_P = 3.0;                    // dial sticks out past the case edge (estimate; pins cover ~0.6–5.2)
DIAL_Z = USB_Z;                  // assumed: same PCB plane as the USB-C
HDR_X0 = 54; HDR_X1 = 92;        // TOP edge pin-header zone (from photos; relief only)

// ---------- design ----------
c      = 0.30;  // pocket clearance; in use the device rests on the bottom wall
RIB_C  = 0.20;  // clearance between the side locating blocks and the device
FP     = 2.40;  // front plate thickness
SKIN   = 2.00;  // side skin
GAP    = 5.50;  // hidden side gap (battery plug + wire on the left, dial + pin on the right)
BOT    = 7.50;  // bottom wall (from pocket)
OV     = 0.70;  // bezel overlaps the photo edge by this much on every side
BP     = 2.50;  // back plate thickness
FIT    = 0.25;  // back plate edge clearance
CRUSH  = 0.15;  // crush-rib interference (shave the ribs with a knife if the back is too tight)
LEAN   = 15;    // degrees

PW  = DW + 2*c;                       // pocket
PHh = DH + 2*c;
TOP = SKIN + GAP - c + PH_L - PH_T;   // top border == side border
OW  = PW + 2*(SKIN + GAP);            // outer width
OH  = PHh + BOT + TOP;                // outer height
DZ  = FP + DT + 0.2;                  // back plate front face (device back + 0.2)
FD  = DZ + BP;                        // total frame depth

DX0 = SKIN + GAP + c;   // device left edge (centred left-right)
DY0 = BOT;              // device bottom edge (resting on the bottom wall)
IX0 = SKIN;             // interior left
IW  = PW + 2*GAP;       // interior width
IY0 = BOT;              // interior bottom

// photo window
WX0 = DX0 + PH_L + OV;
WX1 = DX0 + PH_L + PH_W - OV;
WY1 = DY0 + DH - PH_T - OV;
WY0 = DY0 + DH - PH_T - PH_H + OV;
BEVEL = 1.2;

USB_YC  = DY0 + (USB_Y0 + USB_Y1)/2;
USB_ZC  = FP + USB_Z;
BAT_YC  = DY0 + BAT_Y;
DIAL_YC = DY0 + DIAL_Y;
DIAL_ZC = FP + DIAL_Z;

// push-pin
PIN_D    = 4.5;   // shaft (the "button" you press)
PIN_HOLE = 4.9;
DISC_D   = 7.4;   // head inside the gap (must stay between z = FP and DZ)
PIN_OUT  = 2.0;   // how far the shaft stands proud of the side

// stand block + battery cavity (TinyCircuits 40 x 30 x 8 with room)
FOOT_Z = 60;             // how far back the foot reaches
BLK_X0 = 10; BLK_X1 = OW - 10;
CAV_W = 46; CAV_H = 34; CAV_D = 10;
CAV_X0 = BLK_X0 + 2;     // close to the battery socket: short wire run
CAV_Y0 = BAT_YC - CAV_H/2 - 3;
GROOVE_D = 1.6;

// ---------- helpers ----------
module rbox(size, r) {   // rounded-corner box in XY
    hull() for (x=[r, size[0]-r], y=[r, size[1]-r])
        translate([x, y, 0]) cylinder(r=r, h=size[2]);
}
// The desk. Leaning back LEAN degrees, the frame's front-bottom edge (y=0, z=0) sits on it:
// in frame coordinates the desk is the line y = z * tan(LEAN). Keep what is above it.
module floor_keep() {
    rotate([-LEAN,0,0]) translate([-500, 0, -500]) cube(1000);
}

// ---------- part A: frame ----------
module rib(x0, y0d, y1d) translate([x0, DY0+y0d, FP]) cube([GAP+(c-RIB_C), y1d-y0d, DZ-0.3-FP]);

module frame_body() {
    intersection() {
        union() {
            difference() {
                rbox([OW, OH, FD], 3);
                // interior cavity (pocket + side gaps), open to the back
                translate([IX0, IY0, FP]) cube([IW, PHh, FD]);
                // lead-in chamfer around the back opening (helps the back piece go in)
                hull() {
                    translate([IX0, IY0, FD-0.6]) cube([IW, PHh, 0.01]);
                    translate([IX0-0.6, IY0-0.6, FD]) cube([IW+1.2, PHh+1.2, 0.01]);
                }
                // photo window with front bevel
                hull() {
                    translate([WX0, WY0, BEVEL]) cube([WX1-WX0, WY1-WY0, FP]);
                    translate([WX0-BEVEL, WY0-BEVEL, -0.01]) cube([WX1-WX0+2*BEVEL, WY1-WY0+2*BEVEL, 0.01]);
                }
                // relief in the top wall for the pin header on the device's top edge
                translate([DX0+HDR_X0, IY0+PHh-0.01, FP]) cube([HDR_X1-HDR_X0, 1.0, FD]);
                // USB-C opening, left skin: 14.5 x 8.6 rounded rectangle (fits chunky 12.5 x 7 plugs)
                translate([-1, USB_YC, USB_ZC]) hull() for (dy=[-7.25+2, 7.25-2], dz=[-4.3+2, 4.3-2])
                    translate([0, dy, dz]) rotate([0,90,0]) cylinder(r=2, h=SKIN+2);
                // relief in the left skin for the battery plug + wire bend
                translate([SKIN-1.0, BAT_YC-5.5, FP+1.5]) cube([1.01, 11, FD]);
                // push-pin hole, right skin (in front of the dial)
                translate([OW-SKIN-1, DIAL_YC, DIAL_ZC]) rotate([0,90,0]) cylinder(d=PIN_HOLE, h=SKIN+2);
                // front edge chamfer (printable on the bed)
                difference() {
                    translate([-1,-1,-1]) cube([OW+2, OH+2, 1.6]);
                    hull() {
                        translate([0.6,0.6,0]) rbox([OW-1.2, OH-1.2, 0.01], 2.4);
                        translate([0,0,0.6]) rbox([OW, OH, 0.01], 3);
                    }
                }
            }
            // locating blocks in the side gaps: hold the device centred left-right.
            // They stop 0.3 short of the back plate and keep clear of every edge feature.
            rib(IX0, 3, 12);  rib(IX0, 71, 84);                            // left: clear of USB-C, battery socket, long window
            rib(OW-SKIN-GAP-(c-RIB_C), 3, 14); rib(OW-SKIN-GAP-(c-RIB_C), 72, 84); // right: clear of both buttons and the dial
        }
        floor_keep();   // bevels the bottom wall so the frame sits flat on the desk
    }
}

// ---------- part B: back plate + stand ----------
module crush_rib(x, y, dx, dy) {   // small vertical rib on a plate edge, pointing (dx,dy)
    off = FIT + CRUSH - 0.8;
    translate([x + dx*off, y + dy*off, DZ]) {
        cylinder(r1=0.8-(FIT+CRUSH), r2=0.8, h=0.8);   // lead-in
        translate([0,0,0.8]) cylinder(r=0.8, h=BP-0.8);
    }
}
// Spring clip: a flexible finger cut into the plate edge, with a ramped bump at its free tip.
// Local coords: plate edge along +y at x = 0, plate material at x >= 0, outward = -x.
SPR_W = 2.0;    // finger width (in-plane; this is the direction it flexes)
SPR_L = 22;     // finger length
SPR_INT = 0.7;  // how far the bump reaches past the frame wall (nominal); tolerates a looser print
module spring_bump() {
    reach = FIT + SPR_INT;
    hull() {
        translate([-reach, SPR_L-5, 1.4]) cube([reach, 4, BP-1.4]);
        translate([-0.01, SPR_L-5, 0]) cube([0.01, 4, 0.01]);   // lead-in toward the inserted face
    }
}
module spring_cut() {
    translate([SPR_W, 0, -0.01]) cube([1.0, SPR_L+1, BP+0.02]);       // slot behind the finger
    translate([-1, SPR_L, -0.01]) cube([SPR_W+1.01, 1.0, BP+0.02]);   // frees the tip
}
module at_springs(PX0, PY0, PWd, PHd) {
    for (y=[DY0+49]) translate([PX0, y, DZ]) children();                        // left edge
    for (y=[DY0+12, DY0+49]) translate([PX0+PWd, y, DZ]) mirror([1,0,0]) children();  // right edge
    for (x=[DX0+18]) translate([x, PY0+PHd, DZ]) rotate([0,0,-90]) children();  // top edge
}

module back_body() {
    PX0 = IX0 + FIT; PY0 = IY0 + FIT;
    PWd = IW - 2*FIT; PHd = PHh - 2*FIT;
    difference() {
        union() {
            translate([PX0, PY0, DZ]) cube([PWd, PHd, BP]);
            // crush ribs: kept clear of the corner screw reliefs and the top-edge header relief
            for (x=[OW/2-30, OW/2+30]) crush_rib(x, PY0, 0, -1);       // bottom edge
            for (y=[DY0+8, DY0+78])    { crush_rib(PX0, y, -1, 0); crush_rib(PX0+PWd, y, 1, 0); }
            at_springs(PX0, PY0, PWd, PHd) spring_bump();
            intersection() {
                difference() {
                    hull() {
                        translate([BLK_X0, PY0, FD]) cube([BLK_X1-BLK_X0, 80-PY0, 4]);
                        translate([BLK_X0, -20, FD]) cube([BLK_X1-BLK_X0, 50, FOOT_Z-FD]);
                    }
                    // 45° undercut below the plate so it prints without supports
                    translate([-1, PY0, FD]) rotate([90,0,90]) linear_extrude(OW+2)
                        polygon([[0,0], [-300,300], [-300,-300], [0,-300]]);
                }
                floor_keep();
            }
        }
        at_springs(PX0, PY0, PWd, PHd) spring_cut();
        // battery cavity, open toward the device (the device's back closes it)
        translate([CAV_X0, CAV_Y0, DZ-0.01]) rbox([CAV_W, CAV_H, CAV_D+0.01], 2);
        // wire groove: left gap -> cavity
        translate([PX0-1, BAT_YC-2, DZ-0.01]) cube([CAV_X0-PX0+2, 4, GROOVE_D+0.01]);
        // notch for a chunky USB-C plug at the left edge
        translate([PX0-1, USB_YC-7.5, DZ-0.01]) cube([GAP+1, 15, 1.0]);
        // reliefs for the device's back-corner screw heads (~0.8 proud)
        for (x=[DX0-1, DX0+DW-13], y=[DY0-1, DY0+DH-13])
            translate([x, y, DZ-0.01]) cube([14, 14, 1.3]);
    }
}

// ---------- push-pins ----------
// Disc head sits in the right gap against the skin; the shaft stands PIN_OUT proud of the side.
// p = how far the dial sticks out past the case edge; the disc leaves a 0.3 gap to the dial.
// The number of notches in the disc rim = p, so the pins can be told apart.
module plunger(p) {
    disc = (GAP + c) - p - 0.3;
    difference() {
        cylinder(d=DISC_D, h=disc);
        for (i=[0:p-1]) rotate(i*360/p) translate([DISC_D/2, 0, -1]) cylinder(r=0.7, h=disc+2, $fn=24);
    }
    translate([0,0,disc]) {
        cylinder(d=PIN_D, h=SKIN+PIN_OUT-0.5);
        translate([0,0,SKIN+PIN_OUT-0.5]) cylinder(d1=PIN_D, d2=PIN_D-1, h=0.5);
    }
}

module mirrored() translate([OW,0,0]) mirror([1,0,0]) children();

if (part == "frame")    mirrored() frame_body();
if (part == "back")     translate([0,0,-DZ]) mirrored() back_body();
if (part == "plungers") for (i=[0:3]) translate([i*11,0,0]) plunger(DIAL_P - 1 + i);
// analysis helpers (frame coordinates, not mirrored)
if (part == "raw_frame") frame_body();
if (part == "raw_back")  back_body();
if (part == "assembly") rotate([90+LEAN,0,0]) mirrored() {
    color("white") frame_body();
    color("gainsboro") back_body();
    color("dimgray", 0.6) translate([DX0, DY0, FP]) cube([DW, DH, DT]);
    color("black") translate([DX0+PH_L, DY0+DH-PH_T-PH_H, FP-0.05]) cube([PH_W, PH_H, 0.1]);
}
