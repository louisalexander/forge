// README images (make images): same look as the other projects in this repo.
use <stocking_hanger.scad>

view = "hanger";       // hanger | mantle | parts | test

$fn = 48;

body  = "#e9e7e2";
oak   = "#c8b08a";
arm_c = "#8d9499";
cl_c  = "#b4553a";
hk_c  = "#5b7c6b";

w    = hanger_width();
m    = hanger_mantle();
face = hanger_face();
b    = hanger_band();

// As it hangs: the arm on top, the extrusion running across the mantle's front edge.
module in_use() { rotate([90, 0, 0]) children(); }

// A mantle to hang it on: top face against the underside of the arm, front edge against the
// inside of the clamp. Only as far back as the picture needs.
module mantle_slab() {
    translate([face - 95, -b / 2 - m, -14]) cube([95, m, w + 28]);
}

if (view == "hanger") color(body) hanger();

if (view == "test") color(body) grip_test();

// The three elements of the centreline, each in its own colour: straight arm, clamp arc,
// hook arc. Flat on, so the tangency at each junction reads.
if (view == "parts") {
    color(arm_c) linear_extrude(w) arm_band();
    color(cl_c)  linear_extrude(w) clamp_band();
    color(hk_c)  linear_extrude(w) hook_band();
}

// Seated on a mantle.
if (view == "mantle") in_use() {
    color(body) hanger();
    color(oak)  mantle_slab();
}
