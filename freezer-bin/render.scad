// README images (make images): same look as the other projects in this repo.
use <freezer_bin.scad>
use <freezer_bin_low.scad>

// The bracketed list is Customizer syntax, not a comment: it makes this a dropdown in the GUI.
// It already sat above the first module, which is where OpenSCAD stops collecting parameters,
// so it was reachable -- it just had no menu.
view = "bin";   // [bin, stack, joint, mouth, break, front, front_plan, back_corner, mini_plate, mini_section, low, low_mouth, pair, pair_section, low_divider_part, low_divider_in]

$fn = 48;

body  = "#e9e7e2";
other = "#8d9499";

// Left half only, so a cut through the wall shows how the parts meet.
module half() {
    intersection() { children(); translate([-400, -400, -40]) cube([400, 800, 800]); }
}

// A slice straight through the left wall at one rim joint, in absolute coordinates so it spans
// both bins: the flange, the gap, and the wall of the bin above sitting inside it. Kept inside
// the solid bands -- the rim above z=142, and the floor's solid border within 14 mm of the wall
// -- so the section reads as material rather than as a row of holes. The y also has to miss the
// floor honeycomb's first hole row, which moved when the cell went to 14 mm.
module joint_clip() {
    intersection() { children(); translate([-106, 58, 141]) cube([18, 26, 29]); }
}

if (view == "bin") color(body) bin();

// The back-left corner from inside, where the side panel meets the back panel. Orthographic and
// square on to the corner, so the two walls are foreshortened by exactly the same amount and the
// honeycombs compare directly -- which is the whole point. Same cell, same web, same frame, and
// the same top and bottom line carried round the corner.
module back_corner_clip() {
    intersection() { children(); translate([-104, 25, -5]) cube([100, 110, 170]); }
}

if (view == "back_corner") color(body) back_corner_clip() bin();

// Straight on to the front, orthographic. The only view in which the top edge of the lip is
// its own true shape rather than a curve seen in perspective: one smoothstep from lip_dip below
// front_h at the centre up to lip_rise above it at the corners, flat nowhere.
if (view == "mouth") color(body) bin();

// A 1 mm slab taken through the middle of the left wall's thickness, seen square on along x.
// Everything in frame is that wall and nothing else, so a pixel is either material or a hole --
// which makes this the view the weight-against-strength sweep is measured from. It is the only
// way to get the worst horizontal cut through the WHOLE wall, frame included: the pattern-region
// measurement is taken inside the field, where side_margin cannot reach it.
if (view == "side_section")
    color(body) intersection() {
        bin();
        // Stops at the rim so the stacking flange, which is wider in y, cannot become the widest
        // row -- the measurement calibrates itself on the widest row being the wall's full depth.
        // stack_pitch(), not `height`: use<> imports modules and functions but NOT variables, so
        // `height` is undefined in this file and the cube would come out degenerate.
        translate([-98, -200, 0]) cube([1, 400, stack_pitch()]);
    }

// Two dividers clicked into the side walls' own holes, at two of the six stops.
if (view == "divider") {
    color(body)  bin();
    color(other) divider_body(-2);
    color(other) divider_body(1);
}

// The divider on its own, as it prints: one flat profile, tabs proud on both ends.
if (view == "divider_part") color(body) divider();

// One tab, close enough to read the shoulder, the split and the barb.
if (view == "divider_tab") color(body) divider();

if (view == "break") color(body) break_test();

if (view == "front") color(body) front_break_test();

// The two front-corner test pieces are identical outside: the fillets stand inside the cavity,
// where the front and side walls meet. A plan slice at mid-lip is the only view that shows them.
if (view == "front_plan")
    color(body) intersection() {
        front_break_test();
        translate([54, -126, 30]) cube([50, 50, 3]);
    }

// Two minis as the plate actually has them: on their backs, back face down, 10 mm apart. This
// is the whole reason the variant exists, and it is also the only view in which the bin's depth
// is vertical. pack_plate does the real placement; this is the picture of it.
if (view == "mini_plate") {
    // The bed, 256 x 256, drawn because without it nothing in the picture says which way up these
    // are: a bin on its back still looks like a bin. The two span y = 0..118 and 128..246, so the
    // slab is set to leave the same margin front and back as pack_plate does.
    color("#c8ccd0") translate([-128, -5, -2]) cube([256, 256, 2]);
    for (i = [0, 1])
        translate([0, i * plate_pitch(), 0])
            color(i == 0 ? body : other) back_down() bin();
}

// A 4 mm slab, which is the only view that shows either of the two things a mini changes: the
// front lip's inner face raked to 42 degrees, so it carries itself with the bin on its back, and
// the flange shifted forward at the back so the back face lies flat on the bed. Drawn as printed
// rather than as designed -- back wall down on the bed, depth running up the page -- because
// both features exist for the printer and neither makes any sense in the design orientation.
//
// Taken at x = 89..93, not on the centre plane: the centre is honeycomb in both the floor and the
// back wall and sections as a row of dashes. Out here both panels have run out. The floor's holes
// are clipped 14 mm in, to 86, and then dilated 1.75 by the grid's open, so they reach 87.75; the
// back panel stops at 70 since it took the side's 22 mm frame, and reaches 71.75 the same way.
// 89 clears both and is still inboard of the side wall at 96, so the cut reads as a profile.
module mid_slab() {
    intersection() { children(); translate([89, -400, -40]) cube([4, 800, 800]); }
}

if (view == "mini_section") color(body) back_down() mid_slab() bin();

if (view == "stack")
    for (i = [0 : 2])
        translate([0, 0, i * stack_pitch()])
            color(i % 2 == 0 ? body : other) bin();

if (view == "joint") {
    color(body)  joint_clip() bin();
    color(other) joint_clip() translate([0, 0, stack_pitch()]) bin();
}

// ---- the low bin ------------------------------------------------------------
// A second design in this project: see freezer_bin_low.scad. Its entry points carry a `low_`
// prefix because both files are `use`d here and they share every other module name -- the last
// `use` would otherwise silently win. (Each file resolves its OWN internal calls in its own
// scope, so the two designs cannot corrupt each other; only names called from here collide.)

if (view == "low") color(body) low_bin();

// Straight on to one end, orthographic: the only view in which the scooped edge is its own true
// shape rather than a curve seen in perspective. It is the big bin's img/mouth.png curve, at the
// same absolute heights, which is the whole claim of the design.
if (view == "low_mouth") color(body) low_bin();

// The pair, as they stand in the freezer: the low bin in front of the big one, touching.
//
// The big bin's extents are written out here rather than read from the file, because `use`
// imports modules and functions but NOT top-level variables -- `depth` is undefined in this
// file. It spans y = -126 (the grab rail, 3 mm proud of a 246 body) to +125.35 (the stacking
// flange, 2.35 proud). The low bin spans +/-70 over its own two rails, so sitting against the
// big bin's rail its centre lands at -126 - 70.
big_front = -126;

if (view == "pair") {
    color(body)  bin();
    color(other) translate([0, big_front - 70, 0]) low_bin();
}

// The same pair cut on the centre plane, which is the view that shows the point: the low bin's
// back edge and the big bin's lip are the same curve at the same height, so the hand going into
// the big bin passes over one exactly level with the other.
if (view == "pair_section")
    intersection() {
        union() {
            color(body)  bin();
            color(other) translate([0, big_front - 70, 0]) low_bin();
        }
        translate([-2, -400, -40]) cube([4, 800, 800]);
    }

// The low bin's divider on its own, as it prints: one flat profile, tabs proud on both ends.
if (view == "low_divider_part") color(body) low_divider();

// Two of them in the bin, at the outer pair of its three stops. Their top edge is the bin's own
// end curve, so looking in, the dividers repeat the shape of the ends rather than cutting a flat
// line across them.
if (view == "low_divider_in") {
    color(body)  low_bin();
    color(other) low_divider_body(-1);
    color(other) low_divider_body(1);
}
