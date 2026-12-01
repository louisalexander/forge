// Mantle stocking hanger: a sprung clip that hangs over the front edge of a mantelpiece,
// with a spiral hook underneath for the stocking.
//
// The whole part is one ribbon of constant thickness, extruded flat on the bed. Its centreline
// is three elements, each tangent to the next:
//
//   1. a straight arm that lies on top of the mantle,
//   2. the clamp: an arc of radius clamp_r that wraps the front edge and carries on a little
//      past the half turn, so the return leg rises back towards the arm,
//   3. the hook: an arc of radius hook_r curving the other way, which keeps rising for a moment
//      (that rise is the grip), then falls away and spirals round to the free tip.
//
// Because 2 and 3 curve in opposite directions, the narrowest point of the clip -- the grip --
// sits on the hook arc, at its highest point. Everything follows from that: see `grip` below.
//
// Printed flat on the bed the layers lie in the plane the clip bends in, so the spring load runs
// along the extrusions rather than across the layer lines. Do not print it on end.

// ---- what the clip has to fit -------------------------------------------------------------
mantle      = 18.35;        // mantle thickness this clip is cut for, measured. 25.4 for 1 in.
preload     = 2.82;         // how much thinner the relaxed grip is than the mantle: the spring
                            // load that holds it on. Larger grips harder and spreads further.
mouth_clear = 0.6;          // how much wider than the mantle the mouth of the clamp is

// ---- the ribbon ---------------------------------------------------------------------------
band  = 3.0;                // ribbon thickness
width = 20;                 // how wide the clip is (the extrusion)
arm   = 30;                 // straight length of the arm, centreline, from the clamp

// ---- the hook -----------------------------------------------------------------------------
hook_r = 11.91942;          // hook arc radius, centreline. Independent of the mantle: changing
                            // `mantle` moves the hook but does not resize it.
hook_tail = 270;            // how far past the top of the hook arc the tip runs, so the tip ends
                            // at 90 + hook_tail from the hook centre. 270 brings it back round
                            // level with that centre, and keeps it there as `mantle` changes.

// ---- build --------------------------------------------------------------------------------
print_clear = 1.2;          // least air the tip may have around it, so it does not fuse
test_w      = 6;            // width of the grip test piece
arc_seg     = 1.5;          // degrees per arc segment
cap_fn      = 24;           // facets on the round end caps

part = "hanger";            // hanger | grip_test | tip_check

// ---- derived ------------------------------------------------------------------------------
// Mouth of the clamp, at the half turn, and the clamp radius that gives it.
mouth   = mantle + mouth_clear;
clamp_r = (mouth + band) / 2;

// Relaxed opening at the grip. With the clamp arc carried `alpha` degrees past the half turn,
// the hook arc's highest point sits this far below the underside of the arm:
//
//     grip = clamp_r - hook_r - band + (clamp_r + hook_r) * cos(alpha)
//
// so solving for alpha gives the carry-past that lands the grip exactly on target.
grip      = mantle - preload;
cos_alpha = (grip + band + hook_r - clamp_r) / (clamp_r + hook_r);
alpha     = acos(cos_alpha);

// Centres. The arm centreline is y = 0, running from x = -arm to the clamp at x = 0.
clamp_c = [0, -clamp_r];
theta_j = -90 - alpha;                                  // clamp centre -> hook centre
hook_c  = clamp_c + (clamp_r + hook_r) * [cos(theta_j), sin(theta_j)];
// The hook arc leaves the junction at 90 - alpha and sweeps anticlockwise to 90 + hook_tail,
// so it always passes over its own top (where the grip is) before running out to the tip.
hook_a0 = 90 - alpha;
hook_a1 = 90 + hook_tail;
tip_c   = hook_c + hook_r * [cos(hook_a1), sin(hook_a1)];

assert(cos_alpha >= -1 && cos_alpha <= 1,
       "preload/mantle/hook_r leave no clamp arc that gives that grip");
assert(mouth > mantle, "the mouth has to be wider than the mantle");
assert(grip > 0, "preload is larger than the mantle: the clip would close on itself");
assert(clamp_r - band / 2 > 0, "clamp radius is smaller than half the ribbon");
assert(hook_r - band / 2 > 0, "hook radius is smaller than half the ribbon");

echo(str("mantle ", mantle, " mm (", mantle / 25.4, " in)"));
echo(str("  mouth    ", mouth, " mm   clamp_r ", clamp_r));
echo(str("  grip     ", grip, " mm   preload ", preload));
echo(str("  alpha    ", alpha, " deg past the half turn"));
echo(str("  hook arc ", hook_a0, " to ", hook_a1, " deg (sweep ", hook_a1 - hook_a0, ")"));
echo(str("  hook_c   ", hook_c, "   tip_c ", tip_c));

// ---- geometry -----------------------------------------------------------------------------
function pt(c, r, a) = [c[0] + r * cos(a), c[1] + r * sin(a)];

// A constant-width band following an arc: outer edge forward, inner edge back.
module arc_band(c, r, a0, a1, t) {
    n = max(8, ceil(abs(a1 - a0) / arc_seg));
    polygon(concat(
        [for (i = [0 : n]) pt(c, r + t / 2, a0 + (a1 - a0) * i / n)],
        [for (i = [n : -1 : 0]) pt(c, r - t / 2, a0 + (a1 - a0) * i / n)]));
}

module arm_band() {
    translate([-arm, -band / 2]) square([arm, band]);
    translate([-arm, 0]) circle(band / 2, $fn = cap_fn);     // rounded free end
}

// Half turn plus `alpha`, from the arm at the top round to the hook junction.
module clamp_band() { arc_band(clamp_c, clamp_r, 90, -90 - alpha, band); }

// Curving the other way, from the junction round to the tip.
module hook_band() {
    arc_band(hook_c, hook_r, hook_a0, hook_a1, band);
    translate(tip_c) circle(band / 2, $fn = cap_fn);         // rounded tip
}

module profile() { union() { arm_band(); clamp_band(); hook_band(); } }

module hanger() { linear_extrude(width) profile(); }

// For render.scad, which `use`s this file and so sees only its modules and functions.
function hanger_width()  = width;
function hanger_mantle() = mantle;
function hanger_band()   = band;
function hanger_face()   = clamp_r - band / 2;   // where the mantle's front edge sits

// ---- parts --------------------------------------------------------------------------------
// A narrow slice of the real clip: prints in a few minutes, and tells you whether the grip is
// right on your own mantle before you commit to a full-width one.
module grip_test() { intersection() { hanger(); translate([-200, -200, 0]) cube([400, 400, test_w]); } }

// The tip must not come near enough to the arm or the clamp to fuse in the print: this has to
// come out empty. Shrinking `mantle` pulls the hook in towards the clamp, so it is the check
// that matters when you re-cut the clip for a thinner mantle.
module tip_check() {
    intersection() {
        linear_extrude(width) translate(tip_c) circle(band / 2 + print_clear, $fn = 64);
        linear_extrude(width) union() { arm_band(); clamp_band(); }
    }
}

if (part == "hanger")    hanger();
if (part == "grip_test") grip_test();
if (part == "tip_check") tip_check();
