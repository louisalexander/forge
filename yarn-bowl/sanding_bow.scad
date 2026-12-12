// Sanding bow for the yarn bowl's L slot: a springy U frame that holds a strip of sandpaper taut
// between its two tips, like a coping saw with sandpaper for a blade. One arm goes inside the bowl,
// one outside, and the strip passes through the slot. A taut strip wraps itself round the rounded
// edge of the cut-out, so it sands that edge to an even curve and follows the L round its bends.
// Print it lying down, no supports: the clamp slots are closed top and bottom by a 1.6 skin, which bridges 3 mm.

part = "plate";   // plate | bow | wedge | view

/* [Frame] */
gap    = 58;    // clear distance between the arms: a 90 mm strip spans it with 16 mm in each clamp
reach  = 112;   // from the inside of the back down to the strip: the slot's lowest point is 101 below the rim
arm_w  = 10;    // arm width
back_w = 14;    // back (the handle and the spring)
thick  = 10;    // frame thickness
strip_w = 6;    // widest strip it takes (the L slot is 6 wide)
corner = 9;     // inside corner radius

/* [Strip clamp] */
// Each tip has a tapered slot. The strip comes in through the narrow mouth on the inside and a wedge
// is pushed in from the outside: pulling on the strip drags the wedge tighter.
foot_l   = 14;    // length of the tapered slot
slot_in  = 1.4;   // slot width at the narrow mouth
slot_out = 3.2;   // slot width at the wide end
wedge_tip = 0.9;  // wedge width at its thin end
wedge_l   = 22;
wedge_head = [5, 9];

$fn = 64;
taper = (slot_out - slot_in)/foot_l;   // width gained per mm
tip_h = slot_out + 2*3.4;              // height of the tip block
x_in  = gap/2;                         // inner face of an arm
y_strip = -reach;                      // the strip's line

module frame2d() {
    union() {
        offset(r=3) offset(r=-3) difference() {
            translate([-(x_in + arm_w), y_strip - tip_h/2]) square([2*(x_in + arm_w), reach + tip_h/2 + back_w]);
            offset(r=corner) offset(r=-corner) translate([-x_in, y_strip - tip_h/2 - 20]) square([gap, reach + tip_h/2 + 20]);
        }
        // tip blocks: a little longer than the arm is wide, so the slot has its full length
        for (m=[-1,1]) scale([m,1]) hull() {
            translate([x_in, y_strip - tip_h/2]) square([foot_l, tip_h]);
            translate([x_in, y_strip + tip_h/2 + 8]) square([arm_w, 0.1]);
        }
    }
}
module slots2d() for (m=[-1,1]) scale([m,1])
    polygon([[x_in - 0.1, y_strip - slot_in/2], [x_in + foot_l + 0.1, y_strip - slot_out/2],
             [x_in + foot_l + 0.1, y_strip + slot_out/2], [x_in - 0.1, y_strip + slot_in/2]]);
slot_h = strip_w + 0.8;   // the slots stop short of both faces, so the jaws stay joined
module wedge2d() {
    w1 = wedge_tip + taper*wedge_l;
    polygon([[0, -wedge_tip/2], [wedge_l, -w1/2], [wedge_l, w1/2], [0, wedge_tip/2]]);
    translate([wedge_l, -wedge_head[1]/2]) offset(r=1) offset(r=-1) square(wedge_head);
}
module bow()   difference() { linear_extrude(thick) frame2d(); translate([0, 0, (thick - slot_h)/2]) linear_extrude(slot_h) slots2d(); }
module wedge() linear_extrude(strip_w + 0.4) wedge2d();

if (part == "bow") bow();
else if (part == "wedge") wedge();
else if (part == "plate") {          // the bow with four wedges (two spare) inside it
    bow();
    for (i=[0:3]) translate([-14, -28 - i*14, 0]) wedge();
}
else if (part == "view") {           // strung, with the wedges seated
    color([0.25,0.45,0.75]) bow();
    seat = (slot_in - 0.3 - wedge_tip)/taper;   // how far the wedge tip stands past the mouth with 0.3 paper
    color([0.9,0.55,0.2]) for (m=[-1,1]) scale([m,1,1]) translate([x_in - seat, y_strip, (thick - strip_w - 0.4)/2]) wedge();
    color([0.75,0.7,0.6]) translate([-x_in, y_strip - 0.15, (thick - strip_w)/2]) cube([gap, 0.3, strip_w]);
}
