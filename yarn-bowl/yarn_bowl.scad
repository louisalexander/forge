// Yarn bowl with a script capital-L yarn slot, and a colour band below the rim.
// Frame: z = 0 is the bed and the underside of the bowl; the axis is z.
// The slot is drawn on the unrolled wall in (s, z): s = mm along the wall at the widest radius,
// s = 0 faces -x, and s grows to the right as seen from outside.
// See DESIGN.md and docs/superpowers/specs/2026-12-09-yarn-bowl-design.md.

part = "full";   // full | bowl | accent | accent_check | slot_test
supports = true; // break-away fins under the two hanging slot roofs (print parts only)

/* [Bowl] */
bowl_a  = 95.5;  // outer horizontal semi-axis (191 across)
bowl_b  = 108;   // outer vertical semi-axis
bowl_zc = 69;    // height of the widest point
bowl_h  = 119;   // rim height
wall    = 5;
floor_t = 5;
rim_r   = 2;     // rounding of rim and foot edges
floor_fillet = 10;

/* [Slot] */
slot_w   = 6;
scoop_w  = 38;   // extra width of the scoop at the rim
ease     = 1.5;  // slot edges are eased by this much, inside and out
ease_n   = 3;    // in this many steps
wrap_ds  = 1.5;  // strip width used to wrap the 2D slot onto the wall
sup_t    = 0.8;  // support fin thickness
sup_gap  = 0.25; // gap between fin and roof
sup_s    = [-37, -29.5, -22, -14.5, -1, 9, 19, 28];

/* [Colour] */
band_z  = 105;
band_h  = 3;

wood = [0.45, 0.26, 0.19];
silk = [0.78, 0.13, 0.12];

$fn = 120;

// ---------- stroke ----------
function bez(t, p) = pow(1-t,3)*p[0] + 3*pow(1-t,2)*t*p[1] + 3*(1-t)*t*t*p[2] + t*t*t*p[3];
function seg(p, n=28, first=1) = [for (i=[first:n]) bez(i/n, p)];

cp_scoop = [[-80,126], [-82,98], [-68,70], [-40,70]];
cp_rise  = [[-40,70], [-20,70], [6,76], [13,88]];
cp_top   = [[13,88], [17.9,96.5], [4,100], [0,91]];
cp_stem  = [[0,91], [-5.8,78], [-10,58], [-24,46]];
cp_loop1 = [[-24,46], [-33,38], [-47,38], [-45,48]];
cp_loop2 = [[-45,48], [-43,57], [-28,52], [-14,42]];
cp_tail  = [[-14,42], [0,32], [24,31], [38,41]];

n_scoop = 48;
scoop = [for (i=[0:n_scoop]) let(t=i/n_scoop, p=bez(t, cp_scoop)) [p[0], p[1], scoop_w*pow(1-t,2.2) + slot_w]];
p_rise = seg(cp_rise); p_top = seg(cp_top); p_stem = seg(cp_stem);
p_loop1 = seg(cp_loop1); p_loop2 = seg(cp_loop2); p_tail = seg(cp_tail);
letter = concat([cp_rise[0]], p_rise, p_top, p_stem, p_loop1, p_loop2, p_tail);   // the L without the scoop
stroke = concat(scoop, [for (p=letter) [p[0], p[1], slot_w]]);

// loop interiors: these would be loose islands, so they are cut away too
top_loop  = [for (p=concat(p_rise, p_top, p_stem)) if (p[1] > 73) p];
foot_loop = [for (p=concat(p_stem, p_loop1, p_loop2)) if (p[0] < -23 && p[1] < 56) p];

module stroke2d(pts) for (i=[0:len(pts)-2]) hull() {
    translate([pts[i][0], pts[i][1]]) circle(d=pts[i][2], $fn=24);
    translate([pts[i+1][0], pts[i+1][1]]) circle(d=pts[i+1][2], $fn=24);
}
module slot2d() { stroke2d(stroke); polygon(top_loop); polygon(foot_loop); }

// fins standing on the slot floor under the roof of the rise and of the tail
module fins2d() intersection() {
    stroke2d([for (p=concat([cp_rise[0]], p_rise, p_tail)) [p[0], p[1], slot_w]]);
    translate([0, -sup_gap]) slot2d();
    for (s=sup_s) translate([s - sup_t/2, 20]) square([sup_t, 62]);
    union() { translate([-40, 60]) square([30, 16]); translate([-4, 25]) square([36, 16]); }
}

// wrap a 2D shape drawn in (s, z) onto the wall as a radial cut
module wrap(r0=58, r1=104, s0=-112, s1=48)
    for (s=[s0:wrap_ds:s1])
        rotate([0,0, s/bowl_a*180/PI - 90]) rotate([90,0,0]) translate([0,0,r0])
            linear_extrude(r1-r0, scale=[r1/r0, 1]) scale([r0/bowl_a, 1])
                intersection() {
                    translate([-s, 0]) children();
                    translate([-wrap_ds/2 - 0.02, -10]) square([wrap_ds + 0.04, 160]);
                }

// ---------- bowl ----------
module ellipsoid(d=0) translate([0,0,bowl_zc]) scale([bowl_a-d, bowl_a-d, bowl_b-d]) sphere(1);

module profile2d() intersection() {
    translate([0,-1]) square([200, 200]);
    offset(r=rim_r) offset(r=-rim_r)                       // round rim and foot
    offset(r=-floor_fillet) offset(r=floor_fillet)         // fillet floor to wall
    difference() {
        intersection() { translate([0,bowl_zc]) scale([bowl_a, bowl_b]) circle(1); translate([-200,0]) square([400, bowl_h]); }
        intersection() { translate([0,bowl_zc]) scale([bowl_a-wall, bowl_b-wall]) circle(1); translate([-200,floor_t]) square([400, 200]); }
    }
}
module shell() rotate_extrude() profile2d();

module slot_cut() {
    wrap() slot2d();
    for (k=[1:ease_n]) let(d = ease*(ease_n-k+1)/ease_n, e = ease*k/ease_n) {
        intersection() { wrap() offset(r=e) slot2d(); difference() { ellipsoid(-1); ellipsoid(d); } }          // outside edge
        intersection() { wrap() offset(r=e) slot2d(); ellipsoid(wall - d); }                                    // inside edge
    }
}
module fins() intersection() { wrap() fins2d(); shell(); }

module solid(sup=false) { difference() { shell(); slot_cut(); } if (sup) fins(); }

// ---------- colour ----------
module band_slab() translate([0,0,band_z]) cylinder(r=200, h=band_h);

module accent() intersection() { solid(); band_slab(); }
module bowl(sup=supports) difference() { solid(sup); band_slab(); }
module full() { color(wood) bowl(false); color(silk) accent(); }

// ---------- tests ----------
module slot_test() intersection() {
    union() { bowl(); accent(); }
    difference() {
        rotate([0,0,180]) linear_extrude(bowl_h+1) polygon([[0,0], 200*[cos(78), -sin(78)], [200,0], 200*[cos(40), sin(40)]]);
        translate([0,0,-1]) cylinder(r=62, h=200);
    }
}
if (part == "full") full();
else if (part == "bowl") bowl();
else if (part == "accent") accent();
else if (part == "accent_check") intersection() { bowl(); accent(); }
else if (part == "slot_test") slot_test();
else if (part == "slot2d") slot2d();
else if (part == "fins2d") fins2d();
