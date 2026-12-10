// freezer_bin.scad -- open-front stackable storage bin with honeycomb walls.
//
// Sized to the largest footprint a Bambu P2S bed takes: the printable area is 256 x 256 with an
// exclusion L (28 x 28 at the front left, plus an 8 mm strip up the left edge), so a 204 mm wide
// part clears it and can use nearly the whole 256 in Y. 250 mm over the flange leaves 3 mm either end.
//
// Stacking: the top rim carries a flange that rises above it and wraps the bin above. Bins sit
// wall-on-wall at a pitch of `height`, located by the flange. The front lip is low and the side
// walls slope down to it, so a stacked bin leaves a `height - front_h` opening into the one below.

// ---- what to render ---------------------------------------------------------
// Which object this file renders. The Makefile overrides it per target with -D 'part="name"',
// which wins over whatever is written here.
//
// It lives up here rather than down beside the switch that reads it because OpenSCAD's
// Customizer stops collecting parameters at the first module or function definition -- the last
// one it sees in this file is `$fn`, a few lines above `function stack_pitch()`. A `part`
// declared next to the switch is invisible in the GUI, and the only way to change pieces is to
// edit the string by hand. Check with: openscad --export-format param -o p.json freezer_bin.scad
//
// The bracketed list is Customizer syntax, not a comment: it makes this a dropdown. Three of
// its entries do not draw a solid, and that is correct rather than broken:
//   stack_check     an intersection that must come out EMPTY. Empty is the pass.
//   none            draws nothing, for when only a measurement is wanted.
//   pattern_region  2D. It previews flat in the XY plane and exports to SVG or DXF; F6 to an
//                   STL says "not a 3D object". pattern_plate is the 3D version of it.

// Which piece to render
part = "bin";   // [bin, back_down, break_test, front_break_test, stack_test_top, stack_test_bottom, stack_check, pattern_plate, pattern_region, none]

// ---- cold test piece --------------------------------------------------------
// A small bin for cold-soaking in the freezer before committing to the full print. Everything
// that decides whether this design survives -21 C is left at full size -- wall, cell, web,
// floor, fillet, flange and stacking clearance -- and only the overall box shrinks. A uniform
// scale would thin the walls and close the stacking gap, and then it would be testing a
// different object. Build it with: make freezer_bin_cold_test.stl
cold_test   = false;

// ---- mini: two on one plate, printed on its back ----------------------------
// Two full-size bins cannot share a plate -- one is 204.7 x 251.35 on a 256 x 256 bed. Laid on
// its back, though, the bin's bed footprint becomes width x (height + collar_h) and its depth
// becomes the print's Z, so height is what buys plate room. Two need
// 2 * (height + collar_h) + 10 <= 246, which puts the ceiling at height = 112.
//
// Be clear about what that is worth, because it is less than it looks: measured on this
// project's own P2S profile, two minis on one plate take 17 h 11 m and 494.28 g, against
// 2 x 8 h 43 m and 2 x 247.19 g printed one at a time -- 15 minutes and a tenth of a gram.
// Print time tracks material deposited, so a 2-up plate batches two jobs, it does not speed
// either one up. It is one print to start, not half the hours.
//
// What the orientation does buy is the thing that actually broke. Both full-size failures were
// horizontal layer marks on a full-width flat face. On its back the bin has no horizontal layer
// planes at all -- they run parallel to the back wall -- so the front-lip-to-side-wall junction
// that broke twice is continuous in-plane material: 43 MPa instead of 20. The cost is the floor's
// 110 mm cantilever over the opening, which is in-plane today and becomes across-layers.
//
// Two things have to change for the bin to print that way, and both are mini-only:
//   front_ramp   the lip's inner face is a horizontal roof in that orientation, 192 x 46 of it
//                247 mm up. Raked, it carries itself. See front_ramp below.
//   flat_back    a flange that grows outward at the back stands 2.35 mm proud of the 135 cm2
//                face that is supposed to be the bed. See flat_back below.
mini        = false;

// ---- size -------------------------------------------------------------------
width       = cold_test ?  90 : 200;   // X, left to right
depth       = cold_test ?  60 : 246;   // Y, front to back (250 over the flange)
height      = cold_test ?  70 : mini ? 112 : 150;   // Z, and the stacking pitch
corner_r    = 8;      // outer corner radius

// ---- shell ------------------------------------------------------------------
// One thickness for the whole shell, the same as the floor. The walls and the floor are then the
// same plate in two orientations, which is what makes the honeycomb below a single pattern.
wall        = 4.0;
// Back to 4 now the floor is solid. The extra millimetre was bought to fight sag -- the floor
// does not break, peak bending stress under a full bin is 0.49 MPa against PETG's 43 in-plane,
// but a perforated 4 mm one deflects about 2 mm at the centre under 65 N of frozen food. A
// SOLID 4 mm floor is 2.08x that stiffness, which is more than the perforated 5 mm it replaces,
// so the millimetre has nothing left to buy.
floor_t     = 4.0;
bottom_ch   = 0.6;    // chamfer round the bottom edge: lead-in, and no elephant foot on the fit
fillet_r    = 4.0;    // radius at the floor-to-wall junction. The loaded floor flexes a millimetre
                      // or two and this corner is the highest-stressed line in the part; cold PETG
                      // is notch-sensitive, so it gets a radius rather than a sharp internal edge.

// ---- open front -------------------------------------------------------------
front_h     = cold_test ? 25 : mini ? 30 : 56;    // height of the front lip
slope_run   = cold_test ? 45 : 110;    // how far back the side walls rise to full height
front_curve = true;   // false = a straight diagonal; true = a quarter-ellipse sweep
curve_steps = 48;

// The second full-size print broke at a layer mark just above the front lip, under outward
// pressure. The cause is at the two front corners, and it is three things on one layer:
//
//   a notch     the quarter ellipse left the lip with a vertical tangent, so where the side wall
//               still has material -- only at the corners -- it landed on the lip's top face as a
//               90 degree inside corner. Printed root radius about 0.25 against a 4 mm wall.
//   a step      the front lip is 21% of the perimeter at that height, 200 mm of 892, and all of
//               it vanished between one layer and the next: 3926 mm of extrusion at z = 47.00
//               against 2975 at z = 51.08. The closed ring became an open U in 0.24 mm.
//   the weak    both landed on the same flat full-width horizontal face, which is necessarily a
//   plane      single layer boundary. 20 MPa across the layers against 43 in plane.
//
// front_s takes out the notch, lip_rise takes out the step. Measured, both together are lighter
// and faster than the bin that broke. See DESIGN.md, 2026-11-24.
front_s      = true;   // the sweep is a smoothstep: zero slope at the lip AND at the rim, so it
                       // has a corner at neither end. false restores the quarter ellipse.
// A mini has no horizontal layer plane above the lip to protect, so the scoop has no job to do
// there and is switched off: it would also make the ramp below a swept surface instead of a
// prism, for nothing. front_s stays on -- the notch it removes is a stress riser in any
// orientation, not an artefact of the layer direction.
lip_rise     = cold_test ? 8 : mini ? 0 : 18;   // how much higher the lip's top edge is at the corners
// How far the lip's top edge drops BELOW front_h at mid-span. With lip_rise above it, the top
// edge becomes one continuous smoothstep from the middle of the bin out to the corner: dipped in
// the centre, swept up at the ends, flat nowhere. That is the shape, and it is also the reason
// the run below is the full half-width -- a run shorter than that leaves a flat section in the
// middle with the curve tacked on outside it, which is what this replaces.
//
// It is not only looks. The opening into the bin below is height - (front_h - lip_dip) at
// mid-span, so the dip is reach: 108 mm at the centre against 100 before, still 82 at the
// corners. What it costs is retention -- loose round things sit 8 mm closer to getting out --
// and 0.36 L of the volume held below the lip, measured, 2.09 L down to 1.73.
lip_dip      = cold_test ? 3 : mini ? 0 : 8;
// The full half-width, so there is no flat middle for the curve to start from.
lip_rise_run = width / 2;
corner_fill  = 14;     // inside fillet radius at all four vertical corners. 0 is off, and the
                       // front break test prints one piece each way so the pair still settles it.

// Printed on its back the lip's inner face lies flat: 192 x 46 of unsupported roof 247 mm up.
// Supporting that from the bed is a ~2100 cm3 envelope, more than the bin weighs, so instead the
// face is raked and carries itself. The limit is 45 degrees from the floor -- at that slope the
// material gained per layer exactly equals the layer height -- and 42 leaves a little margin.
//
// It is added as a plate, not as a solid wedge and not as a closed shell round the whole
// triangle: a shell would lay a redundant 4 mm band down the lip's inner face and along the floor,
// which are already there, and double the lip. The plate alone is about 27 cm3, call it 33 g a
// bin. The void it closes off against the lip and the floor is a deep box beam along the front
// edge, which is exactly where the floor's cantilever wants stiffening, and the floor honeycomb
// vents it so nothing is sealed in.
//
// Levers, if the 33 g matters: ramp_t is the first one, since the plate is not a structural wall
// and only carries what rests on it; perforating it is the second, but hole roofs in a panel
// raked 42 degrees are the case the honeycomb comment below says droops, so that wants testing.
front_ramp   = mini ? 42 : 0;    // degrees up from the floor. 0 is off, and the full-size bin is off
ramp_t       = wall;             // plate thickness, measured normal to the slope

// ---- grab rail and label ----------------------------------------------------
// The top of the front lip is where a hand goes when the bin is full, and on its own it is a
// 2.4 mm edge across a 200 mm free span. The rail gives it a rounded 5.4 mm face to pull on and
// stiffens that edge. It grows outward only: an inward bulge would overhang the cavity.
rail_w      = 3.0;    // how far the rail stands proud of the front face
rail_h      = 9.0;    // its height, round-over included

// The pocket sits between the floor and the rail's underside, and with a dipped lip the rail
// comes down with the middle of the lip -- so the top of the pocket is pinned to that rather
// than typed in as a number that the dip would quietly grow through. A wide shallow strip also
// sits better under the new curve than the near-square it replaces, and it is closer to the
// proportions of a label anyone would actually print.
label_w     = cold_test ? 36 : 60;     // label pocket in the front face. 0 for none.
label_h     = cold_test ? 8 : mini ? 14 : 22;
label_d     = 0.6;    // 3 layers at 0.2. It thins the lip to 3.4 mm, which is a place a cold
                      // crack could start, so the cold test piece keeps the pocket.
label_top   = front_h - lip_dip - rail_h - 2;   // 2 mm of clear lip under the rail
label_z     = label_top - label_h / 2;          // centre height follows from it

// ---- stacking ---------------------------------------------------------------
collar_t    = 2.0;    // flange wall thickness
collar_h    = 6.0;    // how far the flange rises above the rim
collar_ramp = cold_test ? 10 : 18;  // the flange fades out over this much, where the slope starts
flare_h     = 3.0;    // the outer wall flares out to the flange over this height
stack_clear = 0.35;   // per side, flange to the bin above
collar_lead = 1.2;    // lead-in chamfer at the top of the flange

// The flange grows 2.35 mm outward all round (stack_clear + collar_t), which on the back face is
// 2.35 mm proud of the one face a mini has to lie on. Measured on the full-size bin: the extreme
// +y is the flange, and it is 11.06 cm2 in a 204.7 x 6 ribbon, while the back wall proper is
// 135.48 cm2 sitting 2.35 mm inboard. The part would balance on the ribbon.
//
// So on a mini the flange is shifted forward by its own growth instead. Its back face then lands
// flush with the back wall and the bin is flat on the bed; its inner face comes in to
// depth/2 - collar_t, and the bin above is relieved by the same 2.35 mm over the bottom
// collar_h + stack_clear of its back wall. Shifting rather than reshaping keeps the side flanges
// exactly as they were -- they grow in X, which is not the bed plane -- and keeps the flare from
// stepping the back wall inward on its way up. stack_check is what proves the joint still fits.
flat_back   = mini;
collar_dy   = flat_back ? -(stack_clear + collar_t) : 0;   // flange shift, flush-back
relief_z    = collar_h + stack_clear;                      // how far up the rebate runs

// ---- honeycomb --------------------------------------------------------------
// One honeycomb for the whole bin: the walls now use the floor's cell and web in the floor's
// thickness. A 2.6 x 4.0 wall web is 10.4 mm2, and at 20 MPa across the layers, printed about
// 88.5% dense, it parts at roughly 184 N -- against 155 for the 20/3.6/2.4 wall this replaces.
//
// Where this really pays is the two load cases that are not a single web: the worst horizontal
// cut through 80 mm of side wall holds 1275 N instead of 714, and the panel is 9.6x stiffer out
// of plane, because stiffness goes as wall^3. Where it does not pay is force per gram against a
// thumb: 0.8 N/g, against 10.7 for going the other way (24 mm cells, 7.2 mm webs). That trade
// was made with the numbers in hand -- see DESIGN.md, 2026-11-23.
// Cell size. The name is the hexagon's -- across the flats -- and it has kept it through the
// change of hole shape because it means the same thing in all four: the diamond's side, the
// circle's diameter, the slot's width. The web is p - cell in every one of them.
hex_af      = 16.0;   // across the flats
hex_web     = 2.6;    // material between holes

// A printed web is a stack of layers, so its weak plane is horizontal and it parts in Z, where
// this filament is 20 MPa against 43 in X-Y. A 1.8 x 2.4 web is 4.3 mm2, so one lets go at about
// 86 N -- fine for a bin full of food, which spreads load over the whole wall, but a thumb puts
// all of it through a single web. A test print duly snapped one, and the sides were made solid.
// They are open again: the fix now is the 4.0 mm wall above, which carries more section into
// every web than solid 2.4 mm panels did, so the airflow costs nothing structural.
side_hex    = true;   // perforate the side walls too
// Width of the solid frame around the side panel's honeycomb. It follows the swept top edge and
// the rim, so widening it puts material exactly where the panel meets the rest of the bin and
// along the edge a hand holds, while leaving the middle open. A wider frame also shortens the
// panel's span, and a poke deflects it less for the same force.
// The cold-test bin is too small to carry a 22 mm frame -- at 90 x 60 it would leave no side
// honeycomb at all, and the piece going in the freezer would be testing a wall the real bin does
// not have. It gets a narrow frame instead, which is also the pessimistic case.
// 22 against 16: measured on the weight-against-strength sweep of 2026-11-27, the frame is
// about 40x better value than a finer cell for buying section. Along the 16 mm cell run, 10 -> 22
// buys 1286 N for 8.9 g -- 145 N per gram -- where stepping the cell 14 -> 11 buys 58 N for
// 16.5 g, or 3.5. See DESIGN.md.
side_margin = cold_test ? 8 : 22;
// The back panel used to carry a frame of its own, 8 mm against the side's 22. Same cell, same
// web, same pitch -- but a frame 14 mm narrower all round, so the back field ran 14 mm lower and
// 14 mm higher than the side field it meets at the corner, and reached 10 mm closer to that
// corner. Two extra rows and a wider field read as bigger holes even though no hole changed
// size, and nothing lined up where the two panels meet. It follows the side now, which makes
// the top line, the bottom line and the gap at the corner common to all three walls.
back_margin = side_margin;
hex_base    = 15;     // extra solid wall below the perforated field, on top of the panel margin
// How hard to "open" the clipped grid. Part-cells narrower than twice this are dropped rather
// than printed as slivers, and it is what stops a panel edge filling with little round offcuts.
// It has to scale with the cell: a 1 mm open that was ample at 9 mm cells leaves debris at 20.
hex_open    = hex_af / 8;

// Which hole shape the perforation uses, on every panel and the floor. All four run on the same
// pitch (hex_af + hex_web) and leave the same hex_web between neighbours, so they are comparable
// at a glance and in the numbers -- what changes is the shape of the hole and therefore how much
// material a cut through the panel finds, and how much of the hole's edge overhangs.
//
//   hex       flat-top hexagons on a triangular lattice. The original. See the note above.
//   diamond   squares on a square lattice with the whole grid turned another 45 degrees, so
//             every edge of every hole stands at 45 degrees: no flat roof anywhere.
//   round     circles on the hexagons' lattice -- a perforated sheet. A circle cannot reach the
//             corners of its cell, so at equal pitch and web it is the least open of the four.
//   slot      vertical slots, slot_cells pitches long, with semicircular ends. Nothing in it
//             overhangs at all, because every edge is either vertical or a small radius.
//
// Measured at equal web, so the force to part one web is 184 N in every one of them and the
// comparison is only about the hole. See DESIGN.md, 2026-11-25, for the four-way table.
//
// round is the choice, taken on looks with the cost understood. Against diamond at the same
// 16 mm cell it is NOT weaker -- 1122 N across the worst cut against 1166, which is inside the
// noise, and metrics (1) and (3) cannot tell the shapes apart at all, since neither depends on
// hole shape -- (2) is the only one that can. What it costs is 6.4 points of open area, and
// therefore weight, plus a rougher
// underside to every hole: a circle's crown passes through every angle from 45 to 90 degrees on
// its way over the top, where a diamond's edges all stand at exactly 45 and never droop.
wall_pattern = "round";
slot_cells   = 3;     // how many pitches long a slot is, for wall_pattern = "slot"

// ---- styling the lattice ----------------------------------------------------
// Three modifiers that change how the field reads without touching the web that carries the
// load. All three are off at their defaults, which gives the plain uniform grid.
//
// cell_aspect  stretches the cell vertically. The horizontal web is untouched, so the narrowest
//              ligament -- and therefore one web at 184 N -- does not move. 2.0 reads as a
//              woven panel rather than a grid.
// grade_lo     holes tighten toward the foot of the panel, where a side wall's bending moment
//              is highest, so the web fattens exactly where the load is. It is the scale at the
//              bottom of the field; 1.0 is uniform. The minimum web stays hex_web, at the top.
// fade_run     over how many mm holes shrink to nothing as they approach the frame, instead of
//              being clipped into half-cells by it. 0 is off. This is cosmetic, and it is the
//              difference between a field trimmed to shape and one that was drawn to shape.
cell_aspect = 1.0;
// Both are off on the cold-test piece, for the same reason side_margin narrows there: the point
// of that piece is to crack if the real wall would, and grading and fading only ever ADD
// material. Its field is 35 mm tall between hex_base and the rim, so a 16 mm fade off each end
// closes it almost completely -- the piece going into the freezer would be testing a solid wall
// the real bin does not have. Full-size holes and the thinnest webs are the pessimistic case,
// which is what a test piece is for.
// The back is the one panel with nothing cut into its outline -- the sides are shaped by the
// swept top edge, the floor by the fillet -- so left as a rectangle it is the one place the
// field reads as a tile rather than a shape. back_n is the superellipse exponent: 2 is a true
// ellipse, higher is fuller and keeps more holes, and large numbers return to the rectangle.
// Off on the cold-test piece, with grade_lo and fade_run. Its back field is 46 x 23 once the
// oval is inscribed, which holds about two holes and slices several more into kidneys -- again
// a test piece standing in for a wall the real bin does not have.
back_oval   = !cold_test;
back_n      = 2.0;
// Target width-to-height of the oval, and the thing that actually sets its size: with the
// margin below it the field could carry 156 x 103, so the aspect is what the oval is up against,
// not the panel. 2.2 gives 156 x 71 and only about three rows of holes, which reads as a
// cluster; 1.8 gives 156 x 87 and five, which reads as a shape. Below about 1.6 it stops being
// wide and the outline starts slicing holes at the foot.
back_ar     = 1.55;
// The oval's own margin, narrower than back_margin. A rectangle needs its frame all the way
// round, corners included; an oval only touches its bounding box at four points and has the
// corners cut away already, so it can run closer to the edges without crowding anything. What
// stops it going further is the corner-fill columns, which stand at |x| = 82 to 96: at 14 the
// field reaches |x| = 78 and keeps 4 mm of clear solid wall between the two.
back_inset  = 12;
// Holes scaled below this by the grade and fade are dropped rather than drawn. It has to be
// well above zero or the boundary of a faded field trails off in faint specks instead of
// ending, which is exactly the noise the fade was meant to remove.
//
// 0.52 is picked from the measured distribution, not by eye. At the apex of the back oval the
// lattice leaves exactly one hole, scaled 0.453, with its neighbours already outside the
// ellipse -- it printed as a lone dot half the size of anything near it. The next hole up on
// that panel is 0.781, and the smallest hole on a side panel that is worth keeping (they are
// what taper the field into the swept edge) is 0.593. So anything in 0.453 to 0.593 drops the
// orphan and keeps the taper; 0.52 sits in the middle of that window.
cell_min    = 0.52;
grade_lo    = cold_test ? 1.0 : 0.78;
// Expressed as a share of the field's own height rather than a fixed number of millimetres, so
// the band scales with the panel instead of eating a short wall alive. The full bin's field is
// 87 mm tall and gets 15.7; the mini's is 49 and gets 8.8, which leaves it a real lattice
// instead of a thin ribbon of holes.
fade_run    = cold_test ? 0
            : 0.13 * (height - side_margin - (floor_t + hex_base + side_margin));

// Which way up the hexagons sit. The comment above reasons about hole roofs against a build
// direction of +z, which is right for a bin printed on its floor -- but a mini is printed on its
// back and builds along the bin's -y, so every hole meets the layers a quarter turn from how it
// was argued. The side walls and the floor both become the "wall" case, where the orientation
// matters; the back wall becomes the first layer, with its holes bored straight up the build
// direction, where it does not matter at all.
//
// Measured as downward-facing facet area past 45 degrees on the print-orientation mesh, which is
// what the slicer would have to support. See DESIGN.md for the four-way table.
// Measured: side_turn 0 / floor_turn 90 is the best of the four, at 125.58 cm2 of past-45 facet
// area against 136.68 for leaving both alone. The side walls want the quarter turn and the floor
// does not, which is what the reasoning above predicts -- flat-top is the wall-correct
// orientation, the side panel is drawn in (y, z) so its good axis moves when the build direction
// does, and the floor is drawn in (x, y) where y was already its second axis.
side_turn   = mini ? 0 : 90;
// The back follows the side. On the full-size bin both are 90 anyway, so this costs nothing
// there. On a mini it is the one panel where the quarter turn is free: the back wall is the
// first layer, its holes bore straight up the build direction, and the overhang argument above
// does not reach it. Before this it was the only wall of the three facing a different way.
back_turn   = side_turn;
floor_turn  = 90;

// The floor is the single heaviest panel, so it is perforated too. It sets the pattern the walls
// now copy; it keeps its own parameters so the two can still be pulled apart.
// Solid, and not for strength -- the floor was never what breaks, and its webs lie in the layer
// plane at 43 MPa against the walls' 20. It is solid because these bins stack three high and a
// perforated floor pours anything that melts straight through onto the bin below. A solid floor
// catches it instead.
floor_hex     = false;
floor_hex_af  = 16.0;
floor_hex_web = 2.6;
floor_margin  = 10.0;  // solid border round the floor, inside the walls

// The front lip carries almost no load, so it can be perforated as well -- worth about 12 g.
// Off by default: it leaves a face to label, and the lip is too short for a tidy pattern.
front_hex     = false;
front_label_h = 0;     // solid band at the top of the lip, when front_hex is on
front_margin  = 5.0;

$fn = 48;

y_front = -depth / 2;

function stack_pitch() = height;

// The Y pitch of two minis on one plate: the bed footprint (height + collar_h, since the bin lies
// on its back) plus the 10 mm pack_plate leaves between objects. A function, not a variable,
// because `use <>` imports modules and functions but not top-level assignments, and render.scad
// needs it. This is also the constraint that fixes mini's height: 2 * plate_pitch() - 10 <= 246.
function plate_pitch() = height + collar_h + 10;

// ---- helpers ----------------------------------------------------------------

// Rounded-rectangle footprint, grown (or shrunk) by d all round.
module footprint(d = 0) {
    $fn = 48;
    hull() for (sx = [-1, 1], sy = [-1, 1])
        translate([sx * (width / 2 - corner_r), sy * (depth / 2 - corner_r)])
            circle(r = max(corner_r + d, 0.01));
}

// Extrude a 2D shape drawn in (y, z) along X, centred on x = 0.
module yz_extrude(len) {
    translate([-len / 2, 0, 0]) rotate([0, 90, 0]) rotate([0, 0, 90]) linear_extrude(len) children();
}

// Extrude a 2D shape drawn in (y, z) along X, from x = xa to x = xb.
module yz_slab(xa, xb) {
    translate([xa, 0, 0]) rotate([0, 90, 0]) rotate([0, 0, 90]) linear_extrude(xb - xa) children();
}

// Keep only the slice xa <= x <= xb of whatever is passed in.
module x_clip(xa, xb) {
    intersection() {
        children();
        translate([xa, -depth, -50]) cube([xb - xa, 2 * depth, height + collar_h + 100]);
    }
}

// Extrude a 2D shape drawn in (x, z) along Y, centred on y = 0.
module xz_extrude(len) {
    translate([0, len / 2, 0]) rotate([90, 0, 0]) linear_extrude(len) children();
}

// ---- the open front ---------------------------------------------------------

// The top edge of a side wall, front to back: it leaves the lip vertically and flattens out
// level with the rim, as a quarter ellipse. Straight if front_curve is off.
function edge_pts(fh = undef) =
    let (f = is_undef(fh) ? front_h : fh)
    !front_curve
    ? [[y_front + wall, f], [y_front + slope_run, height]]
    : front_s
    ? [for (i = [0 : curve_steps])
         let (t = i / curve_steps)
         [y_front + wall + (slope_run - wall) * t,
          f + (height - f) * t * t * (3 - 2 * t)]]
    : [for (i = [0 : curve_steps])
         let (a = i * 90 / curve_steps)
         [y_front + slope_run - (slope_run - wall) * cos(a),
          f + (height - f) * sin(a)]];

// Total travel of the top edge, mid-span to corner.
function lip_sweep() = lip_rise + lip_dip;
function scoop_on()  = lip_sweep() > 0;

// The step between two consecutive stations of the swept cut is 1.5 * lip_sweep() / n whatever
// the run, because 1.5 is the peak slope of a smoothstep. So the station count follows the
// sweep, not the run, and this is what keeps the staircase under one 0.2 mm layer. At 8 + 18 it
// comes out at 195 stations and a 0.20 mm step; the 60 mm run it replaces was 64 stations and
// 0.42, which is two layers.
// $preview is true only in F5. There, OpenSCAD normalizes the whole CSG tree before drawing it,
// and that tree grows with every station -- at the full count this bin blows past the
// normalizer's element limit, the tree is discarded, and the preview comes out EMPTY with
// "CSG normalization resulted in an empty tree" in the console. F6 does not normalize and is
// unaffected, and neither is any export or any image, all of which go through --render. So the
// staircase is coarse while you are looking at it and exact in everything that is kept.
//
// Measured: the preview survives 24 stations and dies at 32, so 16 leaves headroom for turning
// other things on. Raise it for a smoother preview, at the risk of an empty one. It costs the
// preview a visible ~2.4 mm step along the swept edge; F6 shows the real 0.20 mm.
function lip_n(target = 0.2) =
    $preview ? 16 : max(32, ceil(1.5 * lip_sweep() / target));

// Where the lip's top edge sits at x, relative to front_h. One smoothstep across the whole
// half-width: -lip_dip at the centre, +lip_rise at the corner, zero slope at both ends, so it
// has a corner at neither. Everything that has to follow the top edge calls this.
function lift(x) =
    !scoop_on() ? 0 :
    let (run = max(1, min(lip_rise_run, width / 2)),
         x0  = width / 2 - run,
         t   = min(1, max(0, (abs(x) - x0) / run)))
    lip_sweep() * t * t * (3 - 2 * t) - lip_dip;

function rev(v) = [for (i = [len(v) - 1 : -1 : 0]) v[i]];

// Everything above the top edge: the lip, the sweep up to full height, then the flange ramp.
module wedge_profile(fh) {
    polygon(concat([[y_front - 30, fh]],
                   edge_pts(fh),
                   [[y_front + slope_run + collar_ramp, height + collar_h],
                    [y_front + slope_run + collar_ramp, height + collar_h + 40],
                    [y_front - 30,                      height + collar_h + 40]]));
}

// With lip_rise on, the cut is a surface and not a prism: the profile is rebuilt at
// front_h + lift(x). The lifted profile is not a translation of the flat one -- the sweep still
// has to land on the rim at `height` -- and the region above it is not convex, so consecutive
// stations cannot be hulled. It is stepped instead, at lip_n() stations, which keeps the step
// under one layer. The middle slab is at lift(0), not at front_h: with a dip those differ by
// lip_dip, and building it at front_h would leave a hair-thin fin standing on the centreline.
module top_wedge() {
    if (!scoop_on()) yz_extrude(width + 40) wedge_profile(front_h);
    else {
        n   = lip_n();
        run = max(1, min(lip_rise_run, width / 2));
        x0  = width / 2 - run;
        union() {
            yz_slab(-x0 - 0.01, x0 + 0.01) wedge_profile(front_h + lift(0));
            for (s = [-1, 1], i = [0 : n - 1]) {
                xa = x0 + i * run / n;
                xb = x0 + (i + 1) * run / n;
                fh = front_h + lift(xb);
                if (s > 0) yz_slab(xa, xb + 0.01) wedge_profile(fh);
                else       yz_slab(-xb - 0.01, -xa) wedge_profile(fh);
            }
            yz_slab( width / 2,      width / 2 + 20) wedge_profile(front_h + lip_rise);
            yz_slab(-width / 2 - 20, -width / 2)     wedge_profile(front_h + lip_rise);
        }
    }
}

// A rounded rail along the top of the front lip: something to hook cold fingers under when the
// bin is full, and it stiffens what is otherwise a 2.4 mm free edge across the whole width.
// It grows outward only -- an inward bulge would overhang the cavity -- and its underside ramps
// at about 27 degrees from vertical, so it carries itself. The ring runs right round the
// footprint and is trimmed back to the front by the same top_wedge that cuts the opening, so it
// fades out as the side walls sweep up instead of ending in a step.
module lip_rail_at(fh) {
    // Each step is a hull of two footprints, and each footprint is itself a hull of four
    // circles, so this number is multiplied by every station in lip_rail(). It is the largest
    // single contributor to the F5 preview's CSG tree -- see lip_n() above.
    steps = $preview ? 3 : 10;
    intersection() {
        union() {
            hull() {
                translate([0, 0, fh - rail_h]) linear_extrude(0.01) footprint(0);
                translate([0, 0, fh - rail_w]) linear_extrude(0.01) footprint(rail_w);
            }
            for (i = [0 : steps - 1]) {
                a0 = i * 90 / steps;
                a1 = (i + 1) * 90 / steps;
                hull() {
                    translate([0, 0, fh - rail_w + rail_w * sin(a0)])
                        linear_extrude(0.01) footprint(rail_w * cos(a0));
                    translate([0, 0, fh - rail_w + rail_w * sin(a1)])
                        linear_extrude(0.01) footprint(rail_w * cos(a1));
                }
            }
        }
        translate([0, 0, -rail_h]) yz_extrude(width + 40) wedge_profile(fh);
    }
}

// The rail has to climb with the scoop, or it stays at mid-span height, the lip grows past it,
// and it ends in a sliver at the corner. Over the 15 mm of y the rail occupies, lifting the
// front_h bead and rebuilding it at the local height are the same thing to well under a layer.
module lip_rail() {
    // Clipped to the body either way. The rail is built on footprint(rail_w), which runs 3 mm
    // proud all round, and the stationed branch below only ever stays inside width/2 because its
    // loop stops there. Without the same clip here a lip_rise = 0 bin -- which is what a mini is
    // -- comes out 206 wide instead of 204.7, with the rail standing 0.65 mm past the flange and
    // two stacked bins no longer flush down the side.
    if (!scoop_on()) x_clip(-width / 2, width / 2) lip_rail_at(front_h);
    else {
        n   = lip_n();
        run = max(1, min(lip_rise_run, width / 2));
        x0  = width / 2 - run;
        union() {
            x_clip(-x0 - 0.01, x0 + 0.01) translate([0, 0, lift(0)]) lip_rail_at(front_h);
            for (s = [-1, 1], i = [0 : n - 1]) {
                xa = x0 + i * run / n;
                xb = x0 + (i + 1) * run / n;
                if (s > 0) x_clip(xa, xb + 0.01)  translate([0, 0, lift(xb)]) lip_rail_at(front_h);
                else       x_clip(-xb - 0.01, -xa) translate([0, 0, lift(xb)]) lip_rail_at(front_h);
            }
        }
    }
}

// Pocket for a label in the front face. 0.6 deep is three layers at 0.2 -- enough to register a
// sticker or a strip of tape and keep a sleeve from wiping it off. Corners are radiused: this is
// a thinned patch in a wall that gets pulled on, and cold PETG starts cracks at sharp corners.
module label_recess() {
    r = 2;
    translate([0, y_front + (label_d - 0.1) / 2, 0])
        xz_extrude(label_d + 0.1)
            translate([0, label_z])
                hull() for (sx = [-1, 1], sy = [-1, 1])
                    translate([sx * (label_w / 2 - r), sy * (label_h / 2 - r)])
                        circle(r = r, $fn = 24);
}

// ---- honeycomb --------------------------------------------------------------

// Flat-top hexagons on a triangular lattice. This is the orientation that prints in a vertical
// wall: each hole's side edges stand at 60 degrees from horizontal, and its roof is a short flat
// that bridges. Pointy-top is the self-supporting choice for a hole through a horizontal plate,
// but in a wall its roof edges fall to 30 degrees and droop -- measured, that put 11.7% of the
// wall surface below 45 degrees and dropped 22 m of extrusion to the slicer's 10 mm/s
// "unsupported" speed. See DESIGN.md.
module hex_grid(w, h, af = hex_af, web = hex_web, turn = 90, style = true, oval = false, swept = false) {
    R  = af / sqrt(3);              // circumradius
    p  = af + web;                  // centre to centre
    dy = p * sqrt(3) / 2;
    m  = max(w, h);                 // sized square, so turn can be 0 or 90 and still cover the
    nx = ceil(m / p / 2) + 2;       // panel. The grid is clipped to the panel either way, so this
    ny = ceil(m / dy / 2) + 2;      // only ever generates hexes that were going to be thrown away.
    // Centres are turned here rather than the whole grid, so each cell knows where it lands and
    // cell_scale() can size it. Same lattice either way.
    for (j = [-ny : ny], i = [-nx : nx])
        let (lx = i * p + (j % 2 != 0 ? p / 2 : 0), ly = j * dy,
             sx = lx * cos(turn) - ly * sin(turn),
             sy = lx * sin(turn) + ly * cos(turn),
             s  = style ? cell_scale(sx, sy + height / 2, w, h, oval, swept) : 1)
            if (s > cell_min)
                translate([sx, sy]) rotate(turn + 30) circle(r = R * s, $fn = 6);
}

// How big a hole is, by where it sits. px runs across the panel and py up it, both in the
// panel's own frame; w and h are the panel extent that perforation() already passes in. Returns
// 1 for the plain grid, down to 0 for a hole that should not be drawn at all.
// Both modifiers are measured against the perforated FIELD, not the panel: the frame already
// insets it by corner_r + side_margin, so a fade measured from the panel edge lands entirely in
// solid wall and does nothing. These are the same bounds side_panel() and back_panel() cut to.
// oval = true measures the fade radially instead, against the same ellipse back_panel() cuts
// to. Without it an oval field keeps full-size holes on its diagonals -- they are far from any
// rectangle edge -- and the panel's outline slices them in half, which is the hard clip the
// fade exists to remove.
// The back oval's own geometry, shared by back_panel() and the radial fade so the holes and
// the outline cannot drift apart.
function back_xr() = width / 2 - corner_r - back_inset;
function back_y0() = floor_t + hex_base + back_inset;
function back_y1() = height - back_inset;
function back_yc() = (back_y0() + back_y1()) / 2;
function back_yr() = min((back_y1() - back_y0()) / 2, back_xr() / back_ar);

// The side panel's top boundary is not a line, it is the swept edge, and the field is that
// curve inset perpendicular by side_margin. A hole near the slope is far from every rectangle
// edge, so the rectangular fade leaves it full size and the panel outline cuts it in half --
// the teardrops visible along the slope. These two give cell_scale the real boundary.
function sweep_z(y) =
    let (t = min(1, max(0, (y - y_front - wall) / (slope_run - wall))))
    front_h + (height - front_h) * t * t * (3 - 2 * t);

// d/dy of the above, for turning a vertical gap into a perpendicular one.
function sweep_slope(y) =
    let (t = min(1, max(0, (y - y_front - wall) / (slope_run - wall))))
    (height - front_h) * 6 * t * (1 - t) / (slope_run - wall);

function cell_scale(px, py, w, h, oval = false, swept = false) =
    let (xr = max(1, w / 2 - corner_r - side_margin),   // half-width of the field
         y0 = floor_t + hex_base + side_margin,         // its foot
         y1 = max(y0 + 1, height - side_margin),        // its top, at the back
         yc = oval ? back_yc() : (y0 + y1) / 2,
         yr = max(1, oval ? back_yr() : (y1 - y0) / 2),
         u  = min(1, max(0, (py - y0) / (y1 - y0))),
         g  = grade_lo + (1 - grade_lo) * u * u * (3 - 2 * u),
         r  = pow(pow(abs(px / xr), back_n) + pow(abs((py - yc) / yr), back_n), 1 / back_n),
         // perpendicular distance in from the swept edge, less the frame it is inset by
         ds = (sweep_z(px) - py) / sqrt(1 + pow(sweep_slope(px), 2)) - side_margin,
         es = (!swept || fade_run <= 0) ? 0 : max(0, 1 - ds / fade_run),
         e  = fade_run <= 0 ? 0
              : oval
              ? max(0, 1 - (1 - r) * yr / fade_run)
              : max(es,
                    max(0, 1 - (xr - abs(px)) / fade_run),
                    max(0, 1 - (py - y0) / fade_run),
                    max(0, 1 - (y1 - py) / fade_run)),
         t  = min(1, max(0, e)),
         f  = 1 - t * t * (3 - 2 * t))
    g * f;

// Slots at alternating +/-45 degrees, banded up the panel. Every ligament runs on a diagonal and
// nothing in it is horizontal, so it carries in both directions and has no roof to bridge.
module chevron_grid(w, h, af, web, turn, style = true, oval = false, swept = false) {
    p    = af + web;
    len  = 3 * p - web;
    band = len * 0.72;                      // how tall one stripe of same-handed slots is
    nx   = ceil(max(w, h) * 1.5 / p) + 2;
    ny   = ceil(max(w, h) * 1.5 / band) + 2;
    for (j = [-ny : ny], i = [-nx : nx])
        let (dir = (j % 2 == 0 ? 1 : -1),
             cx  = i * p * 1.45 + (j % 2 != 0 ? p * 0.72 : 0),
             cy  = j * band,
             s   = style ? cell_scale(cx, cy + height / 2, w, h, oval, swept) : 1)
            if (s > cell_min)
                rotate(turn - 90) translate([cx, cy]) rotate(dir * 45)
                    hull() for (sx = [-1, 1])
                        translate([sx * (len * s - af) / 2, 0]) circle(d = af * s, $fn = 20);
}

// Squares on a square lattice, the lot turned a further 45 degrees. Every edge of every hole
// then stands at 45 degrees to horizontal, which is exactly the slicer's limit: no flat roof to
// bridge and nothing below the unsupported angle. The web is p - af measured across the flats of
// the square, same as the hexagon's.
module diamond_grid(w, h, af, web, turn, style = true, oval = false, swept = false) {
    p = af + web;
    n = ceil(max(w, h) * 1.5 / p / 2) + 2;
    a = turn + 45;
    // The lattice is written out in the panel's own frame rather than built square and turned
    // afterwards. Identical geometry -- the basis vectors are just rotate(a) applied to [p,0]
    // and [0,p] -- but it means each cell knows where it lands on the panel, which is what lets
    // cell_scale() below size a hole by its position. See the styling parameters at the top.
    e1 = [ p * cos(a), p * sin(a)];
    e2 = [-p * sin(a), p * cos(a)];
    for (j = [-n : n], i = [-n : n])
        let (c = i * e1 + j * e2,
             s = style ? cell_scale(c[0], c[1] + height / 2, w, h, oval, swept) : 1)
            if (s > cell_min)
            let (asp = style ? cell_aspect : 1)
                translate([c[0], c[1] * asp])
                    scale([1, asp])
                        rotate(a) square(af * s, center = true);
}

// Round holes on the hexagons' own triangular lattice. The web is p - af at the closest
// approach, as everywhere else, but a circle leaves the lattice's corners filled, so this is the
// least open of the four at equal pitch -- and the extra material is exactly where a horizontal
// cut goes looking.
module round_grid(w, h, af, web, turn, style = true, oval = false, swept = false) {
    p  = af + web;
    dy = p * sqrt(3) / 2;
    nx = ceil(max(w, h) / p / 2) + 2;
    ny = ceil(max(w, h) / dy / 2) + 2;
    for (j = [-ny : ny], i = [-nx : nx])
        let (lx = i * p + (j % 2 != 0 ? p / 2 : 0), ly = j * dy,
             sx = lx * cos(turn) - ly * sin(turn),
             sy = lx * sin(turn) + ly * cos(turn),
             s  = style ? cell_scale(sx, sy + height / 2, w, h, oval, swept) : 1)
            if (s > cell_min)
                translate([sx, sy]) circle(d = af * s, $fn = 32);
}

// Slots, af across and slot_cells pitches long, with semicircular ends, on a staggered lattice.
// Built long along local x so that the turn = 90 the walls use stands them upright: in a wall
// panel the sketch's second axis is z, and rotate(90) sends local x to it.
module slot_grid(w, h, af, web, turn) {
    p   = af + web;
    len = slot_cells * p - web;       // leaves `web` between two slots end to end
    nx  = ceil(max(w, h) * 1.5 / (len + web) / 2) + 2;
    ny  = ceil(max(w, h) * 1.5 / p / 2) + 2;
    rotate(turn)
        for (j = [-ny : ny], i = [-nx : nx])
            translate([i * (len + web) + (j % 2 != 0 ? (len + web) / 2 : 0), j * p])
                hull() for (sx = [-1, 1])
                    translate([sx * (len - af) / 2, 0]) circle(d = af, $fn = 24);
}

// One entry point, so every panel and the floor pick up wall_pattern together.
// style = false opts a panel out of cell_aspect/grade_lo/fade_run. The floor uses it: those
// modifiers are written in terms of "up the wall", and the floor has no up.
module cell_grid(w, h, af = hex_af, web = hex_web, turn = 90, style = true, oval = false,
                 swept = false) {
    if      (wall_pattern == "diamond") diamond_grid(w, h, af, web, turn, style, oval, swept);
    else if (wall_pattern == "round")   round_grid(w, h, af, web, turn, style, oval, swept);
    else if (wall_pattern == "slot")    slot_grid(w, h, af, web, turn);
    else if (wall_pattern == "chevron") chevron_grid(w, h, af, web, turn, style, oval, swept);
    else                                hex_grid(w, h, af, web, turn, style, oval, swept);
}

// Side wall silhouette in (y, z), inset by side_margin.
module side_panel() {
    offset(-side_margin) intersection() {
        translate([y_front + corner_r, floor_t + hex_base])
            square([depth - 2 * corner_r, height - floor_t - hex_base]);
        polygon(concat([[y_front - 30,   -30],
                        [depth / 2 + 30, -30],
                        [depth / 2 + 30, height]],
                       rev(edge_pts()),
                       [[y_front - 30,   front_h]]));
    }
}

// Front lip silhouette in (x, z), inset by front_margin, minus the label band at the top.
module front_panel() {
    offset(-front_margin)
        translate([-width / 2 + corner_r, floor_t])
            square([width - 2 * corner_r, front_h - floor_t - front_label_h]);
}

// A superellipse: n = 2 is a true ellipse, larger is fuller, and large n returns to a
// rectangle. Drawn as a polygon rather than a scaled circle so the exponent is available.
module superellipse(a, b, n, steps = 128) {
    polygon([for (i = [0 : steps - 1])
                let (t = i * 360 / steps, c = cos(t), sn = sin(t))
                [a * sign(c) * pow(abs(c), 2 / n), b * sign(sn) * pow(abs(sn), 2 / n)]]);
}

// Back wall silhouette in (x, z), inset by back_margin, which follows side_margin. Oval by
// default: the same bounds the rectangle had, with the corners taken off.
module back_panel() {
    xr = width / 2 - corner_r - back_margin;
    y0 = floor_t + hex_base + back_margin;
    y1 = height - back_margin;
    if (!back_oval) translate([-xr, y0]) square([2 * xr, y1 - y0]);
    else translate([0, back_yc()]) superellipse(back_xr(), back_yr(), back_n);
}

// Clip the grid to a panel, then open it (erode, dilate) so part-hexes at the edge drop out
// instead of printing as slivers. It also rounds the hex corners, which extrudes more cleanly.
module perforation(w, h, open = hex_open, turn = 90, style = true, oval = false,
                   swept = false) {
    offset(r = open, $fn = 12) offset(r = -open, $fn = 12) intersection() {
        translate([0, height / 2])
            cell_grid(w, h, turn = turn, style = style, oval = oval, swept = swept);
        children();
    }
}

module hex_cuts() {
    if (side_hex) yz_extrude(width + 40)
        perforation(depth, height, turn = side_turn, swept = true) side_panel();
    translate([0, depth / 2 - wall / 2, 0])
        xz_extrude(wall + 6) perforation(width, height, turn = back_turn, oval = back_oval)
            back_panel();

    // style = false, like the floor. grade_lo and fade_run are written against the side field,
    // which starts at floor_t + hex_base + side_margin; the whole front lip lives below that, so
    // styling it would fade every hole in the lip to nothing and front_hex would silently do
    // nothing at all.
    if (front_hex)
        translate([0, y_front + wall / 2, 0])
            xz_extrude(wall + 6) perforation(width, height, style = false) front_panel();

    // Floor: holes straight down the Z axis, so they need no overhang care at all.
    if (floor_hex)
        translate([0, 0, -1]) linear_extrude(floor_t + 2)
            offset(r = floor_hex_af / 8, $fn = 12) offset(r = -floor_hex_af / 8, $fn = 12) intersection() {
                cell_grid(width, depth, floor_hex_af, floor_hex_web, turn = floor_turn,
                          style = false);
                footprint(-wall - floor_margin);
            }
}

// ---- shell ------------------------------------------------------------------

module outer_solid() {
    union() {
        hull() {
            linear_extrude(0.01) footprint(-bottom_ch);
            translate([0, 0, bottom_ch]) linear_extrude(0.01) footprint(0);
        }
        translate([0, 0, bottom_ch]) linear_extrude(height - bottom_ch) footprint(0);
    }
}

// A quarter-round column standing in each of the four inside corners. It doubles the wall on the
// corner diagonal -- 4.0 mm to 8.1 at r = 14, since the outer face is 2.34 mm out from the sharp
// corner, the plain inner face 1.66 mm in and the filleted one 5.8 -- and takes the sharp inside
// plan-corner out of the cavity, which is where a notch-sensitive cold polymer wants a radius.
//
// Subtracted from the cavity rather than added to the shell, so the rest of the file still trims
// it: top_wedge cuts the two front columns back to the swept edge, and the flange bore cuts all
// four off at the rim. The front pair therefore stands about 60 mm tall and the back pair 146.
//
// The columns clear the honeycomb in both directions. side_panel is inset side_margin = 22 from
// y_front + corner_r, so the side field starts at y = -93 and ends at 93, while the columns live
// at |y| = 105 to 119. back_panel is inset back_margin = 22 from |x| = 92, so the back field
// stops at |x| = 70 against columns at 82 to 96. That used to be an 8 mm frame and a 2 mm
// overlap, saved only by the grid's open/close dropping the part-cell; it is now 12 mm of clear
// solid wall and the columns and the honeycomb no longer meet at all.
module corner_posts() {
    r = corner_fill;
    h = height + collar_h;
    for (sx = [-1, 1], sy = [-1, 1])
        translate([sx * (width / 2 - wall - r), sy * (depth / 2 - wall - r), floor_t])
            difference() {
                translate([min(0, sx * r), min(0, sy * r), 0]) cube([r, r, h]);
                cylinder(h = h, r = r, $fn = 48);
            }
}

// The cavity, open all the way up, with its bottom corner swept out to a quarter-round so the
// floor meets the wall on a radius instead of a sharp internal edge. The cut only ever narrows
// downward, so the fillet is free to print: every layer of it lands on the one below.
module cavity() {
    if (corner_fill > 0) difference() { cavity_raw(); corner_posts(); }
    else cavity_raw();
}

module cavity_raw() {
    steps = 16;
    for (i = [0 : steps - 1]) {
        h0 = fillet_r * i / steps;
        h1 = fillet_r * (i + 1) / steps;
        d0 = fillet_r - sqrt(max(0, fillet_r * fillet_r - pow(fillet_r - h0, 2)));
        d1 = fillet_r - sqrt(max(0, fillet_r * fillet_r - pow(fillet_r - h1, 2)));
        hull() {
            translate([0, 0, floor_t + h0]) linear_extrude(0.01) footprint(-wall - d0);
            translate([0, 0, floor_t + h1]) linear_extrude(0.01) footprint(-wall - d1);
        }
    }
    translate([0, 0, floor_t + fillet_r])
        linear_extrude(height + collar_h + 2) footprint(-wall);
}

// Flange: the wall flares out over flare_h, then rises as a collar the bin above drops into.
module collar_solid() {
    union() {
        hull() {
            translate([0, 0, height - flare_h]) linear_extrude(0.01) footprint(0);
            translate([0, collar_dy, height - 0.01]) linear_extrude(0.01) footprint(stack_clear + collar_t);
        }
        translate([0, collar_dy, height]) linear_extrude(collar_h) footprint(stack_clear + collar_t);
    }
}

// The raked inner face of the front lip: a solid wedge from a line sunk 1 mm into the floor up to
// a line buried 1 mm in the lip, so both ends join solid rather than meeting face to face. Drawn
// in (y, z) and extruded half a millimetre into each side wall.
//
// Solid, not a plate round the triangle. A plate leaves the triangle's inside as a void, and the
// lip's own inner face is then still the void's ceiling -- still a flat roof, just a smaller one.
// Measured on the first attempt: 25.8 cm2 of it left at z = 242. The wedge has to fill.
//
// Filling costs far less than its 81 cm3 suggests, because a solid region prints as perimeters
// and sparse infill, not as solid filament: the same reason the four corner fillets bought
// 16.13 cm3 for 1.77 g. It also deletes two surfaces -- the lip's inner face and the strip of
// floor under the wedge, neither of which needs its solid top and bottom layers any more -- and
// adds one, the rake. See DESIGN.md for what it actually weighed.
module front_ramp_wedge() {
    y0  = y_front + wall;
    zb  = floor_t - 1;
    run = (front_h - zb) / tan(front_ramp);
    yz_extrude(width - 2 * wall + 1)
        polygon([[y0 - 1,   front_h],
                 [y0 + run, zb],
                 [y0 - 1,   zb]]);
}

// The clearance the bin above needs at the foot of its back wall, to drop inside a flush flange.
module back_rebate() {
    d = stack_clear + collar_t;
    translate([-width / 2 - 10, depth / 2 - d, -0.01])
        cube([width + 20, d + 10, relief_z + 0.01]);
}

// The bin with no holes in it. Split out so the break test can borrow it for the solid rib that
// anchors its cut edges.
module shell() {
    difference() {
        union() { outer_solid(); collar_solid(); lip_rail(); }

        // cavity, open all the way up, filleted where it meets the floor
        cavity();
        // bore through the flange
        translate([0, 0, height]) linear_extrude(collar_h + 2) footprint(stack_clear);
        // lead-in chamfer at the top of the flange
        translate([0, 0, height + collar_h - collar_lead]) hull() {
            linear_extrude(0.01) footprint(stack_clear);
            translate([0, 0, collar_lead]) linear_extrude(0.01) footprint(stack_clear + collar_lead);
        }

        top_wedge();
        if (flat_back) back_rebate();
    }
}

// The ramp goes on after the holes, not before: the side honeycomb is extruded clear across the
// bin in X and would otherwise punch straight through it. It sits below that field anyway -- the
// panel starts at floor_t + hex_base + side_margin = 41, against a ramp that tops out at
// front_h = 30 -- but this way the ramp does not depend on that staying true.
module bin() {
    union() {
        difference() {
            shell();
            hex_cuts();
            if (label_w > 0 && label_h > 0) label_recess();
        }
        if (front_ramp > 0) front_ramp_wedge();
    }
}

// ---- checks and test pieces -------------------------------------------------

// Must come out empty. The bins meet face to face on the rim, so the upper one is lifted by a
// hair to keep those coplanar faces out of the result; anything left is real interference.
check_eps = 0.02;

module stack_check() {
    intersection() { bin(); translate([0, 0, height + check_eps]) bin(); }
}

// Back-right corner of the rim and flange, in its printed orientation.
module stack_test_top() {
    translate([0, 0, -(height - 25)]) intersection() {
        bin();
        translate([width / 2 - 60, depth / 2 - 60, height - 25]) cube([70, 70, collar_h + 26]);
    }
}

// Back-right corner of the floor, in its printed orientation.
module stack_test_bottom() {
    intersection() {
        bin();
        translate([width / 2 - 60, depth / 2 - 60, -1]) cube([70, 70, 26]);
    }
}

// Back corner, floor to mid-wall, in the orientation it prints in. The point of this one is to
// be broken: the first test print snapped a honeycomb web clean across a layer line, which is the
// Z direction and this filament's weak axis. Layer direction is the whole experiment, so the
// piece must not be rotated -- break it in the frame it was printed in or it tells you nothing.
//
// It spans the side wall, the corner, the start of the perforated back and the floor fillet,
// so the load path that failed is all present. Two to snap:
//   make freezer_bin_break_test.stl             the bin as it ships: 14 mm cells, 2.6 mm webs,
//                                               4.0 mm wall
//   make freezer_bin_break_test_coarse.stl      the runner-up: 24 mm cells, 7.2 mm webs, 2.4 wall
bt_rib  = 4;    // solid rib left along the cut edges
bt_size = 92;   // the corner's footprint. Coarser cells need a bigger window, or the sample
bt_h    = 84;   // holds barely one hexagon and you are snapping the frame, not a web.
module break_test() {
    org = [width / 2 - bt_size + 2, depth / 2 - bt_size + 2, -1];
    box = [bt_size, bt_size, bt_h];
    union() {
        intersection() { bin(); translate(org) cube(box); }
        // The cut slices straight through the honeycomb, which would leave webs waving in mid-air:
        // unprintable, and nothing like the real panel, where every web is anchored to a solid
        // margin. So the two inner cut faces keep a solid rib, which is what the real bin has.
        intersection() {
            shell();
            union() {
                translate(org) cube([bt_rib, box[1], box[2]]);
                translate(org) cube([box[0], bt_rib, box[2]]);
            }
        }
    }
}

// Front corner, floor to above the scooped lip, in the orientation it prints in. This is the
// one the second full-size print asks for: the first break test is the BACK corner pulled in Z,
// and nothing printed so far has loaded the front corner outward, which is what actually broke.
//
// It spans the floor and its fillet, the front lip with its rail, the whole 60 mm of scoop, the
// swept edge where it leaves the lip, and 90 mm of side wall including the start of the
// honeycomb -- the entire load path that failed. Hold the front lip, push the side wall outward.
//
// Two to snap, identical but for the fillets:
//   make freezer_bin_front_test.stl           as the bin ships: scooped lip, no corner fillets
//   make freezer_bin_front_test_fillet.stl    the same, plus corner_fill = 14
//
// Break them in the frame they were printed in. Rotating the piece tells you nothing: layer
// direction is the whole experiment.
fbt_size = 92;    // footprint, in from the corner
fbt_h    = 104;   // clears the scooped lip at 68 and leaves a paddle to push on
fbt_rib  = 4;     // solid rib along the two cut faces
fbt_fill = 14;    // corner_fill for the fillet half of the pair

module front_break_test() {
    org = [width / 2 - fbt_size + 2, y_front - 2, -1];
    box = [fbt_size, fbt_size, fbt_h];
    union() {
        intersection() { bin(); translate(org) cube(box); }
        // Same reason as the back-corner piece: the cut slices through the honeycomb, and a web
        // left waving in mid-air is both unprintable and nothing like the real panel, where every
        // web lands on a solid margin. The two cut faces keep a rib instead.
        intersection() {
            shell();
            union() {
                translate(org) cube([fbt_rib, box[1], box[2]]);
                translate([org[0], org[1] + box[1] - fbt_rib, org[2]])
                    cube([box[0], fbt_rib, box[2]]);
            }
        }
    }
}

// How a mini goes on the plate: on its back, back face down. With flat_back the extreme +y is
// the back wall at depth/2, so that is what lands on z = 0. The bin's own frame is untouched --
// every parameter, check and test piece above still reads in the design orientation.
module back_down() {
    translate([0, 0, depth / 2]) rotate([-90, 0, 0]) children();
}

// ---- divider ----------------------------------------------------------------
// A plate that spans the bin left to right and clicks into the side walls' OWN holes. The bin
// needs no slots, no channels and no extra material: nothing above this line changed to make
// the divider possible, and a divider printed a year from now still fits a bin printed today.
//
// Three facts about the field decide the shape, all measured off part = "side_holes":
//
//  1. Hole diameter runs 5.1 to 10.9 mm, because the field is graded and faded. A peg therefore
//     fits the row it was sized for and no other. Sizes here are not typed in -- they come from
//     cell_scale(), the same function that cuts the holes, so a change to grade_lo or the cell
//     carries into the divider instead of quietly invalidating it.
//  2. The lattice staggers alternate columns by half a pitch, so only rows of the SAME phase
//     share a depth position. Two pegs on one vertical line are 2 * cell_p() apart, 27.2 mm,
//     never 13.6.
//  3. Which rows work depends on the cell, and `make check-divider` is what says so. At an
//     11 mm cell it was rows -2 and 0; at 16 those land at z = 47.1, inside the fade at the
//     foot of the field, where cell_scale drops the hole entirely and the tab meets solid wall.
//     Rows -1 and 1 (z = 65.7 and 102.9) are the pair with the most stops in common at this
//     cell: four, at y = -16.1, 16.1, 48.3 and 80.5.
function cell_p()    = hex_af + hex_web;
function cell_dy()   = cell_p() * sqrt(3) / 2;
function div_row(i)  = height / 2 + (i + 0.5) * cell_p();     // odd-phase row centre, in z
function div_stop(k) = (k + 0.5) * 2 * cell_dy();             // its hole positions, in y

div_rows   = [-1, 1];   // the two rows the tabs engage. Verified by make check-divider.
div_stop_k = 0;         // which of the four stops: -1..2
div_t      = 2.6;       // plate thickness
// Tight on purpose. Nominal clearance across the whole divider is 0.1 mm -- 0.45 of shoulder
// against a 0.5 gap each side -- and a printed PETG part normally comes out 0.1 to 0.2 over, so
// this lands as a light press that has to be flexed in and is then held by its own side
// pressure. These two are the knobs if it ends up tight or loose; nothing else needs touching.
div_gap    = 0.5;       // clearance to each side wall
div_fit    = 0.15;      // how far under its hole a tab sits, across the corners
div_barb   = 0.8;       // how far the barb springs proud of the shaft -- enough to click and
                        // hold, little enough to pull back out by hand
div_slot   = 1.6;       // the split that lets the barb squeeze through the wall
div_in     = 2.0;       // how far the peg roots INTO the plate. Without it the peg meets the
                        // plate on a plane with no overlap and comes out as a separate shell.
div_latch  = 0.5;       // how far past the wall's outer face the barb's shoulder sits. At zero
                        // the shoulder is coincident with the wall and has nothing to catch on.
div_lift   = 0.4;       // the plate's bottom above the floor, so it does not bind on it

// How the tab retains itself. A snap leg can only be as long as the thing it reaches through,
// and here that is a 4 mm wall -- which is what makes the obvious design unbuildable.
//
//   "barb"    two split legs, each flexing outward past the wall. Free length 5.1 mm, so
//             bending strain at the root is 3*delta*c/L^2 -- 15% at a 0.8 mm barb, which PETG
//             does not survive. Even at 0.3 it is 5.5%, on the yield line, for a weak click.
//   "press"   no barb at all. The tab is a light interference fit, the shoulder stops it, and
//             friction holds it. Nothing flexes, so nothing can break. No click.
//   "tongue"  the tab sits on a cantilever cut from the PLATE, flexing in the plate's own plane
//             -- which is the direction the barb has to move anyway. 28 mm of free length
//             instead of 5.1 drops the strain to about 2%, comfortably elastic, and it is the
//             only one of the three that can be moved between stops repeatedly.
div_snap   = "press";
div_tongue = 28;        // cantilever length, for div_snap = "tongue"
div_tgh    = 13;        // its height. Has to clear the shoulder, which has to exceed the hole.
div_kerf   = 1.4;       // the slot that frees the tongue
// How high the plate stands AT ITS ENDS; the curve carries the middle 25.8 mm below that.
// 115 puts the ends at 75% of the bin's inner height and the middle at 58% -- enough to divide
// the useful volume, low enough to reach over from the front. It is also what lets two fit a
// plate: at 128 the pair needed 257.2 mm of bed against the 256 there is, and pack_plate's gap
// is a fixed 10 mm with no option to squeeze it.
div_top    = 115;

// The top edge is the bin's own mouth, reused: the same lift() that sweeps the front lip up to
// its corners, shifted so the ends sit at div_top. Same smoothstep, same 25.8 mm of sweep, no
// grab rail on it -- so looking into the bin, the divider repeats the curve of the front rather
// than cutting a flat line across it. The dip is also the finger access, which is why there is
// no notch any more.
function div_hw()      = width / 2 - wall - div_gap;
function div_mid_top() = div_top - (lift(div_hw()) - lift(0));
function div_label_z() = div_mid_top() - 9 - label_h / 2;
function div_top_pts() =
    [for (i = [0 : curve_steps])
        let (x = -div_hw() + 2 * div_hw() * i / curve_steps)
        [x, div_top - (lift(div_hw()) - lift(x))]];

// A split barbed tab, not a peg. The plate is 2.6 mm thick and the holes are 8.7 across, so a
// round peg centred in the plate hangs 3 mm below it: the part then rocks on four pegs instead
// of lying flat, and measures 232 cm2 of overhang with nothing on the bed. A tab is the plate's
// own thickness, so the whole divider is one flat profile extruded once -- zero overhang, and
// every fibre in the strong in-plane direction.
//
// It grips rather than rattles. A round peg in a round hole is free to rock by half the
// difference between them; this clamps the 4 mm wall between a shoulder inside and a barb
// outside, so the hole only has to let the tab through. The split lets the two legs squeeze
// together on the way in and spring apart behind.
// H is not d - div_fit. The tab is a RECTANGLE in a ROUND hole, so what has to fit is its
// corner, at radius sqrt((H/2)^2 + (div_t/2)^2). Sizing the height alone puts the corners
// 0.03 mm proud of an 8.72 hole and the tab cuts into the wall.
module div_tab(d) {
    H  = 2 * sqrt(pow(d / 2 - div_fit / 2, 2) - pow(div_t / 2, 2));
    Lw = div_gap + wall + div_latch;         // plate edge, across the gap, through the wall
    sh = div_snap == "tongue" ? H + 4 : H + 6;
    b  = div_snap == "barb" ? 0.3 : div_barb;
    difference() {
        union() {
            // The shoulder stops 0.05 short of the wall rather than touching it: a designed
            // contact and a design error look identical to an intersection test, and the check
            // is worth more than 0.05 mm of clamp.
            // Rooted 0.5 mm back into the plate. Starting it at x = 0 puts it edge-to-edge
            // with the plate on a line, and the union leaves them as separate shells.
            translate([-0.5, -sh / 2]) square([div_gap + 0.45, sh]);        // shoulder, inside
            // From -0.5 too, not from div_gap. The shoulder stops 0.05 short of the wall, so a
            // shaft starting at div_gap leaves a 0.05 mm gap between the two and the tab comes
            // out as two loose pieces -- which a PolySet build reports as Triangles and never
            // questions. Only a boolean forces the manifold check that catches it.
            translate([-0.5, -H / 2]) square([Lw + 0.5, H]);                // through the wall
            if (div_snap == "barb")                                         // two flexing legs
                polygon([[Lw, -(H / 2 + b)], [Lw, H / 2 + b],
                         [Lw + 2.6, H / 2 - 1.2], [Lw + 2.6, -(H / 2 - 1.2)]]);
            if (div_snap == "tongue")                                       // barb one side only
                polygon([[Lw, -H / 2], [Lw, H / 2 + b],
                         [Lw + 2.6, H / 2 - 1.2], [Lw + 2.6, -H / 2]]);
            if (div_snap == "press")                                        // lead-in, no catch
                polygon([[Lw, -H / 2], [Lw, H / 2],
                         [Lw + 1.4, H / 2 - 0.9], [Lw + 1.4, -(H / 2 - 0.9)]]);
        }
        if (div_snap == "barb")
            translate([1.5, -div_slot / 2]) square([Lw + 3, div_slot]);     // the split
    }
}

// The whole divider is one 2D profile. That is the point: extruded once, it cannot have an
// overhang anywhere.
module divider_profile(k) {
    hw = div_hw();
    y  = div_stop(k);
    z0 = floor_t + div_lift;
    c  = fillet_r + 1.5;             // bottom corners cut back to clear the floor fillet
    difference() {
        union() {
            polygon(concat([[-hw + c, z0], [hw - c, z0], [hw, z0 + c]],
                           rev(div_top_pts()),
                           [[-hw, z0 + c]]));
            for (sx = [-1, 1], i = div_rows)
                translate([sx * hw, div_row(i)]) scale([sx, 1])
                    div_tab(hex_af * cell_scale(y, div_row(i), depth, height));
        }
        // The U-slot that frees each tongue. Cut after the tabs are unioned on, so it trims the
        // shoulder to the tongue's height rather than leaving pieces of it floating.
        if (div_snap == "tongue")
            for (sx = [-1, 1], i = div_rows, sz = [-1, 1])
                translate([sx * (hw - div_tongue), div_row(i) + sz * div_tgh / 2 - div_kerf / 2])
                    scale([sx, 1]) square([div_tongue + 2, div_kerf]);
    }
}

// The same label pocket the bin's front carries, in the same size, sunk into one face.
module div_label_2d() {
    r = 3;
    hull() for (sx = [-1, 1], sy = [-1, 1])
        translate([sx * (label_w / 2 - r), sy * (label_h / 2 - r)]) circle(r = r, $fn = 24);
}

// One solid, built in the print frame, so the two views cannot drift apart.
module divider_solid(k) {
    difference() {
        linear_extrude(div_t) divider_profile(k);
        if (label_w > 0)
            translate([0, div_label_z(), div_t - label_d])
                linear_extrude(label_d + 1) div_label_2d();
    }
}

// In the bin's own frame, so it can be drawn sitting in place.
module divider_body(k = undef) {
    kk = is_undef(k) ? div_stop_k : k;
    translate([0, div_stop(kk) + div_t / 2, 0]) rotate([90, 0, 0]) divider_solid(kk);
}

// Laid flat for printing: one 2.6 mm extrusion on the bed, label up.
module divider() { divider_solid(div_stop_k); }

// ---- part switch ------------------------------------------------------------
// `part` itself is declared at the top of the file with the other parameters, so that the GUI's
// Customizer can reach it. See the note there.

// A flat square of the wall pattern in a wall-thick plate, cut from the middle of the field so
// no panel edge or open/close artefact is in it. It is not a print: it is what the pattern table
// in DESIGN.md is measured on, rendered straight down at a known scale and counted. Using the
// real cell_grid rather than a second copy of the maths is the whole point -- the numbers cannot
// drift from the geometry that ships.
// 20 pitches square, which is enough periods of every one of the four that no pattern is
// judged on a lucky window.
pat_size = 20 * (hex_af + hex_web);

module pattern_region() {
    difference() {
        translate([0, height / 2]) square(pat_size, center = true);
        // Opened over a window larger than the plate, so the erode/dilate never sees the plate's
        // own edge and what is measured is the pattern, not its clipping.
        offset(r = hex_open, $fn = 12) offset(r = -hex_open, $fn = 12)
            translate([0, height / 2]) cell_grid(pat_size * 2, pat_size * 2, turn = side_turn);
    }
}

module pattern_plate() { linear_extrude(wall) pattern_region(); }

if (part == "bin")                    bin();
else if (part == "pattern_plate")     pattern_plate();
else if (part == "pattern_region")    pattern_region();
// The side wall's holes as 2D, for working out what a divider peg has to fit. Exported to SVG
// and measured rather than derived, so it cannot drift from the field that actually prints.
// Must come out EMPTY: the pegs have to pass through holes, not into wall material. If any peg
// misses its hole the overlap shows up here. Run it for every stop -- `make check-divider`.
else if (part == "divider_check")     intersection() { bin(); divider_body(); }
else if (part == "divider")           divider();
else if (part == "divider_body")      divider_body();
else if (part == "side_holes")
    perforation(depth, height, turn = side_turn, swept = true) side_panel();
else if (part == "back_down")         back_down() bin();
else if (part == "stack_check")       stack_check();
else if (part == "stack_test_top")    stack_test_top();
else if (part == "stack_test_bottom") stack_test_bottom();
else if (part == "break_test")        break_test();
else if (part == "front_break_test")  front_break_test();
