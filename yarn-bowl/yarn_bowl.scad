// Yarn bowl: a scoop from the rim ends in a swirl that catches the yarn; a serif capital L is inlaid on the
// opposite side in a second colour; a colour band runs below the rim.
// Frame: z = 0 is the bed and the underside of the bowl; the axis is z.
// The slot is drawn on the unrolled wall in (s, z): s = mm along the wall at the widest radius,
// s = 0 faces -x, and s grows to the right as seen from outside.
// See README.md, DESIGN.md and docs/superpowers/specs/2026-12-09-yarn-bowl-design.md.

part = "full";   // full | bowl | base | block | accent | whole_body | accent_check | slot_test_* | texture_test (see the switch at the end)
supports = false; // break-away fins under the hanging slot roofs (print with slicer supports off); false: none

/* [Bowl] */
bowl_a  = 95.5;  // outer horizontal semi-axis (191 across, 7.5 in)
bowl_b  = 108;    // outer vertical semi-axis
bowl_zc = 69;     // height of the widest point
bowl_h  = 119;    // rim height
wall    = 5;
floor_t = 6.8;   // thick enough to bury the weights: weight_skin + weight_h + 1.2 roof
rim_r   = 2;     // rounding of rim and foot edges
floor_fillet = 10;

/* [Slot] */
slot_style = "swirl";  // swirl: the scoop ends in a swirl | script: the scoop runs into a script L (the first design)
slot_w   = 6;
scoop_w  = 38;   // extra width of the scoop at the rim
ease     = 1.5;  // slot edges are rounded over by this radius, inside and out
mouth_r  = 16;   // the corners where the scoop meets the rim are rounded over by this radius
ease_n   = 10;   // in this many steps along the quarter-round (about 0.24 mm each)
swirl    = false; // script style only: true ends the L's tail in a swirl
swirl_r  = 17;   // swirl: radius where the slot runs into it
swirl_pitch = 11; // radius lost per turn: slot_w plus the wall left between turns
swirl_turns = 1.25;
// Exterior texture, carved up to tex_depth into the outside of the wall; it fades out at the foot, under the rim
// and in a smooth oval field round the inlay.
texture   = "carved";  // none | carved | ripple | flutes | facets | twist | diamonds
tex_n     = 40;       // ridges round the bowl (even)
tex_depth = 1.5;      // deepest cut
tex_band  = 28;       // facets: height of one band; diamonds: height of one diamond
tex_zig   = 0.22;     // facets: how far the ridges step sideways, in ridge spacings
tex_twist = 0.04;     // twist: ridge spacings turned per mm of height
needle_d = 14;   // two holes to park the needles in between sessions
needle_holes = [[-95, 66], [-80, 49]];   // [s, z], left of the scoop
wrap_ds  = 2.5;  // strip width used to wrap the 2D slot onto the wall
sup_t    = 0.8;  // support fin thickness
sup_gap  = 0.25; // gap between fin and roof
// fin groups: [fin positions s], [box s, z, width, height] the fins are kept inside
sup_groups = concat([
    [[-52, -45, -38, -31, -24, -17, -10],     [-56, 42, 58, 22]],   // roof of the scoop's low run and of the rise
    [[-4, 2, 8, 14, 20, 25],          [-8, 16, 35, 18]],      // roof of the tail
    [[-29, -25, -21, -17, -13],       [-34, 19, 24, 23]],     // roof of the foot loop
    [[2, 6, 10, 14, 18],              [0.5, 45, 21.5, 28]],       // roof of the top loop
], !swirl ? [] : [   // (placed for the first, full-height L: re-place them before turning the swirl on)
    [[37.5],                          [36, 30, 4, 16.5]],     // where the tail climbs into the swirl
    [[23.5, 27, 30],                  [22, 44, 9, 9]],        // tip of the swirl's tongue
    [[25, 28, 31, 34],                [23, 60, 13, 13]],      // top of the swirl
]);

/* [Inlay] */
// A serif capital L, printed separately in the accent colour and glued into a pocket on the side away from the slot.
inlay      = true;
inlay_font = "Cochin";
inlay_h    = 50;     // letter height
inlay_s    = 245;    // centre of the letter along the wall (the slot side is centred near s = -55; half way round is 300 further)
inlay_z    = 37;     // baseline height
inlay_d    = 1.6;    // pocket depth. The carving fades out round the letter, so the inlay is smooth and an even 1.5 thick
inlay_field = [31, 33, 1.45];   // the smooth field: half width and half height of the oval where the carving is fully out,
                                // and how many times larger the oval is where it is fully back
inlay_fc   = [inlay_s + 1.5, inlay_z + inlay_h/2];   // centre of the field: the middle of the letter's outline
inlay_grow = 0.25;   // the letter is fattened by this much all round, which takes its serif tips to 1.5 mm
inlay_gap  = 0.15;   // clearance round the inlay, each side
inlay_back = 0.1;    // room behind the inlay for glue

/* [Weights] */
// Steel stick-on wheel weights, quarter-ounce (7 g) segments, sealed inside the floor in single-layer rows.
// Pause the print at z = weight_skin + weight_h, press them in, resume.
weight_seg  = [16.4, 19, 3];   // one quarter-ounce steel segment: length along the strip, width, thickness
weight_h    = 3.8;             // channel depth: one segment and its tape, plus clearance
weight_w    = 20;              // channel width
weight_skin = 1.8;             // floor left under the channels (the foot recesses take 0.6 of it)
// rows run along x: [y of the centre line, segments, channel width, length each segment takes along the row];
weight_rows = [for (m=[1,-1]) each [[m*11, 8, weight_w, weight_seg[0]], [m*33, 6, weight_w, weight_seg[0]], [m*55, 3, weight_w, weight_seg[0]]]];

// Stick-on rubber feet (12 mm wide, 2 mm tall) sit in shallow recesses in the bottom, under the 1.8 skin.
foot_n     = 8;      // evenly spaced round the bottom
foot_d     = 12.6;   // recess diameter: the foot plus 0.6
foot_inset = 0.6;    // recess depth, 3 layers; the foot stands 1.4 proud
foot_r     = 60;     // radius of the foot centres

/* [Colour] */
// accent stripes, each [z, height]: whole layers in filament 2. A 1 mm pinstripe, and the rim.
bands = [[108, 1], [114, 6]];

wood = [0.45, 0.26, 0.19];
silk = [0.78, 0.13, 0.12];
rose = [0.90, 0.66, 0.58];

$fn = 120;

// ---------- stroke ----------
function bez(t, p) = pow(1-t,3)*p[0] + 3*pow(1-t,2)*t*p[1] + 3*(1-t)*t*t*p[2] + t*t*t*p[3];
function seg(p, n=28, first=1) = [for (i=[first:n]) bez(i/n, p)];

// A small L, low on the wall, at the end of a long scoop from the rim (2026-12-11). It is the first,
// full-height L at 65 % with both loops enlarged and a taller flick on the tail.
cp_scoop = [[-80,126], [-86,86], [-62,46.7], [-22,46.7]];
cp_rise  = [[-22,46.7], [-9,46.7], [10.5,50.6], [16.35,59.7]];
cp_top   = [[16.35,59.7], [20.9,68.8], [5.3,72.7], [3.35,62.3]];
cp_stem  = [[3.35,62.3], [-0.42,51.9], [-2.5,38.9], [-11.6,31.1]];
cp_loop1 = [[-11.6,31.1], [-19.4,23.95], [-32.4,23.3], [-31.1,33.05]];
cp_loop2 = [[-31.1,33.05], [-29.8,41.5], [-15.5,36.3], [-5.1,28.5]];
cp_tail  = [[-5.1,28.5], [5.3,20.7], [23.5,20.7], [28.7,36.3]];

// the swirl: an inward spiral that carries on from the end of the tail, tangent to it
is_swirl = slot_style == "swirl";
swirl_p  = is_swirl ? cp_scoop[3] : cp_tail[3];                                             // where the swirl starts
swirl_d  = is_swirl ? 0 : atan2(cp_tail[3][1]-cp_tail[2][1], cp_tail[3][0]-cp_tail[2][0]);  // heading there, degrees
swirl_a0 = swirl_d - 90 - atan2(swirl_pitch/(2*PI), swirl_r);
swirl_c  = swirl_p - swirl_r*[cos(swirl_a0), sin(swirl_a0)];
n_swirl  = 72;
p_swirl  = !(swirl || is_swirl) ? [] : [for (i=[1:n_swirl]) let(th = 360*swirl_turns*i/n_swirl, r = swirl_r - swirl_pitch*th/360)
            swirl_c + r*[cos(swirl_a0+th), sin(swirl_a0+th)]];

n_scoop = 48;
scoop = [for (i=[0:n_scoop]) let(t=i/n_scoop, p=bez(t, cp_scoop)) [p[0], p[1], scoop_w*pow(1-t,2.2) + slot_w]];
p_rise = seg(cp_rise); p_top = seg(cp_top); p_stem = seg(cp_stem);
p_loop1 = seg(cp_loop1); p_loop2 = seg(cp_loop2); p_tail = seg(cp_tail);
letter = is_swirl ? p_swirl : concat([cp_rise[0]], p_rise, p_top, p_stem, p_loop1, p_loop2, p_tail, p_swirl);   // what follows the scoop
stroke = concat(scoop, [for (p=letter) [p[0], p[1], slot_w]]);

// loop interiors: these would be loose islands, so they are cut away too
loop_cut  = [48.5, -10.95, 40.5];   // top loop: stroke points above z; foot loop: points left of s and below z
top_loop  = [for (p=concat(p_rise, p_top, p_stem)) if (p[1] > loop_cut[0]) p];
foot_loop = [for (p=concat(p_stem, p_loop1, p_loop2)) if (p[0] < loop_cut[1] && p[1] < loop_cut[2]) p];

module stroke2d(pts) for (i=[0:len(pts)-2]) hull() {
    translate([pts[i][0], pts[i][1]]) circle(d=pts[i][2], $fn=24);
    translate([pts[i+1][0], pts[i+1][1]]) circle(d=pts[i+1][2], $fn=24);
}
module slot2d() { stroke2d(stroke); mouth2d(); if (!is_swirl) { polygon(top_loop); polygon(foot_loop); } for (h=needle_holes) translate(h) circle(d=needle_d, $fn=48); }
// where the scoop breaks through the rim, the two wall corners are rounded over by mouth_r
module mouth2d() if (mouth_r > 0) intersection() {
    translate([-300, bowl_h - mouth_r - 1]) square([600, mouth_r + 1.3]);   // to 0.3 above the rim, so nothing ends flush with its top face
    difference() {
        translate([-300, bowl_h - 40]) square([600, 60]);
        offset(r=mouth_r, $fn=96) offset(r=-mouth_r, $fn=96) difference() {
            translate([-300, bowl_h - 40]) square([600, 40.3]);
            stroke2d(scoop);   // the scoop only: nothing else may open the rim
        }
    }
}

// fins under the roof of the rise and of the tail: they start 1 mm inside the slot floor, so they
// fuse with it, and stop sup_gap short of the roof
module fins2d() intersection() {
    union() { translate([0, -sup_gap]) slot2d(); translate([0, -1]) slot2d(); }
    for (g=sup_groups) intersection() {
        for (s=g[0]) translate([s - sup_t/2, 10]) square([sup_t, 110]);
        translate([g[1][0], g[1][1]]) square([g[1][2], g[1][3]]);
    }
}

// wrap a 2D shape drawn in (s, z) onto the wall as a radial cut
module wrap(r0=58, r1=104, s0=-112, s1=is_swirl ? 6 : 55.5)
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
module shell0() rotate_extrude() profile2d();
module shell() { if (texture == "none") shell0(); else intersection() { shell0(); tex_outer(); } }

// ---------- texture ----------
function sm(x, a, b) = let(t = min(1, max(0, (x-a)/(b-a)))) t*t*(3 - 2*t);
function trap(z, h) = let(q = z/(2*h), ph = q - floor(q)) ph < 0.3 ? 1 : ph < 0.5 ? 1 - 10*(ph-0.3) : ph < 0.8 ? -1 : -1 + 10*(ph-0.8);
function ridge(k, z) = k + (((k+4) % 2 == 0) ? 1 : -1) * tex_zig * trap(z, tex_band);
function f_facets(u, z) = let(k0 = floor(u), k = u < ridge(k0, z) ? k0-1 : (u >= ridge(k0+1, z) ? k0+1 : k0))
    sin(180*(u - ridge(k, z))/(ridge(k+1, z) - ridge(k, z)));
// carved: overlapping gouge strokes in staggered rows, each a shallow dish a little different from its
// neighbours; a smooth maximum blends them, so the ridges between strokes are soft
function hsh(a, b) = let(x = sin(a*127.1 + b*311.7 + 17)*43758.5453) x - floor(x);
tex_row = 17;   // carved: row pitch of the strokes
function f_carved(u, z) = let(r0 = floor(z/tex_row), c0 = floor(u),
    v = [for (r=[r0-1:r0+1], c=[c0-1:c0+1]) let(cm = ((c % tex_n) + tex_n) % tex_n,
            uc = c + 0.5 + 0.5*(((r+40) % 2)) + (hsh(cm, r) - 0.5)*0.3,
            zc = (r + 0.5)*tex_row + (hsh(r, cm + 50) - 0.5)*5,
            d  = 0.72 + 0.28*hsh(cm + 9, r + 3),
            q  = d*(1 - pow((u - uc)/0.66, 2) - pow((z - zc)/15, 2)))
        pow(max(q, 0), 4)])
    pow(v*[for (x=v) 1], 0.25);
function tex_f(u, z) = texture == "flutes" ? abs(sin(180*u))
    : texture == "facets" ? f_facets(u, z)
    : texture == "carved" ? f_carved(u, z)
    : texture == "ripple" ? (0.5 - 0.5*cos(360*(u + 0.32*sin(z*4 + 35*sin(u*27))))) * (0.78 + 0.22*sin(z*9.7 + u*50))
    : texture == "twist" ? abs(sin(180*(u + z*tex_twist)))
    : abs(sin(180*(u + z/tex_band))) * abs(sin(180*(u - z/tex_band)));
// The mesh follows the ridges: column i of row z sits at a fixed fraction of the way between two ridges,
// so every ridge is a mesh edge (no stair-steps), and the rows land on the heights where the facets turn.
tex_m  = 16;                      // columns per ridge spacing
tex_nt = tex_m*tex_n;
tex_dz = 0.4;                     // row height; tex_band*0.6 and tex_band must be multiples of it
tex_nz = ceil((bowl_h + 4)/tex_dz);
function tex_u(i, z) = let(k = floor(i/tex_m), t = (i - k*tex_m)/tex_m)
    texture == "facets" ? ridge(k, z) + t*(ridge(k+1, z) - ridge(k, z))
    : texture == "twist" ? i/tex_m - z*tex_twist
    : i/tex_m;
function tex_fi(i, z) = (texture == "facets" || texture == "flutes" || texture == "twist") ? abs(sin(180*(i % tex_m)/tex_m)) : tex_f(i/tex_m, z);
// 0 inside the smooth field round the inlay, 1 where the carving is fully back
function tex_field(th, z) = !inlay ? 1 : let(da = th - (180 + inlay_fc[0]/bowl_a*180/PI), d = da - 360*round(da/360),
    e = norm([d*PI/180*bowl_a/inlay_field[0], (z - inlay_fc[1])/inlay_field[1]])) sm(e, 1, inlay_field[2]);
function tex_pt(i, z) = let(th = 360*tex_u(i, z)/tex_n,
        r = bowl_a*sqrt(1 - pow((z - bowl_zc)/bowl_b, 2))
            - tex_depth * sm(z, 3, 12) * (1 - sm(z, bowl_h - 13, bowl_h - 5)) * tex_field(th, z) * pow(tex_fi(i, z), 0.8))
    [r*cos(th), r*sin(th), z];
module tex_outer() {
    pts = concat([for (j=[0:tex_nz], i=[0:tex_nt-1]) tex_pt(i, -2 + j*tex_dz)],
                 [[0, 0, -2], [0, 0, -2 + tex_nz*tex_dz]]);
    function p(i, j) = j*tex_nt + (i % tex_nt);
    cb = (tex_nz+1)*tex_nt;
    polyhedron(pts, concat(
        [for (j=[0:tex_nz-1], i=[0:tex_nt-1]) [p(i,j), p(i,j+1), p(i+1,j+1), p(i+1,j)]],
        [for (i=[0:tex_nt-1]) [cb, p(i,0), p(i+1,0)]],
        [for (i=[0:tex_nt-1]) [cb+1, p(i+1,tex_nz), p(i,tex_nz)]]), convexity=6);
}

module slot_cut() {
    wrap() slot2d();
    // quarter-round on both edges: down to depth d below either wall face the cut is e wider
    for (k=[1:ease_n]) let(d = ease*(1 - cos(90*k/ease_n)), e = ease*(1 - sin(90*(k-0.5)/ease_n)))
        intersection() {
            wrap() offset(r=e) slot2d();
            union() { difference() { ellipsoid(-1); ellipsoid(d); } ellipsoid(wall - d); }
        }
}
module fins() intersection() { wrap() fins2d(); shell(); }

// weight channels: single-layer rows across the floor; test=true leaves one single-segment pocket for the slot test piece
module pockets(test=false) {
    if (test) translate([-62, -weight_w/2, weight_skin]) cube([weight_seg[0]+1, weight_w, weight_h]);
    else for (r=weight_rows) let(l = r[1]*r[3] + 1.2)
        translate([-l/2, r[0]-r[2]/2, weight_skin]) cube([l, r[2], weight_h]);
}
module foot_recesses() for (i=[0:foot_n-1]) rotate([0,0, (i+0.5)*360/foot_n])
    translate([foot_r, 0, -1]) cylinder(d=foot_d, h=1+foot_inset, $fn=64);

// ---------- inlay ----------
module inlay2d() translate([inlay_s, inlay_z]) offset(r=inlay_grow) resize([0, inlay_h], auto=true)
    text("L", size=40, font=inlay_font, halign="center", $fn=64);
module inlay_skin(d) difference() { ellipsoid(-1); ellipsoid(d); }   // the outer d of the wall
module inlay_pocket() if (inlay) intersection() { wrap(s0=inlay_s - 40, s1=inlay_s + 40) offset(r=inlay_gap) inlay2d(); inlay_skin(inlay_d); }
module inlay_part() intersection() { wrap(s0=inlay_s - 40, s1=inlay_s + 40) inlay2d(); inlay_skin(inlay_d - inlay_back); shell(); }
inlay_a = 180 + inlay_s/bowl_a*180/PI;   // the direction the inlay faces
module to_bed() rotate([0, 0, -90]) translate([-bowl_a + 12, 0, -inlay_z]) rotate([0, 0, -inlay_a]) children();   // upright, front towards -y (the plate's front), baseline on the bed
inlay_dip = 0.32;   // how far Cochin's L reaches below its baseline at this size   // upright, facing +x, on the bed

// ---------- inlay support ----------
// A printed support for the inlay standing on its foot. Nothing touches the letter's front:
//  - two strips stand in the plane of the letter under the overhanging top serifs, a gap away;
//  - a plate behind the stem joins them into a channel, with a gusset and a pad for the bed;
//  - five small tabs tie the plate to the back of the stem (the glue face) and break off.
// The positions are for Cochin's L at inlay_h = 50: re-measure them for another letter.
sup_xy    = 0.4;        // gap between the strips and the letter's edges
sup_z     = 0.2;        // gap under the serifs, one layer
sup_span  = [-23, 4];   // s range of the top serif's overhangs, from inlay_s
sup_stem  = -10.7;      // centre of the stem, from inlay_s
sup_front = 0.4;        // the strips start this far behind the wall surface
sup_back  = 1.2;        // the plate ends this far behind the pocket floor
sup_tab   = [1.6, 0.6]; // one tab: width, height
sup_zb    = inlay_z - inlay_grow - inlay_dip;   // the letter's lowest point: the bed
sup_ang   = 180 + (inlay_s + sup_stem)/bowl_a*180/PI;
module wrapi() wrap(s0=inlay_s - 40, s1=inlay_s + 40) children();
module inlay_shadow2d() for (k=[0:110]) translate([0, -0.5*k]) inlay2d();
// opened by 0.9, so no neck or sliver under 1.8 mm survives (a pinch leaves edges shared by four faces)
module sup_strips2d() offset(r=0.9) offset(r=-0.9) difference() {
    intersection() { inlay_shadow2d(); translate([inlay_s + sup_span[0], sup_zb]) square([sup_span[1] - sup_span[0], inlay_h + 5]); }
    minkowski() { inlay2d(); square([2*sup_xy, 2*sup_z], center=true); }
}
module sup_tabs2d() for (z=[sup_zb + 10 : 9 : sup_zb + 46]) translate([inlay_s + sup_stem - sup_tab[0]/2, z]) square(sup_tab);
module inlay_support() {
    // the strips end inside the plate, and the plate is 0.3 larger all round than their hull: no face of one
    // lies in, or is tangent to, a face of the other (that left edges shared by four faces)
    intersection() { wrapi() sup_strips2d(); difference() { ellipsoid(sup_front); ellipsoid(inlay_d + sup_back - 0.3); } }
    intersection() { wrapi() offset(delta=0.3) hull() sup_strips2d(); difference() { ellipsoid(inlay_d + 0.3); ellipsoid(inlay_d + sup_back); } }
    intersection() { wrapi() sup_tabs2d(); difference() { ellipsoid(inlay_d - inlay_back - 0.2); ellipsoid(inlay_d + 0.5); } }
    intersection() {
        ellipsoid(inlay_d + 0.75);
        rotate([0, 0, sup_ang]) rotate([90, 0, 0]) linear_extrude(0.9, center=true) polygon([[70, sup_zb], [93, sup_zb], [93, sup_zb + 44]]);
    }
    intersection() { ellipsoid(inlay_d + 0.6); rotate([0, 0, sup_ang]) translate([72, -16, sup_zb]) cube([21, 32, 0.4]); }
}

module solid(sup=false, w="all") { difference() { shell(); slot_cut(); inlay_pocket(); if (w != "none") pockets(w == "test"); foot_recesses(); } if (sup) fins(); }

// ---------- colour ----------
module band_slab() for (b=bands) translate([0,0,b[0]]) cylinder(r=200, h=b[1]);

module accent() intersection() { solid(); band_slab(); }
module bowl(sup=supports, w="all") difference() { solid(sup, w); band_slab(); }
module full() { color(wood) bowl(false); color(silk) accent(); if (inlay) color(rose) inlay_part(); }
echo(pause_at_z = weight_skin + weight_h, segments = [for (r=weight_rows) r[1]] * [for (r=weight_rows) 1]);

// ---------- tests ----------
sand_a = 180 - 17/bowl_a*180/PI;   // direction the sanding test patch faces: its centre is at s = -17
// the test piece carries one whole weight pocket (the one facing -x), on a tab of floor
module test_bowl() intersection() { bowl(supports, "test"); test_sector(); }
module slot_test() { test_bowl(); intersection() { accent(); test_sector(); } }
module test_sector() {
    difference() {
        rotate([0,0,180]) linear_extrude(bowl_h+1) polygon([[0,0], 200*[cos(72), -sin(72)], [200,0], 200*[cos(40), sin(40)]]);
        translate([0,0,-1]) cylinder(r=62, h=200);
    }
    translate([-64, -14, -1]) cube([36, 28, 200]);   // floor tab around the test pocket
}
// The dark body is exported in two parts that meet at the top of the floor: the base (floor, weight
// channels, foot recesses) and the bowl above it. A third solid over the base goes into the 3MF as a
// support blocker, so slicer supports can be on for the slot without filling the channels.
module base_slab() cylinder(r=200, h=floor_t);
module block_slab() cylinder(r=bowl_a, h=floor_t - 0.4);
if (part == "full") full();
else if (part == "bowl") difference() { bowl(); base_slab(); }
else if (part == "base") intersection() { bowl(); base_slab(); }
else if (part == "block") block_slab();
else if (part == "whole_body") bowl();
else if (part == "slot_test_base") intersection() { test_bowl(); base_slab(); }
else if (part == "slot_test_block") intersection() { test_sector(); block_slab(); }
else if (part == "accent") accent();
else if (part == "accent_check") intersection() { bowl(); accent(); }
else if (part == "slot_test") slot_test();
else if (part == "slot_test_bowl") difference() { test_bowl(); base_slab(); }
else if (part == "slot_test_accent") intersection() { accent(); test_sector(); }
else if (part == "slot_test_view") { color(wood) test_bowl(); color(silk) intersection() { accent(); test_sector(); } }
else if (part == "fin_view") difference() { slot2d(); fins2d(); }
else if (part == "slot2d") slot2d();
else if (part == "fins2d") fins2d();
else if (part == "pocket_view") color(wood) difference() { shell(); pockets(); translate([0,0,4]) cylinder(r=200, h=200); }
else if (part == "bottom_view") {   // from below: foot recesses (dark) against the buried pockets (pale)
    color(wood) linear_extrude(0.2) projection(cut=true) translate([0,0,-0.3]) difference() { shell(); foot_recesses(); }
    color(silk) translate([0,0,-0.2]) linear_extrude(0.2) projection(cut=true) translate([0,0,-3]) pockets();
}
else if (part == "shell_only") color(wood) shell();
// the inlay as it prints: standing up, so its layers line up with the bowl's
else if (part == "inlay") translate([0, 0, inlay_grow + inlay_dip]) to_bed() inlay_part();
// inlay fit test: the patch of wall round the pocket, standing up; print it with the inlay and try the fit
else if (part == "inlay_test") translate([0, 0, 6]) to_bed() intersection() {
    bowl();
    rotate([0, 0, inlay_a]) linear_extrude(200) polygon([[0,0], 200*[cos(17), -sin(17)], 200*[cos(17), sin(17)]]);
    translate([0, 0, inlay_z - 6]) cylinder(r=200, h=inlay_h + 12);
}
// sanding test: just the swirl, 50 mm of wall and 46 mm tall, upright and facing the front of the plate. The left
// edge is where the slot comes in from the scoop, so a sanding strip threads in as it does on the bowl. The patch
// starts on a layer boundary of the bowl (38 = 190 layers of 0.2), so the overhangs slice the same.
else if (part == "sanding_test") translate([0, 88, -38]) rotate([0, 0, 90 - sand_a]) rotate([0, 0, 180]) difference() {
    intersection() {
        shell();
        rotate([0, 0, sand_a]) translate([0, 0, 38]) linear_extrude(46) polygon([[0,0], 200*[cos(15), -sin(15)], 200*[cos(15), sin(15)]]);
    }
    slot_cut();
}
else if (part == "inlay_support") translate([0, 0, inlay_grow + inlay_dip]) to_bed() inlay_support();
// must come out empty: no support inside the letter's outline anywhere in front of its back 0.4 mm
else if (part == "inlay_front_check") intersection() { inlay_support(); wrapi() inlay2d(); difference() { ellipsoid(-3); ellipsoid(inlay_d - inlay_back - 0.4); } }
else if (part == "inlay_tab_check") intersection() { inlay_support(); inlay_part(); }   // only the tabs' bite
else if (part == "inlay_view") translate([0, 0, inlay_grow + inlay_dip]) to_bed() { color(rose) inlay_part(); color([0.55,0.6,0.65]) inlay_support(); }
else if (part == "sup2d") { color("gold") inlay2d(); color("gray") translate([0,0,-1]) sup_strips2d(); color("red") translate([0,0,1]) sup_tabs2d(); }
else if (part == "inlay2d") inlay2d();
// texture test: a 32 degree slice of the plain carved wall, floor to rim, upright as the bowl prints
else if (part == "texture_test") rotate([0, 0, -60]) intersection() {
    shell();
    difference() {
        rotate([0, 0, 60]) linear_extrude(bowl_h + 1) polygon([[0,0], 200*[cos(16), -sin(16)], 200*[cos(16), sin(16)]]);   // clear of the slot and of the inlay's smooth field
        translate([0,0,-1]) cylinder(r=25, h=200);
    }
}
