// README pictures (make images). The shade shown is the drawn stand-in, never a real photo.
//   view = "lamp"   the lamp assembled, from the front, the cap on
//   view = "cap"    the cap as printed: top face down, the plug up
//   view = "inside" from behind with the back of the shade cut away: the smooth inside, and the LED puck in the base
//   view = "base"   the base from behind and above, the LED puck lifted out
//   view = "under"  the base upside down: plug hole, cord channel, tie pocket, foot recesses
//   view = "tests"  the three fit tests
include <lamp_base.scad>
part = "none";
shade_stl = ".build/shade_img.stl";
view = "lamp";

pla_white = "#f4f1ea";
oak = "#6e4034";          // the base: a rosewood wood-fill PLA
grey = "#8d9499";
led = "#f7efd8";           // the LED puck

if (view == "lamp") {
    color(oak) base();
    color(led) puck_placed();
    color(pla_white) shade_placed();
    color(oak) cap_placed();
}
if (view == "cap") color(oak) cap();
if (view == "inside") {
    color(oak) base();
    color(led) puck_placed();
    color(pla_white) difference() {
        shade_placed();
        translate([-200, 0, -1]) cube([400, 200, 400]);     // the back half (+y)
    }
    color(oak) difference() {
        cap_placed();
        translate([-200, 0, -1]) cube([400, 200, 400]);
    }
}
if (view == "base") {
    color(oak) base();
    color(led) translate([0, 0, 22]) puck_placed();
}
if (view == "under") color(oak) translate([0, 0, base_h]) rotate([0, 180, 0]) base();
if (view == "tests") {
    color(oak) groove_end();
    color(oak) translate([shade_w / 2 - 75, 0, 0]) puck_ring();
    color(oak) translate([0, -(shade_d / 2 + base_margin + 10), 0]) cap_end();
}
