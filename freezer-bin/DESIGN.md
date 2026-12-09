# Freezer bin: design log

An open-front stackable storage bin with honeycomb walls, as deep as a Bambu P2S will print.
Inspired by PandaN's "Stackable Storage Basket 200×200×150", with the swept front taken from a
second reference design. Nothing is derived from anyone else's mesh: this is a fresh parametric
model, and the reference files stay on the local disk.

## 2026-11-23: first design

### Size, and what the bed actually allows

The brief was "as deep as the printer allows". Read from the shipped P2S profile rather than
guessed:

- `printable_area` = 256 × 256, `printable_height` = 256.
- `bed_exclude_area` is an L: 28 × 28 at the front left, plus an 8 mm strip up the whole left edge.

So a part narrow enough to clear that corner can use nearly the whole 256 in Y. At 204.7 mm wide
the bin sits at x ∈ [28, 232.7], leaving y ∈ [3.5, 251.85] — about 23 mm of slack in X and 4 mm in
Y. Settled on **`depth = 246`** (248.35 over the flange), `width = 200`, `height = 150`.

An earlier instinct to print it rotated 45° was wrong and was dropped: turning a rectangle on the
diagonal only helps when it is much longer than it is wide. At 200 wide, rotating makes the
footprint bigger, not smaller, so the bin prints axis-aligned.

### Stacking

The bin above has to land on the one below without either needing support material, which rules out
anything hanging down off its underside — the floor is the first layer and must stay flat.

So the location feature goes *upward* instead. The top of each wall flares out over `flare_h = 3.0`
and carries on as a `collar_t = 2.0` flange standing `collar_h = 6.0` above the rim. The bin above
drops inside it and bears wall-on-wall on the rim. Outer faces stay flush, nothing overhangs, and
the flare is about 38° from vertical, so it prints clean.

- `stack_clear = 0.35` per side, flange to the bin above.
- The flange exists only where the rim is at full height, and fades out over `collar_ramp = 18`.
- `bottom_ch = 0.6` chamfer round the bottom edge: lead-in, and it keeps elephant foot off the fit.

`part = "stack_check"` intersects a bin with the bin stacked on it; the result must be empty. The
two meet face to face on the rim, so the upper bin is lifted by `check_eps = 0.02` to keep those
coplanar faces out of the result — anything left is real interference. First run flagged a
zero-thickness patch at z = 150 spanning y ∈ [−13, 122.4], which is exactly the intended bearing
ring; the epsilon makes the pass mechanical instead of something you have to measure.

### The front

The first version cut the side walls down to the lip on a straight diagonal, as in the PandaN
original. Changed to a **quarter-ellipse sweep** (`front_curve`), taken from the second reference:
it leaves the lip vertically and flattens out level with the rim. The straight cut is still there
as `front_curve = false`.

The curve leaves about 3100 mm² more wall per side than the diagonal — roughly 4 g — and removes
the stress concentrator where the diagonal met the rim.

`front_h = 50` with `slope_run = 110`: a stacked bin leaves 100 mm of access into the one below, and
the floor above cantilevers 110 mm over that opening. The side walls and front lip act as downstand
beams along that edge. For a 4 mm floor spanning the 195 mm between side walls, 4 kg distributed
works out at about 1.4 mm of sag — acceptable, and the governing reason the floor did not get
thinner (see below).

### Honeycomb

Pointy-top hexagons on a triangular lattice: the only overhang is a self-supporting apex, so no
cell needs support. Each panel is a 2D silhouette inset by a margin, intersected with the grid,
then **opened** (`offset(-1.0)` then `offset(+1.0)`) so part-cells at the panel edge drop out
instead of printing as slivers. That also rounds the cell corners, which extrudes more cleanly.

Two bugs found by looking at the renders rather than trusting the code:

- The grid was generated centred on z = 0, so it only reached about 100 mm up a 150 mm wall and the
  top third of every panel came out solid. The grid is now centred on the panel.
- A 3/4 preview made the side walls *look* solid. They were not — an orthographic side elevation
  showed the honeycomb was there all along. Preview shading was hiding it; the images are now
  rendered with `--render`.

### Weight

First slice of the design as drawn — 9 mm cells, 2.4 mm webs, solid floor — came back at
**294.6 g and 13 h 32 m** (P2S 0.4, 0.20 Standard, Bambu PETG Matte). Too heavy; target was 200 g.

Mesh volume says 334 cm³ but the slicer only lays down 215 cm³, because the 4 mm floor gets sparse
infill between its solid skins. That matters: **thinning the floor mostly removes air, not
plastic.** Dropping it 4.0 → 3.0 would have saved about 8 cm³ while halving its stiffness. It
stayed at 4.0.

What actually works is opening the panels up. Every figure below is a real slice of the real STL,
not an estimate:

| Walls (af/web) | Floor | Wall t | Filament | Time |
|---|---|---|---|---|
| 9 / 2.4 | solid | 2.4 | 294.6 g | 13 h 32 m |
| 12 / 2.0 | solid | 2.4 | 271.1 g | 11 h 41 m |
| 12 / 2.0 | hex 12 / 3.0 | 2.4 | 224.0 g | 12 h 35 m |
| 12 / 2.0 | hex 12 / 3.0 | 2.0 | 211.9 g | 10 h 41 m |
| 14 / 2.0 | hex 12 / 3.0 | 2.4 | 219.4 g | 12 h 00 m |
| 14 / 1.8 | hex 12 / 3.0 | 2.4 | 219.9 g | 12 h 33 m |
| 14 / 1.8 | hex 12 / 3.0, front too | 2.4 | 207.9 g | 12 h 47 m |
| 14 / 1.8 | hex 14 / 2.6 | 2.4 | 210.4 g | 12 h 07 m |
| **16 / 1.8** | **hex 14 / 2.6** | **2.4** | **203.1 g** | **11 h 28 m** |

Reading it:

- **Perforating the floor is the big one, −47 g.** It is also the counter-intuitive one: a
  perforated 4 mm floor is both lighter *and* stiffer than a solid 2.4 mm one, because bending
  stiffness goes with thickness cubed while weight goes with the material that is left.
- Coarsening the walls from 9 to 12 mm cells: −23.5 g. 12 → 16 gives another −21 g.
- Thinning the walls 2.4 → 2.0 only buys 12 g, and costs rigidity on a bin this size plus bearing
  width at the rim. **Rejected** — the walls stay at 2.4 (6 lines at 0.4).
- Perforating the front lip is worth 12 g but the lip is too short for a tidy pattern and it is the
  obvious face to label. Left in as `front_hex`, **off by default**.

Settled on **`hex_af = 16`, `hex_web = 1.8`, floor perforated at 14 / 2.6**: 203 g, 11 h 28 m, a
31% cut in filament and two hours off the print. The floor keeps smaller cells and thicker webs
than the walls — it carries the load, and less falls through it.

### Open questions

- Not yet printed. The fit tests (`stack_test_top`, `stack_test_bottom`) exist so `stack_clear` can
  be checked for 8 g instead of 203 g.
- Intended use is a freezer, which is why the perforation everywhere is a feature rather than only
  a weight saving — but it has not been tested cold, and PETG and PLA both stiffen and embrittle at
  −18 °C. Nothing in the design has been tuned for that yet.
- 14 mm floor cells are large. If small items need to not fall through, drop `floor_hex_af`; the
  cost is in the table above.

## 2026-11-23: structural review, and two fixes

Reviewed for strength and printability before committing to an 11-hour print. Intended filament
and service conditions are now known: **Sunlu PETG 2.0**, in a freezer logged at **-5 to -7 F
(about -21 C)**, spiking to 0 F.

### Strength: not close to the limit

Cross-sections sliced out of the mesh, exactly, rather than estimated:

| Where | Measured |
|---|---|
| Floor, solid fraction | 19,196 of 49,145 mm2 = **39.1%** |
| Wall, weakest plane (through a row of holes) | **310 mm2** (~20% of the solid wall) |
| Wall, through the webs between rows | 780 mm2 |
| Rim band (z 142-150, solid) | 1,240-1,290 mm2 |
| Bearing ledge at z=150 | 2,223 mm2 |

Against that, a loaded bin above is about 100 N:

- Compression through the weakest wall plane: **0.32 MPa**, against ~50 MPa for PETG.
- Bearing on the rim ring (2,398 mm2): **0.042 MPa**.
- Euler buckling of a single 1.8 x 2.4 x 9.2 mm web: critical load ~270 N, versus a fraction of a
  newton actually carried.
- The 110 mm front cantilever, which sounds like the weak point, is not one: the side walls act as
  150 mm deep beams, giving ~0.07 mm deflection and ~1 MPa.
- Floor under 5 kg: ~1-2.5 mm sag, ~5 MPa, rising to ~12 MPa at the hole edges once stress
  concentration is allowed for.

Nothing is within an order of magnitude of failing. At -21 C PETG gets stiffer, so the deflections
improve; what gets worse is ductility, which moves the whole risk to notches.

**Correcting the entry above:** the 2026-11-23 weight section claims a perforated 4 mm floor is
"both lighter *and* stiffer" than a solid 2.4 mm one. Lighter is right, stiffer is not supported.
Perforated-plate stiffness follows ligament efficiency (web / pitch = 2.6 / 16.6 = 0.157), not area
fraction, which puts the effective modulus near 10-20% of solid: E.t^3 of roughly 6-13 against 13.8
for a solid 2.4 mm floor. Call it parity. The perforated floor is still the right choice -- it is
where the 47 g came from and the margins hold -- but the reason given was wrong.

### Fix 1: the honeycomb pointed the wrong way

The cells were pointy-top. For a hole in a **vertical wall** that is the worst orientation: the two
upper edges of each hexagon lie at 30 degrees from horizontal, so each layer advances 0.346 mm over
a 0.42 mm line -- about 18% supported.

Measured on the mesh, over the wall band z 20-140: **108 cm2, 11.7% of the wall surface, below 45
degrees.** Bambu Studio agreed, though not in the way the feature labels suggest -- it tags only
1.03 m as "Overhang wall", but **22.46 m of extrusion runs at 10 mm/s**, which is
`overhang_4_4_speed`, the fully-unsupported bucket. That is about 37 minutes of crawling and a
drooped roof on every cell, and PETG handles this worse than PLA.

The note in the first entry that "pointy-top hexagons self-support" is true for honeycomb infill and
for holes through a horizontal plate. It is wrong for holes in a vertical wall, which is where these
are. The reference design that prints cleanly measures 14.5% flat-bridge and 22.4% above 45 degrees
with ~1% in the 30-40 band -- the flat-top signature.

`hex_grid()` now lays the lattice out pointy-top and gives it a quarter turn, so the cells are
flat-top: side edges at 60 degrees, and each hole roofed by a short flat that bridges.

| | pointy-top | flat-top |
|---|---|---|
| Wall surface below 45 deg | 108.3 cm2 (11.7%) | **16.0 cm2 (1.7%)** |
| Extrusion at or below 30 mm/s | 5.05% | **0.35%** |
| Extrusion at 10 mm/s (unsupported) | 22.46 m | **none** |
| Sliced | 203.1 g, 11 h 28 m | 201.7 g, 10 h 44 m |

Lighter, 44 minutes faster, and the unsupported crawl is gone.

### Fix 2: a radius where the floor meets the wall

That junction was a sharp internal 90 degree corner, and with the floor flexing a millimetre or two
under load it is the highest-stressed line in the part. Cold PETG is notch-sensitive, so it now gets
`fillet_r = 4.0`, swept as a quarter-round out of the cavity.

The cut only ever narrows downward, so the fillet is free to print: re-measuring the overhang
budget over z 3.5-140 leaves the sub-45 figure at **16.0 cm2**, unchanged, with the fillet's own
7.8 cm2 of surface landing above 45 degrees. It adds 3,006 mm3 to the mesh (+3.8 g of solid), but
the sliced weight went *down* 0.8 g, because the thickened base takes sparse infill where the sharp
corner previously forced solid.

### Stacking features: kept, because they carry load rather than cause problems

Checked on the question of whether the flange is a liability. It is not -- it is the strongest part
of the bin:

- Bearing stress on the rim ring is **0.042 MPa** against ~50 MPa. A margin over 1,000x.
- The flare widens the rim radially from 2.4 mm to 4.75 mm. In-plane bending of a ring goes as
  width cubed, so the flare leaves the rim about **7.8x stiffer**. Deleting it would leave a wall
  that is 80% holes with a free top edge -- the floppiest condition available, and the mouth would
  go oval under load.
- It needs no support: the flare stands about 38 degrees off vertical.
- There is no eccentricity problem. The bearing ring's centroid sits 0.175 mm outboard of the wall
  centreline, worth 0.025 N.mm/mm.

The one caveat is the 2 mm upstand itself, which is the most exposed thin feature on the part. A
hard point knock on ~20 mm of it computes to ~94 MPa, past yield for cold PETG; spread along a
whole side the same shove gives ~9 MPa. So it is what breaks first if a loaded stack gets shoved,
and `collar_t` is the knob if that happens in practice.

### Cold service

- Thermal contraction is **not** a fit problem. Both bins shrink about 0.7 mm over 246 mm equally,
  so `stack_clear` is preserved. Fit-test at room temperature and the result holds at -21 C.
- The rounded hole corners from the morphological open matter more than they did at room
  temperature: sharp corners would be crack initiators in cold PETG.
- The floor is well oriented for its load. It is printed flat, so bending puts tension along the
  layers rather than across them.

### Final

**200.90 g, 10 h 43 m 8 s, 780 layers** on the P2S 0.4 / 0.20 Standard / PETG profile. Down from
294.6 g and 13 h 32 m as first drawn: 32% less filament and nearly three hours quicker.

### Still open

- Still not printed. Fit tests first; they are ~8 g and ~23 g against 201 g.
- No cold validation yet. The reasoning above is about where the risk sits, not a test.
- 14 mm floor cells remain large for small items.

## 2026-11-23: grab rail, label pocket, and a cold test piece

### A rail on the front lip

The bin had no grip. 200 mm wide and about 7 kg loaded, and the only thing to hold was the
2.4 mm top edge of the front lip -- which is also a free edge spanning the full width, so it
flexes when pulled.

`lip_rail()` grows the top of the lip outward into a rounded bead: `rail_w = 3.0` proud of the
face over `rail_h = 9.0`, ramping out at about 27 degrees from vertical and then rolling over on
a 3 mm radius. That gives a 5.4 mm rounded face to pull on, and it stiffens the edge.

Outward only, deliberately -- a bulge on the inside would overhang the cavity. The underside
ramp is well inside 45 degrees, so it carries itself: measured over the rail band z 40-51, the
sub-45 overhang is **0.94 cm2**, and the whole-part figure stays at 0.93%.

The ring is built from `footprint()` offsets like the collar, so it follows the rounded corners,
and it is trimmed back to the front by the same `top_wedge()` that cuts the opening, shifted down
by `rail_h`. Because the quarter-ellipse sweep leaves the lip vertically, that trim kills the rail
within about 3 mm of the front face: it covers the flat front, wraps to about x = +/-98 round the
corner radii, and fades out instead of stopping in a step.

### Label pocket

`label_recess()`: 40 x 30 mm, `label_d = 0.6` deep (three layers at 0.2), corners on a 2 mm
radius. Centred at `label_z = 24`, which keeps it clear of the lip root below -- that root is the
section that works hardest if the bin is dragged by the rail -- and 2 mm clear of the rail above.
`label_w = 0` turns it off.

The pocket thins the wall to 1.8 mm locally, the same as a honeycomb web. Radiused corners are not
decoration: this is a thinned patch in a wall that gets pulled on, and cold PETG starts cracks at
sharp corners.

Rail and pocket together cost **0.73 g and 7 minutes**: 201.63 g, 10 h 50 m 41 s.

### Bed placement: an error in the first entry, found by checking the toolpaths

The first entry claims the bin "sits at x in [28, 232.7]". That is where it *has* to sit, but it
is not where a slicer puts it. Reading the actual G-code back: auto-centred, the part lands at
**X 25.86 to 230.14**, and 101 extruding moves fall inside the 28 x 28 front-left exclusion
corner. That was already true before the rail was added; it was simply never checked.

So the part has to be moved right by about 2.5 mm, to a left edge at X >= 28. Then it sits at
X 28-232.7, Y 2.3-253.7, clear of the L. The README now says so.

The rail also pushed the overall depth from 248.35 to **251.35 mm**, since it stands 3 mm proud of
the front. Front and back clearance is now about 2.3 mm rather than 3.8 mm. Kept, because the
brief was the deepest bin the bed takes and the rail is part of the bin; `depth = 243` returns the
old footprint for anyone who would rather have the margin.

### Cold test piece

`cold_test = true` builds a 94.7 x 65.35 x 76 mm bin: **38.2 g, 2 h 6 m**. Only `width`, `depth`,
`height`, `front_h`, `slope_run`, `collar_ramp` and `label_h`/`label_z` change. Everything that
decides cold survival stays at full size -- wall 2.4, cells 16 / 1.8, floor 4.0 perforated at
14 / 2.6, `fillet_r` 4.0, `collar_t` 2.0, `collar_h` 6.0, `stack_clear` 0.35, the rail, and a
label pocket that thins the lip to 1.8 mm exactly as the full one does.

A uniform scale would have been the wrong test. At 0.4 scale the wall becomes 0.96 mm, the webs
0.72 mm and the stacking clearance 0.14 mm: three features that would fail for reasons the real
bin would never see. The flag shrinks the box and nothing else.

Checks on the test piece: `stack_check` passes with `cold_test=true`, the sections oscillate
between 213 and 684 mm2 so the honeycomb is really there, and the sub-45 overhang is 0.81%.

The panels only carry two or three cells each at this size, which is the point -- a cell, a web
junction and a panel edge are what crack, and those are all present.

### Confirmed, not assumed

The all-round perforation is wanted: this is a deep freezer and the holes are for **airflow**.
The first entry guessed at that; it is now the stated reason, and it means the floor cells stay
as they are rather than being closed up to stop things falling through.

## 2026-11-23: Bambu Studio print files, and a correction about the bed

Target filament is now known: **SUNLU PETG 2.0**.

### The P2S has no exclusion zone. The first two entries were wrong about this.

Both earlier entries build on "`bed_exclude_area` is an L: 28 x 28 at the front left, plus an
8 mm strip up the whole left edge", and the last one went further and called auto-centring a bug
because 101 extruding moves landed in that corner.

Reading the profile chain properly:

- `fdm_bbl_3dp_001_common.json` does declare that L:
  `["0x0","28x0","28x28","0x28","0x28","8x28","8x256","0x256"]`.
- `Bambu Lab P2S 0.4 nozzle.json` inherits that file and then sets **`"bed_exclude_area": []`**,
  clearing it. The flattened P2S profile has no exclusion area at all.

So the L belongs to the older machines that inherit 001_common without clearing it. On the P2S the
whole 256 x 256 is usable, centring is correct, and nothing needs moving. The depth argument in
the first entry reached the right answer -- 246 mm of body fits -- but by the wrong route: it is
the bed being 256 deep that allows it, not a part narrow enough to dodge a corner.

Centred, the bin sits at X 25.6-230.4, Y 2.3-253.7. Y is the tight dimension at 2.3 mm either end;
X has 25.6 mm spare. `pack_plate.py` now reads `printable_area` and `bed_exclude_area` out of the
machine profile and only shifts when there is something to shift away from, so the same script
does the right thing on an X1 or P1.

### Filament profile

Bambu ships `SUNLU PETG @base` but instantiates it only for the A1, A1M and X1C, and has nothing
for PETG 2.0. `print_profile.py` therefore starts from `Bambu PETG Matte @BBL P2S 0.4 nozzle` for
the machine-specific keys that have to be right -- retraction 0.4, the overhang speed buckets,
Spiral Lift z-hop, the per-slot array widths -- and lays SUNLU's material numbers over it.

| | SUNLU PETG 2.0 | Bambu PETG Matte | why |
|---|---|---|---|
| density | 1.27 | 1.37 | real unfilled PETG; Matte is filled |
| nozzle | 245 / 250 first | 240 / 240 | SUNLU's own profile |
| textured plate | 70 | 60 | SUNLU publish 70-80; 70 is the low end, and PETG on PEI can bond hard enough to damage the sheet |
| flow ratio | 0.95 | 0.98 | SUNLU's own profile |
| max volumetric | 12 | 13-15 | SUNLU's own limit |
| fan max / min | 30 / 10 | 60 / 30 | PETG wants less part cooling |
| overhang fan | 90% | 40% | every hex roof is a bridge now |

**The density change is why the weight dropped.** Same plastic, same volume: 201 g quoted against
Matte is 186 g in SUNLU. Every figure in the weight table above was sliced against Matte, so
multiply by 0.927 for this filament. The relative comparisons in that table all still hold.

### Process settings: two kept, three rejected on measurement

Kept: `brim_type = no_brim` (2.3 mm of bed front and back, and a flat PETG bottom on textured PEI
does not need one) and `curr_bed_type = Textured PEI Plate`. Everything else is the system
default for 0.20 mm Standard.

Three that looked obviously right and were not. Each A/B sliced on the real part:

| Candidate | Measured | Verdict |
|---|---|---|
| `reduce_crossing_wall = 1` | 10 h 00 -> 10 h 42, 0 g. Travel **up** 8.5% (608 -> 660 m), retractions up 3% | rejected |
| `wall_generator = arachne` | sparse infill in the honeycomb zone 9.07% -> 8.91%, gap infill 0.00% either way, 1.2% more extrusion, ~46 min slower | rejected |
| `seam_position = aligned` | already the system default | no-op |

`reduce_crossing_wall` is the instructive one. It was picked to fight stringing, on the strength
of the 169,000 retractions and 608 m of travel measured earlier -- but it does not reduce travel,
it reroutes it around perimeters, so it buys its (unmeasurable here) anti-ooze benefit by adding
distance. The filament profile already asks for Spiral Lift z-hop, which is the cheap defence. It
is documented in `print_profile.py` as the thing to turn on if the first print strings inside the
cells, with its price attached.

Worth noting for anyone comparing numbers: the earlier sweeps in this file were sliced with
profiles borrowed from `trim-kit-case`, which carry `reduce_crossing_wall = 1` and `arachne` for
that project's two-colour inlays. That is most of why the bin was quoted at 10 h 51 before and
9 h 14 now. The sweep's internal comparisons are unaffected -- every row had the same settings.

### Output

`make print` builds two files, each a single plate so the placement is verifiable:

| File | Contents | Sliced |
|---|---|---|
| `freezer_bin_print.3mf` | the bin, centred | 186.42 g, 9 h 14 m 18 s |
| `freezer_bin_cold_test_print.3mf` | two cold-test bins | 70.88 g, 3 h 6 m 9 s |

A single three-plate project was tried first and abandoned. Bambu writes multi-plate 3MFs by
offsetting each plate in one global coordinate space, and the stride is not in the profile: at
256, 266 and 276 mm plate 2 came back "Found Object partly inside, can not be sliced", at 280 and
above it sliced. Since the correct value could not be established and the GUI's placement cannot
be checked headlessly, one plate per file is the honest answer -- both slice cleanly from the CLI
with every embedded setting verified in the G-code.

## 2026-11-23: real filament data, and what actually makes this print faster

### 3DFP numbers for SUNLU PETG 2.0

Replaced the guesswork in `print_profile.py` with community calibration data from
3dfilamentprofiles.com for this exact filament. The site rate-limits automated fetches (HTTP 429),
so the figures came from the page directly.

| | 3DFP | was using | source of the old value |
|---|---|---|---|
| max volumetric speed | **17.8 mm3/s** | 12 | Bambu's generic SUNLU PETG |
| flow ratio | **0.96** | 0.95 | same |
| density | **1.22 g/cm3** | 1.27 | same |
| nozzle | 240-270 | 245 | kept at 245, see below |
| bed | 70-80 | 70 | confirmed |
| part fan | 40-90% | 30/10 | **changed** |
| bridge fan | 100% | 90 | **changed** |
| fan off for | 0-3 layers | 1 | **changed to 3** |
| dry | 65 C for 12 h | - | added to the README |

Density is 3DFP's figure for the colour they tested (Blush Pink); pigment moves it, so another
colour will not weigh exactly the same. The weight change from 186 g to 181 g is this, not less
plastic.

Nozzle stays at the bottom of the 240-270 range on purpose. This part makes ~170,000 retractions
and stringing is its biggest quality risk, while its stress margins are enormous. If the cold test
cracks *along* layer lines rather than through them, 255-260 is the lever: hotter buys Z strength
and costs stringing.

The manufacturer datasheet 3DFP carries is worth recording against the structural work above:

| | X-Y | Z |
|---|---|---|
| tensile strength | 43 MPa | 20 MPa |
| flexural strength | 70 MPa | 35 MPa |
| flexural modulus | 1900 MPa | 1650 MPa |
| elongation at break | 12% | 8% |
| Izod notched | 4 kJ/m2 | |

Tg 83 C, HDT 71 C at 0.45 MPa. Two things follow. The floor-sag calculation used E = 2100 MPa and
the real flexural modulus is 1900, so the ~1.4 mm estimate becomes ~1.55 mm -- no change to the
conclusion. And **Z strength is under half of X-Y**, so the margins should be read against 20 MPa
rather than 50: the weakest wall plane carries 0.32 MPa, which is still a 60x margin.

### What makes it faster, measured

Every row is a real slice of the real STL. Baseline is the 3DFP profile: **180.97 g, 8 h 50 m**.

| Change | Time | Saving | Weight |
|---|---|---|---|
| 0.24 mm layers | 7 h 49 m | **-1 h 02** | 181.1 g |
| 20 mm cells (`hex_af=20`) | 8 h 18 m | -32 m | 174.7 g |
| z-hop Normal instead of Spiral | 8 h 42 m | -9 m | 181.0 g |
| 0.24 mm + 20 mm cells | 7 h 20 m | -1 h 30 | 174.9 g |
| **all three** | **7 h 13 m** | **-1 h 37** | **174.9 g** |
| all three + `wall=2.0` | 6 h 47 m | -2 h 04 | 169.2 g |

And two that looked obvious and are not:

| Change | Result |
|---|---|
| `enable_arc_fitting = 1` | **30 seconds.** Nothing. |
| raising the volumetric cap 12 -> 20 | only 26 min |

**Why:** this print is layer-count-bound and travel-bound, not flow-bound. Of 8 h 50 m, only about
3.4 h is extrusion at the cap -- the rest is travel (660 m, 45% of all head motion), ~170,000
retractions, and 780 layer changes. So layer height dominates, coarser cells pay twice (less
travel *and* less material), and the flow cap barely matters. That last point is worth keeping:
chasing a higher volumetric number is nearly pointless on a part shaped like this one.

### 0.6 nozzle

Asked and measured, same filament profile and flow cap for fairness:

| Setup | Weight | Time |
|---|---|---|
| 0.4 / 0.20 mm | 186.4 g | 9 h 14 m |
| 0.6 / 0.30 mm, design unchanged | 207.1 g | 7 h 02 m |
| 0.6 / 0.30 mm, `hex_web=1.24` | 196.0 g | 6 h 40 m |
| 0.6 / 0.30 mm, `hex_web=1.24` + `floor_hex_web=1.86` | 186.6 g | 6 h 48 m |
| 0.6 / 0.30 mm, `hex_web=1.24` + `hex_af=20` | 190.6 g | 6 h 23 m |

A straight swap costs 21 g: a 0.62 mm line cannot render a 1.8 mm web finely, so every thin
feature fattens. Aligning the geometry to line-width multiples makes it *worse* (1.86 webs ->
208 g). The fix is the other direction -- let the webs be two lines instead of three.

Worth knowing: the software-and-geometry route gets to 7 h 13 m on the 0.4 for nothing, which is
most of what the 0.6 buys.

## 2026-11-23: the fast settings become the defaults

Applied the measured speed work to the design and to **both** print files. The cold-test bins
matter here: they are only a test if they are the same object, so they take every change.

| | was | now |
|---|---|---|
| layer height | 0.20 mm | **0.24 mm** (`0.24mm Standard @BBL P2S`) |
| wall cells `hex_af` | 16 | **20** |
| z-hop | Spiral Lift | **Normal Lift** |

**178.76 g, 7 h 30 m 29 s, 650 layers**, from 186.42 g and 9 h 14 m: 1 h 44 m and 7.7 g. The
cold-test plate goes to 71.39 g and 2 h 29 m. Margins barely move -- the weakest wall plane was
carrying 0.32 MPa against 20 MPa in the weak direction.

### Opening has to scale with the cell

Going to 20 mm cells exposed a latent bug. `perforation()` opened the clipped grid with a fixed
`offset(1.0)`, which drops part-cells narrower than 2 mm. That was ample at 9 mm cells and is not
at 20: the small panels of the cold-test bin came out ringed with little round offcuts -- genus 48
where about 22 whole cells were expected, so roughly two dozen pieces of debris. The full-size bin
mostly got away with it because its panels are large enough that few cells are clipped.

`hex_open = hex_af / 8` now scales it (2.5 mm at the current cell), and the floor uses
`floor_hex_af / 8` to match. Cold-test genus drops 48 -> 38 and its back panel comes out as six
clean hexagons.

It is not free: rounder cell corners mean less open area, so the bin went 174.90 -> 178.76 g and
7 h 13 m -> 7 h 30 m. Worth it. The debris was ugly, and on the test piece it was actively
misleading -- stress risers the real bin does not have would have cracked first and told us
nothing. Rounder corners also suit cold PETG, which starts cracks at sharp ones.

Overhang cost checked: sub-45 surface goes 1.19% -> 2.00% of the wall band, and extrusion at or
below 30 mm/s 0.35% -> 0.95%. Both are the larger corner radii passing through shallow angles on
their way round, they sit next to a bridge anchor, and both are far below the 11.7% / 5.05% that
the pointy-top orientation cost before it was fixed.

## 2026-11-23: a test print broke, and what it taught us

First real print of the cold-test bin. Hand force snapped it.

### What the photo shows

A vertical honeycomb web, parted clean across a **horizontal** fracture plane. Horizontal means
perpendicular to the print Z, so it failed along a layer bond, in the direction this filament is
weakest. 3DFP's datasheet: **20 MPa in Z against 43 in X-Y**.

The arithmetic nobody did until the part broke:

| | |
|---|---|
| web cross-section | `hex_web` x `wall` = 1.8 x 2.4 = **4.32 mm2** |
| force to part one web in Z | 4.32 x 20 = **~86 N** |

86 N is about 9 kg pulled through one web, which is a hand.

**This corrects the margin claimed earlier in this log.** The "0.32 MPa against 50 MPa, a 150x
margin" figure divided the load by the *whole wall cross-section*, 310 mm2. That is right for a
bin full of food, which spreads its weight over every web in the wall. It is meaningless for a
thumb, which puts the entire load through one 4.32 mm2 web. Two different numbers, and the
analysis quoted the flattering one. The honeycomb is strong in distributed load and weak in point
load, and nothing above said so.

### The fix

Solid side walls, perforation on the back and floor only, and the perforated field starting
higher up the wall:

```
side_hex = false;   // side walls solid
hex_base = 15;      // extra solid wall below the perforated field
```

The reasoning holds up independently of the break: the side walls are the structural members --
they are the 150 mm deep beams that carry the front cantilever -- and they are what a hand grabs.
The back is a panel that holds food in. So the sides get strength and the back and floor keep the
airflow, which is the reason the perforation is there.

It is expensive: **277.74 g, 7 h 25 m**, against 178.76 g and 7 h 30 m. Ninety-nine grams, because
the two side panels are the largest in the bin. Measured alternatives, all at 0.24 mm and 20 mm
cells:

| Sides | `hex_web` | Weight | Time | Force per web |
|---|---|---|---|---|
| honeycomb | 1.8 (what broke) | 196.8 g | 7 h 30 m | 86 N |
| honeycomb | 2.4 | 202.6 g | 7 h 56 m | 115 N |
| honeycomb | 3.0 | 207.9 g | 7 h 59 m | 144 N |
| honeycomb, `hex_base=30` | 3.0 | 222.0 g | 7 h 55 m | 144 N |
| **solid** | - | **277.7 g** | **7 h 25 m** | n/a |
| solid, `wall=2.0` | - | 276.3 g | 6 h 34 m | n/a |

Note that the back keeps 1.8 mm webs in every one of these, so an 86 N web survives in the solid
version too -- just nowhere a hand normally goes.

### Break test

`part = "break_test"` is the back corner, 64 x 64 x 71 mm, **in its printed orientation**. That
last part is the whole experiment: the failure was a layer-bond failure, so a piece broken in a
different frame than it was printed in measures nothing.

It spans the solid side wall, the corner, the start of the perforated back and the floor fillet,
so the load path that failed is present end to end.

A plain cube intersection was not enough. The cut slices straight through the honeycomb and leaves
webs waving in mid-air -- unprintable, and nothing like the real panel, where every web is anchored
to a solid margin. `bin()` is now split into `shell()` (no holes) and the perforations, so the test
piece can borrow `shell()` for a 4 mm solid rib down its two cut faces. That is what the real bin
has, and it makes the test honest.

`make freezer_bin_break_test_print.3mf` puts both versions on one plate -- solid sides and
perforated sides -- for **40.69 g and 1 h 43 m**, so the fix and the control can be snapped
back to back.

## 2026-11-23: does the whole side need to be solid?

Probably not, and the broken piece overstated the case.

What broke was the **cold-test bin**, whose side panel is about 28 x 50 mm after margins -- call it
three cells. A thumb on that loads one web almost directly. The full-size bin's side panel is about
214 x 130 mm and carries some 45 cells, on a panel far more compliant, so the same poke spreads
over many webs and the panel deflects instead of concentrating. The test piece is a pessimistic
proxy for this failure mode, which is worth knowing before paying 99 g to fix it.

So `side_margin` now sets the solid frame around the side panel's honeycomb, separately from
`hex_margin`. Because `side_panel()` applies it to the already-swept silhouette, the frame follows
the swept top edge and the rim: material lands where the panel meets the rest of the bin and along
the edge a hand actually holds, and the middle stays open. It also shortens the panel's span, and
panel bending stress under a point load goes roughly with span squared -- 8 mm to 22 mm takes the
short span from 115 to 87 mm, about 43% less stress for the same poke.

| Sides | Weight | Time | vs solid |
|---|---|---|---|
| honeycomb, `side_margin = 8` (what broke) | 196.8 g | 7 h 30 m | -81 g |
| honeycomb, `side_margin = 22` | 222.3 g | 7 h 34 m | -56 g |
| honeycomb, `side_margin = 22`, `hex_web = 3.0` | 234.2 g | 7 h 51 m | -44 g |
| honeycomb, `side_margin = 35` | 245.0 g | 7 h 31 m | -33 g |
| honeycomb, `side_margin = 35`, `hex_web = 3.0` | 253.3 g | 7 h 47 m | -25 g |
| **solid** | **277.7 g** | 7 h 26 m | - |

The savings are real but not dramatic, because the side panels are the biggest surfaces on the bin
and a 22 mm frame already eats a good share of one.

`side_hex = false` stays the default for now, on the grounds that it is the one option known to be
safe. The break-test plate now prints solid against framed honeycomb rather than against the
original -- the original is already broken and sitting on the bench, so it needs no reprint.

## 2026-11-23: thicker webs, and why the orientation stays

### Webs: 1.8 -> 3.6

Hands-on verdict was that the hex material itself snaps too easily. It does. A wall web is a stack
of layers, so it parts in Z at 20 MPa:

| `hex_web` | section | force to part one |
|---|---|---|
| 1.8 (broke) | 4.32 mm2 | 86 N |
| 3.0 | 7.20 mm2 | 144 N |
| **3.6** | **8.64 mm2** | **173 N** |

Taken to **3.6**, double the original. With solid sides it is nearly free -- **277.74 -> 283.48 g,
under 6 g** -- because once the sides are solid the only honeycomb left in a wall is the back, and
it is a small share of the bin. Framed honeycomb sides with the same webs come in at 237.94 g, which
is 40 g *below* today's default and twice as strong per web; the break test will say whether that
is enough.

### Layer bonding: the lever from two entries ago, pulled

That entry said "if the cold test cracks along layer lines rather than through them, 255-260 is the
lever". It cracked along layer lines. So:

| | was | now | why |
|---|---|---|---|
| nozzle | 245 | **260** | near the top of 3DFP's 240-270; PETG layer bonding is strongly temperature-dependent, and Z is the direction it failed in |
| part fan | 40-90% | **10-30%** | part cooling is what kills PETG layer bonding. Layer times here are 30-96 s, so it cools fine unaided |
| bridge fan | 100% | 100% | unchanged -- the hex roofs still need it, and it is targeted |

The price is stringing over ~170,000 retractions. Dry the filament and look the first one over.

### Orientation: no, and it would not help anyway

Asked whether rotating the print would fix it. It would not, for three reasons.

**It is already the cheapest orientation.** The bin is 204.7 x 251.35 x 156. Bottom-down puts the
*smallest* dimension on Z: 650 layers. On its side is 854, on its back 1046 -- 30 to 60% more
layers and time, for a part that is already layer-count-bound.

**It would need supports.** Every overhang decision in this design assumes this orientation: the
flat-top cells, the 38-degree flare, the floor fillet, the grab rail. Rotate it and the honeycomb
needs support inside the cells, which is not something you get back out of a honeycomb.

**And it does not remove the weakness, it moves it.** A box has walls in three orthogonal planes
and only one plane can lie parallel to the build layers. Whichever way it is turned, two of the
three wall directions end up as vertical walls whose webs cross layer bonds. Lay it on its back to
strengthen the back panel and the sides become the weak ones.

The floor is the proof. It is the one panel already lying in the layer plane, so its webs are
loaded in-plane at 43 MPa rather than across layers at 20:

| | section | force |
|---|---|---|
| floor web, 2.6 x 4.0 | 10.4 mm2 at 43 MPa | **447 N** |
| wall web, 3.6 x 2.4 | 8.64 mm2 at 20 MPa | 173 N |
| wall web, 1.8 x 2.4 (broke) | 4.32 mm2 at 20 MPa | 86 N |

A floor web is five times a wall web of the original thickness, and the floor is not what broke.
That is the whole orientation argument in one table: the panel in the layer plane is fine, and
only one panel can be.

The fixes that do work are the ones above -- more material in the web, and a better bond between
layers.

### Now

**283.48 g, 7 h 36 m.** Cold-test plate 82.32 g / 2 h 24 m, break-test plate 43.44 g / 1 h 44 m.

## 2026-11-23: wall thickness against floor thickness

They are not interchangeable, because they carry load under different laws.

| | what governs it | law |
|---|---|---|
| `wall` | web tension **across** layers, 20 MPa | strength is **linear** in thickness |
| `floor_t` | plate bending | sag goes as **1/t^3** |

Measured against the 283.47 g default, everything else unchanged:

| Change | Weight | Buys |
|---|---|---|
| `hex_web` 3.6 -> 4.5 | **+2.9 g** | web 173 -> 216 N, **14.8 N per gram** |
| `wall` 2.4 -> 3.0 | +6.0 g | web 173 -> 216 N, **7.2 N per gram**, plus stiffer panels, lip and rim |
| `floor_t` 4.0 -> 4.8 | +7.8 g | floor sag -42% |
| `floor_t` 4.0 -> 3.2 | -9.7 g | floor sag +95% |
| `floor_hex_web` 2.6 -> 3.4 | +7.2 g | floor web 447 -> 585 N |

**The floor is already in the right place.** It lies in the layer plane, so it works at 43 MPa
rather than 20; its webs are 447 N against a wall web's 173; and it is not what broke. Thinning it
saves 10 g and nearly doubles the sag, which the cube law makes a poor trade. Thickening it is
available if it ever feels springy under a load, but nothing says it does.

**For the failure we actually have, `hex_web` beats `wall` two to one per gram.** The wall is
everywhere -- including the two large solid side panels -- while the webs exist only in the back.
Buying web section through `wall` means paying for it over the whole bin.

### The wall is not solid, and that moves the numbers

Reading the toolpaths: **18.77% of the wall-zone extrusion is sparse infill.** Two perimeters fill
1.74 mm of the 2.4 mm wall and the remaining 0.66 mm gets 15% infill.

For the **solid side panels this is fine, and arguably good**: they are loaded in bending, where
material near the neutral axis contributes almost nothing. A sparse core there is a sandwich panel,
not a defect.

For the **webs it is not fine.** A web is loaded in near-uniform tension across layers, where area
is area and a hollow core counts against you in full. So the honest web figure is **about 130 N,
not the 173 N quoted in the entry above** -- that number assumed a solid section and the section
is not solid.

The options, measured:

| | Weight | Web, real | Note |
|---|---|---|---|
| `wall = 1.76` (exactly 4 lines) | 257.6 g | ~127 N | everything solid, 26 g saved, but panels lose 61% of their bending stiffness |
| **`wall = 2.4`, 2 loops (now)** | **283.5 g** | **~130 N** | 18.8% sparse |
| `wall = 2.4`, `wall_loops = 3` | 331.4 g | 173 N | 0.34% sparse: genuinely solid, for 48 g |

Note the first and second lines: the current wall buys almost no real web strength over a wall
that is 0.64 mm thinner, because the extra thickness lands in the hollow core. What it does buy is
panel stiffness, which is why it stays.

**Nothing changed here yet.** The break test is printing, and if the corners hold then none of this
needs spending. If the back honeycomb still snaps, `hex_web` is the cheap lever at 14.8 N/g and
`wall_loops = 3` is the complete-but-expensive one at 48 g.

## 2026-11-23 — the floor's honeycomb on the sides, and a correction to the web figure

The question: the side panels are a honeycomb of 20 mm cells, 3.6 mm webs, in a 2.4 mm wall. The
floor is 14 mm cells, 2.6 mm webs, in a 4.0 mm plate. Should the sides copy the floor?

### First, the measurement that made the last entry wrong

The entry above derated the web from 173 N to "about 130 N" using the sparse-infill share of the
whole wall zone, 18.77%. That share is a real number but it answers a different question. It is an
average over the side panels, the back, the lip and the rail, and it is dominated by the **solid**
side panels, which are 2.4 mm of broad flat area and so get a genuine 15%-infill core.

A web is not broad flat area. It is a narrow island a few millimetres across, and perimeters and
gap fill very nearly close it. Measured properly — clip the same 12 x 80 x 60 window out of the
model and out of the toolpaths, and compare material to volume:

| | solid fraction |
|---|---|
| solid side panel, 2.4 mm | 78.3% |
| honeycomb web, 20 mm cell, 3.6 mm web, 2.4 mm wall | **89.4%** |
| honeycomb web, 14 mm cell, 2.6 mm web, 2.4 mm wall | 92.5% |
| honeycomb web, 20 mm cell, 3.6 mm web, 4.0 mm wall | 85.1% |

So **a wall web is about 155 N, not 130 N.** The hollow core is in the solid panels, where it costs
nothing because those panels work in bending. Corrected, and the toolpath reader fixed with it:
Bambu emits `M83`, relative E, and E-only moves are retract/unretract, not deposited material.
Counting them overstated extrusion by 9.2%. The reader now agrees with the G-code header to 0.02%.

### The floor-like sides, measured

Everything else at the current defaults, `side_hex = true`, `side_margin = 22`, 0.24 mm layers:

| cell | web | wall | Weight | Time | Web, real | open |
|---|---|---|---|---|---|---|
| 20 | 3.6 | 2.4 | **237.9 g** | **7 h 52 m** | **155 N** | 71.8% |
| 14 | 2.6 | 4.0 — *the floor's geometry* | 275.7 g | 9 h 34 m | 184 N | 71.1% |
| 14 | 2.6 | 2.4 | 240.2 g | 8 h 27 m | 115 N | 71.1% |
| 20 | 3.6 | 4.0 | 271.5 g | 8 h 52 m | 245 N | 71.8% |
| 14 | 3.6 | 3.0 | 260.4 g | 8 h 54 m | 186 N | 63.3% |

The floor's geometry is **dominated** — 20/3.6/4.0 is 4 g lighter, 42 minutes faster and 33%
stronger than it, and 14/3.6/3.0 is 15 g lighter, 40 minutes faster and the same strength.

Why: at a fixed web-to-cell ratio the hole fraction barely moves with cell size, so shrinking the
cell buys no openness. What it does is multiply the **number** of holes, and the hole count sets
perimeter length, which sets both material and travel time. Meanwhile 2.6 mm of web at the floor's
proportions is *less* section than 3.6, so the wall has to go to 4.0 mm just to get back to par.
Small cells pay twice and collect once.

The floor uses small cells for reasons that are not strength: less falls through, and the plate's
unsupported span between webs stays short. Neither reason transfers to a wall that failed by a web
parting across its layers.

### The direction that actually wins

Widening a web is nearly free, because the void it fills sits **between perimeters that are already
being printed**. Going coarser is better still, because it deletes perimeters outright:

| cell | web | wall | Weight | Time | Web, real | open | N per extra gram |
|---|---|---|---|---|---|---|---|
| 20 | 3.6 | 2.4 | 237.9 g | 7 h 52 m | 155 N | 71.8% | — |
| 20 | 4.5 | 2.4 | 243.6 g | 7 h 51 m | 192 N | 67.8% | 6.7 |
| **20** | **5.4** | **2.4** | **249.8 g** | **7 h 50 m** | **229 N** | **62.0%** | **6.3** |
| 20 | 7.2 | 2.4 | 259.6 g | 7 h 47 m | 298 N | 52.9% | 6.6 |
| 24 | 5.4 | 2.4 | 245.3 g | 7 h 32 m | 229 N | 66.6% | 10.2 |
| **24** | **7.2** | **2.4** | **251.5 g** | **7 h 34 m** | **301 N** | **59.2%** | **10.8** |
| 26 | 6.3 | 2.4 | 244.9 g | 7 h 32 m | 265 N | 64.8% | 15.8 |
| 30 | 8.1 | 2.4 | 251.7 g | 7 h 24 m | 335 N | 62.0% | 13.6 |
| 32 | 9.0 | 2.4 | 251.9 g | 7 h 17 m | 369 N | 60.9% | 14.3 |

Set against the shipped default — solid sides, 283.5 g, 7 h 36 m, back webs 155 N — 24/7.2 is
32 g lighter, two minutes faster, twice as strong in the web, and open on all four sides.

Bridging does not object. The flat roof of a flat-top cell spans `af/sqrt(3)`, so 20 mm cells bridge
11.5 mm and 32 mm cells bridge 18.5 mm, and the share of extrusion the slicer marks as bridge,
overhang wall or floating shell *falls* from 5.82% to 5.28% as the cells grow — fewer holes, fewer
roofs.

### Where it stops

Out-of-plane panel stiffness. Poke a web between its anchors and it is a beam of length one cell
pitch, bending the wall thickness, so `k ∝ web · wall³ / pitch³`. Relative to today:

| cell | web | wall | panel stiffness | web |
|---|---|---|---|---|
| 14 | 2.6 | 4.0 | **9.6x** | 1.19x |
| 14 | 3.6 | 3.0 | 5.6x | 1.20x |
| 20 | 3.6 | 4.0 | 4.6x | 1.58x |
| 20 | 5.4 | 2.4 | 1.20x | 1.48x |
| 20 | 3.6 | 2.4 — now | 1.00x | 1.00x |
| 24 | 7.2 | 2.4 | 0.87x | 1.94x |
| 32 | 9.0 | 2.4 | 0.48x | 2.38x |

This is the one axis on which the floor's geometry is excellent: `wall³` is a cube law, and 4.0 mm
makes the panel nine times stiffer out of plane. If the complaint were "the side flexes when I grab
it", 14/2.6/4.0 would be the right answer. The complaint was a web snapping, and against that it is
the expensive way round.

Past about 26 mm cells the panel goes soft faster than the web gains, so the useful band is 20–26.

### What changed

Nothing in the defaults. Two more break-test corners, and a bigger window so coarse cells get a
real sample rather than one hexagon of frame:

- `bt_size` 64 -> **92**, `bt_h` 71 -> **84**.
- `freezer_bin_break_test_floorlike.stl` — 14 mm cells, 2.6 mm webs, 4.0 mm wall.
- `freezer_bin_break_test_coarse.stl` — 24 mm cells, 7.2 mm webs, 2.4 mm wall.
- `freezer_bin_break_test_print.3mf` is now those two plus `_hexside` — **112.9 g, 3 h 57 m**.
- `pack_plate.py --cols N` wraps the objects into a grid; three 92 mm corners do not fit in a row.

Snap all three in the frame they printed in. If `_coarse` outlives `_hexside`, the defaults should
go to `hex_af = 24`, `hex_web = 7.2`, `side_hex = true`: lighter and faster than the solid sides
shipping today, and twice the web.

## 2026-11-23 — decided: one honeycomb, the floor's, everywhere

Chosen from the numbers in the entry above. The walls now use the floor's cell and web in the
floor's thickness, and the side walls are perforated again.

| | was | now |
|---|---|---|
| `wall` | 2.4 | **4.0** |
| `hex_af` | 20.0 | **14.0** |
| `hex_web` | 3.6 | **2.6** |
| `side_hex` | `false` | **`true`** |

Sliced: **275.71 g, 9 h 33 m** against 283.48 g and 7 h 36 m — 8 g lighter, 1 h 57 m slower, and
open on all four sides.

This was taken against the recommendation in the previous entry, with the trade understood: it is
the weaker of the two candidates against the point load that actually broke a test print (184 N
per web against 301 N), and it buys that strength at 0.8 N per extra gram where the other direction
buys it at 10.7. What it does win, and wins by a distance, is every *other* measure — 1275 N across
the worst horizontal cut through 80 mm of side wall against 861 N, and 9.6x the out-of-plane panel
stiffness, because stiffness goes as `wall³`. The bin should feel considerably more solid in the
hand, and should resist a thumb somewhat less well than 24 mm cells with 7.2 mm webs would have.

### What else had to move

- **`side_margin` is now `cold_test ? 8 : 22`.** At 90 x 60 the cold-test bin's side panel is
  smaller than twice a 22 mm frame, so `offset(-22)` emptied it: the piece going into the freezer
  had solid sides, and was therefore testing a wall the real bin does not have. 8 mm restores a
  real field, and is also the pessimistic case — it is the frame the piece that snapped had.
- **The rim-joint render moved**, `[-106, 50, 141]` -> `[-106, 58, 141]`. The 14 mm floor grid put
  a hole row where the section used to cut solid material, which showed up as a dark stripe across
  the floor slab in `img/joint.png`.
- **The break-test plate is two corners now**, not three: the shipping geometry and the runner-up
  (24 / 7.2 / 2.4), at **77.63 g, 2 h 49 m**. `_hexside` and `_floorlike` are gone — one is no
  longer a configuration the bin can be in, and the other is the default.

### Re-measured at the new geometry, because the old figures no longer hold

| | Weight | Time |
|---|---|---|
| **default** | **275.71 g** | **9 h 33 m** |
| `side_hex = false` | 314.19 g | 8 h 37 m |
| `floor_hex = false` | 337.68 g | 9 h 10 m |
| `front_hex = true` | 268.47 g | 9 h 45 m |
| `side_margin = 8` | 255.40 g | 10 h 01 m |
| `side_margin = 35` | 292.06 g | 9 h 09 m |

Two of these run the opposite way to intuition, and for the same reason. Solid area is *faster*
than honeycomb at equal coverage, because a hole has an outline to trace and travel to reach;
this print is bound by travel, not by flow. So a wider frame is heavier and quicker, and
perforating the front lip saves 7 g while costing 12 minutes.

Not re-measured: the 0.6 nozzle figure in the README was taken on the 20 / 3.6 / 2.4 geometry and
is flagged as such. Its caveat has lapsed either way — a 0.62 mm line renders a 2.6 mm web in four
passes, so the web no longer needs retuning for the bigger nozzle.

### Still unvalidated

Nothing here has been printed. `stack_clear = 0.35`, the cold behaviour at -21 C, and whether a
184 N web is enough for a hand all remain open. `freezer_bin_break_test_print.3mf` settles the
last of those for 78 g.

## 2026-11-24 — the second break: the front corner, and a scoop instead of a step

The full-size bin broke again, at a layer mark just above the front lip, under **outward
pressure** — the one load case nothing had tested. The first break test is the *back* corner
pulled in Z; nothing printed so far had loaded the front corner outward.

### What the geometry was doing there

`top_wedge()` was one (y, z) profile extruded across the whole width, and `edge_pts()` was a
quarter ellipse whose tangent at `a = 0` is vertical:

```
dy/da = (slope_run - wall) * sin(a) -> 0   at a = 0
dz/da = (height - front_h) * cos(a) -> max
```

So the swept top edge left the lip going straight up. In the middle of the bin that is harmless —
there is nothing above the lip but air. At the two **front corners**, where the side wall still
has material above the lip, it landed on the lip's top face as a 90° inside corner.

Three separate things sat on that one layer:

- **A notch.** Printed root radius about 0.25 mm against a 4 mm wall, `r/t ≈ 0.06`. Handbook
  step-fillet curves put that at Kt ≈ 2–3, against about 1.2 for a generous radius. That figure
  is published, not measured here, and it is the only number in this entry that is not.
- **A section step.** Measured in the sliced G-code, extrusion per layer:

  | z | total | what changes |
  |---|---|---|
  | 47.00 | 3926 mm | steady |
  | 49.88 | 4743 mm | `Top surface 732`, `Bridge 96`, `Overhang wall 142` — the rail finishing |
  | 50.12 | 4246 mm | `Top surface 831`; inner wall 1492 → 1173 |
  | 50.36 | **3043 mm** | outer wall 1517 → 1193 |

  The front lip is 21% of the perimeter at that height — 200 mm of 892 — and all of it vanishes
  between one layer and the next. The closed ring becomes an open U in 0.24 mm.
- **The weak plane.** Both land on the same flat, full-width horizontal face, which is
  necessarily a single layer boundary. 20 MPa across the layers against 43 in plane.

### Three candidates, all of them measured

| | Change | Weight | Time | Solid cm³ | Notch | Step |
|---|---|---|---|---|---|---|
| as printed | — | 275.71 g | 9 h 33 m | 360.3 | no | no |
| A tangent sweep | `front_s` | 267.11 g | 9 h 06 m | 351.2 | **yes** | no |
| **B scooped lip** | `front_s`, `lip_rise = 18` | **274.46 g** | **9 h 24 m** | 362.3 | **yes** | **yes** |
| C B + corner fillets | … `corner_fill = 14` | 274.85 g | 9 h 27 m | 367.2 | **yes** | **yes** |

Weight and time are real slices on the project's own P2S profile; the solid volume is integrated
from the STL by signed-tetrahedron sum.

**None of them costs anything.** All three come out lighter and faster than the bin that broke.
A saves a real 8.6 g and half an hour, because the sheer vertical sliver above the lip — a thin
island the printer traces for 100 mm of height — goes away. B and C land within a gram and ten
minutes even though B puts 2 cm³ more solid material in the part and C another 4.9 on top: the
fillet is interior, so it prints mostly as sparse infill, and it merges two inner perimeters into
one. (The fillet STL is *smaller* than the plain one for the same reason.)

### Decided: B is the default, C is the test variable

A is a patch. It removes the corner for free, but the full-width discontinuity on a single layer
is untouched, and that is half the problem.

On C the first instinct was to hold it back until a test asked for it. At **0.39 g and three and
a half minutes** over B that argument does not survive contact with the numbers. What is left is
that one change at a time tells you more when it breaks — so B ships and C is the second half of
the break-test pair.

### How it is built

- **`front_s`** replaces the quarter ellipse with a smoothstep, `t²(3 − 2t)`: zero slope where it
  leaves the lip *and* zero slope where it meets the rim, so it has a corner at neither end. The
  old ellipse was smooth at the rim and sharp at the lip; flipping its parameterisation would
  only have moved the corner to the other end.
- **`lip_rise = 18`, `lip_rise_run = 60`** raise the lip's top edge toward each corner, on the
  same smoothstep, so there is no corner where the scoop leaves the flat middle either. The box
  now opens into a U over about 75 layers instead of one, and the corner is 36% deeper.
- **The cut is a surface, not a prism.** `top_wedge()` rebuilds the profile at `front_h + lift(x)`
  per station. The lifted profile is not a translation of the flat one — the sweep still has to
  land on the rim at `height` — and the region *above* the profile is not convex, so consecutive
  stations cannot be hulled. It is stepped instead: 64 stations over a 60 mm run with an 18 mm
  rise is **0.33 mm at the steepest point**, under one layer.
- **The rail has to climb with it.** Left at mid-span height, `lip_rail()` is trimmed by a wedge
  that has moved 18 mm up at the corner, and the bead ends in a sliver. It is rebuilt per station
  too, at 96 stations; over the 15 mm of y the rail occupies, lifting the `front_h` bead and
  rebuilding it at the local height are the same thing to well under a layer.
- **`corner_fill`** subtracts a quarter-round column from the *cavity* rather than adding one to
  the shell, so `top_wedge()` still trims it. At r = 14 it takes the wall on the corner diagonal
  from 4.0 mm to 8.1 — the outer face is 2.34 mm out from the sharp corner, the old inner face
  1.66 mm in, the filleted one 5.8 mm in.
- `side_panel()` still clips the honeycomb against the *unscooped* edge, so the solid margin near
  the corner is wider than `side_margin`, not narrower. Conservative, and left alone.

### The new test pieces

`freezer_bin_front_test_print.3mf` — **84.49 g, 3 h 00 m** — is the pair:
`freezer_bin_front_test.stl` as the bin ships and `freezer_bin_front_test_fillet.stl` with
`corner_fill = 14`. Each is the front corner, 92 × 92 × 104 mm (`fbt_size`, `fbt_h`), spanning the
floor and its fillet, the lip with its rail, the whole 60 mm of scoop, the swept edge where it
leaves the lip, and 90 mm of side wall including the start of the honeycomb — the entire load path
that failed. Hold the front lip, push the side wall outward. **Do not reorient them:** layer
direction is the whole experiment.

### What it cost

Reach, at the corners only. A stacked bin leaves a `height - front_h` = 100 mm opening into the
one below at mid-span, unchanged, but **82 mm** at the corners. `make check` still passes — the
stacking intersection is empty.

### Re-measured at the scooped geometry

| | Weight | Time |
|---|---|---|
| **default** | **274.46 g** | **9 h 24 m** |
| `side_hex = false` | 306.07 g | 8 h 38 m |
| `floor_hex = false` | 336.43 g | 9 h 01 m |
| `front_hex = true` | 267.12 g | 9 h 37 m |
| `side_margin = 8` | 254.80 g | 9 h 52 m |
| `side_margin = 35` | 289.13 g | 9 h 02 m |

The deltas barely move from the previous entry, as expected -- the scoop is a local change at the
front corners. `side_hex = false` is the one worth noting: it now costs 32 g and saves 46 minutes,
against 38 g and 57 minutes before, because the solid side it would print no longer has the
vertical sliver above the lip to trace.

### Still unvalidated

Nothing here has been printed. `stack_clear = 0.35`, the cold behaviour at -21 °C, whether a
184 N web is enough for a hand, and now whether the scoop is enough for an outward shove — and
whether the fillets earn their three and a half minutes.

## 2026-11-24 (later) — the corner fillet goes in all four corners

The fillet was built as half of a break-test pair for the front corner, and it was meant to stay
off until the pair said it earned its keep. Looked at, it is worth having everywhere on its own
account: a sharp inside corner is a stress riser wherever it is, and the bin had four of them
running its full height, not two.

`corner_fill = 14` is now the default and `corner_posts()` runs over `sx` and `sy` rather than
`sx` alone:

```
for (sx = [-1, 1], sy = [-1, 1])
    translate([sx * (width / 2 - wall - r), sy * (depth / 2 - wall - r), floor_t])
        difference() {
            translate([min(0, sx * r), min(0, sy * r), 0]) cube([r, r, h]);
            cylinder(h = h, r = r, $fn = 48);
        }
```

The `min(0, s * r)` on each axis is what makes the same expression place all four: it puts the
cube on the inboard side of the arc centre in whichever direction the corner lies.

### What it costs

| | Weight | Time | Solid cm³ |
|---|---|---|---|
| the bin that broke | 275.71 g | 9 h 33 m | 360.3 |
| scooped lip, no fillets | 274.46 g | 9 h 24 m | 362.3 |
| scooped lip, two front fillets | 274.85 g | 9 h 27 m | 367.2 |
| **scooped lip, four fillets — now** | **276.23 g** | **9 h 34 m** | **378.5** |

**16.1 cm³ more solid material than the scoop alone, for 1.77 g and ten minutes** — and the whole
change still lands within half a gram and one minute of the bin that broke. Most of the fillet is
interior, so it prints as sparse infill rather than as perimeters, and it merges two inner
perimeters into one at each corner.

The volume splits the way the trimming predicts: the front pair is cut back by `top_wedge` to
about 60 mm tall and the back pair runs 146 mm from the floor to the flange bore, so
2 x 2.4 + 2 x 5.65 = 16.1 cm³ against 16.13 measured.

### What it does not break

- `make check` still passes; the fillets are internal and nowhere near the stacking faces.
- The columns clear both honeycombs. `side_panel` is inset `side_margin` = 22 from
  `y_front + corner_r`, so the side field runs from y = -93 to 93 while the columns live at
  |y| = 105 to 119. `back_panel` is inset `hex_margin` = 8 from |x| = 92, so the back field stops
  at |x| = 84 against columns at 82 to 96 -- a 2 mm overlap on paper, but the grid's open/close
  drops any part-cell that close to an edge, so nothing is punched through them. Rendered and
  checked rather than assumed.
- The floor honeycomb is clipped to `footprint(-wall - floor_margin)`, 14 mm in from the outer
  face, and the columns start at z = `floor_t`. They do not meet.

### The break-test pair flips round

`freezer_bin_front_test.stl` is now the bin as it ships, fillet and all, and
`freezer_bin_front_test_plain.stl` is `corner_fill = 0` -- which is what the bin had when it broke
there. Same plate, same 84.49 g and 3 h 00 m, same instruction: hold the lip, push the side wall
outward, do not reorient. The fillet is in the shipping geometry on the strength of costing
almost nothing, not on the strength of a measurement. This pair is the measurement.

### Re-measured at the four-fillet baseline

| | Weight | Time |
|---|---|---|
| **default** | **276.23 g** | **9 h 34 m** |
| `corner_fill = 0` | 274.46 g | 9 h 24 m |
| `side_hex = false` | 307.84 g | 8 h 48 m |
| `floor_hex = false` | 338.19 g | 9 h 12 m |
| `front_hex = true` | 268.97 g | 9 h 46 m |
| `side_margin = 8` | 256.81 g | 9 h 58 m |
| `side_margin = 35` | 290.90 g | 9 h 12 m |

Print plates, all re-sliced: `freezer_bin_print.3mf` 276.23 g / 9 h 34 m,
`freezer_bin_front_test_print.3mf` 84.49 g / 3 h 00 m, `freezer_bin_break_test_print.3mf`
78.19 g / 2 h 51 m (the back corner picked up a fillet too), `freezer_bin_cold_test_print.3mf`
84.85 g / 2 h 56 m.

## 2026-11-24 (later still) — the mini: two on one plate, printed on its back

The ask was to print two bins at a time. Two full-size bins cannot share a plate: one is
204.7 x 251.35 on a bed of 256 x 256, so there is no packing of two. Halving the footprint is the
only way, and the question is which way to halve.

The proposal that came back was better than either of mine: lay the bin on its **back**. Then the
bed footprint is `width x (height + collar_h)` and the depth becomes the print's Z, so **height**
is what buys plate room -- and height is the dimension this design cares least about. Depth, the
whole reason the project exists, survives untouched.

### What two-up is actually worth

Measured first, before building anything, on the project's own P2S profile with supports off:

| | Weight | Time | Layers |
|---|---|---|---|
| the full-size bin, flat -- what ships | 276.23 g | 9 h 34 m | 650 |
| one mini, flat on its floor | 236.01 g | 7 h 47 m | 492 |
| one mini, on its back | 239.19 g | 8 h 46 m | 1038 |
| **two minis, on their backs, one plate** | **478.29 g** | **17 h 16 m** | 1038 |

Two on a plate saves **16 minutes and 0.09 g** against the same two printed one after the other.
That is not a disappointing result, it is the expected one: FDM time tracks material deposited, so
a 2-up plate batches two jobs rather than speeding either up. The gain is one print to start and
one bed to clear. It was worth saying out loud before spending a day of printer time on it.

The height ceiling is arithmetic, not taste: two bins need `2 * (height + collar_h) + 10 <= 246`,
where the 10 is the gap pack_plate leaves, which gives **height <= 112**. The first attempt at 118
was rejected by pack_plate for exactly that reason -- the footprint is `height + collar_h`, not
`height`, and the flange is easy to forget.

### What the orientation buys, which is the real prize

Both full-size failures were horizontal layer marks on a full-width flat face. On its back the bin
has no horizontal layer planes at all: they run parallel to the back wall. The
front-lip-to-side-wall junction that broke twice becomes continuous in-plane material, 43 MPa
against 20. That costs 1 hour and 3.2 g a bin, and it does not need the 2-up -- one mini on its
back is 204.7 x 118 on the bed.

Against that, the floor's 110 mm cantilever over the opening is in-plane bending today and becomes
across-layers. That is the one thing the trade makes worse, and it is untested. Stiffness is far
less anisotropic than strength, so the 1.4 mm sag figure should hold; the margin against breaking
does not.

### The front lip had to be raked

Lying on its back, the lip's inner face is a horizontal roof: 192 x 46 mm of it, 247 mm up.
Supporting that from the bed is a ~2100 cm3 envelope -- more than the bin weighs -- so it had to
become self-supporting instead. The limit is 45 degrees from the floor, where the material gained
per layer exactly equals the layer height; `front_ramp = 42` leaves margin.

**The first attempt was wrong and the measurement caught it.** I built the rake as a 4 mm plate
around the triangle rather than a solid wedge, reasoning that a band down the lip's inner face and
along the floor would be redundant material. The material is redundant; the *face* is not. A plate
leaves the triangle's inside as a void, and the lip's own inner face is still that void's ceiling
-- still a flat roof, just a smaller one. Downward-facing facet area at z = 242 on the
print-orientation mesh: 25.8 cm2 still there. The wedge has to fill.

Filling costs much less than its 81 cm3 of model volume suggests, because a solid region prints as
perimeters and sparse infill, not as solid filament -- the same reason the four corner fillets
bought 16.13 cm3 for 1.77 g. It also deletes two surfaces, the lip's inner face and the strip of
floor under the wedge, and adds one, the rake.

`front_h` drops to 30 on a mini and `lip_rise` to 0. The scoop existed to spread a section step
across a horizontal layer boundary; there is no such boundary here, so it has no job to do, and
leaving it on would have made the rake a swept surface instead of a prism for nothing. `front_s`
stays on: the notch it removes is a stress riser in any orientation.

### The back flange had to go flush

The flange grows `stack_clear + collar_t` = 2.35 mm outward all round, which at the back is 2.35 mm
proud of the one face the bin has to lie on. Measured on the full-size bin: the extreme +y is the
flange, 11.06 cm2 in a 204.7 x 6 mm ribbon, while the back wall proper is 135.48 cm2 sitting
2.35 mm inboard. The part would balance on the ribbon.

The fix is to shift the whole flange forward by its own growth rather than reshape it. Its back
face then lands flush at `depth/2`, its inner face comes in to `depth/2 - collar_t`, and the bin
above is relieved by a 2.35 x 6.35 mm rebate at the foot of its back wall. Shifting rather than
reshaping keeps the side flanges exactly as they were -- they grow in X, which is not the bed plane
-- and keeps the flare from stepping the back wall inward on its way up, which a naive shift of
`collar_solid` alone would have done.

Bed contact after the change: **105.90 cm2** at z = 0, the back wall less the rebate strip and less
the honeycomb. `make check` grew a `check-mini` so the reshaped joint is re-proved mechanically
rather than argued; both pass.

### The honeycomb needed a quarter turn, but only half of it

The hex orientation was chosen so that each hole's roof is a short flat that bridges, reasoned
against a build direction of +z. On a mini the build direction is the bin's -y, so every hole meets
the layers a quarter turn from how it was argued. Measured as downward-facing facet area past 45
degrees on the print-orientation mesh:

| | past 45 |
|---|---|
| `side_turn` 90, `floor_turn` 90 -- leave both alone | 136.68 cm2 |
| `side_turn` 0, `floor_turn` 0 | 165.72 cm2 |
| `side_turn` 90, `floor_turn` 0 | 176.82 cm2 |
| **`side_turn` 0, `floor_turn` 90** | **125.58 cm2** |

The side walls want the turn and the floor does not, which is what the reasoning predicts once it
is stated carefully: the side panel is drawn in (y, z), so its good axis moves when the build
direction moves from z to y, while the floor is drawn in (x, y) where y was already its second
axis. Guessing had it backwards for the floor; the four-way measurement settled it.

`hex_grid` now takes a `turn` and is generated square (`max(w, h)` both ways) so either turn still
covers the panel. The grid is clipped to the panel regardless, so this only ever generates hexes
that were going to be thrown away, and the full-size bin's STL is byte-identical across the change.

### Is 125.58 cm2 acceptable?

The right comparison is the full-size bin in its own orientation, which prints fine: **85.64 cm2**.
The kinds of overhang are the same -- short hex-roof bridges, which is what the design already
accepts -- there are just more of them, because the floor's holes stop being vertical bores and
become tunnels. The one genuinely new item is the rebate step: 11.8 cm2 of flat roof 2.35 mm above
the bed, spanning 6.35 mm, anchored along one edge. It will droop a little, at the bottom of the
back wall where nothing sees it.

### One inconsistency found on the way

With `lip_rise = 0` the grab rail was not clipped to the body: `lip_rail()` only ever stayed inside
`width/2` because the stationed branch's loop stops there, and the flat branch had no such clip.
The mini came out 204.7 wide over the flange but **206** over the rail, so the rail stood 0.65 mm
proud of the flange and two stacked bins were no longer flush down the side. Clipped in the flat
branch too. This never affected a shipping configuration -- the bin runs `lip_rise = 18` and the
cold test 8 -- but a mini is the first `lip_rise = 0` part the project builds.

### Still unprinted

All of it. The orientation argument is sound and the geometry is measured, but whether a 249 mm
tall thin-walled U prints cleanly, and whether the floor's cantilever survives being turned into
the weak direction, are both open. The front break test on the plate tests the *flat* bin's
corner, and a mini does not have that failure mode in the same form.

## 2026-11-24 (later still) — the back panel stops having a frame of its own

Looking at `img/bin.png`, the back wall's hexagons read as larger than the side walls'. They are
not. Both panels call `hex_grid` with `hex_af = 14.0` and `hex_web = 2.6`, both at `turn = 90`,
so the cell, the web and the pitch were already identical. Measured rather than assumed: two
orthographic renders, one square on to the back wall and one square on to a side, same camera
distance, gave a hole-centre pitch of 56.5 px and 55.3 px. Same hexagon.

What differed was the frame around it.

| | side panel | back panel |
|---|---|---|
| margin | `side_margin` = 22 | `hex_margin` = 8 |
| field, bottom | z = 41 | z = 27 |
| field, top | z = 128 | z = 142 |
| field, in from the corner | 26 mm | 16 mm |

So the back field ran 14 mm lower, 14 mm higher and 10 mm closer to the corner than the side
field it meets there — two extra rows and a wider span. A bigger field of identical holes reads
as bigger holes, and at the corner nothing lined up at all.

### The change

`hex_margin` is deleted. In its place, defined *after* `side_margin` so it does not evaluate to
`undef`:

```
back_margin = side_margin;
back_turn   = side_turn;
```

`back_panel()` insets by `back_margin`, and `hex_cuts()` passes `turn = back_turn`. One number
now sets the frame on all three walls, so the top line, the bottom line and the gap at the
corner are common to them.

`back_turn` only bites on a mini. A mini prints on its back, so the side panels take a quarter
turn — `side_turn = 0`, the best of the four orientations measured on 2026-11-24 at 125.58 cm2
of past-45 facet area — while the back kept the flat bin's `90`. It was the only wall of the
three facing a different way. Following the side costs nothing there: the mini's back wall is
the first layer, its holes bore straight up the build direction, and the overhang argument never
reached it. On the full-size bin both are 90 either way, so this line changes nothing.

### What it costs

| | Weight | Time | Solid cm3 |
|---|---|---|---|
| `back_margin = 8` — the back's own frame | 276.23 g | 9 h 34 m | 378.5 |
| **`back_margin = side_margin` — now** | **283.53 g** | **9 h 20 m** | **398.6** |

**7.30 g, and fourteen minutes back.** The same effect the side frame showed on 2026-11-23, and
for the same reason: the band that fills in was honeycomb, and honeycomb is almost all perimeter.
Replacing it with solid wall adds 20.1 cm3 that the slicer mostly fills as sparse infill, and
removes about 60 hole outlines it had been tracing on every layer through the field. This print
is bound by travel, not by flow.

`back_margin = 8` reproducing 276.23 g and 9 h 34 m to the gram and the minute is also the proof
that nothing else moved: that is exactly the bin measured earlier today.

### Everything re-measured at the new baseline

| | Weight | Time |
|---|---|---|
| **default** | **283.53 g** | **9 h 20 m** |
| `back_margin = 8` | 276.23 g | 9 h 34 m |
| `corner_fill = 0` | 281.90 g | 9 h 08 m |
| `side_hex = false` | 315.12 g | 8 h 34 m |
| `floor_hex = false` | 345.49 g | 8 h 58 m |
| `front_hex = true` | 276.31 g | 9 h 32 m |
| `side_margin = 8` | 256.81 g | 9 h 58 m |
| `side_margin = 35` | 303.90 g | 8 h 48 m |

`side_margin` now moves the back panel with it, which is why 8 and 35 are further apart than they
were.

Plates: `freezer_bin_print.3mf` 283.53 g / 9 h 20 m, `freezer_bin_mini_print.3mf` 494.28 g /
17 h 11 m, `freezer_bin_front_test_print.3mf` 84.49 g / 2 h 59 m,
`freezer_bin_break_test_print.3mf` 81.64 g / 2 h 46 m, `freezer_bin_cold_test_print.3mf`
84.85 g / 2 h 56 m — the cold test unchanged to the gram, as it must be, since at `cold_test`
`side_margin` is 8 and the back was already following that number by coincidence.

The mini re-measured: one on its back 247.19 g / 8 h 43 m, one flat on its floor 242.34 g /
7 h 39 m, two on a plate 494.28 g / 17 h 11 m — still 15 minutes and a tenth of a gram for
going two-up.

### Two notes on what this does not fix

The **row phase** at the corner is still whatever the lattice gives. Each grid is centred on its
own panel, the columns alternate by half a pitch, and the two panels are different widths, so
which parity lands against the corner is incidental. The frames line up exactly; the holes
inside them fall where the lattice puts them.

The **floor** keeps `floor_turn = 90` on a mini while the walls are at 0, so it is now the one
panel facing a different way. That was measured as the right call for overhang (the floor is
drawn in (x, y), where y was already its second axis) and it is left alone.

### A side effect worth recording

The corner-fill columns and the back honeycomb no longer meet. The note of 2026-11-24 had
`back_panel` inset 8 mm from |x| = 92, stopping the field at |x| = 84 against columns at 82 to
96 — a 2 mm overlap on paper, saved only by the grid's open/close dropping the part-cell that
close to an edge. At 22 mm the field stops at |x| = 70, so there is 12 mm of clear solid wall
between the honeycomb and the fillet, and the argument no longer rests on the open.

## 2026-11-24 (later again) — the mouth becomes one curve

Asked to make the front opening feel modern, IKEA-like. The honest reading of that: every
open-front bin in that world has a top edge that is one continuous curve into a dipped centre,
soft, no flat anywhere, nothing fussy. This one had a flat across the middle two-thirds with the
corner sweep bolted on outside it, which reads as a box that needed a fix rather than a shape
anyone drew.

### The change

`lip_rise_run` goes from 60 to `width / 2`, so there is no flat middle left for the curve to
start from, and a new `lip_dip = 8` takes the middle of the edge below `front_h`:

```
function lift(x) =
    !scoop_on() ? 0 :
    let (run = max(1, min(lip_rise_run, width / 2)),
         x0  = width / 2 - run,
         t   = min(1, max(0, (abs(x) - x0) / run)))
    lip_sweep() * t * t * (3 - 2 * t) - lip_dip;
```

One smoothstep from `-lip_dip` at the centreline to `+lip_rise` at the corner, zero slope at both
ends, so there is a corner at neither. The edge runs 42 at the centre, through 50 where it used
to sit flat, to 68 at the corners. Echoed back from the three variants: full 42/68, cold 22/33,
mini flat at 30 (its scoop stays off, as before -- on a mini the lip's inner face is a ramp and
the scoop would make it a swept surface for nothing).

### Three things had to follow

**The station count.** The swept cut is a stepped surface, not a smooth one, and the step between
consecutive stations is `1.5 * lip_sweep() / n` whatever the run, since 1.5 is the peak slope of
a smoothstep. The run therefore does not enter it and the old hard-coded 64 was only ever right
for one sweep. It is derived now:

```
function lip_n(target = 0.2) = max(32, ceil(1.5 * lip_sweep() / target));
```

At 8 + 18 that is 195 stations and a 0.200 mm step -- one layer. The 64 stations it replaces gave
0.42, two layers, on a sweep of 18. The cold test lands at 83 stations and 0.199. Render cost of
going from 64 + 96 slabs to 195 + 195: the bin builds in 1.4 s.

**The centre slab.** `top_wedge()` and `lip_rail()` both lay a thin slab across the middle before
stationing outward from `x0`. That slab was built at `front_h`. With a dip, `front_h` and
`front_h + lift(0)` differ by 8 mm, and building it at `front_h` leaves a 0.02 mm fin standing
8 mm proud on the centreline. Both now use `lift(0)`.

**The label pocket.** It sat at z = 24 with `label_h` 30, so its top was 39, and the rail's
underside at mid-span was 41. Drop the lip 8 mm and the rail's underside comes down to 33 -- the
pocket would have been cut straight through it. Rather than retype a number that the next change
to `lip_dip` would break again, the top is pinned and the centre follows:

```
label_top = front_h - lip_dip - rail_h - 2;
label_z   = label_top - label_h / 2;
```

Checked on all three: full 9..31 against a rail base of 33, mini 5..19 against 21, cold 3..11
against 13. Two millimetres of clear lip in each. While it was moving, `label_w`/`label_h` went
from 40 x 30 to 60 x 22 -- a strip rather than a near-square, which sits better under the curve
and is closer to the proportions of a label anyone would print. That part is taste, not
necessity, and it is two numbers to put back.

### What it costs

| | Weight | Time | Solid cm3 |
|---|---|---|---|
| flat middle, 60 mm run -- what it replaces | 283.43 g | 9 h 20 m | 398.5 |
| the curve carried to the centreline, no dip | 285.26 g | 9 h 24 m | 401.5 |
| **dipped 8 mm -- now** | **283.30 g** | **9 h 24 m** | **398.3** |

Killing the flat costs 1.83 g, because more of the lip ends up raised. The dip hands all of it
back and 0.13 g more. Net against the lip it replaces: **0.13 g lighter, four minutes slower.**

The four minutes are the finer staircase, not the shape -- 195 stations against 64 leaves the
slicer more distinct Z transitions to resolve along the swept edge.

### What it costs that is not filament

Measured on the cavity, not estimated: 6.64 L to the rim either way, but the volume below the
lowest point of the lip goes from **2.09 L to 1.73 L**. That is the real price of the dip, and
it is the one a user would notice -- loose round things sit 8 mm closer to getting out. What it
buys is 8 mm of reach at mid-span, 100 mm of opening to 108, corners unchanged at 82.

### Re-measured at the new baseline

| | Weight | Time |
|---|---|---|
| **default** | **283.30 g** | **9 h 24 m** |
| `lip_dip = 0` | 285.26 g | 9 h 24 m |
| `back_margin = 8` | 276.00 g | 9 h 38 m |
| `corner_fill = 0` | 281.66 g | 9 h 11 m |
| `side_hex = false` | 314.90 g | 8 h 38 m |
| `floor_hex = false` | 345.27 g | 9 h 01 m |
| `front_hex = true` | 275.98 g | 9 h 32 m |
| `side_margin = 8` | 256.58 g | 10 h 01 m |
| `side_margin = 35` | 303.67 g | 8 h 51 m |

Plates: `freezer_bin_print.3mf` 283.30 g / 9 h 24 m, `freezer_bin_mini_print.3mf` 493.73 g /
17 h 06 m, `freezer_bin_front_test_print.3mf` 84.62 g / 3 h 01 m,
`freezer_bin_break_test_print.3mf` 81.64 g / 2 h 46 m (unchanged to the gram -- it is a back
corner and has no lip in it), `freezer_bin_cold_test_print.3mf` 84.98 g / 2 h 58 m.

The mini moved by 0.55 g on the pair despite having no dip at all: that is the label pocket
changing shape, nothing else.

`make check` passes for the bin and the mini. New view `mouth` in `render.scad`, an orthographic
front elevation, because it is the only view in which the top edge shows its own shape rather
than a curve in perspective -- and `--viewall` is wrong for it, since from the front the bounding
sphere is set by the 246 mm depth being looked straight down.

### Still open

Whether 8 mm is the right dip is a judgement, not a measurement. It is one number. The argument
for less is the 0.36 L; the argument for more is that the curve gets stronger the deeper it goes,
up to the point where the label pocket runs out of lip to sit in -- at `lip_dip` 8 there is 9 mm
of clear lip below the pocket, so there is room for perhaps 6 mm more before that binds.

## 2026-11-25 — four hole shapes, and the hexagon loses

The hexagon had been in the bin since the first version and had never been compared with
anything. It is now, on four candidates, every one of them holding the **2.6 mm web and the
4.0 mm wall** so that metric ① -- the force to part one web in Z -- is 184 N in all of them and
drops out. What varies is only the shape of the hole.

`wall_pattern` picks one of `hex`, `diamond`, `round`, `slot`, on every panel and the floor.
They share the same pitch (`hex_af + hex_web`) and the same web, so they are comparable by
construction:

- **hex** -- flat-top hexagons on a triangular lattice. The original.
- **diamond** -- squares on a square lattice with the grid turned a further 45 degrees, so every
  edge of every hole stands at exactly 45 degrees and no hole has a roof to bridge.
- **round** -- circles on the hexagons' lattice. A circle cannot reach the corners of its cell,
  so at equal pitch it is the least open.
- **slot** -- vertical slots `slot_cells` pitches long with semicircular ends. Built long along
  local x, because the walls' `turn = 90` sends local x to the sketch's vertical.

### Measured

| Hole | Cell | Open | Worst cut | N / 80 mm | Weight | Time | Past 50 deg |
|---|---|---|---|---|---|---|---|
| hex | 14.0 | 70.4% | 20.5% | 1163 | 283.30 g | 9 h 24 m | 53.3 cm2 |
| diamond | 14.0 | 70.1% | 22.1% | 1253 | 290.14 g | 9 h 42 m | 20.9 cm2 |
| diamond | 15.0 | 71.6% | 21.3% | 1207 | 284.43 g | 9 h 18 m | 24.2 cm2 |
| **diamond** | **16.0** | **72.9%** | **20.6%** | **1166** | **279.45 g** | **9 h 09 m** | **24.0 cm2** |
| round | 14.0 | 63.8% | 22.3% | 1262 | 299.52 g | 10 h 01 m | 69.6 cm2 |
| slot | 12.0 | 72.5% | 17.8% | 1009 | 276.13 g | 8 h 48 m | 32.2 cm2 |
| slot | 14.0 | 74.9% | 15.7% | 887 | 268.99 g | 8 h 20 m | 28.4 cm2 |

Diamond at a 16 mm cell beats the hexagon on every column there: 3.9 g lighter, 15 minutes
faster, 2.5 points more open, the same material across the worst cut, and less than half the
unsupported overhang.

### How it was measured, which matters more than usual here

**Open area and worst cut** come from the exact polygons OpenSCAD exports for `part =
"pattern_region"` -- a 332 mm square, 20 pitches, of the real `cell_grid`, opened exactly as the
bin opens it. Area by shoelace, and each row's solid length by a nonzero-winding scanline at
0.05 mm. Nothing is rasterised and the lattice maths is not re-derived anywhere, so these numbers
cannot drift from the geometry that ships.

**Past 50 degrees, not 45.** The first run of this scored the diamond at 106.62 cm2 past 45,
worse than the hexagon's 72.58, which is the opposite of what the shape is for. Of that, 85.71
was in the 45-50 bucket: the diamond's edges sit exactly on the threshold by construction, and
floating point puts them on either side of it. Measured past 50, where a slicer actually
struggles, the diamond has 20.9 cm2 against the hexagon's 53.3. The threshold facets are
excluded from the table above for every pattern, not just the diamond.

| | 45-50 (at the line) | past 50 | of which flat roofs |
|---|---|---|---|
| hex 14 | 19.3 cm2 | 53.3 cm2 | 40.5 cm2 |
| diamond 16 | 87.7 cm2 | 24.0 cm2 | 12.3 cm2 |
| round 14 | 10.7 cm2 | 69.6 cm2 | 7.7 cm2 |
| slot 12 | 8.9 cm2 | 32.2 cm2 | 9.7 cm2 |

The hexagon's 40.5 cm2 of flat roof is the flat top of every hole, which is exactly the thing the
2026-11-21 entry chose flat-top orientation to keep *short* rather than to remove.

### A correction, and a second one the other way

Validating the scanline against the hexagon turned up a discrepancy with a published number.
`README.md` has quoted **1275 N** for the worst horizontal cut since 2026-11-23, which is 22.5%
of the section. The worst row of a real flat-top hex lattice holds **20.5%**; deriving it by hand
for an ideal lattice gives 20.9%, and the remaining 0.4 is corner rounding from the open/close.
So the honest figure for the bin that has been shipping is **1163 N**, about 9% below what was
written down.

Re-measuring the whole column on the same basis moved a second row the *other* way: 24 / 7.2 /
2.4 was published at 861 N and is really **1038 N**. The coarse option was undersold, not
oversold. It still loses the decision -- 1038 against 1163, and 0.87x the out-of-plane stiffness
against 9.6x -- so nothing already chosen changes, but the column is worth trusting now.

| hole / cell / web / wall | (1) one web | (2) panel, was | (2) panel, measured |
|---|---|---|---|
| hex 20 / 3.6 / 2.4 | 153 N | 714 N | 679 N |
| hex 14 / 2.6 / 4.0 | 184 N | 1275 N | 1163 N |
| hex 24 / 7.2 / 2.4 | 306 N | 861 N | 1038 N |
| diamond 16 / 2.6 / 4.0 | 184 N | -- | 1166 N |

(1) also moved by a couple of newtons in two rows: it is `web * wall * 20 MPa * 0.885`, and the
published 155 and 301 were rounded from a slightly different arithmetic. 153 and 306 are what
that expression gives.

### What this costs, and it is not nothing

**Out-of-plane stiffness, metric (3), drops from 9.6x to 6.8x.** That is a real loss and it is
worth being plain about: `web * wall^3 / pitch^3` is a cube law in the pitch as well as the wall,
and going from a 14 mm cell to a 16 mm one gives up 29% of the panel's stiffness out of plane.
It is the bigger cell that costs it, not the diamond -- a diamond on the old 14 mm cell measures
9.6x like the hexagon, and on a 15 mm cell 8.1x.

This was not in the table the choice was made from, and it should have been. The decision stands
as taken, but the fallback is one parameter: `hex_af = 15` gives back most of the stiffness
(8.1x) and 44 N of panel strength for 1.1 g and nine minutes.

| cell | (3) stiffness | (2) panel | Weight | Time |
|---|---|---|---|---|
| hex 14 | 9.6x | 1163 N | 283.30 g | 9 h 24 m |
| diamond 14 | 9.6x | 1253 N | 290.14 g | 9 h 42 m |
| diamond 15 | 8.1x | 1207 N | 284.43 g | 9 h 18 m |
| **diamond 16 -- shipping** | **6.8x** | **1166 N** | **279.45 g** | **9 h 09 m** |

### The mini goes the other way on time

The full-size bin got 15 minutes quicker. The mini pair went from 17 h 06 m to **17 h 44 m** --
38 minutes *slower* -- while getting 2.9 g lighter. Chased rather than assumed, because the
mini's whole orientation argument is built on overhang:

- Its unsupported area **halved**, 100.5 cm2 to 50.4, and its flat roofs went 72.9 to 24.4. So
  the extra time is not overhang; `Overhang wall` extrusion actually fell from 18.8 m to 8.7 m.
- Total extruded path is 14 m *shorter*, 4587 m to 4573 m. So it is not extra material either.
- What moved is the mix: **+87 m of internal solid infill**, with top surface, bridge and
  floating vertical shell all down. Average feed over the whole plate drops from 74.5 mm/s to
  71.6 -- about 4%, which is the 38 minutes.

Shorter segments on a 1038-layer print are acceleration-bound rather than flow-bound, which is
the same effect the solid-area measurements have shown throughout this project, running in the
unhelpful direction this time. Accepted: it is 3.7% on a batch print that was always going to be
left overnight, and the mini gets the halved overhang in exchange.

### What else had to move

- `hex_af` and `floor_hex_af` 14.0 -> **16.0**. The name still says `hex`; it means the cell in
  all four patterns -- the hexagon's across-flats, the diamond's side, the circle's diameter, the
  slot's width -- and renaming it would churn the Makefile, both READMEs and every entry above
  for no geometric gain.
- `freezer_bin_break_test_coarse.stl` and `img/break_test_coarse.png` are **pinned to
  `wall_pattern = "hex"`**. That piece is the cell-size alternative the 2026-11-23 entry weighed
  and did not take; letting it follow `wall_pattern` would quietly turn a one-variable comparison
  into a two-variable one.
- New part `pattern_region` (2D) and `pattern_plate` (3D), which exist only to be measured.

### Re-measured at the diamond baseline

| | Weight | Time |
|---|---|---|
| **default** | **279.45 g** | **9 h 09 m** |
| `wall_pattern = "hex"`, `hex_af = 14` | 283.30 g | 9 h 24 m |
| `hex_af = 15` | 284.43 g | 9 h 18 m |
| `corner_fill = 0` | 277.83 g | 8 h 56 m |
| `back_margin = 8` | 271.35 g | 9 h 24 m |
| `side_hex = false` | 311.20 g | 8 h 14 m |
| `floor_hex = false` | 344.40 g | 9 h 11 m |
| `front_hex = true` | 271.75 g | 9 h 20 m |
| `side_margin = 8` | 251.87 g | 9 h 53 m |
| `side_margin = 35` | 300.11 g | 8 h 34 m |

`floor_hex = false` is worth a second look: a solid floor is now 65 g heavier **and two minutes
slower**. It used to save 23 minutes. Bigger cells mean fewer hole outlines to trace, so the
honeycomb's travel penalty has shrunk to the point where perforating the floor is free.

Plates: `freezer_bin_print.3mf` 279.45 g / 9 h 09 m, `freezer_bin_mini_print.3mf` 490.84 g /
17 h 44 m, `freezer_bin_front_test_print.3mf` 83.98 g / 2 h 55 m,
`freezer_bin_break_test_print.3mf` 81.20 g / 2 h 41 m, `freezer_bin_cold_test_print.3mf`
84.22 g / 2 h 56 m. Solid volume 392.90 cm3 for the bin, 379.74 for the mini. `make check`
passes for both.

## 2026-11-25 (later) — round holes, graded and faded

Taken on looks, with the cost measured first. The bin's walls were an even field of 16 mm
diamonds; they are now round holes that tighten toward the foot of each wall and shrink to
nothing where they meet the frame.

### Round is not the weaker shape

Worth settling, because it is the obvious thing to assume. Measured at matched cell sizes, off
the same scanline rig as the hole-shape trial:

| at the same cell | open | worst cut | (2) panel |
|---|---|---|---|
| diamond 16 | 72.9% | 20.6% | 1166 N |
| round 16 | 66.5% | 19.8% | 1122 N |
| diamond 14 | 70.1% | 22.1% | 1253 N |
| round 14 | 63.8% | 22.3% | 1262 N |

Plus or minus 4%, and which shape leads depends on the cell size. Metrics (1) and (3) cannot
distinguish them at all: both are functions of web, wall and pitch, and hole shape does not
enter either. (2) is the only column where shape shows up.

What round actually wastes is placement. At a 16 mm cell it carries 33.5% solid against the
diamond's 27.1%, and finds only 19.8% of it on the worst row against 20.6% -- so the diamond
delivers 76% of its average material to the critical row and round manages 59%. A circle cannot
reach the corners of its lattice cell, so the surplus piles into gussets a horizontal cut never
crosses, while the diamond's 45-degree lattice guarantees every horizontal line meets ligament.

### What the overhang costs, corrected

An earlier draft of the comparison page said round made you "pay again in overhang". That was
wrong and the slicer says so:

| | total path | overhang wall | minutes | m per min |
|---|---|---|---|---|
| diamond | 2768 m | 1.2 m | 520.3 | 5.32 |
| hex | 2812 m | 3.1 m | 528.3 | 5.32 |
| round | 2897 m | 3.9 m | 536.4 | 5.40 |

Round's extra 16 minutes is its extra 129 m of path and nothing else -- +4.7% material for +3.1%
time, so it is running marginally *faster* per metre than the diamond. The slicer classes 1.2 m
against 3.9 m as overhang wall, a rounding error on a 2.8 km path. There is no speed penalty.

So the 37.4 cm2 past 50 degrees buys a cosmetic problem, not an economic one: drooped, stringy
undersides to the hole roofs where each circle's crown goes over. On a part whose visual identity
is the field, that is still worth knowing, but it is a surface-finish cost and was reported as a
second bill. Corrected on the page and here.

### Grading and fading

One mechanism: a scale factor applied per hole by where it sits, never above 1.

- `grade_lo = 0.78` -- holes tighten toward the foot of each wall, where a side panel's bending
  moment is highest.
- `fade_run` -- holes shrink to nothing as they approach the frame, so the field runs out rather
  than being clipped into half-cells.

Because the factor is never above 1, every hole is a concentric shrink of the one the even grid
would have placed; the solid material on every horizontal row is therefore >= the uniform case
and (2) cannot fall below the plain field's 1122 N. That follows from the function, not from a
slice, and is labelled that way wherever it appears.

| | Weight | Time |
|---|---|---|
| plain round, even grid | 295.63 g | 9 h 26 m |
| graded only | 305.32 g | 9 h 20 m |
| faded only | 304.63 g | 9 h 02 m |
| **both -- now** | **313.06 g** | **8 h 57 m** |

17.4 g, and 29 minutes back. The weight is the fade turning a ring of holes next to the frame
into solid wall; the time goes the other way because solid wall has no outlines to trace.

### Three things that had to be handled

**`fade_run` is a share of the field, not millimetres.** Fixed at 16 mm it ate 32 mm off a field
and the mini's is only 49 mm tall, which left it a ribbon of holes. It is now
`0.18 * (height - side_margin - (floor_t + hex_base + side_margin))`: 15.7 mm on the full bin's
87 mm field, 8.8 on the mini's 49.

**The cold-test piece opts out of both.** Its field is 35 mm tall, so any useful fade closes it
almost completely -- the first attempt left five holes in the back panel and the piece going into
the freezer would have been testing a solid wall the real bin does not have. Same reasoning as
`side_margin` narrowing to 8 there on 2026-11-23: grading and fading only ever ADD material, and
a test piece wants the pessimistic case.

**The front lip opts out too, and this one was a real bug.** `grade_lo` and `fade_run` are
written against the side field, which starts at `floor_t + hex_base + side_margin` = 41. The
whole front lip lives below that, so every hole in it faded to zero and `front_hex = true`
silently did nothing -- it sliced to 313.06 g, identical to the default, which is how it was
caught. `perforation()` now takes `style`, and the lip and the floor both pass `false`.

### Re-measured at the round baseline

| | Weight | Time |
|---|---|---|
| **default** | **313.06 g** | **8 h 57 m** |
| `wall_pattern = "diamond"` | 299.06 g | 8 h 40 m |
| `grade_lo = 1` | 304.63 g | 9 h 02 m |
| `fade_run = 0` | 305.32 g | 9 h 20 m |
| plain round, neither | 295.63 g | 9 h 26 m |
| `corner_fill = 0` | 311.42 g | 8 h 44 m |
| `side_hex = false` | 328.08 g | 8 h 15 m |
| `floor_hex = false` | 369.33 g | 8 h 48 m |
| `front_hex = true` | 306.22 g | 9 h 08 m |
| `side_margin = 8` | 300.65 g | 9 h 39 m |
| `side_margin = 35` | 321.40 g | 8 h 29 m |

Plates: `freezer_bin_print.3mf` 313.06 g / 8 h 57 m, `freezer_bin_mini_print.3mf` 535.06 g /
16 h 52 m, `freezer_bin_front_test_print.3mf` 87.85 g / 2 h 53 m,
`freezer_bin_break_test_print.3mf` 88.57 g / 2 h 37 m, `freezer_bin_cold_test_print.3mf`
86.12 g / 2 h 57 m. Solid volume 460.77 cm3 for the bin, 425.07 for the mini. One mini on its
back 267.57 g / 8 h 32 m, flat on its floor 258.03 g / 6 h 55 m. Overhang past 50 degrees
37.4 cm2, against the diamond field's 24.0. `make check` passes for both.

### The bill, plainly

Against the diamond field it replaces: **33.6 g heavier (+12%), 12 minutes quicker, 68 cm3 more
solid material, 55% more unsupported overhang, and 44 N less across the worst horizontal cut**
-- the last of which is inside the measurement noise. Nothing here was bought with strength. It
was bought with filament and surface finish.

### 2026-11-25 (later still) — the rear panel becomes an oval

The back is the only panel whose outline is a plain rectangle: the sides are cut by the swept top
edge and the floor by the fillet, so it was the one place the field read as a tile stamped to
size. It is a superellipse now, `back_n = 2`, at `back_ar = 1.8`.

Three things it needed, two of which were not obvious:

**The fade had to follow the oval.** `cell_scale` measured distance to a rectangle. Holes on an
oval's diagonals are far from any rectangle edge, so they stayed full size and the panel outline
cut them in half -- precisely the hard clip the fade was added to remove. The oval branch uses a
radial falloff against the same superellipse `back_panel()` cuts to, through shared
`back_xr()` / `back_yc()` / `back_yr()` functions so the two cannot drift apart.

**A drop threshold.** Faded holes trailed off into faint specks rather than ending, which looked
like noise instead of a boundary. `cell_min = 0.45` discards anything the grade and fade scale
below it. That cleaned up the side panels as well.

**The aspect, not the margin, sets the size.** First attempt at a full-height ellipse was 1.6 : 1
and read as a lozenge. Pushing to 2.2 made it properly wide but left only three rows of holes in
it -- fifteen dots and two orphans at the ends. Widening the field underneath it changed almost
nothing, because at 2.2 the aspect was binding, not the panel: with `back_inset = 14` the field
could carry 156 x 103 and the oval was taking 156 x 71. **1.8 is the size**: 156 x 87, five rows.
Below about 1.6 it stops being wide and the outline starts slicing holes at the foot, which is
visible as half-moons in the bottom row.

`back_inset = 14` against the rectangle's `back_margin = 22`, because an oval touches its
bounding box at only four points. The limit is the corner-fill columns at |x| = 82 to 96: at 14
the field reaches 78 and keeps 4 mm of clear solid wall.

**The cold-test piece keeps its rectangle**, alongside opting out of the grade and the fade. Its
back field inscribes to 46 x 23, which holds about two holes and slices several more into
kidneys. Same reasoning as the other two opt-outs: that piece exists to crack if the real wall
would, and it cannot do that standing in for a wall the real bin does not have. Confirmed by its
weight returning to exactly 86.12 g, unchanged from before the oval went in.

| | Weight | Time | Solid cm3 |
|---|---|---|---|
| round, graded and faded, rectangular back | 313.06 g | 8 h 57 m | 460.8 |
| **the above with the back an oval -- now** | **314.86 g** | **8 h 50 m** | **465.9** |

Plates: `freezer_bin_print.3mf` 314.86 g / 8 h 50 m, `freezer_bin_mini_print.3mf` 533.25 g /
16 h 55 m, `freezer_bin_front_test_print.3mf` 87.85 g / 2 h 53 m,
`freezer_bin_break_test_print.3mf` 89.44 g / 2 h 36 m, `freezer_bin_cold_test_print.3mf`
86.12 g / 2 h 57 m. One mini on its back 266.67 g / 8 h 33 m, flat 257.17 g / 6 h 57 m. Solid
465.93 cm3 for the bin, 423.25 for the mini. `make check` passes for both.

### Still open

Whether the 16 mm cell is right for an oval. At that cell the oval holds five rows and reads as
a bold scatter of large dots; at 11 it reads as a halftone, which is the better drawing and costs
**336.44 g and 10 h 16 m** -- 21 g and an hour and a half. `hex_af` is global, so that is not a
change to the rear panel but to the whole bin. A third way, not built: give the back its own cell
and let it be a feature panel, at the cost of the back and sides no longer matching at the
corner, which 2026-11-24 deliberately fixed.

## 2026-11-27 — the weight-against-strength frontier, and an 11 mm cell on a 22 mm frame

The walls had been growing all week -- round holes, then a grade, then a fade, then an oval,
then an 11 mm cell -- each step small and the total not. From 279.45 g on 2026-11-25 to 331.46
by the 27th, 18.6% in two days. So: a sweep, to find out which of those levers was actually
buying anything.

### A strength metric that responds to the frame

The `(2)` figure used everywhere above is measured **inside** the perforated field, so
`side_margin` cannot reach it -- widening the frame does not change the field's own worst row at
all. For a question about how much of the panel should be perforated, that metric is blind.

The one used here is the worst horizontal cut through the **whole** side wall, frame included.
It is read off a square-on render of a 1 mm slab taken through the wall's thickness (`view =
"side_section"` in render.scad): in that view every pixel is either material or a hole, so each
image row gives the solid length at that height directly. Self-calibrating, because the widest
solid row is the wall at its full depth, which is `depth` mm -- no camera arithmetic, and the
number cannot drift with the framing.

A row counts only if it has white **enclosed** by material, that is an actual hole. A row in the
wall's sloped nose also carries less material than the solid band, but it has less wall above it
to hold up; the governing section is a row with holes in it.

Two bugs on the way to that, both worth recording:

- First attempt returned 245.3 mm -- the full depth -- for all fifteen configurations. The
  camera had `--viewall` with distance 0, which collapsed it, and the 1 mm slab rendered edge-on
  as a line. Every row was then either empty or the whole line.
- The clip cube was written `cube([1, 400, height])`. **`use <freezer_bin.scad>` imports modules
  and functions but NOT variables**, so `height` is undefined in render.scad and the cube came
  out degenerate. That is what `stack_pitch()` exists for, and it is now what the clip uses.
  Stderr was being discarded, which is why the warning went unseen.

### The frontier

| Frame | Cell | Weight | Time | Cut | Whole wall |
|---|---|---|---|---|---|
| 6 | 16 | 298.58 g | 9 h 34 m | 65.0 mm | 4604 N |
| 10 | 16 | 302.45 g | 9 h 30 m | 78.3 mm | 5543 N |
| 14 | 16 | 305.97 g | 9 h 13 m | 83.4 mm | 5908 N |
| 18 | 16 | 307.53 g | 9 h 09 m | 92.7 mm | 6560 N |
| 22 | 16 | 311.32 g | 9 h 01 m | 96.4 mm | 6829 N |
| 22 | 14 | 315.87 g | 9 h 36 m | 99.2 mm | 7020 N |
| 18 | 11 | 332.39 g | 10 h 52 m | 100.0 mm | 7078 N |
| **22** | **11** | **333.46 g** | **10 h 44 m** | **103.0 mm** | **7289 N** |

Dominated and not listed: 6/14, 10/14, 14/14, 18/14, 6/11, 10/11, 14/11. Seven of the eight
frontier points are the 16 mm cell.

**The frame is about 40x better value than the cell.** Along the 16 mm run, `side_margin`
10 -> 22 buys 1286 N for 8.9 g, or 145 N per gram. Stepping from the best 14 mm point to the
best 11 mm one buys 58 N for 16.5 g, or 3.5. That is the whole case against a finer cell on
structural grounds -- and the cell was not chosen on structural grounds.

### The honest caveat, which matters more than the frontier

Every point on that chart is 30 to 50 times the load it will ever carry. Three loaded bins
stacked put roughly 137 N through the bottom one's walls; the weakest configuration measured is
4604 N. The failure that actually happened was a thumb through one web -- metric `(1)`, 184 N,
set by the web and the wall -- and **none of the fifteen configurations moves it.** So the
frontier is real and it is also not where the risk is. It was worth measuring to find that out.

### What shipped

`hex_af = 11`, `side_margin = 22`: the strongest point on the chart, and the heaviest. Taken
knowing the 16 mm cell is 22 g lighter and 1 h 43 m faster for 6% less section, because the fine
field is the look that was wanted and 22 mm of frame is the cheap way to put the section back.

| | value |
|---|---|
| (1) one web in Z | 184 N |
| (2) field, worst cut over 80 mm | 1546 N (27.3% of section) |
| whole side wall, worst cut | 7289 N |
| (3) out-of-plane stiffness | 17.5x the 20/3.6/2.4 baseline |
| open area, field | 58.7% |
| past 50 degrees | 53.6 cm2 |

`(3)` is worth noting: the 16 mm cell had given away 29% of the panel's out-of-plane stiffness
against the old 14 mm hex field (9.6x -> 6.8x). At 11 mm it is **17.5x**, nearly double what the
bin has ever had, because that term goes as `pitch^3`. The bin should feel markedly stiffer in
the hand than anything built so far.

Plates: `freezer_bin_print.3mf` 333.46 g / 10 h 44 m, `freezer_bin_mini_print.3mf` 567.40 g /
19 h 42 m, `freezer_bin_front_test_print.3mf` 92.50 g / 3 h 19 m,
`freezer_bin_break_test_print.3mf` 93.34 g / 3 h 03 m, `freezer_bin_cold_test_print.3mf`
88.96 g / 3 h 10 m. One mini on its back 283.74 g / 9 h 53 m, flat 274.37 g / 8 h 16 m. Solid
470.95 cm3 for the bin, 431.58 for the mini. `make check` passes for both.

### Re-measured at this baseline

| | Weight | Time |
|---|---|---|
| **default** | **333.46 g** | **10 h 44 m** |
| `hex_af = 16` | 311.32 g | 9 h 01 m |
| plain round, no grade or fade | 318.77 g | 11 h 25 m |
| `back_oval = false` | 332.83 g | 10 h 49 m |
| `corner_fill = 0` | 331.80 g | 10 h 32 m |
| `side_hex = false` | 343.12 g | 9 h 34 m |
| `floor_hex = false` | 377.30 g | 9 h 30 m |
| `front_hex = true` | 328.70 g | 11 h 03 m |
| `side_margin = 16` | 331.46 g | 10 h 54 m |

`floor_hex = false` is now 43.8 g heavier and an hour quicker. A solid floor was asked about on
the 26th and the answer was no: floor webs lie **in** the layer plane and work at 43 MPa against
the walls' 20, which is why the floor has never been what breaks, and why its pattern was the
one the walls copied rather than the other way round.

### Still open

The mini pair is now **19 h 42 m**, which is a long plate to commit to. Nothing about the
styling has been printed or broken yet, and the two break-test pairs and the cold test are all
unprinted.

## 2026-11-27 (later) — a taller lip, a 16 mm cell, a solid floor, and a divider

Four changes, measured as they went in. What ships is round holes on a 16 mm cell, graded and
faded, an oval back panel, a solid floor, a front lip at 56, and a press-in divider that uses the
side walls' own holes.

### The front lip, 50 -> 56

Costs 4.5 g and seven minutes, buys 0.27 L of what the lip holds back -- 1.73 L up to 2.00. The
opening at mid-span goes 108 mm to 102, and at the corners 82 to 76. The label pocket followed on
its own: its top is pinned 2 mm under the rail, so it moved from z 9..31 to 15..37 untouched.

### The cell, 11 -> 16

The 11 mm cell was taken on looks on the 26th with the cost stated, and the cost arrived as a
12-hour print. Against it, 16 mm is **22 g lighter and 1 h 45 m faster**, which is a better trade
than any other lever available: a solid floor buys an hour and a quarter but 44 g in the wrong
direction. The frontier sweep had already said the 11 mm cell sits off the efficient frontier;
this is that finding arriving in practice.

What it gives up is metric (3), out-of-plane stiffness, 17.5x back to 6.8x, because that term
goes as pitch^3.

### Why the floor is solid

Argued against twice, on strength, and strength was never the question. These bins stack three
high: a perforated floor drains, which helps only the bottom bin and means **anything that melts
in the top one runs straight through onto everything below**. A solid floor catches it.

Measured: the bin holds **2.09 L before anything reaches a hole**, 46 mm deep, from the floor at
z = 4 to the lowest side hole at z = 50.

The strength case, for the record, is that there is no case. Peak bending stress under a full bin
is 0.49 MPa against PETG's 43 in-plane. One floor web is 396 N where a wall web is 184, because
floor webs lie IN the layer plane at 43 MPa rather than across it at 20. The bins above load the
rim, not the floor. The margin is about thirty times.

What a perforated floor does is sag, about 2 mm at the centre under 65 N, and sag goes as t^3:

| | Floor stiffness | Weight | Time |
|---|---|---|---|
| perforated, 4 mm | 1.00x | 324.43 g | 9 h 23 m |
| perforated, 5 mm | 1.95x | 350.25 g | 11 h 09 m |
| **solid, 4 mm -- now** | **2.08x** | **371.98 g** | **8 h 57 m** |
| solid, 5 mm | 4.06x | 379.11 g | 9 h 02 m |

`floor_t` went 4 -> 5 and back to 4 within the hour. The millimetre was bought to fight sag; a
solid 4 mm floor is stiffer than a perforated 5 mm one, so it had nothing left to buy. Net cost
of the solid floor: 48 g, and 26 minutes BACK, because a few hundred hole outlines per layer stop
being traced.

### The divider

A flat plate that presses into the side walls' own holes. **Nothing on the bin changed to accept
it** -- no slots, no channels, no extra material -- so a divider printed later fits a bin printed
today. Two on a plate: 90.01 g, 1 h 48 m, 11 layers, no supports.

Four facts out of the field decided the shape, all measured off `part = "side_holes"`:

1. **Hole diameter is not constant.** The field is graded and faded, so it runs 5 to 16 mm. Tab
   sizes come from `cell_scale()`, the same function that cuts the holes, rather than being typed
   in, so the cell and the grade carry into the divider instead of silently invalidating it.
2. **Only same-phase rows share a depth.** The lattice staggers alternate columns by half a
   pitch, so two tabs on one vertical line are two rows apart, 37.2 mm, never one.
3. **Which rows work depends on the cell, and only the check knows.** `div_rows` was [-2, 0] at
   11 mm; at 16 those land at z = 47.1, inside the fade at the foot of the field, where
   `cell_scale` drops the hole and the tab meets solid wall. All four stops failed until the rows
   were re-chosen as [-1, 1]. `make check-divider` is the only thing that catches this.
4. **A rectangle in a round hole fits on its corner**, at sqrt((H/2)^2 + (t/2)^2). Sizing the
   height alone put the corners 0.03 mm proud and cut into the wall.

Three dead ends, each found only by measuring:

- **Round pegs are unbuildable here.** A peg wide enough for the hole is wider than the 2.6 mm
  plate is thick, so it hangs 3 mm below the plate and the part rocks on four pegs: 232 cm2 of
  overhang with nothing on the bed, and no orientation fixes it. A flat tab is the plate's own
  thickness, so the whole divider is one 2D profile extruded once -- zero overhang, and every
  fibre in the strong in-plane direction.
- **A barb needs a leg, and a leg can only be as long as the wall it reaches through.** Free
  length is 5.1 mm and bending strain at the root is 3*delta*c/L^2 -- 15% at a 0.8 mm barb, where
  PETG yields near 5. Cut to 0.3 it is still 5.5%, on the yield line, for a click you would not
  feel. A cantilever cut from the PLATE gets 28 mm of free length and about 2%, kept as
  `div_snap = "tongue"`.
- **Press fit is what ships**, on the grounds that movability matters more than a click and that
  a thin tongue flexed repeatedly in a freezer is a fatigue risk. Nominal clearance across the
  whole divider is 0.1 mm and a printed PETG part comes out 0.1 to 0.2 over, so it lands as a
  light flex-to-insert fit. `div_gap` and `div_fit` are the knobs.

And a bug every check passed over: the tab was in **two disconnected pieces**, shoulder and
shaft, for several rounds, because a 0.05 mm clearance added to make the interference check pass
also opened a gap between them. It went unseen because those builds reported `Triangles`, a plain
PolySet, rather than `Genus`. **A part that never goes through a boolean never gets its
connectivity checked.** The label's difference is what finally forced it.

The top edge is the bin's own mouth: the same `lift(x)` that sweeps the front lip to its corners,
shifted so the ends sit at `div_top`, with no grab rail on it. The dip is the finger access,
which is why there is no notch. It carries the same 60 x 22 label pocket as the bin's front.

### What ships

| | Weight | Time |
|---|---|---|
| `freezer_bin_print.3mf` | 371.98 g | 8 h 57 m |
| `freezer_bin_mini_print.3mf` | 606.68 g | 14 h 04 m |
| `freezer_bin_divider_print.3mf` | 90.01 g | 1 h 48 m |
| `freezer_bin_front_test_print.3mf` | 107.26 g | 2 h 50 m |
| `freezer_bin_break_test_print.3mf` | 104.97 g | 2 h 33 m |
| `freezer_bin_cold_test_print.3mf` | 94.88 g | 2 h 53 m |

Solid volume 571.02 cm3 for the bin, 524.76 for the mini, 48.31 for a divider. Capacity 6.64 L to
the rim, 2.00 L below the lip, 2.09 L of liquid before it reaches a hole. Field: 66.5% open,
worst cut 19.8% -> 1122 N over 80 mm; (1) one web 184 N; (3) 6.8x. Overhang past 50 degrees
40.3 cm2. All six checks pass.

### Re-measured at this baseline

| | Weight | Time |
|---|---|---|
| **default** | **371.98 g** | **8 h 57 m** |
| `floor_hex = true` | 315.71 g | 9 h 06 m |
| `hex_af = 11` | 381.76 g | 9 h 36 m |
| plain round, no grade or fade | 355.06 g | 9 h 26 m |
| `back_oval = false` | 372.43 g | 8 h 58 m |
| `corner_fill = 0` | 370.33 g | 8 h 43 m |
| `side_hex = false` | 388.09 g | 8 h 13 m |
| `front_hex = true` | 363.70 g | 9 h 08 m |
| `side_margin = 16` | 366.92 g | 9 h 09 m |
| `lip_dip = 0` | 373.96 g | 8 h 57 m |

### A reporting failure worth recording

A 3MF on disk sliced to 348.01 g / 12 h 07 m while a freshly packed one from the identical STL
gave 337.92 / 10 h 51. The geometry was never wrong: the file had been packed before
`.build/print/project_settings.config` was regenerated during an unrelated build, and the figure
quoted in conversation came from the measurement rather than from the file. **A measurement is
only current while the file it came from is** -- re-slice the artifact, not the model, before
quoting a number. The stale 3MF was deleted before it could be diffed, so why the regenerated
profile differs is still unknown, and that is worth chasing.

### Still unprinted

All of it. Both break-test pairs, the cold test, the dividers, and the bin itself at every change
made since the second break. Nothing in this entry has met a printer.

### 2026-11-27 (evening) — two holes the fade was supposed to have handled

Both found by looking at the sliced bin in Bambu Studio rather than at a render, and both the
same underlying thing: `cell_scale` fades a hole by its distance to the field's **rectangle**,
and neither of these boundaries is a rectangle.

**A lone dot at the apex of the back oval.** At the top of the ellipse the lattice leaves exactly
one hole, its neighbours already outside, and the radial fade scaled it to **0.453** -- three
thousandths above `cell_min`, so it survived. It printed as a dot half the size of anything near
it. Measured, the next hole up on that panel is 0.781 and the smallest hole worth keeping on a
side panel is 0.593, so anything in 0.453..0.593 drops the orphan and keeps the taper.
`cell_min` 0.45 -> **0.52**, the middle of that window. Back panel 29 holes -> 28; side panels
unchanged at 35.

I had seen this one in a render two days earlier, called it "a stray small dot that looks like a
wart", and moved on to the aspect ratio without fixing it.

**Two teardrops along the side panel's swept edge.** Roundness 0.48 and 0.65, at (-28.9, 109.3)
and (-47.0, 83.3). A hole near the slope is far from every *rectangle* edge, so the fade left it
at full size and the panel outline -- which follows the swept curve, inset by `side_margin` --
cut it in half. Exactly the hard clip the fade exists to remove, in the one place the fade could
not see.

`cell_scale` now takes a `swept` flag, and the side panel passes it. Two new functions give it
the real boundary:

```
function sweep_z(y)     = front_h + (height - front_h) * smoothstep(t);
function sweep_slope(y) = (height - front_h) * 6t(1-t) / (slope_run - wall);
```

with the vertical gap turned perpendicular by `/ sqrt(1 + slope^2)` and `side_margin` taken off,
then faded over `fade_run` like any other edge. Side panel 35 holes -> 33, **0 clipped**.

A measurement trap worth recording: the first attempt looked like it had done nothing, because
`part = "side_holes"` -- the part the hole measurements are taken from -- still called
`perforation()` without `swept`. The measurement part and the real one had diverged, so the
check was of the unmodified path. **A measurement part has to be built the same way the thing it
measures is**, or it quietly certifies the wrong geometry.

And one false alarm, recorded because the evidence was convincing: half-moons appear along the
bottom of the back oval in a straight-on render. They are not geometry. All 28 back holes measure
roundness 1.00; what is visible through the lower ones is the front lip behind them, whose top
edge curves up toward the sides and so cuts the outer holes more than the middle one. Looking
through a bin is not the same as looking at a panel.

| | Weight | Time |
|---|---|---|
| `freezer_bin_print.3mf` | 372.74 g | 8 h 54 m |
| `freezer_bin_front_test_print.3mf` | 107.73 g | 2 h 49 m |

All six checks pass, including the divider at all four stops -- the side field lost two holes but
not any the tabs use.

## 2026-12-02 — the low bin (`freezer_bin_low.scad`), written up 2026-12-09

A second design in this project: a shallow bin that parks in front of the full-size one. The
brief, the approaches weighed and the acceptance are in
[`docs/superpowers/specs/2026-12-02-freezer-low-bin-design.md`](../docs/superpowers/specs/2026-12-02-freezer-low-bin-design.md).
`freezer_bin.scad` is not touched by any of this.

### What it is for

The floor in front of the big bin has to stay clear or the reach into its mouth is blocked. The
low bin uses that floor without blocking it: both of its ends carry the big bin's mouth curve at
the same absolute heights, so its back edge stands level with the lip behind it.

### Parameters

Carried over unchanged, because the curve only matches while they match: `width = 200`,
`front_h = 56`, `lip_rise = 18`, `lip_dip = 8`, `lip_rise_run = width / 2`, `front_curve` and
`front_s` true. Also the wall section that passed the cold and break tests: `wall = 4.0`,
`floor_t = 4.0`, `fillet_r = 4.0`, `corner_fill = 14`, `hex_af = 16.0`, `hex_web = 2.6`,
`wall_pattern = "round"`, `rail_w = 3.0`, `rail_h = 9.0`.

New or different:

| | | why |
|---|---|---|
| `depth` | 134 | 140 over the two 3 mm rails. 140 is read as the gap in the freezer, so it is the part, not the body, that measures 140 |
| `height` | 78 | `front_h + lip_rise + 4`: one wall thickness above the curve's peak |
| `slope_run` | 30 | the shoulder from the 74 corner up to the 78 rim, at both ends |
| `side_margin` | 12 | the big bin's 22 would leave a field under one row high on a 78 mm wall |
| `hex_base` | 10 | same. The field runs z 26 to 66: two rows |
| `fade_run` | `0.13 *` field height = 5.2 | the big bin's grading, scaled to the shorter field; `grade_lo = 0.78` and `cell_min = 0.52` are kept |
| flange, flare, rebate | absent | it does not stack |

An `assert()` keeps `2 * slope_run` inside `depth - 2 * wall`, so the two end sweeps cannot be
edited into each other.

### The divider, which the spec had ruled out

The spec listed dividers as a non-goal, on the grounds that a 78 mm wall has no room for the big
bin's tab rows. That was true of the rows the big bin uses and not of the lattice's other phase.
The even-phase rows sit at z = 39.0 and 57.6 with holes at y = 0 and ±32.2, which gives three
stops, one dead centre, and hole sizes within 0.3 mm of the ones the big bin's tabs are cut to.
So `div_rows = [0, 1]`, `div_stop_k` in -1, 0, 1, and the fit numbers are the parent's unchanged:
`div_t = 2.6`, `div_gap = 0.5`, `div_fit = 0.15`, `div_lift = 0.4`, `div_snap = "press"`,
`div_top = 70`.

### Checks

- `make check-low`: `reach_check`, the low bin against the half-space above the big bin's mouth
  surface over the clear opening. Empty.
- `make check-low-divider`: `divider_check` at stops -1, 0 and 1. No interference at any of them.

Both run 2026-12-09 and pass.

### No test piece

Same wall, cell, web, curve and material as the bin that passed the cold test and the break test,
in a shallower part. The one new thing is torsion: the big bin's closed back squares its box, and
this bin has a scoop at both ends instead. Judged not to need a test at 78 mm tall on a solid
floor with filleted corners. **If a printed one racks, that is where to look.**

### Sliced

| | Weight | Time |
|---|---|---|
| `freezer_bin_low_print.3mf` | 170.81 g | 4 h 11 m |
| `freezer_bin_low_divider_print.3mf` (two) | 24.97 g | 39 m |

### Still unprinted

Neither the low bin nor its divider has been printed. The divider's press fit rests on the big
bin's numbers and has not been tried in this wall's holes.
