// The low bin -- a shallow freezer bin that parks IN FRONT of freezer_bin.scad's full-size bin.
//
// It exists so the floor space in front of the big bin can be used without taking away the reach
// into it. The big bin's mouth is a smoothstep curve: 48 mm above the floor at mid-span, sweeping
// up to 74 at the corners. The low bin carries that SAME curve, at the same absolute heights, on
// BOTH of its ends -- so a hand going into the big bin passes over the low bin's back edge exactly
// level with the lip it is reaching over. Nothing new is in the way. See `reach_check`.
//
// A second design in the same project, not a variant of the first: it is symmetric and it does not
// stack, so it has no flange, no collar bore, no stacking rebate and no wall flare, and about half
// of freezer_bin.scad would be dead code for it. freezer_bin.scad is printed and in service and is
// not touched. The curve, the cell grid and the grading are copied from it rather than shared --
// `use <>` imports modules and functions but not top-level variables, so sharing them would mean
// parameterising every module that reads `width`, `front_h` or `hex_af` as a file global.
//
// Module names that render.scad calls directly carry a `low_` prefix, because it `use`s both files
// and the last `use` would otherwise silently win. Internal names are left alone so this file
// still diffs against its parent. (A module in a `use`d file resolves its own internal calls in
// its own file scope, so the two designs cannot corrupt each other -- verified.)

part = "bin";   // [bin, divider, reach_check, divider_check, none]

// ---- size -------------------------------------------------------------------
// 200 is NOT free: the mouth curve runs over lip_rise_run = width / 2, so the curve is only
// literally the big bin's curve while this matches the big bin's width. It also lines the two
// bins up front to back, which is wanted anyway.
width       = 200;    // X, left to right
// The body. 134 + a 3 mm grab rail on each end = 140 over everything that sticks out, which is
// the dimension that has to fit the freezer. The big bin makes the same distinction: a 246 body
// that measures 251.35 once its flange and rail are counted.
depth       = 134;    // Y, front to back (140 over the rails)
// front_h + lip_rise + 4: one wall thickness above the curve's highest point, which is the
// "smidge" the brief asked for. Everything above the curve is the 4 mm band of side rim.
height      = 78;     // Z
corner_r    = 8;      // outer corner radius

wall        = 4.0;
floor_t     = 4.0;
bottom_ch   = 0.6;    // chamfer round the bottom edge, so no elephant foot on the footprint
fillet_r    = 4.0;    // radius at the floor-to-wall junction

// ---- the two open ends ------------------------------------------------------
// These four are the big bin's, verbatim, and changing any of them stops the curve matching --
// which is the entire point of the design. The lip's top edge runs from front_h - lip_dip = 48 at
// mid-span to front_h + lip_rise = 74 at the corners, one smoothstep, flat nowhere.
front_h      = 56;
lip_rise     = 18;
lip_dip      = 8;
lip_rise_run = width / 2;   // the full half-width, so there is no flat middle
front_curve  = true;
front_s      = true;   // smoothstep: zero slope at the lip AND at the rim, so the side wall does
                       // not land on the lip's top face as a 90 degree inside corner. That notch
                       // is what the big bin's second print broke at, and it is a stress riser in
                       // any orientation, so it stays taken out here.
curve_steps  = 48;
// The sweep from the 74 corner up to the 78 rim. Only 4 mm of rise, so this is a shoulder rather
// than a slope -- its job is to remove the corner, not to climb. Both ends have one, and they
// share one depth, which the assert below keeps honest.
slope_run    = 30;
corner_fill  = 14;     // inside fillet radius at all four vertical corners

assert(2 * slope_run < depth - 2 * wall,
       "the two end sweeps overlap: slope_run is too long for this depth");

// ---- grab rail and label ----------------------------------------------------
// One on each end: the bin is symmetric, so whichever way round it goes there is a rail to pull
// on and a label facing out.
rail_w      = 3.0;    // how far the rail stands proud of the end face
rail_h      = 9.0;    // its height, round-over included

label_w     = 60;
label_h     = 22;
// 0.6 is the big bin's value, kept: it is what its cold-test piece carried, and it thins the end
// wall to 3.4 mm, which is a place a cold crack could start. Note it is NOT a whole number of
// layers -- print_profile.py selects "0.24mm Standard @BBL P2S", so this is 2.5 of them. The big
// bin's README and source both say 0.2 and are stale on that point; the pocket is cosmetic, not a
// fit feature, so the depth is left matching rather than snapped to the layer grid.
label_d     = 0.6;
label_top   = front_h - lip_dip - rail_h - 2;   // 2 mm of clear lip under the rail
label_z     = label_top - label_h / 2;

// ---- honeycomb --------------------------------------------------------------
// Cell, web, wall and hole shape are the big bin's, unchanged: this is the wall section that
// passed the cold test and the break test, and nothing here is more highly loaded than that.
hex_af      = 16.0;   // across the flats -- the circle's diameter, for "round"
hex_web     = 2.6;    // material between holes
hex_open    = hex_af / 8;
wall_pattern = "round";

// What a 78 mm wall DOES have to change is the frame. The big bin's 22 mm margin and 15 mm solid
// base were sized against a 150 mm wall; carried over here they leave a field 15 mm tall, which is
// under one row, and the bin would have a token hole or two instead of a lattice. The precedent is
// the cold-test piece, which narrows the frame to 8 and keeps every other feature at full size.
// 12 and 10 are the same move, less drastically: they leave z 26 -> 66, about 5 columns x 2 rows.
side_margin = 12;
hex_base    = 10;     // extra solid wall below the perforated field, on top of the margin
// The solid band is therefore floor_t + hex_base + side_margin = 26 mm, or a third of the wall --
// the big bin's is 46 of 150, the same share. It holds about 0.53 L of a melt, which with the
// solid floor is why the floor is not perforated here either.

side_hex    = true;
side_turn   = 90;     // flat-top, the wall-correct orientation for a part printed on its floor

cell_aspect = 1.0;
cell_min    = 0.52;   // holes graded below this are dropped, not drawn as specks
grade_lo    = 0.78;   // holes tighten toward the foot of the panel, where the moment is highest
back_n      = 2.0;    // superellipse exponent, for the radial term in cell_scale
// A share of the field's own height, not a fixed number of mm, so a short panel is not eaten
// alive by it. 0.13 * 40 = 5.2 here, against 15.7 on the big bin's 87 mm field.
fade_run    = 0.13 * (height - side_margin - (floor_t + hex_base + side_margin));

$fn = 48;

y_front = -depth / 2;

// =============================================================================
// helpers
// =============================================================================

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

// Keep only the slice xa <= x <= xb.
module x_clip(xa, xb) {
    intersection() {
        children();
        translate([xa, -depth, -50]) cube([xb - xa, 2 * depth, height + 100]);
    }
}

// Keep only the slice ya <= y <= yb.
module y_clip(ya, yb) {
    intersection() {
        children();
        translate([-width, ya, -50]) cube([2 * width, yb - ya, height + 100]);
    }
}

// Extrude a 2D shape drawn in (x, z) along Y, centred on y = 0.
module xz_extrude(len) {
    translate([0, len / 2, 0]) rotate([90, 0, 0]) linear_extrude(len) children();
}

function rev(v) = [for (i = [len(v) - 1 : -1 : 0]) v[i]];

// =============================================================================
// the curve
// =============================================================================

// The top edge of a side wall, running back from one end: it leaves the lip vertically and
// flattens out level with the rim. Written front-referenced; the back end is this mirrored.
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

function lip_sweep() = lip_rise + lip_dip;
function scoop_on()  = lip_sweep() > 0;

// The swept cut is stepped, and the step follows the sweep rather than the run, because 1.5 is
// the peak slope of a smoothstep. The 0.2 target below is a step size, not the layer height --
// this project slices at 0.24 -- so it keeps the staircase comfortably inside one layer.
//
// $preview is true only in F5, where OpenSCAD normalizes the
// whole CSG tree and a high station count makes it give up and draw NOTHING. F6, every export and
// every image go through --render and are unaffected, so the staircase is coarse while you look
// at it and exact in everything that is kept.
function lip_n(target = 0.2) =
    $preview ? 16 : max(32, ceil(1.5 * lip_sweep() / target));

// Where an end's top edge sits at x, relative to front_h: one smoothstep across the whole
// half-width, -lip_dip at the centre and +lip_rise at the corner, zero slope at both ends.
// Everything that has to follow that edge calls this.
function lift(x) =
    !scoop_on() ? 0 :
    let (run = max(1, min(lip_rise_run, width / 2)),
         x0  = width / 2 - run,
         t   = min(1, max(0, (abs(x) - x0) / run)))
    lip_sweep() * t * t * (3 - 2 * t) - lip_dip;

// Everything above one end's top edge. No flange, so it simply runs out flat at the rim.
module wedge_profile(fh) {
    polygon(concat([[y_front - 30, fh]],
                   edge_pts(fh),
                   [[depth / 2 + 30, height],
                    [depth / 2 + 30, height + 40],
                    [y_front - 30,   height + 40]]));
}

// One end's cut. With lip_rise on, the cut is a surface and not a prism -- the profile is rebuilt
// at front_h + lift(x) -- and the region above it is not convex, so consecutive stations cannot be
// hulled. It is stepped instead, which keeps the step under one layer. The middle slab is built at
// lift(0), not at front_h: with a dip those differ, and building it at front_h would leave a
// hair-thin fin standing on the centreline.
module end_wedge() {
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

// Both ends.
module top_wedge() {
    end_wedge();
    mirror([0, 1, 0]) end_wedge();
}

// =============================================================================
// grab rail
// =============================================================================

// A rounded bead along the top of one end wall: something to hook cold fingers under, and it
// stiffens what is otherwise a 2.4 mm free edge across the whole width. It grows outward only --
// an inward bulge would overhang the cavity -- and its underside ramps at about 27 degrees from
// vertical, so it carries itself.
module lip_rail_at(fh) {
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

// The rail has to climb with the scoop, or it stays at mid-span height, the lip grows past it, and
// it ends in a sliver at the corner.
//
// x_clip keeps it inside the body: the bead is built on footprint(rail_w), which runs 3 mm proud
// all round, and without the clip the bin would come out 206 wide. y_clip is new here. On the big
// bin the side wall sweeps up 94 mm, far more than rail_h, so the far side of the bead falls out
// of the trimming wedge on its own. This bin's sweep is 4 mm -- less than rail_h -- so it does
// not, and each end's bead is cut to its own half of the bin instead. They never meet: the bead
// lives within rail_h of the end edge and the halves are 67 mm apart.
module end_rail() {
    y_clip(-depth, 0) x_clip(-width / 2, width / 2)
        if (!scoop_on()) lip_rail_at(front_h);
        else {
            n   = lip_n();
            run = max(1, min(lip_rise_run, width / 2));
            x0  = width / 2 - run;
            union() {
                x_clip(-x0 - 0.01, x0 + 0.01) translate([0, 0, lift(0)]) lip_rail_at(front_h);
                for (s = [-1, 1], i = [0 : n - 1]) {
                    xa = x0 + i * run / n;
                    xb = x0 + (i + 1) * run / n;
                    if (s > 0) x_clip(xa, xb + 0.01)   translate([0, 0, lift(xb)]) lip_rail_at(front_h);
                    else       x_clip(-xb - 0.01, -xa) translate([0, 0, lift(xb)]) lip_rail_at(front_h);
                }
            }
        }
}

module lip_rail() {
    end_rail();
    mirror([0, 1, 0]) end_rail();
}

// Pocket for a label in each end face. Corners are radiused: this is a thinned patch in a wall
// that gets pulled on, and cold PETG starts cracks at sharp corners.
module label_recess_at() {
    r = 2;
    translate([0, y_front + (label_d - 0.1) / 2, 0])
        xz_extrude(label_d + 0.1)
            translate([0, label_z])
                hull() for (sx = [-1, 1], sy = [-1, 1])
                    translate([sx * (label_w / 2 - r), sy * (label_h / 2 - r)]) circle(r = r);
}

module label_recess() {
    label_recess_at();
    mirror([0, 1, 0]) label_recess_at();
}

// =============================================================================
// the lattice
// =============================================================================

// The side panel's top boundary is not a line, it is the swept edge, and the field is that curve
// inset perpendicular by side_margin. Symmetric here: measured from whichever end is nearer, so a
// hole near either shoulder fades instead of being sliced in half by the outline.
function sweep_t(y) =
    let (d = depth / 2 - abs(y))
    min(1, max(0, (d - wall) / (slope_run - wall)));

function sweep_z(y) =
    let (t = sweep_t(y)) front_h + (height - front_h) * t * t * (3 - 2 * t);

function sweep_slope(y) =
    let (t = sweep_t(y))
    (height - front_h) * 6 * t * (1 - t) / (slope_run - wall);

// How big a hole is, by where it sits. px runs across the panel and py up it, both in the panel's
// own frame. Returns 1 for the plain grid, down to 0 for a hole that should not be drawn at all.
// Measured against the perforated FIELD, not the panel: the frame already insets it, so a fade
// measured from the panel edge would land entirely in solid wall and do nothing.
function cell_scale(px, py, w, h, swept = false) =
    let (xr = max(1, w / 2 - corner_r - side_margin),   // half-width of the field
         y0 = floor_t + hex_base + side_margin,         // its foot
         y1 = max(y0 + 1, height - side_margin),        // its top
         u  = min(1, max(0, (py - y0) / (y1 - y0))),
         g  = grade_lo + (1 - grade_lo) * u * u * (3 - 2 * u),
         // perpendicular distance in from the swept edge, less the frame it is inset by
         ds = (sweep_z(px) - py) / sqrt(1 + pow(sweep_slope(px), 2)) - side_margin,
         es = (!swept || fade_run <= 0) ? 0 : max(0, 1 - ds / fade_run),
         e  = fade_run <= 0 ? 0
              : max(es,
                    max(0, 1 - (xr - abs(px)) / fade_run),
                    max(0, 1 - (py - y0) / fade_run),
                    max(0, 1 - (y1 - py) / fade_run)),
         t  = min(1, max(0, e)),
         f  = 1 - t * t * (3 - 2 * t))
    g * f;

// Round holes on the hexagons' own triangular lattice. The web is p - af at the closest approach,
// and a circle leaves the lattice's corners filled, so this is the least open shape at equal
// pitch -- the extra material sits exactly where a horizontal cut goes looking.
module round_grid(w, h, af, web, turn, style = true, swept = false) {
    p  = af + web;
    dy = p * sqrt(3) / 2;
    nx = ceil(max(w, h) / p / 2) + 2;
    ny = ceil(max(w, h) / dy / 2) + 2;
    for (j = [-ny : ny], i = [-nx : nx])
        let (lx = i * p + (j % 2 != 0 ? p / 2 : 0), ly = j * dy,
             sx = lx * cos(turn) - ly * sin(turn),
             sy = lx * sin(turn) + ly * cos(turn),
             s  = style ? cell_scale(sx, sy + height / 2, w, h, swept) : 1)
            if (s > cell_min)
                translate([sx, sy]) circle(d = af * s, $fn = 32);
}

module cell_grid(w, h, af = hex_af, web = hex_web, turn = 90, style = true, swept = false) {
    round_grid(w, h, af, web, turn, style, swept);
}

// Side wall silhouette in (y, z), inset by side_margin and cut by BOTH swept edges.
module below_edge() {
    polygon(concat([[y_front - 30,   -30],
                    [depth / 2 + 30, -30],
                    [depth / 2 + 30, height]],
                   rev(edge_pts()),
                   [[y_front - 30,   front_h]]));
}

module side_panel() {
    offset(-side_margin) intersection() {
        translate([y_front + corner_r, floor_t + hex_base])
            square([depth - 2 * corner_r, height - floor_t - hex_base]);
        below_edge();
        mirror([1, 0]) below_edge();
    }
}

// Clip the grid to a panel, then open it (erode, dilate) so part-cells at the edge drop out
// instead of printing as slivers.
module perforation(w, h, open = hex_open, turn = 90, style = true, swept = false) {
    offset(r = open, $fn = 12) offset(r = -open, $fn = 12) intersection() {
        translate([0, height / 2]) cell_grid(w, h, turn = turn, style = style, swept = swept);
        children();
    }
}

// Sides only. Both end walls stay solid -- they are the walls a hand goes over, and the big bin's
// front lip is solid for the same reason. The floor stays solid so a melt is caught rather than
// poured onto the freezer floor.
module hex_cuts() {
    if (side_hex) yz_extrude(width + 40)
        perforation(depth, height, turn = side_turn, swept = true) side_panel();
}

// =============================================================================
// the shell
// =============================================================================

module outer_solid() {
    union() {
        hull() {
            linear_extrude(0.01) footprint(-bottom_ch);
            translate([0, 0, bottom_ch]) linear_extrude(0.01) footprint(0);
        }
        translate([0, 0, bottom_ch]) linear_extrude(height - bottom_ch) footprint(0);
    }
}

// A quarter-round column in each of the four inside corners. It doubles the wall on the corner
// diagonal and takes the sharp inside plan-corner out of the cavity, which is where a
// notch-sensitive cold polymer wants a radius. Subtracted from the cavity rather than added to
// the shell, so top_wedge still trims it back to the swept edge.
module corner_posts() {
    r = corner_fill;
    h = height + 2;
    for (sx = [-1, 1], sy = [-1, 1])
        translate([sx * (width / 2 - wall - r), sy * (depth / 2 - wall - r), floor_t])
            difference() {
                translate([min(0, sx * r), min(0, sy * r), 0]) cube([r, r, h]);
                cylinder(h = h, r = r, $fn = 48);
            }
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
    translate([0, 0, floor_t + fillet_r]) linear_extrude(height + 2) footprint(-wall);
}

module cavity() {
    if (corner_fill > 0) difference() { cavity_raw(); corner_posts(); }
    else cavity_raw();
}

module shell() {
    difference() {
        union() { outer_solid(); lip_rail(); }
        cavity();
        top_wedge();
    }
}

module low_bin() {
    difference() {
        shell();
        hex_cuts();
        if (label_w > 0 && label_h > 0) label_recess();
    }
}

// =============================================================================
// the divider
// =============================================================================

// A flat plate that presses into the side walls' own holes, exactly as the big bin's does.
// Nothing on the bin changes to accept it: the holes are already there.
//
// WHICH ROWS. This is the one place the low bin cannot copy its parent's numbers. The lattice is
// staggered, so it has two interleaved families of rows:
//
//   odd-phase   z = height/2 + (i + 0.5) * cell_p() -> 29.7 and 48.3, holes at y = +/-16.1 only
//   even-phase  z = height/2 +  i        * cell_p() -> 39.0 and 57.6, holes at y = 0, +/-32.2
//
// The big bin uses the ODD rows, because at its size those are the pair with the most stops in
// common. Here the even rows win on all three counts: three stops instead of two, one of them
// dead centre; bigger holes (13.3 and 15.6 against 10.0 and 14.5, the lower odd row being half
// eaten by the fade at the foot of the field); and those two diameters land within 0.3 mm of the
// 13.17 and 15.29 the big bin's own tabs are cut to, so the tab geometry transfers untouched.
//
// So div_row() and div_stop() below are NOT the parent's functions with different numbers in
// them -- they are the other phase of the same lattice. make check-low-divider is what says the
// tabs actually land in holes, at every stop.
function cell_p()    = hex_af + hex_web;
function cell_dy()   = cell_p() * sqrt(3) / 2;
function div_row(i)  = height / 2 + i * cell_p();     // even-phase row centre, in z
function div_stop(k) = k * 2 * cell_dy();             // its hole positions, in y

div_rows   = [0, 1];    // z = 39.0 and 57.6. Verified by make check-low-divider.
div_stop_k = 0;         // which of the three stops: -1, 0, 1 -- 0 is the middle of the bin
div_t      = 2.6;       // plate thickness
// The parent's fit numbers, unchanged: same wall, same material, same press. Nominal clearance
// across the whole divider is 0.1 mm -- 0.45 of shoulder against a 0.5 gap each side -- and a
// printed PETG part normally comes out 0.1 to 0.2 over, so this lands as a light press that has
// to be flexed in and is then held by its own side pressure.
div_gap    = 0.5;       // clearance to each side wall
div_fit    = 0.15;      // how far under its hole a tab sits, across the corners
div_barb   = 0.8;       // how far the barb springs proud of the shaft, for div_snap = "barb"
div_slot   = 1.6;       // the split that lets the barb squeeze through the wall
div_latch  = 0.5;       // how far past the wall's outer face the barb's shoulder sits
div_lift   = 0.4;       // the plate's bottom above the floor, so it does not bind on it

// "press" for the same reason the big bin uses it: a snap leg can only be as long as the thing it
// reaches through, and that is a 4 mm wall either way. Two split legs flexing past it run about
// 15% bending strain at the root, which PETG does not survive. The press fit flexes nothing.
div_snap   = "press";
div_tongue = 28;
div_tgh    = 13;
div_kerf   = 1.4;

// How high the plate stands AT ITS ENDS. Set by the upper tab, not by taste: that tab's shoulder
// is 21.2 mm tall centred on z = 57.6, so it tops out at 68.2 and the plate has to contain it.
// 70 leaves 1.8 mm above it, which is what the big bin leaves above its own (115 against 113.4).
// The middle then sits 25.9 lower, at 44.2 -- just under the 48 the end walls dip to, so the
// divider never stands higher than the mouth you reach over.
div_top    = 70;

// The top edge is the bin's own mouth, reused: the same lift() that sweeps the end walls up to
// their corners, shifted so the ends sit at div_top. Same smoothstep, same 25.9 mm of sweep, no
// grab rail on it -- so looking into the bin, the divider repeats the curve of the ends rather
// than cutting a flat line across it. The dip is also the finger access.
//
// On a plate this short that sweep is 39% of its height, against 23% on the big bin's. That is
// not a mistake and it is not scaled: it is the same absolute curve, and it reads as more here
// for exactly the reason the whole bin does.
function div_hw()      = width / 2 - wall - div_gap;
function div_mid_top() = div_top - (lift(div_hw()) - lift(0));
function div_label_z() = div_mid_top() - 9 - label_h / 2;
function div_top_pts() =
    [for (i = [0 : curve_steps])
        let (x = -div_hw() + 2 * div_hw() * i / curve_steps)
        [x, div_top - (lift(div_hw()) - lift(x))]];

// WHY THE ROWS ARE ASSERTED AND NOT JUST CHECKED.
//
// divider_check intersects the divider with the bin and must come out empty. That catches a tab
// landing on solid wall -- but only when the tab is DRAWN. cell_scale returns 0 where the field
// has faded out completely, div_tab(0) has no real solution for H, and the tab degenerates to
// nothing at all. So a row with no hole whatever produces a divider quietly MISSING that pair of
// tabs, and divider_check reports a clean pass. Verified: div_rows = [-1, 1] here puts a row at
// z = 20.4, below the field, and the check passes with two tabs instead of four.
//
// The parent has the same blind spot. It never bit there because the row it rejected (z = 47.1 at
// a 16 mm cell) was HALF faded rather than gone -- cell_scale returned something under cell_min,
// so the bin cut no hole but the divider still drew an undersized tab, and the intersection fired.
//
// An assert covers what the intersection cannot see: every tab position must sit on a hole the
// bin actually cuts, which means a scale above cell_min, at every stop and not just the current
// one. The two together are what make "make check-low-divider" mean something.
function div_tab_d(i, k) = hex_af * cell_scale(div_stop(k), div_row(i), depth, height, true);

assert(div_stop_k >= -1 && div_stop_k <= 1,
       "div_stop_k must be -1, 0 or 1: this bin has three stops, not the big bin's four");
assert(len([for (i = div_rows, k = [-1 : 1]) if (div_tab_d(i, k) <= hex_af * cell_min) 1]) == 0,
       "a divider tab lands where the bin cuts no hole -- check div_rows against the field");

// A tab, not a peg. The plate is 2.6 mm thick, so a round peg centred in it would hang below the
// plate and the part would rock on four pegs instead of lying flat. A tab is the plate's own
// thickness, so the whole divider is one flat profile extruded once -- zero overhang, and every
// fibre in the strong in-plane direction.
//
// H is not d - div_fit. The tab is a RECTANGLE in a ROUND hole, so what has to fit is its corner,
// at radius sqrt((H/2)^2 + (div_t/2)^2). Sizing the height alone puts the corners proud of the
// hole and the tab cuts into the wall.
module div_tab(d) {
    H  = 2 * sqrt(pow(d / 2 - div_fit / 2, 2) - pow(div_t / 2, 2));
    Lw = div_gap + wall + div_latch;         // plate edge, across the gap, through the wall
    sh = div_snap == "tongue" ? H + 4 : H + 6;
    b  = div_snap == "barb" ? 0.3 : div_barb;
    difference() {
        union() {
            // The shoulder stops 0.05 short of the wall rather than touching it: a designed
            // contact and a design error look identical to an intersection test, and the check is
            // worth more than 0.05 mm of clamp. Rooted 0.5 mm back into the plate, because
            // starting it at x = 0 puts it edge-to-edge with the plate on a line and the union
            // leaves them as separate shells.
            translate([-0.5, -sh / 2]) square([div_gap + 0.45, sh]);        // shoulder, inside
            translate([-0.5, -H / 2]) square([Lw + 0.5, H]);                // through the wall
            if (div_snap == "barb")
                polygon([[Lw, -(H / 2 + b)], [Lw, H / 2 + b],
                         [Lw + 2.6, H / 2 - 1.2], [Lw + 2.6, -(H / 2 - 1.2)]]);
            if (div_snap == "tongue")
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
//
// The tab is sized from the hole it goes into -- cell_scale at that exact (y, z) -- so the two
// rows get different tabs, 12.9 and 15.2 mm tall, without either number being typed in. Because
// the two rows here are one pitch apart rather than the big bin's two, the two shoulders meet
// and merge into a single strip up the plate edge. That is sound: a merged shoulder is a taller
// shoulder, and the shafts that pass through the wall stay separate, 32.6-45.5 and 50.0-65.2.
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
                    div_tab(hex_af * cell_scale(y, div_row(i), depth, height, true));
        }
        if (div_snap == "tongue")
            for (sx = [-1, 1], i = div_rows, sz = [-1, 1])
                translate([sx * (hw - div_tongue), div_row(i) + sz * div_tgh / 2 - div_kerf / 2])
                    scale([sx, 1]) square([div_tongue + 2, div_kerf]);
    }
}

// The same label pocket the bin's ends carry, in the same size, sunk into one face.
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
module low_divider_body(k = undef) {
    kk = is_undef(k) ? div_stop_k : k;
    translate([0, div_stop(kk) + div_t / 2, 0]) rotate([90, 0, 0]) divider_solid(kk);
}

// Laid flat for printing: one 2.6 mm extrusion on the bed, label up.
module low_divider() { divider_solid(div_stop_k); }

// =============================================================================
// checks
// =============================================================================

// The reason the design exists, as a test that fails loudly.
//
// Anything of the low bin standing above the BIG bin's mouth surface, anywhere a hand actually
// goes in, is reach taken away. So the reference curve below is built from the big bin's numbers
// written out as literals -- NOT from this file's own front_h, lip_rise, lip_dip and width.
//
// That is the whole point. Built from this file's parameters the band would move with them, the
// check would pass whatever they said, and it would be testing nothing. Written out, it fails the
// moment this bin's curve stops being the big bin's curve, which is the one thing that must stay
// true. The source is freezer_bin.scad's own parameter block; if the big bin's lip is ever
// reshaped, these four change with it and this check is what notices.
ref_front_h  = 56;    // freezer_bin.scad, full-size bin
ref_lip_rise = 18;
ref_lip_dip  = 8;
ref_width    = 200;

function ref_lift(x) =
    let (run = ref_width / 2,
         x0  = ref_width / 2 - run,
         t   = min(1, max(0, (abs(x) - x0) / run)))
    (ref_lip_rise + ref_lip_dip) * t * t * (3 - 2 * t) - ref_lip_dip;

// The clear opening: outside |x| <= width/2 - wall - corner_fill are the corner-fill columns and
// the side walls, which stand 4 mm proud of the lip by design and sit hard against the drawer
// wall, nowhere a hand goes.
//
// The band is stationed in x exactly the way top_wedge() cuts the bin -- each slab taken at the
// height of its OUTER edge -- because that is the surface the bin actually has. Taken any other
// way the two differ by one station step (~0.2 mm) all along the curve and the check reports a
// failure that is pure bookkeeping. check_eps then lifts the band off the result so the two
// coplanar faces do not register as contact, the same trick freezer_bin.scad's stack_check uses.
check_eps = 0.02;

// Must come out empty: "Current top level object is empty."
module low_reach_check() {
    xc  = width / 2 - wall - corner_fill;
    n   = lip_n();
    run = max(1, min(lip_rise_run, width / 2));
    x0  = width / 2 - run;
    intersection() {
        low_bin();
        union() {
            for (s = [-1, 1], i = [0 : n - 1]) {
                xa = min(xc, x0 + i * run / n);
                xb = min(xc, x0 + (i + 1) * run / n);
                z  = ref_front_h + ref_lift(x0 + (i + 1) * run / n);
                if (xb > xa)
                    translate([s > 0 ? xa : -xb, -depth, z + check_eps])
                        cube([xb - xa, 2 * depth, height]);
            }
            if (x0 > 0)
                translate([-min(xc, x0), -depth, ref_front_h + ref_lift(0) + check_eps])
                    cube([2 * min(xc, x0), 2 * depth, height]);
        }
    }
}

// =============================================================================

if      (part == "bin")           low_bin();
else if (part == "reach_check")   low_reach_check();
else if (part == "divider")       low_divider();
// Must come out empty: a tab that meets solid wall instead of a hole shows up here and nowhere
// else. Run at every stop -- a tab that misses only shows up at the stop it misses.
else if (part == "divider_check") intersection() { low_bin(); low_divider_body(); }
