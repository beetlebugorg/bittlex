// The screw pod on the robot, for editing. The pod parts are the installed STLs of the screw version (robot frame, Y up), rotated to Z-up.
// Put a change in mod_body(), mod_panel() or mod_door(). Each one imports its part now and has no change yet.
R = "../..";
P = str(R, "/bittle_platform");
S = str(R, "/bittle_pi_addon/stl/screw/installed");

M = str(R, "/bittle_pi_addon/stl/screw/models");

show_robot = true;     // false: the part alone
show_cover = true;     // the cover (lid) with the snap clips and the USB-C slot
show_panel = false;     // the panel hides the floor from above
show_door = true;
show_head = true;      // the robot's head (hide it to see the pod and the frame from the front)
show_tail = true;      // the robot's tail (the SnapPodX robot has none)
show_pi = true;        // the Raspberry Pi Zero 2 W and its microSD card (not a printed part)
show_pisugar = true;   // the PiSugar S board and its battery (not a printed part)
show_mic = true;       // the SPH0645 microphone board (not a printed part)
show_amp = true;       // the NS4168 amplifier board (not a printed part)
show_speaker = true;   // the 3 W speaker (not a printed part)
xray = false;          // draw the pod and the cover see-through so the parts inside show
section = false;       // true: cut away the near half

$vpt = [0, 0, 20];
$vpr = [60, 0, 320];
$vpd = 330;

// The hole in the pod floor over the BiBoard pin header (UART_X, UART_Z) is a big cutout against the left wall (X -27.61 to -20.6, Z -32.9 to -11.6).
// Fill it back in and leave only the opening around the header: from the wall (X -27.61) to 1.5 mm past the header on the inside (X -23.23), and from
// 1.5 mm past the header at the head end (Z -26.6) to the old edge of the hole at the other end (Z -11.6, 0.8 mm past the header end).
// The header is X -27.27 to -24.73, Z -25.1 to -12.4. Its side toward the wall has 0.34 mm to the wall, as it did before.
FILL_Y = [25.95, 27.5];        // the pod floor: underside 26.0, top 27.5
HOLE_X = [-27.7, -20.5];       // the old hole, a little bigger so the fill overlaps the floor around it
HOLE_Z = [-33.0, -11.5];
OPEN_X = [-27.7, -23.23];      // the opening that stays
OPEN_Z = [-26.6, -11.5];
// The second hole in the floor, at the head end, past the header: open from X -25.5 to -12.5 and from Z -26.5 to the head-end edge of the floor (Z -37.8).
HEAD_X = [-26.0, -12.4];       // a little past the hole on both sides, so the fill overlaps the floor
HEAD_Z = [-35.2, -26.4];       // the floor at the head-end edge (Z -37.8 to -35) comes from the mirrored right side in window_fill(), so it follows the rounded corner
module header_fill() {
    translate([HOLE_X[0], FILL_Y[0], HOLE_Z[0]]) cube([HOLE_X[1] - HOLE_X[0], FILL_Y[1] - FILL_Y[0], HOLE_Z[1] - HOLE_Z[0]]);
    translate([HEAD_X[0], FILL_Y[0], HEAD_Z[0]]) cube([HEAD_X[1] - HEAD_X[0], FILL_Y[1] - FILL_Y[0], HEAD_Z[1] - HEAD_Z[0]]);
}
module header_opening() {
    translate([OPEN_X[0] - 0.01, FILL_Y[0] - 0.1, OPEN_Z[0]]) cube([OPEN_X[1] - OPEN_X[0] + 0.01, FILL_Y[1] - FILL_Y[0] + 0.2, OPEN_Z[1] - OPEN_Z[0]]);
}
// The window in the head-end (front) wall, above the floor: open from X -25.5 to -12.5, from the floor (Y 27.5) up to a slanted top, through the wall.
// The pod is the same on both sides except for this window, so it is filled with the right side of the body mirrored across X = 0 (the part of it
// at the head end, Z -37.8 to -35, Y 26 to 34). That gives the same rounded corner outside and inside as the right side has.
module window_fill() {
    render() intersection() {     // render(): evaluated as one solid, since the preview draws an intersection of two imported meshes with holes in it
        mirror([1, 0, 0]) import(str(S, "/pod_body.stl"));
        translate([-30, 26, -38]) cube([30 - 12.4, 8, 3]);
    }
}

// Shallow grooves (1 mm wide, 0.4 mm deep, floor top 27.1 instead of 27.5) in the floor near the window: along X at Z -34 to -33 (from X -12.5 on),
// along Z at X -12 to -11, and along X at Z -27 to -26 (X -20.5 to -11). A flat plate over the floor there brings them up to the floor top. It stops at
// X -5; the groove goes on to X 23 past that.
FLAT_X = [-21.0, -5.0];
FLAT_Z = [-34.5, -25.5];
module floor_flat() { translate([FLAT_X[0], 27.0, FLAT_Z[0]]) cube([FLAT_X[1] - FLAT_X[0], 27.5 - 27.0, FLAT_Z[1] - FLAT_Z[0]]); }

module mod_body() {
    import(str(S, "/pod_body.stl"));
    difference() { header_fill(); header_opening(); }
    window_fill();
    floor_flat();
}
module mod_panel() { import(str(S, "/pod_panel.stl")); }
module mod_door()  { import(str(S, "/pod_door.stl")); }

// The USB-C opening of the BiBoard, copied from bittleXSnapPodX (the port is on the right edge and faces +X; X 23.04 to 28.8, Z 12.1 to 21.77,
// Y 15.5 to 18.7). A rounded slot 12 wide along the body by 7 tall, centered on the port, cut from just inside the port face out through the lid.
USBC_Y = (15.5 + 18.7) / 2;
USBC_Z = (12.096 + 21.7728) / 2;
USBC_W = 12.0;
USBC_H = 7.0;
module usbc_opening() {
    translate([27.5, 0, 0]) rotate([90, 0, 90]) linear_extrude(20)     // 2D (y, z) -> 3D, extruded along +X
        translate([USBC_Y, USBC_Z]) offset(r = 3) square([USBC_H - 6, USBC_W - 6], center = true);
}
// ---- Lock design A: snap clips, part of the lid ----------------------------------------------------------------------------------------------
// Two clips on each side, each 18 mm wide, at Z -23 to -5 and 5 to 23. A clip is a flexing strap that hangs from the lid, just above the foot, outside
// the frame rail, 13.5 to 15 mm down past the rail. At its bottom a lip goes 1.2 mm in under the rail. The pieces follow the rail, which gets wider and
// deeper toward the servo ends, so everything is a straight blend between stations 2 mm apart in Z. A web joins the strap to the skin of the lid
// (Y 11.8 to 13.2, under the USB-C opening) and a small gusset in the inside corner spreads the bending at the root.
// Fit (checked by moving the lid down the frame in 0.1 mm steps against the rail section at six places along the clip):
//  - snap-over: the strap must give 1.25 mm (the lip goes 1.2 mm in, and 0.05 more to clear the rail face). Strain 0.8 to 1.0 %, from 1.5 t d / L^2.
//    The lip goes in under the flat part of the underside of the rail, not under its rounded edge, so a pull cannot slide it back out.
//  - play: 0.10 mm up and down (the lip is 0.10 mm under the rail), 0.3 mm in and out on each side.
//  - the strap is 1.0 mm thick (2 walls of the 0.5 mm Cura lines), bends about 5 N per clip. It is PETG or PLA; PETG has more margin.
// To seat the lid you push it down; the slanted lead-in on each lip rides over the rounded bottom edge of the rail and bends the strap out. To
// release it, pull the tab at the bottom of each clip outward (both sides) and lift the lid.
function rail_face(z) = 33.0 + 0.0051 * z * z;       // outer face of the frame rail (fit to the reference rail)
function rail_low(z) = 0.35 - 0.00327 * z * z;       // underside of the rail where the lip meets it (fit to the reference rail)
function lid_out(z) = 32.4 + 0.005 * z * z;          // outer edge of the lid foot
SN_T = 1.0;              // strap thickness (2 walls)
SN_GAP = 0.3;            // strap to rail face
SN_BITE = 1.2;           // how far the lip goes in under the rail
SN_LIPGAP = 0.10;        // lip top to the underside of the rail
SN_ROOT = [11.8, 13.2];  // Y of the web
SN_WINDOWS = [[-23, -5], [5, 23]];
module sn_loft(f, za, zb) {
    for (z = [za : 2 : zb - 2]) hull() {
        translate([0, 0, z]) linear_extrude(0.01) polygon(f(z));
        translate([0, 0, z + 2]) linear_extrude(0.01) polygon(f(z + 2));
    }
}
function sn_ltop(z) = rail_low(z) - SN_LIPGAP;
function sn_beam(z) = let(x0 = rail_face(z) + SN_GAP, x1 = x0 + SN_T, yb = sn_ltop(z) - 1.0) [[x0, yb], [x1, yb], [x1, SN_ROOT[1]], [x0, SN_ROOT[1]]];
function sn_lip(z) = let(x0 = rail_face(z) + SN_GAP, x1 = x0 + SN_T, lx = rail_face(z) - SN_BITE, yt = sn_ltop(z), yb = yt - 1.0)
    [[x1, yb], [lx + 1.2, yb], [lx, yt - 0.2], [lx, yt], [x1, yt]];
function sn_tab(z) = let(x1 = rail_face(z) + SN_GAP + SN_T, yb = sn_ltop(z) - 1.0) [[x1, yb], [x1 + 1.4, yb], [x1 + 1.4, yb + 2.4], [x1, yb + 2.4]];
function sn_web(z) = let(x1 = rail_face(z) + SN_GAP + SN_T) [[lid_out(z) - 0.5, SN_ROOT[0]], [x1, SN_ROOT[0]], [x1, SN_ROOT[1]], [lid_out(z) - 0.5, SN_ROOT[1]]];
function sn_gusset(z) = let(x0 = rail_face(z) + SN_GAP) [[x0 - 1.2, SN_ROOT[0]], [x0, SN_ROOT[0]], [x0, SN_ROOT[0] - 1.2]];
module snap_clip(za, zb) { for (f = [function(z) sn_beam(z), function(z) sn_lip(z), function(z) sn_tab(z), function(z) sn_web(z), function(z) sn_gusset(z)]) sn_loft(f, za, zb); }
module snap_clips() { for (w = SN_WINDOWS) { snap_clip(w[0], w[1]); mirror([1, 0, 0]) snap_clip(w[0], w[1]); } }

// The lid has a notch in its head-end edge (X -25 to -12.5, Z -37 to -27) for the BiBoard, open to the pod floor above. The lid is the same on both
// sides except for this notch, so it is filled with the right side of the lid mirrored across X = 0 (X -26 to -12.4, Z -37.5 to -26.5). The slot
// for the Pi header (X -27.6 to -20.6, Z -26.5 to -11.6) is not touched.
module lid_notch_fill() {
    render() intersection() {
        mirror([1, 0, 0]) import(str(S, "/cover_screw.stl"));
        translate([-26, 0, -37.5]) cube([26 - 12.4, 30, 37.5 - 26.5]);
    }
}
// The Pi header slot in the lid is tightened to the same room as the opening in the pod floor: 1.5 mm past the header on the inside, so the slot now
// ends at X -23.23 (it ran to -20.6). The wall side (0.33 mm to the header), the head end (Z -26.5) and the far end (Z -11.6) stay as they were.
// Filled the same way, with the right side of the lid mirrored (X -23.23 to -20.3, Z -26.6 to -11.4).
module lid_slot_fill() {
    render() intersection() {
        mirror([1, 0, 0]) import(str(S, "/cover_screw.stl"));
        translate([-23.23, 0, -26.6]) cube([23.23 - 20.3, 30, 26.6 - 11.4]);
    }
}
module mod_cover() { difference() { union() { import(str(S, "/cover_screw.stl")); snap_clips(); lid_notch_fill(); lid_slot_fill(); } usbc_opening(); } }

module scene() {
    difference() {
        union() {
            color("#f2f2ef", xray ? 0.25 : 1) mod_body();
            if (show_panel) color("#e8641b", xray ? 0.25 : 1) mod_panel();
            if (show_door) color("#f2c21c", xray ? 0.25 : 1) mod_door();
            if (show_cover) color("#34363b", xray ? 0.25 : 1) mod_cover();
            if (show_pi) { color("#2e9b4f") import(str(M, "/pizero.stl")); color("#c9c9c9") import(str(M, "/sd_card.stl")); }
            if (show_pisugar) { color("#3b6fd6") import(str(M, "/pisugar_s.stl")); color("#4a4c52") import(str(M, "/battery.stl")); }
            if (show_mic) color("#d6453b") import(str(M, "/mic_sph0645.stl"));
            if (show_amp) color("#8a3bd6") import(str(M, "/amp_ns4168.stl"));
            if (show_speaker) color("#4a4a4f") import(str(M, "/speaker.stl"));
            if (show_robot) robot();
        }
        if (section) translate([-200, -200, -200]) cube([200 + 12, 400, 400]);
    }
}

module robot() {
    // the two side rails of the frame (the Petoi side shoulders), the right one from the reference STL and the left one its mirror image
    color("#3a3c42") import(str(P, "/reference/Bittle_SideShoulder.stl"));
    color("#3a3c42") mirror([1, 0, 0]) import(str(P, "/reference/Bittle_SideShoulder.stl"));
    color("#26272b") import(str(P, "/reference/Bittle_FrontPlate.stl"));
    for (n = ["rear_plate", "neck_mount"]) color("#26272b") import(str(P, "/stl/robot/", n, ".stl"));
    if (show_head) color("#3a3b40") import(str(P, "/stl/robot/head.stl"));
    if (show_tail) color("#3a3b40") import(str(P, "/stl/robot/tail.stl"));
    color("#4a4c52") import(str(P, "/stl/robot/battery.stl"));
    color("#26272b") import(str(P, "/stl/robot/hip_servos.stl"));
    for (h = ["lf", "rf", "lr", "rr"]) {
        color("#f2a71c") import(str(P, "/stl/robot/thigh_", h, ".stl"));
        color("#2c2d31") import(str(P, "/stl/robot/shank_", h, ".stl"));
    }
}

rotate([90, 0, 0]) scene();
