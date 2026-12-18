// Lithophane lamp: the base, with a pocket for a round USB LED puck, and its fit tests.
// The shade itself comes from litho.py; the numbers the two share are checked by tests/test_params_sync.py.
//
// Frame: z up from the table, the lamp's front towards -y, the cord leaves at the back (+y).

// ---- the shade's outline (same as layout.Params; the Makefile passes all three to both) ----
shade_w = 150;        // point to point, outside
shade_d = 70;         // front to back at the middle, outside
tip_r = 6;            // rounding of the two side points
t_max = 2.8;          // thickest wall: the collar that sits in the groove
collar_bottom = 8;    // height of that collar

// ---- base ----
base_margin = 8;      // base outline = shade outline grown by this
base_h = 24;
groove_clear = 0.2;   // each side of the collar; to be fit-tested (groove_end)
top_round = 4;        // rounding of the top edge
bottom_chamfer = 1;

// ---- the light: a round 5 V USB LED puck (Bambu LED Lamp Kit 001 or a copy), not measured yet ----
puck_d = 59;          // placeholder: the puck's diameter
puck_h = 18;          // placeholder: its height (listings say 18 or 8); the pocket is this deep
plug_pass_d = 20;     // placeholder: hole in the pocket floor the USB plug and switch pass down through
puck_clear = 0.6;     // on diameter; to be fit-tested (puck_ring)
cord_w = 7;           // channel width
cord_h = 4;           // channel depth under the base
foot_d = 10;
foot_depth = 1;

// the cap: a lid on the shade's open top, so the lamp does not light the ceiling
shade_h = 130;        // the shade's height (layout.py)
cap_over = 2;         // the lid overhangs the shade by this all round
cap_t = 3;            // lid thickness
cap_chamfer = 1;      // on the lid's top edge
cap_plug_h = 5;       // the ring that stands down into the shade's rim
cap_plug_w = 2;       // its wall
cap_clear = 0.2;      // each side between the plug and the rim; to be fit-tested (cap_end)

shade_stl = ".build/shade_render.stl";   // coarse stand-in shade, for the check and the pictures
part = "base";        // base | cap | puck_ring | groove_end | cap_end | check | assembly

$fn = 96;
eps = 0.01;

// ---- the pointed oval ----
function _arc(c, r, a0, a1, n) = [for (i = [0 : n]) c + r * [cos(a0 + (a1 - a0) * i / n), sin(a0 + (a1 - a0) * i / n)]];

// The shade's outline grown by delta (negative: shrunk). Two face arcs and two tip fillets, as in outline.py.
module outline2d(delta = 0) {
    w = shade_w + 2 * delta;
    d = shade_d + 2 * delta;
    r = tip_r + delta;
    xc = w / 2 - r;
    R = (xc * xc + d * d / 4 - r * r) / (d - 2 * r);
    yc = R - d / 2;
    a = atan2(xc, yc);
    polygon(concat(
        _arc([0, yc], R, -90 - a, -90 + a, 120),      // front face
        _arc([xc, 0], r, a - 90, 90 - a, 24),         // right point
        _arc([0, -yc], R, 90 - a, 90 + a, 120),       // back face
        _arc([-xc, 0], r, 90 + a, 270 - a, 24)));     // left point
}

module slice(delta, z) { translate([0, 0, z]) linear_extrude(eps) outline2d(delta); }

// ---- base ----
module base_body() {
    hull() {
        slice(base_margin - bottom_chamfer, 0);
        slice(base_margin, bottom_chamfer);
        for (i = [0 : 8]) let (t = 90 * i / 8)
            slice(base_margin - top_round * (1 - cos(t)), base_h - top_round + top_round * sin(t) - eps);
    }
}

module groove() {
    translate([0, 0, base_h - collar_bottom]) linear_extrude(collar_bottom + 1) difference() {
        outline2d(groove_clear);
        outline2d(-t_max - groove_clear);
    }
}

function foot_xy() = [shade_w / 2 - 25, shade_d / 2 - 19];

module base() {
    back = shade_d / 2 + base_margin;
    difference() {
        base_body();
        groove();
        // the puck lies in this pocket, face up and flush with the top; its plug goes down the hole
        translate([0, 0, base_h - puck_h]) cylinder(d = puck_d + puck_clear, h = puck_h + 1);
        translate([0, 0, -1]) cylinder(d = plug_pass_d, h = base_h);
        // a cable that leaves the puck's edge instead drops through this slot at the back of the pocket
        translate([-cord_w / 2, 0, -1]) cube([cord_w, (puck_d + puck_clear) / 2, base_h]);
        // cord channel underneath, out the back, with a pocket for a cable tie head (strain relief)
        translate([-cord_w / 2, 0, -1]) cube([cord_w, back + 1, cord_h + 1]);
        translate([-6, back / 2 - 4, -1]) cube([12, 8, 6 + 1]);
        // stick-on feet
        for (sx = [-1, 1], sy = [-1, 1])
            translate([sx * foot_xy()[0], sy * foot_xy()[1], -1]) cylinder(d = foot_d, h = foot_depth + 1);
    }
}

// The puck itself, for the pictures.
module puck_placed() { translate([0, 0, base_h - puck_h]) cylinder(d = puck_d, h = puck_h); }

// ---- the shade, for the check and the pictures ----
module shade_placed(lift = 0) { translate([0, 0, base_h - collar_bottom + lift]) import(shade_stl, convexity = 10); }

// ---- cap ----
// As printed: the top face on the bed, the plug pointing up. The plug's free end tapers in 0.6 as a lead-in.
module cap() {
    lead = 0.6;
    d = -t_max - cap_clear;
    hull() {
        slice(cap_over - cap_chamfer, 0);
        slice(cap_over, cap_chamfer);
        slice(cap_over, cap_t - eps);
    }
    difference() {
        hull() {
            slice(d, cap_t - eps);
            slice(d, cap_t + cap_plug_h - lead);
            slice(d - lead, cap_t + cap_plug_h - eps);
        }
        translate([0, 0, cap_t]) linear_extrude(cap_plug_h + 1) outline2d(d - cap_plug_w);
    }
}

// On the lamp: turned over, the lid resting on the shade's top edge.
module cap_placed(lift = 0) {
    translate([0, 0, base_h - collar_bottom + shade_h + cap_t + lift]) rotate([0, 180, 0]) cap();
}

// ---- fit tests ----
// One pointed end of the base (groove included) and, beside it, the matching end of the shade's collar.
module groove_end() {
    cut = 30;
    x0 = shade_w / 2 - cut;
    intersection() {
        base();
        translate([x0, -100, -1]) cube([200, 200, 100]);
    }
    translate([0, shade_d + base_margin + 6, 0]) intersection() {
        linear_extrude(collar_bottom + 6) difference() { outline2d(0); outline2d(-t_max); }
        translate([x0, -100, -1]) cube([200, 200, 100]);
    }
}

// One pointed end of the cap, to try in the top of the shade (or in the collar piece of groove_end:
// the collar and the rim are the same thickness).
module cap_end() {
    cut = 30;
    intersection() {
        cap();
        translate([shade_w / 2 - cut, -100, -1]) cube([200, 200, 100]);
    }
}

// The top 6 mm of the puck pocket as a ring: the puck should drop in without rattling.
module puck_ring() {
    translate([0, 0, -(base_h - 6)]) intersection() {
        base();
        translate([0, 0, base_h - 6]) cylinder(d = puck_d + puck_clear + 4, h = 7);
    }
}

if (part == "base") base();
if (part == "cap") cap();
if (part == "cap_end") cap_end();
if (part == "puck_ring") puck_ring();
if (part == "groove_end") groove_end();
if (part == "assembly") { base(); puck_placed(); shade_placed(); cap_placed(); }
// Must come out empty: the shade, standing in its groove, shares no volume with the base, the puck or
// the cap. The shade rests on the groove floor and the cap on the shade, so they touch there; each is
// lifted 0.01 off the one below so that touching face does not come out as a zero-thickness sliver.
if (part == "check") intersection() {
    union() { base(); puck_placed(); cap_placed(lift = 0.02); }
    shade_placed(lift = 0.01);
}
