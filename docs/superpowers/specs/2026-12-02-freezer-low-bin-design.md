# The low bin — design

A second freezer bin that parks in front of the existing one.

Date: 2026-12-02
Project: `freezer-bin/`
New file: `freezer-bin/freezer_bin_low.scad`

## Intent, and why

The full-size freezer bin works. It is 200 × 246 × 150, open at the front, and it stacks. In the
freezer there is floor space left *in front* of it that nothing uses, because anything put there
would block the reach into the big bin's mouth.

The low bin fills that space without taking the reach away. It is short enough to reach over, and
its back end is scooped on exactly the same curve as the big bin's front, so a hand going into the
big bin passes over the low bin's back edge at the same height the big bin's own lip sits at.
Nothing new is in the way.

It is also a sibling, not a one-off: same curve, same wall, same cell, same hole shape, so the two
read as one set in the drawer.

## Goals

- Sits in front of the big bin and takes up no more than **140 mm** of freezer depth, measured over
  everything that sticks out.
- The big bin's mouth curve appears on **both** ends of the low bin, unchanged — not a rescaled
  version of it, the same curve.
- Stands no higher than a little above that curve's peak.
- Catches a melt rather than pouring it on the floor: solid floor, solid band up the walls.
- Looks like it belongs to the big bin.

## Non-goals

- **Stacking.** Decided in conversation: it does not stack, so it has no flange, no collar bore, no
  stacking rebate, no wall flare. This is what lets 140 be the true footprint.
- Dividers. The big bin's divider keys into its side-wall holes at rows pitched off a 150 mm
  height; a 78 mm bin has two hole rows and no room for the tab geometry. Not in this design.
- A new print profile. It uses the folder's existing P2S / SUNLU PETG 2.0 pipeline as-is.
- Touching `freezer_bin.scad`. The big bin is printed and in service; this change must not alter a
  single facet of it.

## Anti-goals — what would make this a failure even if it printed

- **The reach is blocked.** If the low bin's back end stands above the big bin's lip anywhere in
  the clear opening, the whole point is gone and the big bin has become hard to use.
- It overruns 140 mm and does not fit the gap it was measured for.
- The curve is "close to" the big bin's rather than identical, so the pair looks like two designs.
- The side walls end up with a token hole or two, or holes graded down to slivers, because the
  big bin's field parameters were carried over to a wall a third the height.

## Constraints

- **The curve is a function of width.** `lip_rise_run = width / 2`, so the mouth curve is only
  literally the same curve if the low bin keeps `width = 200`. That also lines the two bins up
  front to back, which is wanted anyway. Width is therefore fixed, not free.
- The two end sweeps share one 134 mm depth: `2 * slope_run` must stay well clear of it.
- `use <>` imports modules and functions but not top-level variables (the existing file documents
  this at `plate_pitch()`), so anything `render.scad` needs from the new file has to be a function
  or module.
- The repo's rules apply: preview images rendered from source, project README showing them, a dated
  `DESIGN.md` entry, the root README row, STL and 3MF through Git LFS, committed with the source.

## Approaches

Three ways to add a second design to this project were considered.

**A — a `tray` flag inside `freezer_bin.scad`**, the way `cold_test` and `mini` already work.
Cheapest to start. Rejected: this variant is flangeless *and* symmetric, which needs branches
inside `shell()`, `collar_solid()`, `side_panel()` and `hex_cuts()` — the four modules the big
bin's validated geometry runs through. Six branch points in a part already printed and in service,
for a variant that cannot use half the machinery (stacking, rebate, ramp, dividers, the stack and
break tests) anyway.

**B — a new project folder.** Matches "one folder per project". Rejected: it would duplicate
`print_profile.py` and `pack_plate.py`, which are live code rather than frozen shape, and it would
split one set of freezer bins across two READMEs.

**C — a second `.scad` beside `freezer_bin.scad` in the same folder. Chosen.** CLAUDE.md asks for
one file per *design* and one folder per *project*, and lists ".scad sources" plural: this is a
second design in the same project. `freezer_bin.scad` is never opened. The Makefile, the print
pipeline, `render.scad` and the README are shared, so the two bins can be photographed together.

The cost is about 250 lines of curve and cell-grid code copied rather than shared. Accepted: that
shape is frozen and printed, so it will not drift, and factoring it out would mean parameterising
every module that currently reads `width`, `front_h`, `hex_af` and friends as file globals — a
large refactor of working code for no benefit today.

A fourth option, a shared library file `use`d by both, is the same refactor as the tail of C and
was dropped for the same reason.

## The design

### Shape

```
side view, 134 body (140 over the rails)      end elevation, 200 wide
   78 ┌────────────────────┐ 78                  78 ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─  side wall
   74 ╰╮                  ╭╯ 74                  74 ╲__              __╱ 74
       ╰──────────────────╯                            ╲___ 48 ___╱
        30mm sweep each end                     the big bin's mouth, verbatim
```

The rim runs flat at 78 down both sides, dips 4 mm to 74 at each of the four corners, and both ends
sweep down to 48 at mid-span. A grab rail runs along both end edges, and a label pocket sits in
both end faces — the bin is symmetric, so whichever way it is turned there is a label facing out
and a rail to pull on.

### Parameters

Carried from the big bin **unchanged**, and they must stay unchanged or the curve stops matching:

| | |
|---|---|
| `width` | 200 |
| `front_h` | 56 |
| `lip_rise` | 18 |
| `lip_dip` | 8 |
| `lip_rise_run` | `width / 2` = 100 |
| `front_curve`, `front_s` | both true |
| `wall`, `floor_t` | 4.0 |
| `corner_r` | 8 |
| `bottom_ch` | 0.6 |
| `fillet_r` | 4.0 |
| `corner_fill` | 14 |
| `rail_w`, `rail_h` | 3.0, 9.0 |
| `hex_af`, `hex_web` | 16.0, 2.6 |
| `wall_pattern` | `"round"` |
| `label_w`, `label_h`, `label_d` | 60, 22, 0.6 |

New or changed:

| | | why |
|---|---|---|
| `depth` | **134** | 140 over the two 3 mm rails — see *The 140* below |
| `height` | **78** | `front_h + lip_rise + 4`: one wall thickness above the curve's peak |
| `slope_run` | **30** | the sweep from the 74 corner up to the 78 rim |
| `side_margin` | **12** | 22 leaves a 15 mm field on a 78 mm wall — see *The hole field* |
| `hex_base` | **10** | same |
| flange | **absent** | no `collar_*`, no `stack_clear`, no `flare_h`, no `back_rebate` |
| `front_ramp` | **0** | prints bottom-down; nothing overhangs |

### The 140

The big bin's body is 246 but its real footprint is 251.35 — the flange adds 2.35 mm at the back and
the grab rail 3 mm at the front. Dropping the flange removes one of those. The rail does not go
away, and on this bin there are two of them.

**So the body is 134 and the part measures 140 front to back over the rails.** The reading is that
140 is the gap in the freezer, which is the number that has to be true; if 140 was meant as the body
and there is room for 146, this is one parameter.

Combined with the big bin standing behind it, the pair occupies about **391 mm** of depth.

### Capacity

Interior 192 × 126 × 74.

- **1.79 L** to the rim.
- **1.06 L** below 48, the lowest point of the end scoops — the line above which a loose round
  thing can roll out.
- Solid floor and a solid wall band to z = 26 hold about **0.53 L** of a melt.

### Reach — the thing the design exists for

The low bin's back end and the big bin's front lip are the same curve at the same absolute heights:
48 at mid-span, 74 at the corners. The back end is therefore level with the lip it stands in front
of, never above it. The only part of the low bin that rises above the big bin's lip surface is the
side rim, by 4 mm, at |x| ≥ 96 — outside the clear opening, hard against the drawer wall, nowhere a
hand goes.

This is the property that must not silently break, so it is a check (below).

### The hole field

The big bin's 22 mm frame and 15 mm solid base were sized for a 150 mm wall. On a 78 mm wall they
would leave a 15 mm high field — under one row. The precedent in the file is the cold test, which
narrows the frame to 8 and keeps every other feature at full size; the low bin does the same thing
less drastically.

At `side_margin = 12`, `hex_base = 10` the side field runs z 26 → 66 and about 94 mm along y before
the two sweeps clip it: roughly **5 columns × 2 rows** of Ø16 holes per side.

Both end walls stay solid — they are the walls a hand goes over, and the big bin's front lip is
solid for the same reason. The floor stays solid, for melt.

The big bin's grading (`grade_lo`, `fade_run`, `cell_min`) is written against a field four times
taller. It is kept on, but the builder tunes it so that **both rows are clearly open and no hole
finishes under about 6 mm**, judged on the render. If the grading cannot be made to read on two
rows, turning it off for this bin is the right answer and goes in `DESIGN.md`.

### Printing

Bottom down, as exported. No supports — nothing overhangs beyond the hole roofs and the rail
undersides, both of which the big bin already prints unsupported. No brim is needed on a flat
200 × 134 footprint, and unlike the big bin there is room for one. One per plate: 200 mm wide means
two will not sit side by side on a 256 bed.

### Checks

Part modes, in the house style: an `intersection()` that must come out empty.

- **`reach_check`** — the low bin intersected with the solid half-space above the big bin's mouth
  surface (`front_h + lift(x)`), clipped to the clear opening, |x| ≤ `width/2 - wall - corner_fill`.
  **Must be empty.** This is the design's whole reason for existing, expressed as a test.
- **`assert()` on the sweeps** — `2 * slope_run < depth - 2 * wall`, so a future edit to either
  cannot quietly run the two end sweeps into each other. An assert rather than a part mode, because
  OpenSCAD will otherwise accept it silently, which CLAUDE.md warns about.

**No new cold test or break test.** Same wall section, same cell, same web, same curve, same
material as the bin that passed both, in a shallower part that is less leveraged in every direction.
The one thing that is genuinely new is torsional stiffness: the big bin's closed back panel squares
its box, and the low bin has a scoop at both ends instead. At 78 mm tall, on a 4 mm wall, over a
solid floor, with 14 mm fillets in all four inside corners, this is judged not to need a test piece
— it is noted in `DESIGN.md` as the thing to look at if a printed one ever racks.

### Naming, and the render collision

`render.scad` already does `use <freezer_bin.scad>`, and both files will define `bin()`,
`footprint()`, `shell()` and so on. Verified by experiment: a module in a `use`d file resolves its
own internal calls in its own file scope, so the two designs cannot corrupt each other. Only the
names `render.scad` calls *directly* collide, and the last `use` would silently win.

So the low bin's **entry points carry a `low_` prefix** — `low_bin()`, plus any helper the render
file needs. Internal module names are left alone, which keeps the copied code diffable against the
original.

## Deliverables

- `freezer-bin/freezer_bin_low.scad` — the design, parameters at the top, `part =` switch at the
  bottom (`bin`, `reach_check`, `none`).
- **Makefile**: `freezer_bin_low.stl`, `freezer_bin_low_print.3mf` via the existing
  `pack_plate.py` / `project_settings.config` path, `check-low` wired into `check`, and the new
  image targets. Added to `all`.
- **`render.scad`**: `use <freezer_bin_low.scad>` and new views.
- **`img/`**: at minimum `low.png` (three-quarter), `low_mouth.png` (end elevation, orthographic,
  the curve in its true shape) and **`pair.png`** — the low bin standing in front of the big one,
  which is the picture that explains the project. Each one looked at before it is committed;
  `--render` or explicit `color()`, never preview mode.
- **`freezer-bin/README.md`**: thumbnails at the top, a "The low bin" section, rows in the size,
  print and ready-made-3MF tables, with the slicer's real grams and time.
- **`freezer-bin/DESIGN.md`**: a dated 2026-12-02 entry — the brief, the 140-over-the-rails call,
  the margin and `hex_base` numbers and why they left the big bin's values, the no-test-piece
  decision and the racking note.
- **Root `README.md`**: the freezer-bin row updated to name both bins and the new 3MF.
- **`CLAUDE.md`**: the freezer-bin build line extended with the low bin's targets.
- STL and 3MF through Git LFS, committed with the `.scad` change.

## Left to the builder

- Exact grading values for a two-row field, against the acceptance above.
- Whether `slope_run = 30` reads well once rendered; anything from about 20 to 45 is defensible, and
  it only has to beat the sharp corner it exists to remove.
- Camera angles and image sizes, following the conventions already in the Makefile.
- Whether `low_bin()` needs any helper exported beyond itself for the `pair` view.
- The actual grams and print time, read out of the sliced G-code header the way the README's other
  figures were.
