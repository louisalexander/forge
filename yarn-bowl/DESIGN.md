# Yarn bowl: design log

The original design (intent, goals, the approaches considered) is in
[`docs/superpowers/specs/2026-12-09-yarn-bowl-design.md`](../docs/superpowers/specs/2026-12-09-yarn-bowl-design.md).
This file logs every change since, newest last, with parameter names and values.

**Status, 2026-12-11:** nothing has been sliced or printed. Every number below is from the model,
not from a print. The weight segment size is from the seller's listing, not measured.

## Where the design stands

| | |
|---|---|
| Bowl | `bowl_a = 95.5`, `bowl_b = 108`, `bowl_zc = 69`, `bowl_h = 119`, `wall = 5`, `floor_t = 6.8`: 191 mm across (190.0 over the carving), 119 mm tall |
| Slot | `slot_style = "swirl"`: a scoop from the rim into a counter-clockwise swirl (`swirl_r = 17`, `swirl_pitch = 11`, `swirl_turns = 1.25`); `slot_w = 6`, `scoop_w = 38`, edges eased `ease = 1.5`, rim corners rounded `mouth_r = 16` |
| Inlay | Cochin L in a smooth field (`inlay_field = [31, 33, 1.45]`), `inlay_h = 50`, `inlay_s = 245`, `inlay_z = 37`, `inlay_d = 1.6`, `inlay_grow = 0.25`, `inlay_gap = 0.15`, `inlay_back = 0.1` |
| Needle holes | `needle_d = 14`, `needle_holes = [[-95, 66], [-80, 49]]` |
| Texture | `texture = "carved"`, `tex_n = 40`, `tex_row = 17`, `tex_depth = 1.5` |
| Weights | 34 quarter-ounce segments (8.5 oz) in six channels: `weight_h = 3.8`, `weight_w = 20`, `weight_skin = 1.8`; pause at z = 5.6 |
| Feet | `foot_n = 8`, `foot_d = 12.6`, `foot_inset = 0.6`, `foot_r = 60` |
| Colour | `bands = [[108, 1], [114, 6]]`: pinstripe and rim in filament 2 |
| Supports | `supports = false`: slicer supports, with a support blocker over the base |

## 2026-12-10: slim weights, foot recesses, whole-bowl print file

- Weights changed to quarter-ounce steel segments, 16.4 x 19 x 3 mm (listing dimensions, not measured). Each pocket takes four: two end to end, two high. `weight_pocket = [34, 20, 7.6]`, `floor_t = 10`, pause at z = 8.8. 32 segments, 8 oz in all.
- Eight recesses for 12 x 2 mm stick-on feet in the bottom, one in each gap between the weight spokes: `foot_n = 8`, `foot_d = 12.6`, `foot_inset = 0.6`, `foot_r = 60`. `part="bottom_view"` shows them against the pockets.
- `make print` packs `yarn_bowl.3mf`: the bowl (filament 1) and the rim and pinstripe (filament 2), no print settings embedded. Not sliced yet.

### Later the same day: single-layer weight rows

The stacked spokes are gone (stack height was the risk: a tall stack meets the nozzle). The quarter-ounce segments now lie one deep in six straight channels across the floor: `weight_rows = [[11, 8], [33, 6], [55, 3], ...]` mirrored, 34 segments, 8.5 oz. `weight_h = 3.8`, `weight_w = 20`, `weight_skin = 1.8` (the foot recesses take 0.6 of it where they cross a channel), `floor_t = 6.8`, pause at z = 5.6. The slot test piece carries one single-segment pocket.

## 2026-12-11: a small L, low on the wall, and two needle holes

- The full-height L is replaced by the same letter at 65 %, set low, with both loops enlarged and a taller flick on the tail, at the end of a long scoop from the rim. New `cp_*` points in the .scad; `loop_cut = [48.5, -10.95, 40.5]` opens the loop centres. The letter runs from 21 to 71 mm up; the yarn rests in the top loop about 68 mm up (98 before) or in the tail tip 36 mm up. Why: a lower resting point, as on common yarn bowls, and no long hanging flap under the scoop.
- Two needle holes left of the scoop: `needle_d = 10`, `needle_holes = [[-92, 68], [-78, 50]]`.
- Fins re-placed for the new shape (`sup_groups`, 23 fins). A fin where the stem crosses the rise floated and was removed; the roof there spans 12 mm between fins. The swirl's fin groups still belong to the old L.
- Not sliced, not printed.

### Later the same day: scaled to 7 in across

- `bowl_a = 88.9`, `bowl_b = 100.5`, `bowl_zc = 64.2`, `bowl_h = 110.8` (93 % of the earlier 191 mm bowl); wall, floor and slot width unchanged. The L keeps its size and height; the scoop's top came down with the rim (`cp_scoop` starts at z = 118).
- Colour bands follow the rim: `bands = [[100, 1], [106, 6]]`.
- Weights refitted to the smaller floor: rows of 7, 6 and 2 segments each side (the two outer segments turned a quarter turn), 30 segments, 7.5 oz. `weight_rows` now carries each row's channel width and segment pitch. Pause still at z = 5.6.
- `foot_r = 56`; `needle_holes = [[-95, 66], [-80, 49]]`.

### Base split off, slicer supports (2026-12-11)

- The dark body is exported in two parts that meet at z = `floor_t` (6.8): `part="base"` (floor, weight channels, foot recesses) and `part="bowl"` (everything above). `part="whole_body"` is the old single body.
- The 3MF also carries `part="block"`, a disc over the base (z 0 to 6.4), as a Bambu support blocker (`pack_plate.py ...@blocker`, subtype `support_blocker`), so slicer supports can be on for the slot without filling the channels or foot recesses. Not yet opened in Bambu Studio.
- `supports = false`: the built-in fins are off again, slicer supports instead. The fin groups stay in the file.

### Needle holes 14 mm, facets texture (2026-12-11)

- `needle_d = 14` (10 was too tight for a needle resting at an angle through a 5 mm wall).
- Exterior texture: `texture = "facets"`, `tex_n = 40`, `tex_depth = 1.5`, `tex_band = 28`, `tex_zig = 0.22`. A polyhedron (`tex_outer`) is intersected with the shell, so the texture only cuts inward; it fades out below z = 12 and from 13 to 5 mm under the rim. Other styles in the file: flutes, twist, diamonds. The wall is 3.5 mm at the deepest cut. Build time rises to roughly 15 minutes a print file.

### Carved texture replaces facets (2026-12-11)

The facets came out jagged in the 3MF (ridges crossing a square mesh) and too hard-edged. `texture = "carved"`: overlapping gouge strokes in staggered rows (`tex_row = 17`, `tex_n = 40`, `tex_depth = 1.5`), each with its own depth and offset, blended with a smooth maximum so the ridges are soft. "ripple" (wandering grooves) is the other soft style in the file. The texture mesh now follows the ridges for flutes, facets and twist (`tex_m` columns per ridge, `tex_dz = 0.4`).

### Sanding bow (2026-12-11)

`sanding_bow.scad`, `make tools` -> `sanding_bow.stl` (frame and four wedges, printed flat). A U frame, `gap = 64`, `reach = 106`, 10 thick, holds a sandpaper strip up to `strip_w = 6` wide taut between its tips; a wedge in a tapered slot (`slot_in = 1.4`, `slot_out = 3.2` over `foot_l = 14`) clamps each end. Not printed yet: the wedge grip and the frame's spring are untested.

### Back to 7.5 in; test pieces and bow (2026-12-11)

- Size reverted: `bowl_a = 95.5`, `bowl_b = 108`, `bowl_zc = 69`, `bowl_h = 119`; `bands = [[108, 1], [114, 6]]`; weight rows 8, 6, 3 each side (34 segments, 8.5 oz); `foot_r = 60`; `cp_scoop` starts at z = 126 again. Why: the 7 in bowl's 146 mm opening is snug for 200 g cakes and bulky yarn.
- `part="texture_test"` / `yarn_bowl_texture_test.stl`: a 32 degree slice of the plain wall, floor to rim, upright.
- Sanding bow resized for 30 x 90 mm strips cut into 6 mm strips: `gap = 58`, `reach = 112`.

### Images, README, checks (2026-12-11)

- `render.scad` and `make images`: seven pictures in `img/`. The bowl views read the built STLs (the carved wall takes minutes to build from source); the weights view is drawn from source at the pause height.
- Checks on the 7.5 in build: `yarn_bowl.stl` 240.2 cm3, one body plus the ring between the two colour bands; `yarn_bowl_base.stl` 78.9 cm3, one body with six sealed channel voids from z = 1.8 to 5.6; `yarn_bowl_accent.stl` 14.4 cm3, two bodies (pinstripe and rim); no loose pieces in any part. `accent_check` was last run before the texture was added (zero-volume slivers only) and has not been rerun.
- Open: the slot test, texture test and sanding bow are unprinted; the support blocker has not been confirmed in Bambu Studio's preview; the weight channel fit rests on listing dimensions.

## 2026-12-12: rounded mouth

The two corners where the scoop breaks through the rim were square in elevation. `mouth_r = 16` rounds them over (`mouth2d()`, added to `slot2d()`: the wall outline near the rim is opened by `mouth_r`, and the difference joins the cut). The rounding runs through the 5 mm rim band, so body colour shows at each corner. Why: a softer entry for the yarn and for the hand. Print files, tests and images rebuilt; not sliced or printed.

## 2026-12-13: the slot becomes scoop and swirl; the L moves to an inlay on the far side

The owner went off the cursive letter, and wanted a better trap for the yarn than its loops gave.

- `slot_style = "swirl"`: the scoop (the small L's scoop, ending at s = -22, z = 46.7) runs straight into the swirl that used to be the tail option: `swirl_r = 17`, `swirl_pitch = 11`, `swirl_turns = 1.25`, counter-clockwise seen from outside. The yarn rests in the eye, about 60 mm up, and has to unwind the swirl to leave. `slot_style = "script"` keeps the old letter-as-slot.
- The L is now a separate inlay on the side away from the slot (`inlay_s = 245`; the slot side is centred near s = -55): Cochin, `inlay_h = 50`, baseline at `inlay_z = 37`. Why separate: printed in, it would need two colour changes on each of about 250 layers; as its own part the colour can be chosen after the bowl is printed, and a bad letter costs a ten-minute reprint. Why the far side: the round swirl and the angular serif letter clashed side by side.
- Pocket `inlay_d = 2.7` below the uncarved surface (the carving cuts up to 1.5, so the inlay is at least 1.1 thick and 2.3 of wall is left behind it). `inlay_grow = 0.25` fattens the letter so its serif tips reach 1.5 mm. `inlay_gap = 0.15` a side, `inlay_back = 0.1` for glue. `part="inlay"` prints standing up; `part="inlay_test"` is the wall patch with the pocket.
- `mouth2d()` now rounds only the scoop's corners (with the tall first L it had opened the rim above the top loop).
- Checks: `yarn_bowl.stl` 242.1 cm3, one body plus the ring between the bands; base unchanged with six sealed channels; inlay one body, 0.9 cm3, 8.3 x 45.7 x 50.5 mm; inlay test one body, 12.8 cm3; slot test one body plus the two rim-gap pieces. No loose pieces.
- Considered and dropped: curl on the L's tail (small and full-size L), the L's loops as needle rests (top loop has no cradle), an engraved L beside the swirl.
- Not sliced, not printed. The inlay fit, the 1.1 mm thin spots and the swirl's 5 mm tongue are untested.

### A modelled support and a print file for the inlay (2026-12-13)

- `part="inlay_support"` / `yarn_bowl_inlay_support.stl`: two strips in the letter's plane under the top serifs (`sup_xy = 0.4` from the edges, `sup_z = 0.2` under the serifs, starting `sup_front = 1.2` behind the uncarved surface), a plate behind the stem (0.4 clear of the back, ending `sup_back = 1.2` behind the pocket floor), a 0.9 mm gusset and a 0.4 mm pad, and five tabs `sup_tab = [1.6, 0.6]` biting 0.2 into the back of the stem. Why modelled: slicer supports cannot be kept off one face, and the front is the face that shows. `sup_span` and `sup_stem` are measured for Cochin at `inlay_h = 50`.
- Checks: `inlay_front_check` is empty (no support inside the letter's outline in front of its back 0.4 mm); `inlay_tab_check` is the five tab bites only; the support is one body, 2.9 cm3, 33 x 25 x 49 mm.
- The inlay now loads with its front towards the plate's front (`to_bed()` turned a quarter turn), so `seam_position = back` hides the seams.
- `print_profile.py` + `make print` -> `yarn_bowl_inlay_print.3mf`: P2S 0.4, 0.20 Standard, Bambu PLA Silk+, `curr_bed_type = Supertack Plate` (35 C), `enable_support = 0`, `brim_type = no_brim`, `wall_loops = 4`, `outer_wall_speed = 60`, `seam_position = back`.
- `make check-inlay` (Bambu Studio CLI): 31 m 51 s, 4.68 g, Supertack Plate, 0 support lines in the G-code.
- Bambu Studio reported 7 non-manifold edges and reversed faces on the first file. Cause: the strips' rounded corners were tangent to the plate's outline and their back faces lay in the plate's back face, leaving edges shared by four faces. Fix: the strips stop 0.3 short of the plate's back, the plate is 0.3 larger all round than the strips' hull, and the strips are opened by 0.9 instead of 0.5. `pack_plate.py` now warns about any part with an edge not shared by exactly two faces; all thirteen STLs pass.
- Not printed. Untested: whether the tabs print and snap cleanly, bed hold of the foot without a brim, the serif undersides over a 0.2 gap.

### A smooth inlay in a smooth field (2026-12-13)

The inlay had been cut from the carved wall, so the gouges ran across the letter: not how an inlay looks, 1.1 mm thin in the dips, and broken up in silk.

- `tex_field()` fades the carving out round the letter: fully out inside an oval of half-axes `inlay_field = [31, 33]` mm centred on the letter's outline (`inlay_fc`), fully back at 1.45 times that.
- `inlay_d = 1.6` (was 2.7): the inlay is an even 1.5 mm and 3.4 mm of wall is left behind it. `sup_front = 0.4` (was 1.2).
- The texture test slice moved 60 degrees round, clear of the field; the piece is unchanged in size.
- Checks: bowl 246.8 cm3, one body plus the rim-gap ring; inlay 0.9 cm3, one body; support 2.8 cm3, one body; fit test 16.0 cm3; all meshes clean; `inlay_front_check` empty. `make check-inlay`: 30 m 41 s, 4.50 g, Supertack Plate, 0 support lines.
- Not printed.

### Smooth variant (2026-12-13)

`make smooth` -> `yarn_bowl_smooth.3mf`: the bowl built with `texture="none"`, as an alternative to the carved one, not a replacement. Parts `yarn_bowl_smooth.stl` (296.0 cm3), `yarn_bowl_smooth_base.stl` (79.2 cm3, six sealed channels) and `yarn_bowl_smooth_accent.stl` (14.6 cm3), with the same support blocker; 191.0 mm across; meshes clean, no loose pieces. The inlay built with `texture="none"` has the same size and volume as the carved bowl's (46.3 x 8.1 x 50.5 mm, 0.9 cm3), so one inlay and one support serve both. No separate smooth slot test. Not sliced, not printed.

### Packer precision fix; a 0.08 mm inlay file (2026-12-14)

- Bambu Studio reported "reversed faces detected" on `yarn_bowl_smooth.3mf`. Cause: `pack_2color.py` wrote vertices with `%g` (six significant digits), so on a 190 mm part vertices closer than about 0.001 mm were written as the same point. Merged, that left thousands of collapsed triangles and four backwards edges in the bowl body of `yarn_bowl.3mf`, `yarn_bowl_smooth.3mf` and `yarn_bowl_slot_test.3mf`. Fix: `%.5f`. All five 3MFs repacked; read back with equal vertices merged, every part has 0 collapsed triangles, 0 bad edges, 0 backwards edges. The STLs were never affected.
- `yarn_bowl_inlay_print_fine.3mf`: the same inlay and support with `0.08mm High Quality @BBL P2S` (`INLAY_PROCESS`), same overrides. `make check-inlay-fine`: 1 h 17 m, 4.64 g, layer height 0.08, 0 support lines. Not printed.
- The pause for the weights assumes the bowl at 0.20 mm (z = 5.6, pause at layer 29). 0.16 mm gives layer 36 and 0.08 mm layer 71; 0.24 and 0.12 mm have no layer boundary at 5.6.

### Sanding test (2026-12-17)

`part="sanding_test"`: the swirl only, a 30 degree patch centred on s = -17 (`sand_a`), z 38 to 84, for trying supports, sanding and finishes in PLA Wood without printing the slot test. 38 mm is a layer boundary at 0.20, so the layers fall where the bowl's do. Two files, carved and smooth (`texture="none"`).

- 49.1 x 11.6 x 46 mm, 6.4 cm3 (carved); 49.4 x 12.2 x 46 mm, 7.9 cm3 (smooth); one body each, meshes clean.
- Trial slice, Bambu PLA Wood, 0.20 mm Standard, tree(auto) supports, 5 mm outer brim: carved 29 m 36 s, 7.03 g; smooth 32 m 16 s, 7.46 g.
- Seen in the render: the quarter-round on the slot edge is measured from the uncarved surface, so where the carving is deep it removes most of the outside rounding. The smooth patch keeps all of it.
- Not printed.

### Print file for the sanding test (2026-12-17)

`yarn_bowl_sanding_test_print.3mf`: the carved and smooth patches 25 mm apart (`pack_plate.py --gap`), with settings from `PRINT_JOB=sanding print_profile.py`: PLA Wood, textured PEI, 0.20 mm, `wall_loops` 4, `outer_only` brim 5 mm, seam back.

Support styles compared by slicing the smooth patch (time, total grams):

| Style | Time | Grams | Where it goes |
|---|---|---|---|
| tree(auto) default | 37 m 13 s | 9.95 | trunks up both faces, a narrow contact at each roof |
| tree(auto) slim | 36 m 11 s | 10.41 | the same |
| normal(auto) grid | 33 m 54 s | 9.68 | plugs, plus a block in front of the face |
| normal(auto) snug | 32 m 6 s | 8.93 | plugs inside the slot, full contact along the roofs; also rests on the slot floors |

Chosen: snug, Z distance 0.2 top and bottom, 3 top interface layers. `make check-sanding`: 55 m 37 s, 17.34 g for the pair.

### Sanding test, first print: supports welded on (2026-12-17)

Result: the supports could not be removed. Likely causes are the settings above: a gap of one layer in the same material, three dense interface layers, contact on the slot floors too, and 0.35 mm at the sides. Bambu's PLA Wood preset has the same 220 C and flow as PLA Basic, so the wood is probably not the main cause.

What needs support (STL cut at 0.2 mm layers): two places start in mid-air, the bottom of the outer turn (z +11.8, 21 mm2) and the tip of the tongue (z +22.6, 6 mm2). Elsewhere the overhang reaches about 2 mm at most, at the top of the slot (z +40).

New settings, still PLA Wood only:

| Setting | First print | Now |
|---|---|---|
| `support_top_z_distance`, `support_bottom_z_distance` | 0.2 | 0.25 carved, 0.30 smooth |
| `support_interface_top_layers` / `_bottom_layers` | 3 / 2 | 2 / 0 |
| `support_interface_spacing` | 0.5 | 1 |
| `support_object_xy_distance` | 0.35 | 0.8 |
| `support_threshold_angle` | 30 | 20 |

- Smooth patch, read from the G-code: support lines under a roof cover about 15 mm2, was 37.
- `make check-sanding`: 53 m 29 s, 16.80 g; the G-code has the 0.25 and 0.30 gaps on their own pieces. Not printed.
- If the undersides come out too rough: a Support for PLA/PETG interface at zero gap, through the AMS.
- Don't print the bowl with the first settings.

### Sanding test, second print: the tongue failed; tree supports (2026-12-17)

Result: printed with the wood-only settings above, switched to organic tree in Bambu Studio; the tip of the swirl did not print.

- The tongue starts at z +22.6 as 6 mm2 and joins the rest at z +28.2, so it stands on its support alone for 28 layers. The open contact lines (`support_interface_spacing` 1) and 0.8 mm side clearance left support lines under only about 55% of it with organic trees. Likely cause: too little to hold on to.
- Gaps read from the G-code under the tongue: organic gives 0.2 for any setting from 0.2 to 0.3. Slim gives 0.2 at 0.2 and 0.3 at 0.3, but 0.5 at 0.22 and 0.25. So the 0.25 / 0.30 comparison does not carry over to trees.
- Now: `tree(auto)`, gap 0.2, `support_interface_top_layers` 3, `_bottom_layers` 0, `support_interface_spacing` 0.5, `support_object_xy_distance` 0.35, `support_threshold_angle` 30. Carved patch `tree_organic`, smooth patch `tree_slim`.
- Support under the tongue's first layer: 72% organic, 69% slim. `make check-sanding`: 1 h 6 m 41 s, 19.92 g. Not printed.
- If the tongue still fails: model a thin snap-off tab from its tip to the slot floor.

### Sanding test: support settings back to Bambu's defaults (2026-12-17)

All support overrides are gone, per object too; only `enable_support = 1` is set. The preset's defaults: `tree(auto)`, style `default`, Z distance 0.2, interface layers 2 top and 2 bottom, spacing 0.5, side clearance 0.35, threshold 30. Style `default` slices to the same time, weight and support length as `tree_organic`.

- Support under the tongue's first layer: 76% carved, 78% smooth, at 0.2 mm. `make check-sanding`: 1 h 7 m 23 s, 19.32 g. Not printed.
