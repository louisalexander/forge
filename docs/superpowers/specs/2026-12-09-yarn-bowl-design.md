# Yarn bowl with a script-L slot: design

Date: 2026-12-09. Status: awaiting approval.

## Intent

A personalised yarn bowl, a gift for the owner's wife, whose initial is L. It started from a
downloaded bowl (JL3D Yarn Bowl v1, 166 mm across, 103 mm tall, about 3 mm walls, swirl slot).
He wants it a little larger, with thicker walls, in rosewood wood-fill filament with an accent
of red silk, and with her initial worked into it.

During brainstorming the initial moved from "an L on the floor" to "the yarn slot itself is a
handwritten capital script L". That is the feature that makes this bowl hers.

## Goals

- A bowl that works well as a yarn bowl: yarn drops in from the rim, feeds smoothly, stays put,
  and lifts out again without cutting.
- The yarn slot reads clearly as a capital script L (variant "D" from the brainstorm).
- Bigger and sturdier than the reference: about 191 mm across, 119 mm tall, 5 mm walls.
- Two colours: wood body, a thin red band below the rim. (A red L inlaid in
  the floor was planned and then dropped by the owner on 2026-12-09: the L slot is enough.)
- Every surface yarn can touch is smooth and rounded.
- A normal forge project: parametric, one `.scad`, checks, fit tests, preview images, README.

## Non-goals

- Not a copy of the JL3D model. Nothing is derived from its mesh; the file stays in Downloads
  and is never committed. The pot-like proportions are the only thing carried over.
- No lid, no extra strand holes, no needle holders.
- No general "any letter" generator. The L is hand-drawn for this bowl.

## Anti-goals

- Anything that snags yarn: sharp slot edges, raised or engraved lettering, stepped inlays.
- Fragile slivers of wall around the slot that could snap in use.
- Supports inside the bowl. (Supports under the two hanging roofs of the slot are needed and
  accepted; see "Printing the slot".)

## Constraints

- Printer: Bambu P2S, 0.4 mm nozzle, 256 mm bed, AMS for two filaments (as the other projects).
- Filaments: Bambu PLA Wood (rosewood) for the body; Bambu PLA Silk Dual Color (red/black) for
  the accent. Both are PLA. Wood-fill needs the 0.4 nozzle or larger.
- Repo rules in `CLAUDE.md`: `--backend=manifold`, one file per design with a `part` switch,
  checks as part modes, `render.scad` + `make images`, project `README.md`, `DESIGN.md` log,
  root README row, CLAUDE.md build list, STL/3MF through LFS, no third-party material.
- No system-font dependency: the build must not need a font that cannot be committed.

## Approaches

1. **Own parametric OpenSCAD model (chosen).** Bowl as a solid of revolution; the slot as one
   Bézier stroke defined on the unrolled wall and wrapped around it. Size and wall are plain
   parameters, it fits the repo, and it can be published.
2. **Edit the downloaded STL.** Quick to start, but walls cannot be thickened cleanly, the old
   swirl has to be patched, and the result cannot be committed.
3. **Sculpt in a mesh tool.** Most freedom of shape, but nothing stays adjustable and it breaks
   how this repo builds and checks models.

The owner left the how to the builder; approach 1 is the builder's call.

## The design

Project folder `yarn-bowl/`, source `yarn_bowl.scad`. Closest precedent in the repo is
`desk-dial-pod/` (two-colour accent, `pack_2color.py` / `pack_plate.py`, pytest checks,
`print_settings.config`); follow its layout.

### Bowl body

Frame: z = 0 is the bed and the underside of the bowl; the axis is z.

| Parameter | Value | Note |
|---|---|---|
| `bowl_a` | 95.5 | outer horizontal semi-axis, so 191 mm across |
| `bowl_b` | 108 | outer vertical semi-axis |
| `bowl_zc` | 69 | height of the widest point |
| `bowl_h` | 119 | rim height |
| `wall` | 5 | wall thickness |
| `floor_t` | 8 | floor thickness (was 5; thickened to bury the weights) |

Outer shape: the ellipsoid of revolution `(r/a)^2 + ((z-zc)/b)^2 = 1`, cut flat at z = 0 and
z = `bowl_h`. This is the reference's profile scaled 1.15 (decided with the owner from the
mock). The foot comes out about 147 mm across, the mouth about 170 mm outside.

Cavity: the same ellipsoid shrunk by `wall`, above `floor_t`. Steepest overhang is about 36°
from vertical at the foot, so no supports.

Builder's calls here: a rounded rim (full round or about 2 mm radius both sides), a generous
fillet where the flat floor meets the wall (about 10 mm), and a small chamfer on the foot edge.

### Yarn slot: script capital L (variant D)

Defined in unrolled-wall coordinates `(s, z)`: `s` is millimetres along the wall at the widest
radius (`angle = s / bowl_a`), `z` is height. One continuous stroke, cut through the wall with
radial sides. Slot width `slot_w = 6`.

Stroke, as cubic Bézier control points (from the approved drawing; G1-continuous joins):

| Segment | Control points (s, z) |
|---|---|
| Scoop from rim | (-80,126) (-82,98) (-68,70) (-40,70) |
| Rise into top loop | (-40,70) (-20,70) (6,76) (13,88) |
| Over the top | (13,88) (17,97) (4,100) (0,91) |
| Stem | (0,91) (-5,78) (-10,58) (-24,46) |
| Foot loop, out | (-24,46) (-33,38) (-47,38) (-45,48) |
| Foot loop, back | (-45,48) (-43,57) (-28,52) (-14,42) |
| Tail | (-14,42) (0,32) (24,31) (38,41) |
| Swirl | not a Bézier: an inward spiral tangent to the end of the tail (below) |

- The scoop is wide at the rim and tapers smoothly to `slot_w`:
  width `= 38 * (1 - t)^2.2 + slot_w` along the scoop segment (about 44 mm at the rim).
- Optional swirl, behind `swirl` (default `false`: dropped by the owner on 2026-12-10, the same
  day he asked for it, because the top loop already holds the yarn and the swirl's tongue is
  fragile and hard to finish). With `swirl = true` the tail ends in a spiral
  that starts at radius `swirl_r = 17`, loses `swirl_pitch = 11` per turn (the 6 mm slot plus
  5 mm of wall between turns) and runs `swirl_turns = 1.25`. It leaves a curled tongue of wall
  5 mm wide; its strength is a thing to check on `slot_test`.
- Where the stroke crosses itself (top loop, foot loop) the enclosed piece would be loose, so
  both loop interiors are cut away as well. The top loop becomes an open teardrop: that is
  where the yarn rests, because it is a high point the yarn can only leave by going down first.
- These points are the starting shape, not fitted values. The builder may adjust them to meet
  the rules below, as long as it still reads as the same letter:
  - at least 5 mm of wall left between any two cuts (tightest: foot loop to scoop);
  - at least 4 mm of wood showing between the top of the loop and the band (with the points
    above the loop cut tops out at z = 99.4, so the band sits at 105);
  - no corners anywhere along the slot; the tail ends in a full round. The points as given
    have small tangent kinks (about 6 and 3 degrees) at the rise/top and top/stem joins:
    smooth them out.
- Every slot edge, inside and outside the bowl, is eased by at least 1 mm (round or chamfer).
  How is the builder's call; a sharp printed edge here is a failure.

### Printing the slot

Found in review: two pieces of wall above the slot start in mid-air when the bowl prints
upright. This is inherent to any slot that dips and climbs again (the reference bowl's swirl
has the same problem), so it is handled, not designed away.

- **The flap between the scoop and the top loop.** It hangs from the 20 mm of wall above the
  loop. Its lowest edge is the roof of the "rise" segment at about z = 73, with only the 6 mm
  slot beneath it.
- **The roof of the tail**, which sags to about z = 37 mid-way, 4 to 7 mm below where it joins
  solid wall at either end.

History: on 2026-12-09 the owner chose slicer supports and the fins were switched off. A print
with slicer supports left whole roofs rough and whitened, so on 2026-12-10 he asked for the
modelled fins back: `supports = true` is the default again, and slicer supports stay off.

The fins are 0.8 mm thick (`sup_t`), stand on the slot floor (they start 1 mm inside it) and
stop `sup_gap = 0.25` under the roof. `sup_groups` lists them, 19 in all: under the flap (5),
under the tail (5), under the roof of the foot loop (6) and of the top loop (3); 8 more with
`swirl = true`. They snap out and the contact lines are sanded. Tried on `slot_test` first.

### Weights

Owner's request (2026-12-10): the bowl should be heavy enough not to slide. Eight steel
stick-on wheel weights, 1 oz (28 g) each, listed as 33 x 19 x 5 mm, are sealed inside the
floor: about 227 g added.

- `weight_n = 8` pockets laid out as spokes, centres at `weight_r = 52`.
- `weight_pocket = [34, 20, 5.6]` (radial length, width, depth), over `weight_skin = 1.2` of
  floor, under a 1.2 mm roof that bridges the 20 mm width.
- Print: pause at z = 6.8 (after layer 34 at 0.2), press the weights in, resume.
- The weight dimensions are from the listing, not measured. `slot_test` carries one whole
  pocket on a tab of floor, so the fit and the pause are tried there first.

### Colour

Changed 2026-12-10 (owner's choice from six rendered layouts): the accent is a lighter wood
filament, not the silk, laid out as a pale rim with a pinstripe under it:
`bands = [[108, 1], [114, 6]]`, that is a 1 mm line at z = 108 and the rim from z = 114 up.
Encoding dates in the stripes was considered and dropped as too busy. The notes below about a
single band at `band_z = 105` and the silk filament are history.

Two filaments: 1 = wood, 2 = silk.

- **Band.** All of the bowl between `band_z = 105` and `band_z + band_h`, `band_h = 3`
  (15 layers at 0.2). Whole layers in silk, so it costs one filament change each way and shows
  as a line on the inside too. Builder's call over a shallow surface inlay, which would keep
  the wood wall unbroken but needs about 30 changes. The flap beside the slot hangs from
  wall that the band crosses; that strip is 20 mm tall and 5 mm thick, so two wood/silk layer
  joins in it are acceptable, but `slot_test` must include the band so this is tried by hand.
- The silk is a red/black dual-colour filament. The band will drift between red and black
  around the bowl. The owner was told and has not asked for a
  single-colour red; if he does, nothing in the model changes.

### Parts, checks and tests

`part` modes:

- `bowl`: the wood body with the band removed. Main print part. It is two bodies by
  construction (below the band, and the rim ring above it).
- `accent`: the band. Second filament.
- `full`: both, for renders.
- `accent_check`: `intersection()` of `bowl` and `accent`; must be empty.
- `slot_test`: a wall sector that contains the whole slot, cut from the real part, from the
  floor to the rim (so it includes the band), with a short strip
  of floor so it stands. For checking yarn glide, edge feel, support removal and strength.

Automated checks (pytest, as in `desk-dial-pod/tests`):

- `full` is one connected body (no loose islands from the
  loops) and manifold; `bowl` is exactly two bodies.
- `accent_check` is empty.
- Overall size matches the parameters; minimum wall between cuts meets the 5 mm rule.

Order of work: model, then show the owner renders of the slot and get his
OK before any test print. Then print the slot test piece before the full bowl. The full bowl is roughly 350 cm3 of plastic and a
long print; the test is small.

### Print file

`make` produces the STLs and `yarn_bowl.3mf`: one object, two parts (bowl = filament 1,
accent = filament 2), using the repo's `pack_2color.py` / `pack_plate.py` pattern with embedded
settings. 0.2 mm layers. Prints upright as modelled, with slicer supports in the slot only. Wall count, infill and
wood-fill temperature are the builder's call, recorded in `DESIGN.md`.

### Docs and images

Per repo rules: `render.scad` and `make images` (outside view with the slot, top view into the bowl,
a view through the slot), project `README.md` with those images, `DESIGN.md` with this
design as its first dated entry, a row in the root `README.md`, and the build lines in
`CLAUDE.md`. The README may say the proportions were inspired by the JL3D yarn bowl.

## Left to the builder

- Exact fillets, rim profile and foot chamfer.
- How the slot edges are eased in OpenSCAD.
- Fine-tuning the stroke control points within the rules above.
- Slicer settings and the print-settings file.
- Test layout and helper code.

## Later changes

Every change after this design was approved is logged, with parameter values, in
[`yarn-bowl/DESIGN.md`](../../../yarn-bowl/DESIGN.md). The bowl as built differs from the text above:
a smaller L set low on the wall at the end of a long scoop, a carved outside, weights in
single-layer rows in a separate base part, and slicer supports instead of built-in fins.
