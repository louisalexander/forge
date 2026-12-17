// README images (make images). The bowl views read the built print parts (the carved wall takes
// minutes to build from source), so run `make` first; the Makefile does. Parameters come from
// yarn_bowl.scad, so the weights and feet drawn here follow the design.
include <yarn_bowl.scad>
part = "none";         // draw nothing from yarn_bowl.scad itself

view = "bowl";         // bowl | front | inside | weights | bottom | slot_test | texture_test | sanding_test | inlay

steel  = "#b9bdc2";
rubber = "#2b2b2b";
turn   = 125;          // turns the L (which faces -x) towards the camera

variant = "";         // "" the carved bowl | "_smooth" the smooth variant
module body()  { import(str("yarn_bowl", variant, ".stl"), convexity=10); import(str("yarn_bowl", variant, "_base.stl"), convexity=10); }
module whole() { color(wood) body(); color(silk) import(str("yarn_bowl", variant, "_accent.stl"), convexity=10); color(rose) inlay_part(); }

// one quarter-ounce segment per place in the channels
module segments() for (r=weight_rows) for (i=[0:r[1]-1])
    translate([-r[1]*r[3]/2 + i*r[3] + 0.3, r[0] - weight_seg[1]/2, weight_skin])
        cube([weight_seg[0] - 0.6, weight_seg[1], weight_seg[2]]);

if (view == "bowl" || view == "inside") rotate([0, 0, turn]) whole();
if (view == "front") rotate([0, 0, 270 - inlay_a]) whole();      // the side away from the slot, with the inlaid L
if (view == "inlay") {                                           // the inlay beside its fit-test patch, as they print
    color(rose) import("yarn_bowl_inlay.stl", convexity=10);
    color(wood) translate([0, 60, 0]) import("yarn_bowl_inlay_test.stl", convexity=10);
}

// The print at the pause (z = weight_skin + weight_h): channels open, one side loaded.
if (view == "weights") {
    color(wood) difference() {
        intersection() { shell0(); cylinder(r=200, h=weight_skin + weight_h); }
        pockets();
    }
    color(steel) intersection() { segments(); translate([-200, -200, 0]) cube([400, 200, 50]); }
}

// The underside, bowl turned over: eight recesses, four of them with their feet on.
if (view == "bottom") rotate([180, 0, 0]) {
    color(wood) import("yarn_bowl_base.stl", convexity=10);
    color(rubber) for (i=[0:2:foot_n-1]) rotate([0, 0, (i+0.5)*360/foot_n])
        translate([foot_r, 0, foot_inset - 2]) cylinder(d=12, h=2, $fn=48);
}

if (view == "slot_test") rotate([0, 0, 90]) {
    color(wood) { import("yarn_bowl_slot_test.stl", convexity=10); import("yarn_bowl_slot_test_base.stl", convexity=10); }
    color(silk) import("yarn_bowl_slot_test_accent.stl", convexity=10);
}

if (view == "sanding_test") color(wood) {                       // carved on the left, smooth on the right
    translate([-30, 0, 0]) import("yarn_bowl_sanding_test.stl", convexity=10);
    translate([30, 0, 0]) import("yarn_bowl_sanding_test_smooth.stl", convexity=10);
}
if (view == "texture_test") rotate([0, 0, -90]) color(wood) import("yarn_bowl_texture_test.stl", convexity=10);
