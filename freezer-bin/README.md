# Freezer bin

| One bin | Three stacked | The rim joint, in section |
|---|---|---|
| ![Open-front bin, three-quarter view: round holes grading smaller toward the base and fading into the frame, over a solid floor](img/bin.png) | ![Three bins stacked, each one's front still open](img/stack.png) | ![Section through the rim: the lower bin's flange wraps the bin above](img/joint.png) |

| The mouth, straight on |
|---|
| ![Front elevation: the lip's top edge is one continuous curve, dipped in the middle and swept up to the corners](img/mouth.png) |

| The cold test piece | The break-test corner, as it ships | the same corner, the road not taken |
|---|---|---|
| ![A small version of the same bin, for freezing before committing to the full print](img/cold_test.png) | ![A corner of the bin: 14 mm cells, 2.6 mm webs, 4 mm wall](img/break_test.png) | ![The same corner with fewer, larger cells and much fatter webs in a 2.4 mm wall](img/break_test_coarse.png) |

| The front corner, and the piece that tests it | The inside corner, as it ships | …without the fillet |
|---|---|---|
| ![The front corner of the bin: the lip sweeps up into the side wall with no step](img/front_corner.png) | ![Plan section at the inside corner: a 14 mm fillet fills the corner where the two walls meet](img/front_plan.png) | ![The same section with no fillet, a tight radius and a 4 mm wall on the diagonal](img/front_plan_plain.png) |

| A divider, as it prints | Two of them, pressed into the side walls' holes |
|---|---|
| ![A flat divider plate with four tabs and a label pocket, its top edge the bin's own mouth curve](img/divider.png) | ![Two dividers in the bin, their curved tops repeating the curve of the front](img/divider_in.png) |

| Where the side meets the back | …and the same corner on the mini |
|---|---|
| ![The back corner from inside: side panel and back panel, same cell and same frame, their top and bottom lines level](img/back_corner.png) | ![The same corner on the mini, the back panel's hexagons now facing the same way as the side's](img/back_corner_mini.png) |

| The mini | Two of them, as the plate has them | The mini in section, as printed |
|---|---|---|
| ![A 112 mm tall version of the same bin, with a ramped front lip](img/mini.png) | ![Two minis standing on their backs on the bed, 10 mm apart](img/mini_plate.png) | ![Section in print orientation: back wall on the bed, and one 42 degree rake at the top](img/mini_section.png) |

| The low bin | …parked in front of the big one | One end, straight on |
|---|---|---|
| ![A shallow bin scooped at both ends, with two rows of round holes in each side wall](img/low.png) | ![The low bin standing in front of the full-size bin, its back edge level with the big bin's lip](img/pair.png) | ![End elevation of the low bin: the same dipped curve as the big bin's mouth](img/low_mouth.png) |

| The pair in centre section | The low bin's divider, as it prints | Two of them in the bin |
|---|---|---|
| ![Side section through both bins: the low bin's back wall and the big bin's front lip stand to the same height, side by side](img/pair_section.png) | ![A flat divider plate with two tabs on each end and a label pocket, its top edge the bin's end curve](img/low_divider.png) | ![Two dividers across the low bin, their curved tops repeating the curve of its ends](img/low_divider_in.png) |

An open-front stackable storage bin with a graded field of round holes in its walls and a solid floor, sized to the biggest footprint
a Bambu P2S bed will take. Stack them and the front of every bin stays open, so you can reach into
the bottom one without lifting the stack apart.

Rebuild the STLs with `make`, the pictures with `make images`. Design decisions and the filament
numbers behind the default cell size: [`DESIGN.md`](DESIGN.md).

## Size

**204.7 × 251.35 × 156.0 mm** overall. The body is 200 × 246 × 150; the rest is the stacking
flange around the rim, which stands 6 mm above it, and the grab rail standing 3 mm proud of the
front.

- **Stack pitch 150 mm.** Bins sit wall-on-wall, so three of them stand 456 mm tall.
- **Front opening 102 mm at the centre, 76 at the corners.** The lip's top edge is a curve, not a
  line: it dips to 48 mm in the middle and sweeps up to 74 mm at the ends, so a stacked bin leaves
  `150 − 48` of clear access where your hand goes in.
- **Capacity** 6.64 L to the rim, of which 2.00 L sits below the lowest point of the lip. Anything
  loose above that line can roll out the front — raise `front_h`, or drop `lip_dip` to 0, if that
  matters more than access.
- **It holds 2.09 L of liquid.** The floor is solid and the walls are solid for 46 mm above it,
  so anything that melts is caught rather than poured through onto the bin below. That is the
  reason the floor is not perforated; see *Why the floor is solid*.
- **Grab rail** along the top of the front lip: a rounded 7 mm face to pull on instead of a bare
  4 mm edge, which also stiffens that span.
- **Label pocket** 40 × 30 mm, 0.6 mm deep, in the front face.

### Placing it on the bed

Centred is correct. The P2S printable area is 256 × 256 and it has **no exclusion zone** — its
profile sets `bed_exclude_area: []`, explicitly clearing the 28 × 28 front-left corner and 8 mm
left strip it would otherwise inherit from `fdm_bbl_3dp_001_common`. Older Bambu machines keep
that L; this one does not, so nothing has to be moved out of the way.

Centred, the bin sits at X 25.6–230.4 and Y 2.3–253.7: about 25.6 mm spare each side in X, and
**2.3 mm front and back**, which is the tight dimension. `freezer_bin_print.3mf` places it there
already, and `pack_plate.py` reads the bed geometry out of the machine profile rather than
assuming it, so pointing it at an X1 or P1 profile would shift the part clear of their L.

**Print it without a brim** — the flat 200 × 246 bottom does not need one, and there is no room
for one front or back. If you would rather have the margin than the depth, drop `depth` to 243 and
the overall goes back to 248.35 mm.

## The low bin

A second, shallow bin (`freezer_bin_low.scad`) that parks **in front of** the full-size one, on the
floor space that would otherwise have to stay empty so a hand can get into the big bin's mouth.

**200 × 140 × 78 mm** overall: a 200 × 134 body with a 3 mm grab rail on each end.

- **It does not block the reach.** Both of its ends carry the big bin's mouth curve, unchanged and
  at the same heights: 48 mm at mid-span, 74 at the corners. Its back edge therefore stands exactly
  level with the lip behind it. `make check-low` proves it: the low bin intersected with everything
  above the big bin's mouth surface, across the clear opening, must come out empty.
- **Symmetric.** A rail and a label pocket on both ends, so it can go in either way round.
- **It does not stack**, so it has no flange, and 140 mm is the true front-to-back footprint. With
  the big bin behind it the pair takes about 391 mm of depth.
- **Capacity** 1.79 L to the rim, 1.06 L below the lowest point of the scoops. The floor is solid
  and the walls are solid for 26 mm above it, which holds about 0.53 L of a melt.
- **Same wall as the big bin**: 4 mm, Ø16 round holes on a 2.6 mm web, 14 mm fillets in the inside
  corners. Only the side walls are perforated, in two rows; both ends stay solid.
- **Dividers** press into the side walls' own holes at three stops: the middle of the bin and
  32 mm either side of it. Their top edge is the bin's end curve.

Nothing of the low bin has been printed yet.

## Print

| File | Material | Print |
|---|---|---|
| `freezer_bin.stl` | PETG or PLA | Bottom down, as exported. **No supports.** The hole roofs are the one place this part asks anything of the printer — a circle's crown passes through every angle on its way over the top, so expect a slightly rough underside there. The wall flares out to the flange at about 38° from vertical. |
| `freezer_bin_mini.stl` | same | The mini, **already lying on its back** — that is the orientation, not a mistake. **No supports.** ~303 g. |
| `freezer_bin_divider.stl` | same | A divider. Flat, **no supports**, 11 layers. ~45 g. Print two. |
| `freezer_bin_low.stl` | same | The low bin. Bottom down, as exported. **No supports**, one per plate. ~171 g. |
| `freezer_bin_low_divider.stl` | same | A divider for the low bin. Flat, **no supports**, 11 layers. ~12 g. |
| `freezer_bin_stack_test_top.stl` | same | Fit test — a corner of the rim and flange, already in its printed orientation. ~9 g. |
| `freezer_bin_stack_test_bottom.stl` | same | Fit test — a corner of the floor. ~12 g. |
| `freezer_bin_cold_test.stl` | same | **Cold test** — a small bin, every feature at full size except the side frame, which has to narrow to 8 mm or the little bin has no side lattice to test. Print two. |
| `freezer_bin_front_test.stl` | same | **Break test** — the front corner, the one that broke second, as the bin ships. ~42 g. |
| `freezer_bin_front_test_plain.stl` | same | The same corner with `corner_fill = 0`. Snap both and compare. ~42 g. |

### Ready-made Bambu Studio files

| File | What it is |
|---|---|
| `freezer_bin_print.3mf` | The bin, placed, with the P2S / SUNLU PETG 2.0 profile embedded. **373 g, 8 h 54 m.** |
| `freezer_bin_mini_print.3mf` | **Two minis on one plate**, on their backs. **607 g, 14 h 04 m.** |
| `freezer_bin_divider_print.3mf` | **Two dividers**, flat. **90 g, 1 h 48 m.** |
| `freezer_bin_low_print.3mf` | The low bin, placed. **171 g, 4 h 11 m.** |
| `freezer_bin_low_divider_print.3mf` | **Two low-bin dividers**, flat. **25 g, 39 m.** |
| `freezer_bin_front_test_print.3mf` | Two front corners to snap, with and without the inside fillet. **84 g, 3 h 00 m.** |
| `freezer_bin_break_test_print.3mf` | Two back corners to snap: the bin as it ships, and the alternative it beat. **105 g, 2 h 33 m.** |
| `freezer_bin_cold_test_print.3mf` | Two cold-test bins on one plate. **85 g, 2 h 56 m.** Print this one first. |

Open either in Bambu Studio and slice — the plate, filament and process are already set. The
filament profile is **SUNLU PETG 2.0 @BBL P2S 0.4 nozzle**: 245 °C nozzle (250 first layer),
70 °C textured plate, 0.96 flow, **17.8 mm³/s** volumetric cap, 1.22 g/cm³, part fan 40–90% with
100% on bridges. Those are calibration figures for this exact filament from
[3dfilamentprofiles.com](https://3dfilamentprofiles.com), not a vendor range — Bambu ships a
SUNLU PETG profile only for the A1/A1M/X1C and nothing for PETG 2.0. `make print` rebuilds both
files; `print_profile.py` has every value and its reason.

**Dry the filament first** — 65 °C for 12 h. This part travels 660 m and makes about 170,000
retractions, so it is unusually good at showing up damp PETG as stringing, and strings inside a
lattice cannot be cleaned out.

If you would rather set it up yourself: 0.20 mm Standard, textured PEI, **no brim**, no supports.
Everything else is the system default — see `DESIGN.md` for the settings that were tried,
measured and rejected.

PETG is the right material for a freezer. It stiffens as it cools and stays usable at −20 °C,
where PLA turns brittle. Nothing in the design needs changing for the cold: both bins in a stack
contract by the same ~0.7 mm over 246 mm, so a fit test done on the desk still holds in the
freezer.

## Why the walls are the floor's lattice

A test print snapped under hand force: a vertical honeycomb web parted clean across a **horizontal**
fracture — perpendicular to the print Z, so it failed along a layer bond, which is this filament's
weak direction at **20 MPa against 43 in X-Y**. The webs were 1.8 mm in a 2.4 mm wall: 4.3 mm², so
about 86 N, which is 9 kg through one web. A thumb reaches that. The honeycomb is strong under
distributed load, which is what a bin full of food applies, and weak under a point load, which is
what a thumb applies.

The bin now uses **one pattern throughout** — the floor's web in the floor's thickness, on
every panel:

| | hole | cell | web | wall |
|---|---|---|---|---|
| walls and floor | round | 16 mm | 2.6 mm | 4.0 mm |

The holes were hexagons on a 14 mm cell until the trial in *Four hole shapes* below; the web and
the wall are what carry the load, and neither has changed. That makes a wall web 2.6 × 4.0 =
10.4 mm². Printed, a web comes out about 88.5% dense —
perimeters and gap fill nearly close a strip that narrow — so one parts at roughly **184 N**.
A *solid* panel is only 78% dense, because a broad flat area is wide enough to get a real
sparse-infill core; that core is harmless there, since a panel works in bending and material near
the neutral axis does little.

Floor webs lie **in** the layer plane and so work at 43 MPa, not 20. That is why the floor has
never been what breaks, and why it was the right pattern to copy.

### What this choice bought, and what it cost

Three different ways to be strong. ① is one web under a point load — the failure that actually
happened, `web · wall · 20 MPa · 0.885`. ② is the worst horizontal cut through 80 mm of side
wall, which is what a loaded bin applies. ③ is out-of-plane stiffness, `web · wall³ / pitch³`.

**② is re-measured as of 25 November** and three of these numbers moved. It used to be derived by
hand from the lattice; it is now taken off the exact polygons OpenSCAD exports, by finding the
row of the real pattern that has the least material in it. The old method was optimistic about
the hexagon (1275 N, really 1163) and pessimistic about coarse cells (861 N, really 1038). The
decisions it was used for do not change, but the column is worth trusting now.

| hole / cell / web / wall | ① one web | ② whole panel | ③ stiffness | Weight | Time |
|---|---|---|---|---|---|
| hex 20 / 3.6 / 2.4, solid sides — *was* | 153 N | — | 1.00× | 283 g | 7 h 36 m |
| hex 20 / 3.6 / 2.4, open sides | 153 N | 679 N | 1.00× | 238 g | 7 h 52 m |
| hex 14 / 2.6 / 4.0 | 184 N | 1163 N | 9.6× | 283 g | 9 h 24 m |
| hex 24 / 7.2 / 2.4 | 306 N | 1038 N | 0.87× | 251 g | 7 h 34 m |
| diamond 16 / 2.6 / 4.0 | 184 N | 1166 N | 6.8× | 279 g | 9 h 09 m |
| round 11 / 2.6 / 4.0 | 184 N | 1546 N | 17.5× | 334 g | 10 h 44 m |
| **round 16 / 2.6 / 4.0, solid floor — now** | **184 N** | **1122 N** | **6.8×** | **373 g** | **8 h 54 m** |

The 4 mm wall wins ② and ③ outright — ③ because stiffness goes as `wall³`, a cube law. It loses ①,
and it loses it on value: per extra gram over the open-sided 20/3.6/2.4 bin it buys 0.8 N of
point-load strength, where 24 mm cells with 7.2 mm webs buy 10.7 N. Set against the solid-sided bin
it replaces, this one is 4 g lighter, an hour and a half slower, and open on all four sides for
airflow.

Note that ① and ③ cannot distinguish the hole shapes at all — both are functions of web, wall
and pitch, and the shape does not enter either. ② is the only column where it shows, and
round against diamond at the same cell is 1122 N against 1166, a 3.8% gap that reverses at a
14 mm cell. **Round is not the weaker shape; it is the wasteful one** — see *Four hole shapes*.

**The one thing the 16 mm cell gives up is ③**, and it gives it up to the cell rather than to
the hole shape: `pitch³` is also a cube law, and 16 + 2.6 against 14 + 2.6 costs 29% of the
panel's out-of-plane stiffness. A diamond on the old 14 mm cell is 9.6× like the hexagon, and on
a 15 mm cell 8.1×. If a side flexing under a grab turns out to matter more than the 4 g,
`hex_af = 15` is the knob.

The counter-intuitive part, for anyone changing `hex_af`: at a fixed web-to-cell ratio the hole
fraction barely moves with cell size, so **smaller cells buy no openness**. What they multiply is
the number of holes, and the hole count sets perimeter length, which sets both material and travel
time. The cheap direction for point-load strength is fewer, bigger holes with much fatter webs,
because that material lands in a void between perimeters that get printed either way. The full
numbers are in [`DESIGN.md`](DESIGN.md).

### The side frame

`side_margin` sets a solid frame around each side panel's lattice. The frame follows the swept
top edge and the rim, putting material where the panel meets the rest of the bin and along the edge
a hand holds, while leaving the middle open. It also shortens the panel's span, so a poke deflects
it less.

| `side_margin` | Weight | Time |
|---|---|---|
| 16 | 367 g | 9 h 09 m |
| **22 (default)** | **373 g** | **8 h 54 m** |

Note which way that runs: the **wider** frame is both heavier and faster, and it is also the
cheapest strength on the bin. See *The efficient frontier* below.

Note which way time runs: a wider frame is *heavier but faster*, because solid area traces fewer
hole outlines than a lattice does. This print is bound by travel, not by flow.

### …and the back panel follows it

The back panel used to carry a frame of its own, `hex_margin = 8`, against the side's 22. Same
cell, same web, same pitch — the holes were never a different size — but a frame 14 mm narrower
all round, so where the two panels meet at the back corner the back field **started 14 mm lower,
stopped 14 mm higher and reached 10 mm closer to the corner** than the side field beside it. Two
extra rows and a wider field read as bigger holes even though no hole had changed size, and
nothing lined up at the corner.

`hex_margin` is gone. `back_margin = side_margin`, so one number sets the frame on all three
walls and the top line, the bottom line and the gap at the corner are common to them.

On the mini there was a second mismatch. A mini prints on its back, so the side panels take a
quarter turn — `side_turn = 0`, measured as the best of four orientations for overhang — while
the back kept the full-size bin's `90`. It was the only wall of the three facing a different way.
`back_turn = side_turn` now, and on a mini that is free: the back wall is the first layer, its
holes bore straight up the build direction, and the overhang argument never reached it.

| | Weight | Time | Solid cm³ |
|---|---|---|---|
| `back_margin = 8` — the back's own frame | 271.35 g | 9 h 24 m | 378.1 |
| **`back_margin = side_margin` — now** | **279.45 g** | **9 h 09 m** | **392.9** |

*(measured when the holes were diamonds; the frame argument is unchanged by the hole shape)*

**7.3 g, and fourteen minutes back.** Same reason as the side frame: the band that fills in was
lattice, and a lattice is perimeter. Solid wall there is 20 cm³ of material the slicer mostly
fills as sparse infill, against about 60 hole outlines it no longer has to trace.

### Four hole shapes

The hexagon was never examined against anything else, so it was. Each candidate keeps the
**2.6 mm web and the 4.0 mm wall**, which means ① is 184 N in every row and the comparison is
only about the shape of the hole: how much material a horizontal cut finds, how much of the
hole's edge overhangs, and what it weighs.

| Hole | Cell | Open area | ② panel | Weight | Time | Unsupported |
|---|---|---|---|---|---|---|
| hexagon | 14.0 | 70.4% | 1163 N | 283.30 g | 9 h 24 m | 53.3 cm² |
| diamond | 14.0 | 70.1% | 1253 N | 290.14 g | 9 h 42 m | 20.9 cm² |
| diamond | 15.0 | 71.6% | 1207 N | 284.43 g | 9 h 18 m | 24.2 cm² |
| diamond | 16.0 | 72.9% | 1166 N | 279.45 g | 9 h 09 m | 24.0 cm² |
| round | 14.0 | 63.8% | 1262 N | 299.52 g | 10 h 01 m | 69.6 cm² |
| slot | 12.0 | 72.5% | 1009 N | 276.13 g | 8 h 48 m | 32.2 cm² |
| slot | 14.0 | 74.9% | 887 N | 268.99 g | 8 h 20 m | 28.4 cm² |

**Diamond** is squares on a square lattice with the grid turned a further 45°, so every edge of
every hole stands at exactly 45° and no hole has a roof to bridge. At a 16 mm cell it beats the
hexagon on everything in that table: 3.9 g lighter, 15 minutes faster, 2.5 points more open, the
same material across the worst cut, and **less than half the unsupported overhang** — 24.0 cm²
against 53.3, because the hexagon's 40 cm² of flat roofs are gone. What it gives up is ③, and it
gives that up to the bigger cell, not to the shape; see the note under the table above.

**Round** lost this comparison on weight and overhang — and then won the bin anyway, on looks,
once the field was graded and faded. See *A field, not a grid* below for what that cost, and note
that it was never the weaker shape: at the same cell it is 1122 N against the diamond's 1166, a
gap that reverses at 14 mm. What it wastes is placement. It carries 33.5% solid against the
diamond's 27.1% and finds only 19.8% of it on the worst row against 20.6%: **the diamond
delivers 76% of its average material to the critical row and round manages 59%**, because a
circle cannot reach the corners of its cell and the surplus piles into gussets no horizontal cut
crosses. It is the wasteful shape, not the weak one.

**Slot** is the one real trade — much the lightest and fastest, but a horizontal cut only ever
crosses the vertical bars, so it gives up an eighth of the panel's strength to get there.

All five are still in the file; `wall_pattern` picks one.

### A field, not a grid

The even grid is honest and it reads as infill trimmed to shape: holes all one size, stopping at
a hard rectangle where the frame clips them into half-cells. Two modifiers change that, and they
are one mechanism — a scale factor applied per hole, by where it sits.

- **`grade_lo = 0.78`** tightens the holes toward the foot of each wall, which is where a side
  panel's bending moment is highest. Material lands where the load is.
- **`fade_run`** shrinks them to nothing as they approach the frame, so the field ends by running
  out rather than by being cut off.

Neither can weaken the panel, and that follows from the function rather than from a slice: the
scale factor is never above 1, so every hole is a concentric shrink of the one the even grid
would have placed, the solid material on every horizontal row is greater than or equal to the
uniform case, and ② cannot drop below the 1122 N the plain round field measures.

| | Weight | Time | Solid cm³ |
|---|---|---|---|
| plain round, even grid | 295.63 g | 9 h 26 m | — |
| graded only | 305.32 g | 9 h 20 m | — |
| faded only | 304.63 g | 9 h 02 m | — |
| both | 313.06 g | 8 h 57 m | 460.8 |
| the above, with the back panel an oval | 314.86 g | 8 h 50 m | 465.9 |
| the above, on an 11 mm cell | 333.46 g | 10 h 44 m | 471.0 |
| **the above, back to 16 mm with a solid floor — now** | **372.74 g** | **8 h 54 m** | **571.6** |

**17.4 g, and 29 minutes back.** The weight is the fade converting a ring of holes next to the
frame into solid wall; the time runs the other way because solid wall has no hole outlines to
trace. Against the diamond field it replaces it is 33.6 g heavier and 12 minutes quicker.

### The rear panel is an oval

The back is the one panel with nothing cut into its outline — the sides are shaped by the swept
top edge, the floor by the fillet — so left as a rectangle it was the one place the field read as
a tile rather than a shape. It is a superellipse now (`back_oval`, `back_n = 2`), **1.8 : 1**,
inset by its own `back_inset = 14` rather than the 22 the rectangle needed: an oval only touches
its bounding box at four points and has the corners cut away already, so it can run closer to the
edge. What stops it going further is the corner-fill columns at |x| = 82–96; at 14 the field
reaches 78 and keeps 4 mm of clear wall between the two.

**The fade had to learn the shape too.** It measured distance to a rectangle, and holes on the
oval's diagonals sit far from any rectangle edge — they would have stayed full size and been
sliced in half by the outline, which is the hard clip the fade exists to remove. It is a radial
falloff against the same ellipse now, so the holes and the outline cannot drift apart.

The aspect, not the panel, is what sets the size: the field could carry 156 × 103, so at 2.2 the
oval is 156 × 71 and holds about three rows, which reads as a cluster. 1.8 gives 156 × 87 and
five rows. Below about 1.6 it stops being wide and the outline starts slicing holes at the foot.
`back_oval = false` puts the rectangle back.

### The efficient frontier

Fifteen configurations, varying only the solid frame (`side_margin`) and the hole cell
(`hex_af`), every one keeping the 2.6 mm web and the 4.0 mm wall. Strength here is the worst
horizontal cut through the **whole** side wall, frame included — the `②` column elsewhere in
this file is measured inside the field, where `side_margin` cannot reach it.

| Frame | Cell | Weight | Whole-wall cut | |
|---|---|---|---|---|
| 6 | 16 | 298.58 g | 4604 N | frontier |
| 10 | 16 | 302.45 g | 5543 N | frontier |
| 14 | 16 | 305.97 g | 5908 N | frontier |
| 18 | 16 | 307.53 g | 6560 N | frontier |
| 22 | 16 | 311.32 g | 6829 N | frontier |
| 22 | 14 | 315.87 g | 7020 N | frontier |
| 18 | 11 | 332.39 g | 7078 N | frontier |
| **22** | **11** | **333.46 g** | **7289 N** | **frontier — now** |

Everything not listed is dominated: something lighter *and* stronger exists. Seven of the eight
frontier points are the 16 mm cell.

**A wider frame is about 40× better value than a finer cell.** Along the 16 mm run,
`side_margin` 10 → 22 buys 1286 N for 8.9 g — **145 N per gram**. Stepping the cell from the best
14 mm point to the best 11 mm one buys 58 N for 16.5 g — **3.5 N per gram**. The bin runs an
11 mm cell anyway, chosen on looks; 22 mm of frame is then the cheap way to put the section back.

**And this axis is not the binding constraint.** Three loaded bins stacked put roughly 137 N
through the bottom one's walls. The weakest configuration above is 4604 N — thirty-four times
that. What broke a test print was a thumb through a single web, which is `①` at 184 N, set by
the web and the wall, and **not one of these fifteen points moves it.**

`fade_run` is a share of the field's own height, not a fixed number of millimetres, so a short
wall gets a proportionally short band — the full bin's field is 87 mm and gets 15.7, the mini's
is 49 and gets 8.8. **The cold-test piece opts out of both.** Grading and fading only ever add
material, and that piece exists to crack if the real wall would, so it keeps full-size holes and
the thinnest webs — the pessimistic case, for the same reason its `side_margin` narrows to 8.

*Unsupported* here means downward-facing facet area steeper than **50°** from vertical, not 45°.
The diamond puts 86 cm² exactly on the 45° line by construction, and counting facets at the
threshold would have scored its best feature as its worst.

## Why the front lip is scooped

The first full-size print broke a honeycomb web. The second broke somewhere else: **at a layer
mark just above the front lip, under outward pressure** — the one load case nothing had tested.

The cause was at the two front corners, and it was three things on a single layer.

The swept top edge used to leave the lip with a *vertical* tangent. In the middle of the bin that
is harmless, because there is nothing above the lip but air. At the corners, where the side wall
still has material above the lip, it landed on the lip's top face as a **90° inside corner** —
printed root radius about 0.25 mm against a 4 mm wall. On top of that, the front lip is **21% of
the perimeter** at that height, 200 mm of 892, and all of it used to vanish between one layer and
the next: 3926 mm of extrusion at z = 47.00 against 2975 at z = 51.08. The closed ring became an
open U in 0.24 mm. And both of those landed on the same flat, full-width horizontal face, which
is necessarily a layer boundary — 20 MPa across the layers against 43 in plane.

Two parameters fix it, and they are the default now:

- **`front_s`** makes the sweep a smoothstep, `t²(3 − 2t)`, with zero slope where it leaves the
  lip *and* where it meets the rim. No corner at either end.
- **`lip_rise = 18`** raises the lip's top edge toward each corner, on the same curve. The box
  now opens into a U over about 75 layers instead of one, the corner is 36% deeper, and the grab
  rail climbs with the scoop. (`lip_rise_run` was 60 mm when this was measured, leaving a flat
  middle; it is the full half-width now — see *And dipped into one curve* below.)

| | Weight | Time | Solid cm³ |
|---|---|---|---|
| as printed, the bin that broke | 275.71 g | 9 h 33 m | 360.3 |
| `front_s` alone | 267.11 g | 9 h 06 m | 351.2 |
| **`front_s` + `lip_rise = 18`** | **274.46 g** | **9 h 24 m** | **362.3** |
| the above + `corner_fill = 14` | 274.85 g | 9 h 27 m | 367.2 |

**It costs nothing.** Every one of those is lighter *and* faster than the bin that broke, even
though the scoop puts 2 cm³ more solid material in the part. The sheer vertical sliver above the
lip — a thin island the printer traced for 100 mm of height — is gone, and it was expensive.

What it does cost is reach, at the corners only: a stacked bin leaves 82 mm of opening into the
one below there, against 108 at mid-span.

### And a fillet in every inside corner

A sharp inside corner is a stress riser wherever it is, not only at the front, and the bin had
four of them running its full height. `corner_fill = 14` stands a quarter-round column in each,
which takes the wall **on the corner diagonal from 4.0 mm to 8.1** — the outer face is 2.34 mm
out from the sharp corner, the plain inner face 1.66 mm in, and the filleted one 5.8.

The columns are subtracted from the cavity rather than added to the shell, so the rest of the
file still trims them: the swept top edge cuts the two front columns back, and the flange bore
cuts all four off at the rim. The front pair ends up about 60 mm tall and the back pair 146.

| | Weight | Time | Solid cm³ |
|---|---|---|---|
| the bin that broke | 275.71 g | 9 h 33 m | 360.3 |
| scooped lip, no fillets | 274.46 g | 9 h 24 m | 362.3 |
| scooped lip, four fillets | 276.23 g | 9 h 34 m | 378.5 |
| the above, back panel framed like the sides | 283.53 g | 9 h 20 m | 398.6 |
| the above, with the mouth dipped | 283.30 g | 9 h 24 m | 398.3 |
| the above, on a 16 mm diamond lattice | 279.45 g | 9 h 09 m | 392.9 |
| the above, round holes graded and faded | 313.06 g | 8 h 57 m | 460.8 |
| the above, with the back panel an oval | 314.86 g | 8 h 50 m | 465.9 |
| the above, on an 11 mm cell | 333.46 g | 10 h 44 m | 471.0 |
| **the above, back to 16 mm with a solid floor — now** | **372.74 g** | **8 h 54 m** | **571.6** |

Sixteen cm³ more solid material than the scoop alone, for **1.8 g and ten minutes** — and at the
time that landed within half a gram and one minute of the bin that broke. Most of the fillet is
interior, so it prints as sparse infill, and it merges two inner perimeters into one. The last
row is the back frame above, which took the bin 7 g heavier and fourteen minutes quicker.

### And dipped into one curve

Everything above was structural. This part is not: the lip's top edge used to be **flat across
the middle two-thirds** with the sweep bolted on outside it, and a flat with raised ends reads as
a box with a problem rather than a shape anyone drew.

Two changes make it one line. `lip_rise_run` goes to the full half-width, so the curve starts at
the centreline and there is no flat for it to begin from. And `lip_dip = 8` takes the middle of
the edge *below* `front_h`, so the edge runs 42 mm at the centre, through 50 where it used to sit
flat, up to 68 at the corners — one smoothstep, zero slope at both ends, no corner anywhere. The
grab rail rides it the whole way.

| | Weight | Time | Solid cm³ |
|---|---|---|---|
| flat middle, 60 mm run — what it replaces | 283.43 g | 9 h 20 m | 398.5 |
| the curve carried to the centreline, no dip | 285.26 g | 9 h 24 m | 401.5 |
| **dipped 8 mm** | **283.30 g** | **9 h 24 m** | **398.3** |

Killing the flat costs 1.8 g, because more of the lip ends up raised. The dip hands all of it
back and 0.13 g more. **Net: 0.1 g lighter and four minutes slower** than the lip it replaces.

It is not only a shape. The opening into the bin below is `height − (front_h − lip_dip)` at
mid-span, so the dip is reach: **108 mm where your hand goes in**, against 100 before, with the
corners untouched at 82. What it costs is retention — 0.36 L of the volume the lip held back,
2.09 L down to 1.73 — so loose round things sit 8 mm closer to getting out. `lip_dip = 0` is a
flat-bottomed mouth again.

Two things had to follow it. The swept cut is stepped, not smooth, and the step is
`1.5 · (lip_rise + lip_dip) / n` whatever the run — so the station count is now derived from the
sweep rather than typed in, and at 8 + 18 it comes out at **195 stations and a 0.20 mm step, one
layer**, where the old 64 stations gave 0.42. And the label pocket, which sat 39 mm up, would
have been straight through the rail once the rail came down 8 mm with the lip. Its top is pinned
2 mm under the rail now and the centre follows, on every variant. While it moved it also went
from 40 × 30 to **60 × 22** — a strip rather than a near-square, which suits the curve above it.

## Why the floor is solid

Every other panel is perforated and the floor is not, which looks inconsistent until you stack
three of them.

A perforated floor drains, which helps exactly one bin in a stack: the bottom one. For the other
two it means **anything that melts in the top bin runs straight through onto everything below**.
A solid floor catches it. The bin holds **2.09 L before anything reaches a hole** — 46 mm deep,
from the floor at z = 4 up to the lowest side hole at z = 50, which is a whole bag's worth.

It is not about strength, and the arguments that say it is are wrong:

| | |
|---|---|
| Peak bending stress under a full bin | **0.49 MPa** against PETG's 43 in-plane |
| One floor web in tension | **396 N** — floor webs lie *in* the layer plane at 43 MPa, where a wall web works across them at 20 and manages 184 |
| Load from the bins above | **none** — they sit wall-on-wall on the rim |

6.6 L of frozen food is about 65 N, and the floor has roughly thirty times the margin it needs.
What it does instead is *sag*, about 2 mm at the centre when perforated, and sag goes as `t³`.

| | Floor stiffness | Weight | Time |
|---|---|---|---|
| perforated, 4 mm | 1.00× | 324 g | 9 h 23 m |
| perforated, 5 mm | 1.95× | 338 g | 10 h 51 m |
| **solid, 4 mm — now** | **2.08×** | **373 g** | **8 h 54 m** |
| solid, 5 mm | 4.06× | 379 g | 9 h 02 m |

A **solid 4 mm floor is stiffer than a perforated 5 mm one**, which is why `floor_t` is back at 4:
the extra millimetre was bought to fight sag and the solid floor fights it better. The real price
is **48 g**. The compensation is 26 minutes, because a few hundred hole outlines per layer stop
being traced. `floor_hex = true` puts the holes back.

## The dividers

A divider is a flat plate that **presses into the side walls' own holes**. Nothing on the bin was
added or changed to accept one, so a divider printed next year still fits a bin printed today.
`freezer_bin_divider_print.3mf` has two on a plate for **90 g and 1 h 48 m**, 11 layers, flat,
no supports.

| | |
|---|---|
| Positions | **4 stops**, 32.2 mm apart, at y = −16.1, 16.1, 48.3 and 80.5 |
| Retention | press fit — it flexes in and side pressure holds it |
| Top edge | the bin's own mouth curve, `lift(x)`, without the grab rail |
| Label | the same 60 × 22 pocket the bin's front carries |

**The tabs are two per side, one above the other, 37.2 mm apart.** That spacing is forced: the
field staggers alternate columns by half a pitch, so only rows of the same phase share a depth
position, and a pair has to be two rows apart rather than one.

**Tab sizes are derived, not typed in.** They come from `cell_scale()`, the same function that
cuts the holes, so a change to the cell or the grade carries into the divider. What does *not*
carry automatically is which rows to use — `div_rows` is a choice, and the wrong one puts a tab
into solid wall. **`make check-divider` is what catches that**, and it did: moving the cell from
11 mm to 16 made the old rows land inside the fade at the foot of the field, where `cell_scale`
drops the hole entirely, and all four stops failed until the rows were re-chosen.

Two things it is not. It is **not snapped in** — a barb needs a flexing leg, a leg can only be as
long as the wall it reaches through, and 5.1 mm of free length puts the bending strain at 15%
where PETG yields near 5. A cantilever cut from the plate solves that at about 2%, and
`div_snap = "tongue"` is still in the file if the press fit disappoints. And the tab is **not
round**: a rectangle in a round hole has to fit on its corner radius, and it clamps the wall
between a shoulder inside and the plate outside rather than rattling in the hole.

## The mini: two on one plate

`mini = true` gives a **200 × 246 × 112** bin that prints lying on its back, which is the only way
two of them fit a 256 × 256 bed at once. Everything else is the full-size bin: same 200 × 246
footprint, same 4 mm shell, same lattice, same stacking flange. The opening into the bin below
is `height − front_h`, so it comes down with the bin — **82 mm against 100**.

**Be clear about what two-up is worth, because it is less than it looks.** All measured on this
project's own P2S profile:

| | Weight | Time | Layers |
|---|---|---|---|
| the full-size bin, flat — what ships | 372.74 g | 8 h 54 m | 650 |
| one mini, flat on its floor | 306.31 g | 6 h 45 m | 492 |
| one mini, on its back | 303.38 g | 7 h 05 m | 1038 |
| **two minis, on their backs, one plate** | **606.68 g** | **14 h 04 m** | 1038 |

Two on a plate saves **12 minutes and 0.08 g** against printing the same two one after the other.
Print time tracks material deposited, so a 2-up plate batches two jobs — it does not halve
anything. What you get is one print to start and one bed to clear, not half the hours.

The height is not a taste decision either. Lying on its back the bin's bed footprint is
`width × (height + collar_h)`, so two need `2 × (height + 6) + 10 ≤ 246`. That is a hard ceiling of
**112**, and it is why the mini is 25% shorter rather than, say, 130.

### What the orientation actually buys

Both full-size breaks were horizontal layer marks on a full-width flat face. On its back the bin
has **no horizontal layer planes at all** — they run parallel to the back wall — so the
front-lip-to-side-wall junction that broke twice becomes continuous in-plane material: 43 MPa
instead of 20. That costs **1 hour and 3.2 g** per bin, and it is available without the 2-up, since
one mini on its back is 204.7 × 118 on the bed.

The honest other side: the floor's 110 mm cantilever over the opening is in-plane bending today and
becomes across-layers. That is the one thing this trade makes worse, and it is untested.

### Two things had to change for it to print at all

**The front lip is raked to 42°.** Lying on its back, the lip's inner face is a horizontal roof —
192 × 46 mm of it, 247 mm up. Supporting that from the bed is a ~2100 cm³ envelope, more than the
bin weighs. So the face is raked instead, at 42° where the limit is 45, and carries itself. It is a
solid wedge, not a plate around the triangle: a plate leaves the triangle's inside as a void and
the lip's own face is then still that void's ceiling. Measured on the first attempt, 25.8 cm² of
flat roof was still there.

**The back flange is shifted flush.** The flange grows 2.35 mm outward all round, which at the back
is 2.35 mm proud of the one face the bin has to lie on — the part would balance on a 204.7 × 6 mm
ribbon of 11 cm² while the 135 cm² back wall floated clear. So on a mini the whole flange is
shifted forward by its own growth: its back face lands flush, its inner face comes in to
`depth/2 − collar_t`, and the bin above is relieved by a 2.35 × 6.35 mm rebate at the foot of its
back wall. `make check` re-proves the joint for the mini as well as the full-size bin.

The side lattice also gets a quarter turn (`side_turn = 0`). The orientation was chosen so
each hole's roof is a short flat that bridges, reasoned against a build direction of +z; on a mini
the build direction is the bin's −y, so the side panel's good axis moves with it. Measured as
downward-facing facet area past 45°: 125.58 cm² turned, 136.68 cm² left alone. The floor does *not*
want the turn — it is already drawn in the right plane — and keeps `floor_turn = 90`.

Judge that 125.58 cm² against **85.64 cm²** for the full-size bin in its own orientation, which
prints fine: the kinds of overhang are the same, short hex-roof bridges, there are just more of
them. The one new thing is the rebate step, 11.8 cm² of flat roof 2.35 mm above the bed.

### Still unproven

Nothing here has been printed. The orientation argument is sound and the geometry is measured, but
whether a 249 mm tall thin-walled U prints cleanly, and whether the floor's cantilever survives
being turned into the weak direction, are both open.

## Break tests

Snap a corner before committing 9 hours of filament. There are two pairs, because the bin has
broken twice in two different places: the back corner in a honeycomb web, and the front corner
above the lip.

### The back corner, and the cell size

`freezer_bin_break_test_print.3mf` has two on one plate for **105 g and 2 h 33 m**:
`freezer_bin_break_test.stl` is the bin as it ships, and `freezer_bin_break_test_coarse.stl` is
the alternative it beat — 24 mm cells, 7.2 mm webs, 2.4 mm wall — kept so the choice can be
checked by hand rather than on paper.

The coarse piece is **pinned to `wall_pattern = "hex"`**, so the pair now differs in hole shape
as well as in cell size. That is deliberate: it is the piece the design log actually weighed,
and what makes it interesting is its 7.2 mm webs — 306 N against 184 — which is a web-thickness
question, not a hole-shape one. Letting it follow `wall_pattern` would have quietly changed what
the record refers to.

Each is the back corner, 92 × 92 × 84 mm (`bt_size`, `bt_h`), spanning the side wall, the corner,
the start of the perforated back and the floor fillet. The window is that large on purpose: at
64 mm a coarse cell leaves barely one hexagon, so you would be snapping the frame rather than a web.

**Do not reorient them.** The failure was a layer-bond failure, so a piece broken in a different
frame than it was printed in measures nothing — break them standing the way they came off the plate.

What to do: hold the solid frame, push or twist the perforated field, and compare. Expect the
shipping corner to feel much more rigid and the coarse one to survive a harder single poke. If the
coarse one clearly outlasts it, the numbers say to reconsider — `hex_af = 24`, `hex_web = 7.2`,
`wall = 2.4`.

### The front corner

`freezer_bin_front_test_print.3mf` is the second pair, **84 g and 3 h 00 m**, and it tests the
break that actually happened. `freezer_bin_front_test.stl` is the bin as it ships, fillet and
all; `freezer_bin_front_test_plain.stl` is the same piece with `corner_fill = 0`, which is what
the bin had when it broke there. From outside the two are identical — the only difference is
internal, which is what the two plan sections at the top of this page show.

Each is the front corner, 92 × 92 × 104 mm (`fbt_size`, `fbt_h`), spanning the floor and its
fillet, the lip with its rail, the whole 60 mm of scoop, the swept edge where it leaves the lip,
and 90 mm of side wall including the start of the lattice — the entire load path that failed.

What to do: hold the front lip and **push the side wall outward**, which is how the real one
broke. Again, **do not reorient them.** The fillet is in the shipping geometry on the strength of
costing almost nothing, not on the strength of a measurement — this pair is the measurement. If
the plain one holds up just as well, `corner_fill = 0` saves 1.8 g and ten minutes.

## Cold test

Before committing 179 g and seven and a half hours, freeze a small one. `freezer_bin_cold_test.stl`
is **94.7 × 65.35 × 76 mm**; two of them are 71 g and about two and a half hours, and
`freezer_bin_cold_test_print.3mf` has both on a plate ready to slice.

It is not a scale model. Everything that decides whether this survives −21 °C is left at full
size — 2.4 mm wall, 16 mm cells on 1.8 mm webs, 4 mm perforated floor, 4 mm floor fillet, 2 mm
flange, 0.35 mm stacking clearance, the grab rail, and a label pocket that thins the lip to
1.8 mm just as the full one does. Only the overall box shrinks. Scaling the whole model would
have thinned the walls and closed the stacking gap, and then it would be testing a different
object.

Print two, leave them in the freezer overnight, then — while they are still cold, because they
warm up fast:

1. **Stack them.** Does the flange still take the other bin, and does it come apart again? This is
   the `stack_clear` check at temperature.
2. **Load one and lift it by the rail.** That is the pull the front lip and the label pocket were
   sized for.
3. **Press a wall in with a thumb**, and flex the floor. You are feeling for a crack or a crunch,
   not for stiffness — cold PETG is stiffer, not weaker, until it breaks.
4. **Drop something frozen into it** from a hand's height onto the floor, over a hole rather than
   a web.
5. **Knock the flange sideways.** It is the most exposed thin feature on the part and the first
   thing that should fail.

Anything that cracks, say which feature and I can thicken it. Nothing cracking is a reasonable
green light for the full print.

### Fit test

Print `stack_test_top` and `stack_test_bottom` and sit the bottom piece's corner inside the top
piece's flange. It should drop in under its own weight and have no sideways rattle. The gap is
`stack_clear`, 0.35 mm per side; raise it if the pieces bind, lower it if they are sloppy.

## How the stacking works

The top of each wall flares outward and carries on upward as a 2 mm flange standing 6 mm proud of
the rim. The bin above drops inside that flange and lands wall-on-wall on the rim, so the outer
faces stay flush and the stack cannot creep sideways. The section picture shows it: light is the
lower bin, dark is the one sitting on it.

The flange only runs where the rim is at full height — around the back and up the sides as far
forward as the sweep — and it fades out over 18 mm so it grows out of the rim rather than ending in
a step. Across the open front there is nothing to rest on, so the front of each floor cantilevers
over the bin below. The side walls and the front lip act as downstand beams along that edge, which
is what keeps it stiff.

`make check` proves the two bins share no volume: it intersects a bin with the bin stacked on it
and the result must be empty.

## Changing it

Everything is at the top of `freezer_bin.scad`. The ones worth knowing:

| Parameter | Default | What it does |
|---|---|---|
| `width`, `depth`, `height` | 200, 246, 150 | Outer body. `depth` is what the bed limits. |
| `wall`, `floor_t` | 4.0, 4.0 | One thickness for the whole shell. `wall` is linear in web strength and **cubic** in panel stiffness, so thinning it costs flex far faster than it costs strength. |
| `front_h`, `slope_run` | 50, 110 | The front lip, and how far back the sweep rises to full height. |
| `front_curve` | `true` | The swept top edge. Set `false` for a straight diagonal. |
| `front_s` | `true` | Makes that sweep a smoothstep instead of a quarter ellipse: zero slope at the lip and at the rim, so it has a corner at neither end. `false` restores the ellipse — and the 90° inside corner at the front that broke the second print. |
| `lip_rise`, `lip_rise_run` | 18, `width/2` | How much higher the lip's top edge sits at the corners, and over how much x. Spreads the closed-box-to-open-U step over ~75 layers instead of one. At the full half-width there is no flat middle for the curve to start from. |
| `lip_dip` | 8 | How far the same edge drops *below* `front_h` at mid-span, which is what makes it one continuous S rather than a flat with raised ends. Buys 8 mm of reach, costs 0.36 L of what the lip holds back. `0` gives a flat-bottomed mouth. |
| `corner_fill` | 14 | Inside fillet radius at all four vertical corners. Doubles the wall on the corner diagonal, 4.0 mm to 8.1, for 1.6 g and thirteen minutes. `0` turns it off. |
| `side_hex` | `true` | Perforate the side walls too. `false` makes them solid — costs 32 g and saves 46 minutes. |
| `hex_base` | 15 | Extra solid wall below the perforated field, on top of the panel margin. |
| `wall_pattern` | `"round"` | The hole shape, on every panel and the floor: `hex`, `diamond`, `round`, `slot` or `chevron`. All run on the same pitch and leave the same web, so one web is 184 N whichever you pick. See *Four hole shapes* above. |
| `grade_lo` | 0.78, 1.0 cold | How far holes tighten at the foot of a wall, as a fraction of full size. `1.0` is an even grid. |
| `fade_run` | 0.18 of the field, 0 cold | Over what depth holes shrink to nothing as they meet the frame. `0` leaves them clipped at a hard edge. |
| `cell_aspect` | 1.0 | Stretches the cell vertically. `2.0` reads as a trellis — and costs 23% of ②, because the lattice's half-cell stagger stretches with it and more columns reach full width on the same row. Measured, not guessed. |
| `slot_cells` | 3 | How many pitches long a slot is, when `wall_pattern = "slot"`. |
| `hex_af`, `hex_web` | 16.0, 2.6 | Cell size and the material between cells — the hexagon's across-flats, the diamond's side, the circle's diameter, the slot's width. **The main filament knob**, and it sets `③ stiffness` as `pitch³`; smaller cells buy no extra openness, only more holes to trace. See *What this choice bought* above. |
| `side_margin` | 22 | Width of the solid frame around a side panel's lattice, when `side_hex` is on. **The cheapest strength on the bin** — 145 N per gram, against 3.5 for a finer cell. See *The efficient frontier*. |
| `back_margin` | `side_margin` | The back panel's frame. Follows the side so the three lattices share a top line, a bottom line and a gap at the corner. Set it to 8 for the old back-panel-only frame: 7 g lighter, fourteen minutes slower. |
| `back_turn` | `side_turn` | Which way up the back panel's hexagons sit. Follows the side as well, which only bites on a mini — there the sides take a quarter turn for overhang and the back used not to. |
| `bt_size`, `bt_h` | 92, 84 | The back break-test corner's footprint and height. Big enough that even coarse cells give a real web to snap. |
| `fbt_size`, `fbt_h` | 92, 104 | The front break-test corner's footprint and height. Tall enough to clear the scooped lip at 68 and leave a paddle to push on. |
| `hex_open` | `hex_af/8` | How hard the clipped grid is opened. Drops part-cells at panel edges instead of printing them as little offcuts; it has to scale with the cell. |
| `floor_hex` | `false` | Perforate the floor. It is off, so a melt is caught rather than poured onto the bin below — see *Why the floor is solid*. `true` saves 48 g and costs 26 minutes. |
| `div_rows`, `div_stop_k` | `[-1, 1]`, 0 | Which hole rows a divider's tabs engage, and which of the four depth stops it sits at. The rows depend on the cell; `make check-divider` says whether a pair works. |
| `div_snap` | `"press"` | How a divider holds: `press`, or `tongue` for a cantilever snap. See *The dividers*. |
| `div_top` | 115 | How high a divider stands at its ends; the mouth curve carries the middle 25.8 mm below that. |
| `front_hex` | `false` | Perforate the front lip too. Saves 7 g, costs 8 minutes, and loses the label face. |
| `stack_clear` | 0.35 | Flange to the bin above, per side. |
| `fillet_r` | 4.0 | Radius where the floor meets the wall. Costs nothing to print; see below. |
| `rail_w`, `rail_h` | 3.0, 9.0 | The grab rail: how far it stands proud of the front, and how tall. |
| `label_w`, `label_h` | 60, 22 | Label pocket, a wide strip rather than the near-square it used to be. Set `label_w = 0` for a plain front. |
| `label_z` | derived | Not typed in: the pocket's top is pinned 2 mm under the rail's underside at mid-span, which moves with `lip_dip`. Keeps the two from growing into each other on any variant. |
| `cold_test` | `false` | `true` shrinks the box to the 95 × 65 × 76 test piece. Features stay full size, except `side_margin`, which has to drop to 8 or the small bin has no side lattice left. |
| `mini` | `false` | `true` gives the 112 mm bin that prints on its back, two to a plate. Sets `height`, `front_h`, `lip_rise`, `front_ramp`, `flat_back` and `side_turn` together; see above. |
| `front_ramp` | `0`, 42 on a mini | Angle the front lip's inner face is raked to, in degrees up from the floor. 45 is the self-supporting limit. `0` is a vertical face, which is right for a bin printed on its floor. |
| `flat_back` | `= mini` | Shifts the flange forward so the back face is flush and the bin lies flat on the bed, and rebates the foot of the back wall to suit. |
| `side_turn` | `90`, 0 on a mini | Quarter turn on the side lattice, so the hole edges stay steep against whichever way the part is built. |

The weights above are in SUNLU PETG 2.0 at 1.22 g/cm³. Density moves with pigment, and a filled
filament moves it a lot — the same bin in Bambu PETG Matte (1.37) is about 203 g. Same plastic,
denser filament.

### Speed, and what is already in the defaults

The defaults are the fast ones. Everything below was measured on the real part; `DESIGN.md` has
the full table.

| | Time | Weight |
|---|---|---|
| 0.20 mm layers, 16 mm cells, Spiral z-hop, 2.4 mm wall | 9 h 14 m | 186 g |
| 0.24 mm layers, 20 mm cells, Normal z-hop, 2.4 mm wall | 7 h 30 m | 179 g |
| the above, solid sides and 3.6 mm webs | 7 h 36 m | 283 g |
| the above, open sides, the floor's honeycomb in a 4 mm wall | 9 h 33 m | 276 g |
| the above, with the scooped front lip | 9 h 24 m | 274 g |
| the above, with a fillet in all four inside corners | 9 h 34 m | 276 g |
| the above, with the back panel framed like the sides | 9 h 20 m | 284 g |
| the above, with the mouth dipped into one curve | 9 h 24 m | 283 g |
| the above, on a 16 mm diamond lattice | 9 h 09 m | 279 g |
| the above, round holes graded and faded | 8 h 57 m | 313 g |
| the above, with the back panel an oval | 8 h 50 m | 315 g |
| the above, on an 11 mm cell | 10 h 44 m | 333 g |
| **the above, back to 16 mm with a solid floor** | **8 h 54 m** | **373 g** |

The speed settings themselves are free — 1 h 44 m and 8 g, and the margins barely move. The last
two hours are the structural choice, not the slicer: a 4 mm wall is 67% more material to lay down
per layer, and 14 mm cells mean roughly twice as many hole outlines to trace as 20 mm ones. Every
test piece uses the same settings as the bin, which matters: a test on different geometry is not a
test.

If print time matters more than panel stiffness, `hex_af = 24`, `hex_web = 7.2`, `wall = 2.4` is
2 hours faster, 25 g lighter and stronger per web — the trade is in *What this choice bought*
above.

Two levers that look obvious and are not: arc fitting saves **30 seconds**, and raising the
volumetric cap is worth 26 minutes even taken to 20 mm³/s. This print is bound by layer count and
travel, not by flow — 45% of head motion is travel between lattice loops, which is why layer
height dominates and why *finer* cells, not coarser ones, are what cost time.

A 0.6 nozzle was measured at about 6 h 40 m — but on the previous 20 / 3.6 / 2.4 geometry, and it
has not been re-run against this one. A 0.62 mm line renders a 2.6 mm web in four passes, so the
web no longer has to be retuned for it; the layer height is where the time would come from.

## Build

```sh
make            # images, freezer_bin.stl, the fit tests and the cold test
make check      # stacking interference check -- must print "PASS"
make images     # README pictures -> img/*.png
make tests      # just the fit-test and cold-test pieces
make print      # the two Bambu Studio 3MFs (needs Bambu Studio)

openscad --backend=manifold -D 'part="bin"' -o out.stl freezer_bin.scad   # any single part
```

## Why it prints bottom-down

Rotating the print does not help *this* bin, and the floor shows why. (The mini is the exception,
and it is an exception because its geometry was changed to earn it — see above.)

The bin is 204.7 × 251.35 × 156 mm, so bottom-down puts the **smallest** dimension on Z: 650
layers, against 854 on its side and 1046 on its back. It is also the only orientation this
geometry needs no supports in — the flat-top cells, the 38° flare, the floor fillet and the grab
rail were all chosen for it, and support inside a lattice does not come back out. Lying the
**full-size** bin on its back leaves 192 × 46 mm of unsupported lip and stands the flange 2.35 mm
proud of the bed; a mini pays for the orientation with a raked lip and a flush flange, and a bin
that has not paid cannot simply be rotated.

More fundamentally, a rotation moves the weakness rather than removing it. A box has walls in three
orthogonal planes and only one plane can lie parallel to the build layers, so two of the three wall
directions will always be vertical walls whose webs cross layer bonds. Lay it on its back to
strengthen the back and the sides become the weak ones.

The floor is the panel that already lies in the layer plane, and it is not what breaks:

| | section | force |
|---|---|---|
| floor web, 2.6 × 4.0, loaded in-plane at 43 MPa | 10.4 mm² | **447 N** |
| wall web, 3.6 × 2.4, loaded across layers at 20 MPa | 8.6 mm² | 173 N |

The fixes that work are more material in the web, and a better bond between layers — a hotter
nozzle and less part cooling, both of which are in the profile.

### Wall thickness against floor thickness

They answer to different laws, so they are not interchangeable: wall strength is **linear** in
thickness (web tension across layers), while floor sag goes as **1/t³** (plate bending).

| Change | Weight | Buys |
|---|---|---|
| `hex_web` 3.6 → 4.5 | **+2.9 g** | +25% web strength — **14.8 N per gram** |
| `wall` 2.4 → 3.0 | +6.0 g | +25% web strength — 7.2 N per gram, plus stiffer panels and rim |
| `floor_t` 4.0 → 4.8 | +7.8 g | floor sag −42% |
| `floor_t` 4.0 → 3.2 | −9.7 g | floor sag +95% |

The floor is already where it should be — it is in the layer plane at 43 MPa, its webs are 447 N
against a wall web's 173, and it is not what broke. Thinning it saves 10 g and nearly doubles the
sag. For strength, `hex_web` is twice as efficient as `wall`, because the wall is everywhere while
the webs are only in the back panel.
