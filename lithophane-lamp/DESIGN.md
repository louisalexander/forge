# Lithophane lamp: design log

## 2026-12-13: first design (not yet built)

### Intent

A table lamp whose shade is a lithophane of a photo with a name glowing under
it. It should look like a finished lamp on a side table, not a 3D-printing
demo, and the faces must be recognisable when it is lit. Time was short, so
the design favours things that work on the first or second print.

### Goals

- A tall open shade whose footprint is a pointed oval (two shallow arcs
  meeting in a soft point at each side). Photo on the front face, plain
  glow on the back face.
- A name in a band under the photo, lit by the same bulb.
- Even light over the whole photo (bulb at mid-height of the picture).
- A real lamp: mains cord with an inline switch, a replaceable LED bulb.
- Photo, crop and size are inputs: changing any of them is one command.
- A lit preview on screen before committing to a long print.

### Non-goals

- Colour (CMYK) lithophanes, multi-photo shades, dimmers, smart control.
- Rewiring anything. The cord set is used exactly as bought.
- Weights in the base, unless the fit test shows the lamp tips on a cord tug.

### Anti-goals

- Faces that come out blotchy or unrecognisable. A sharp background with muddy
  faces is a failure.
- The family photo, or any mesh or image made from it, in the public repo.
- Anything that runs hot. LED bulbs only, 4 W or less.

### Constraints

- Printer: Bambu P2S, 0.4 nozzle. Shade in white PLA, base in PETG.
- Repo rules: one self-contained folder, `Makefile`, `render.scad`,
  `make images`, README with previews, this log, root README row, CLAUDE.md
  build list. Always `--backend=manifold`.
- Public repo: see Privacy below.
- The socket's size is unknown until the cord set arrives.

### Approaches

1. **Script builds the shade from the photo; OpenSCAD builds the base.**
   Chosen (2026-12-13). Reproducible, any crop or size is a
   re-run, and it can simulate the lit result. Most work up front.
2. **Lithophane website for the shade, OpenSCAD base.** Fastest first print,
   but each photo tweak is hand work in a browser, the softened background
   and name band are limited to what the site offers, and nothing rebuilds
   from the repo.
3. **OpenSCAD alone.** `surface()` gives a flat relief only; the shade would
   be faceted flat strips. Ruled out for the look.

### Decided

- Table lamp: a shade standing on a low base, as in the reference picture.
- Shape: not a cylinder. Seen from above the shade is a pointed oval, or
  rounded diamond (2026-12-13, after the first write-up). The base
  follows the same outline.
- Light: E12 clip-in socket on a cord with an inline switch, small warm LED
  bulb (option 1 of three; a USB puck and a battery light were rejected for
  uneven or dim light).
- Shade made by a script in the repo (approach 1).
- Candidate photo: a group shot of six people.
  **Crop is still open**: four of them versus all six.

### My calls (correct any of these)

**Shade** (`litho.py`, Python, numpy + Pillow in a local venv)

| Parameter | Value | Note |
|---|---|---|
| `shade_w` | 150 | point to point; 170 if all six people stay in |
| `shade_d` | 70 | front to back at the middle |
| `tip_r` | 6 | rounding of the two side points |
| `shade_h` | 130 | |
| `t_min` / `t_max` | 0.6 / 2.8 | brightest / darkest wall |
| `t_plain` | 1.2 | plain glow around the back |
| `photo_w` | 150 | picture width along the front face, background included |
| `face_w` | 120 | every face sits inside this middle width |
| `photo_h` | 96 | |
| `name_band_h` | 16 | under the photo, 3 mm gap |
| `collar_bottom` | 8 | solid, sits in the base groove |
| `rim_top` | 3 | solid, stiffens the open top |
| `pitch` | 0.25 | mesh pitch around and up, mm |

- Outline: two equal circular arcs joined by a `tip_r` fillet at each side.
  `shade_w` and `shade_d` are the finished outside sizes, fillets included,
  so the arc radius is `((w/2 - r)^2 + d^2/4 - r^2) / (d - 2r)`: 102.6 mm at
  150 x 70, each face 163 mm long, 345 mm all round. At 170 x 70 it is
  128.1 mm and 180 mm. The mesh runs along the outline by arc length, so
  `photo_w` and `face_w` are millimetres on the surface. The bore is
  the outline shrunk by `t_max`, and the wall is measured outwards from the
  bore, so only the thickest wall reaches the outline.
- Every face must read from one spot in front of the lamp. The front face
  is shallow, so the squeeze is mild: inside `face_w` the wall turns at most
  35° away from the viewer (18 % narrower at worst). Faces go inside
  `face_w`; only background runs out towards the points, feathered into the
  plain wall before `tip_r`. Six people use `shade_w` 170 with `face_w`
  145. Limits: `shade_w` 180 at most, about 14 h for the shade print.
- The bulb is 32 mm from the wall at the middle of the picture and about
  70 mm at the points, so the middle is lit harder. `falloff_comp` evens
  this out across the width as well as up and down.
- Open top, no cap, as in the reference.
- Relief on the outside, plain bore on the inside, so the base fit is a
  plain outline and the print needs no supports.
- Printed upright in one piece: 0.12 layers, walls only (100 % solid),
  slow outer wall. Roughly 10 h.
- Brightness to thickness goes through the light model, not a straight line:
  transmission is taken as `exp(-t / tau)` with `tau` about 1.0 mm for white
  PLA (to be corrected from the tone test), and thickness is chosen so that
  perceived brightness follows the photo.
- Photo treatment, in order: crop, greyscale, soften and lighten the
  background behind the people, pull the sky down, local contrast on faces,
  feather the photo's edges into the plain wall. The people mask is an
  optional PNG input; on macOS `make mask` produces it with Apple's person
  segmentation (a small Swift script). Without a mask the background is
  left as it is.
- Name: bright letters (thin wall) on a darker band, a rounded bold face
  with strokes of at least 1.2 mm so they survive a 0.4 nozzle. `name` is a
  parameter, default "Alexander".
- The picture must read the right way round from outside. A test checks it.
- The script evens out the bulb's fall-off towards the top and bottom of
  the picture, mildly (`falloff_comp`, 0 to 1, default 0.5), using the
  bulb's height and length. A long frosted bulb does most of this job.
- `make preview` writes a simulated lit picture: the unrolled shade and a
  view of the shade from the front, warm tinted.

**Base** (`lamp_base.scad`, part switch as in the other projects)

- The reference picture (a product photo, not kept in the
  repo) shows a plain open-topped cylinder shade standing just inside the
  edge of a low round disc: the disc is about 15 % wider than the shade and
  about a sixth of its height, with a softly rounded top edge, in a light
  wood colour. No visible hardware. This lamp keeps those proportions but
  not the round outline.

- A PETG base in the shade's pointed-oval outline grown by 8 mm all round
  (`base_margin`), 24 tall, built from the same outline numbers as the
  shade so the two cannot drift apart, with a groove
  that the shade's bottom collar drops into (`groove_clear = 0.2`, to be
  fit-tested).
- A centre stem holds the socket so the bulb's middle sits at the middle of
  the photo. The stem is its own printed part (see the cord, below). `socket_d`, `socket_clip_t` and `stem_h` are parameters, set
  from the real parts.
- The bore is only about 64 mm front to back at the middle. The stem and
  socket stay inside a 40 mm circle, and the bulb is 30 mm across or less.
- The cord set has a plug on one end and the socket on the other, so the
  cord cannot be threaded through a hole. The base has a centre hole big
  enough for the socket to pass up through from below, and a channel
  underneath, open at the bottom, running out the back. The stem is a
  separate tube with a slot down one side: it slips onto the cord sideways,
  drops into the base hole on a shoulder, and the socket clips into its
  top. A cable tie on the cord in a pocket under the base is the strain
  relief, and also stops the stem lifting. (Revised the same day while
  planning: one slot through a one-piece base would have had to cut the
  groove and leak light at the back.)
- Four recesses underneath for stick-on rubber feet.
- Base colour: chosen at print time. It does not change the model.

**Checks and tests**

- Fit tests, printed first: `socket_ring` (top 12 mm of the stem) and `groove_arc`
  (one pointed end of the base groove plus the matching end of the shade
  collar).
- Tone test: a slice of the real front face at true curvature holding two faces
  and part of the name, about 1 h to print. This is the go/no-go for the
  full shade and gives the real `tau`.
- `make check`: shade against base, closed, must not overlap except in the
  groove clearance. `make test` (pytest): mesh is watertight, wall stays
  within `t_min`..`t_max`, picture is not mirrored.

**Privacy**

- `photo/` and everything built from the family photo (shade STL, 3MF, tone
  test, previews) are git-ignored and stay on this disk.
- The public README pictures come from a stand-in image the script draws
  itself, so `make images` works for anyone and shows no real person.
- The base STL and the fit-test STLs are committed as usual (LFS).

### Order of work

1. Order now: an E12 clip-in cord set with inline switch; a warm
   (2700 K) frosted tubular E12 LED bulb, 4 W or less, about 80 to 100 mm
   long (a "T22" or "T6" shape), not a short clear one; white PLA if there
   is none on the shelf. With the product links the stem can be drawn from
   the listed sizes before delivery, and the fit test then only confirms.
2. `litho.py` with the stand-in image, preview, tests.
3. Settle the crop using lit previews of the real photo.
4. Print the tone test; correct `tau` and contrast.
5. Cord set arrives: measure, print `socket_ring` and `groove_arc`.
6. Print base and shade. Assemble. README, images, root README, CLAUDE.md.

### Photo and schedule

- The candidate photo (2048 x 1536) is copied by hand to `photo/family.jpg`, which is git-ignored. Faces in it are
  evenly lit from the front, so it is a sound candidate.
- If the tone test is a no-go: first a tighter crop (less background, bigger
  faces), then a bigger shade within the limits above. Changing to another
  photo is the owner's decision.
- Assume one print round a day and room for one
  retry of the shade: the tone test goes out on a provisional crop as soon
  as the script works, and the fit tests the day the cord set arrives.

### Left to the builder

- Mesh layout and STL writing, venv setup, the Swift mask helper's details.
- Exact base profile (chamfers, lip), within the look of the reference.
- Font choice for the name, within the stroke rule above.
- Slicer settings beyond those listed, and whether to pack a print 3MF.

### Open

- Which people are in the picture (four or six). Sets `shade_w`.
- Product links for the cord set and bulb, once ordered.
- Socket and bulb measurements, once they arrive.

## 2026-12-13: first build

Built as designed above, with these differences and additions.

- **Columns are placed by the outside outline.** The first mesh looked up each column's arc
  length on the bore, which is 17.6 mm shorter all round, so the back wall came out kinked and
  the picture sat about 5 % off. `make check` caught it. `layout.wall_frame()` now gives each
  column its bore point straight behind its outline point, and a test pins it.
- **Stem:** a straight tube, `stem_od = 38`, `stem_wall = 3`, bore 32, with the socket lip
  (`socket_clip_t = 1.6`, hole `socket_d = 28`) at the top. It is printed lip-down, so nothing
  overhangs. It stands in a counterbore `stem_seat = 6` deep, `stem_clear = 0.3` on diameter.
  A stem that narrowed to the socket would leave no room for the socket's spring clips.
- **Still placeholders,** until the cord set is measured: `socket_d = 28`, `socket_clip_t = 1.6`,
  `socket_pass_d = 32`, `stem_h = 30`. A test keeps them marked.
- **Base:** `top_round = 4`, `bottom_chamfer = 1`, feet at (±50, ±16), tie pocket 12 x 8 x 6.
- **Tone options** added to the shade's parameters: `bg_soften = 0.6`, `sky_pull = 0.5`,
  `local_contrast = 0.5`. `bulb_z = 68`, `bulb_len = 60` until the bulb is in hand.
- **Check:** the shade is lifted 0.01 mm in `part="check"`, because it rests on the groove floor
  and the touching face otherwise comes out as a zero-thickness sliver. The check was proven by
  running it with `groove_clear = -0.3`, which fails as it should. It passes at `shade_w` 150
  and 170.
- **Shade:** 1.44 million triangles at `pitch = 0.25` (72 MB, not committed), 63 cm3, about 80 g
  of PLA. The pictures use a `pitch = 0.5` stand-in; the check uses `pitch = 1.0`.
- **Not done yet:** the crop (four people or six), the tone test, both fit tests, and the real
  socket sizes.

## 2026-12-13: review fixes

A whole-branch review found six things worth fixing before anything is printed. Each has a test
in `tests/test_review_fixes.py`.

- **Groove fit test:** the collar end was only 49 mm from the base end and the two were fused
  into one piece. It now stands `shade_d + base_margin + 6` = 84 mm away.
- **Resizing:** `make SHADE_W=170` did not rebuild the base, because the STLs depended only on
  the `.scad`. They are now always rebuilt. `photo_w` defaults to `shade_w` and `face_w` to
  `photo_w - 30`, so the picture widens with the shade (150 / 120 as before; 170 / 140).
- **Rim:** the wall stepped out 1.6 mm at z = 127 with nothing under it. It now leads up to the
  rim at `RIM_SLOPE = 0.8` mm per mm (39° from vertical), over the last 2 mm on the plain wall.
- **Fall-off compensation:** it levelled everything down to the dimmest corner of the face zone,
  which put up to 1 mm of extra wall over the middle of the picture and flattened dark tones.
  It now levels towards the median light in the face zone, and `falloff_comp` defaults to 0.25
  (was 0.5). The tone test decides whether more is wanted.
- **Tone test:** `--tone-test=...` so older Pythons do not read the leading minus as an option;
  the window is the Makefile variable `TONE`.
- **Mask:** named after its photo (`photo/family.jpg` -> `photo/family_mask.png`), so a mask is
  never laid over a different photo.

## 2026-12-14: crop chosen

- **Crop:** four people (2026-12-14, from lit previews of both candidates).
  `SHADE_W = 150` stays; the 170 mm six-person version is dropped.
- **Makefile defaults:** `CROP = 0.095,0.13,0.655,0.608` (left, top, right, bottom as
  fractions of the photo) and `TONE = -18,54,52,92` (tone-test window: mm along the front
  face from the middle, mm up the shade; two faces inside). Both belong to this one photo:
  for another, pass `CROP=` and a new `TONE`.
- Tone settings unchanged from the review fixes: `tau = 1.0`, `falloff_comp = 0.25`,
  `bg_soften = 0.6`, `sky_pull = 0.5`, `local_contrast = 0.5`.
- **Next:** print `out/tone_test.stl` (white PLA, 0.12 mm layers, brim) and judge it in
  front of a light before the full shade. Still open: socket and bulb sizes, both fit tests.

## 2026-12-14: different photo

- **Photo changed** (2026-12-14): a portrait-format photo replaces the
  first one. The shade stays `SHADE_W = 150`; the picture uses a landscape band across the
  photo, chest up, so faces come out about 20 mm wide.
- **Makefile defaults:** `CROP = 0.12,0.27,0.92,0.654`, `TONE = -10,60,58,106` (two faces
  in a 70 x 48 mm window). Tone settings unchanged.
- The earlier tone-test piece belongs to the first photo and says nothing about this one's
  faces; it still answers whether the filament is translucent enough.

## 2026-12-14: relief on the inside

- **Change** (2026-12-14): the relief moves to the inside of the shade, so with the bulb
  off the outside is smooth and the lamp looks plain. This replaces "relief on the outside,
  plain bore" from the first design.
- **Geometry:** the outside surface is now the outline itself, all the way up. The inside surface
  is `t` in from it along the normal. Columns are still placed by the outline's arc length, so the
  picture seen from outside is unchanged and nothing is mirrored.
- **Base fit unchanged:** the collar is `t_max` thick for its whole height, so it still fills the
  same groove, and the inside never comes further in than the old bore (`t_max` from the outline).
  `make check` passes.
- **Thickness map, tone and fall-off:** unchanged. `layout.wall_frame()` still gives the deepest
  inside line and is used only by the fall-off model.
- **Printing:** the outside is one smooth wall, so the seam goes at one of the two points.
- **Pictures:** `img/back.png` is replaced by `img/inside.png` (back of the shade cut away).

## 2026-12-14: materials

- **Base:** Bambu PLA Wood, Rosewood (2026-12-14), replacing PETG. PLA is acceptable
  because the bulb is an LED of 4 W or less; the lamp must not take a hotter bulb.
- **Stem:** hidden inside the shade, so any PLA or PETG.
- **Shade:** Bambu PLA Matte, Ivory White or Bone White, not yet decided. Matte PLA is more
  opaque than the plain white the first `tau = 1.0` guess assumed, so the tone test must be
  printed in the chosen filament and `tau` (and perhaps `t_max`) set from it.
- **Fit tests:** print `groove_end` in the wood PLA, since a filled filament can run a little
  fat; adjust `groove_clear` from that print.
- Renders: the base colour in `render.scad` is now rosewood.

## 2026-12-14: name font and nozzles

- **Font** (2026-12-14, from a page of lit mock-ups): Baskerville SemiBold, upright,
  mixed case. `font = /System/Library/Fonts/Supplemental/Baskerville.ttc`, and a new parameter
  `font_style = "SemiBold"` picks the face inside a font collection (`--font-style`; an unknown
  style lists the ones the file has). It passes the 1.2 mm stroke rule at the default band.
- **Nozzles** (2026-12-14): the shade on a 0.2 mm nozzle, everything else (base, stem,
  fit tests) on 0.4 mm. Nothing in the geometry changes: `pitch = 0.25` already suits a 0.2
  nozzle, `t_min = 0.6` is three 0.2 walls, and `MIN_STROKE` stays 1.2 mm so the same shade
  also prints on 0.4.
- **Cost of the 0.2 nozzle:** flow is a small fraction of a 0.4's, so the 64 cm3 shade is a long
  print (my estimate 15 to 20 hours, not sliced). The tone test must be printed with the same
  nozzle, layer height and filament as the shade, or it predicts nothing.
- Wood-fill PLA is not for a 0.2 nozzle; the base on 0.4 is as it must be.

## 2026-12-14: light changed to a USB LED puck in the base

- **Change** (2026-12-14): the E12 cord set, bulb and stem are replaced by a round 5 V
  USB LED puck, the Bambu Lab LED Lamp Kit 001 (MH001) or a copy, warm white. It is the light
  the published lithophane lamps on MakerWorld are built for. A flat backlight board (FAZ007,
  156 x 120 mm) was looked at first and does not fit a 150 mm shade.
- **Not verified:** the MakerWorld project pages could not be read (the site refuses automated
  reads), so "the usual kit" rests on their titles and on retailer listings.
- **Base:** `stem` and `socket_ring` parts and all `socket_*` / `stem_*` parameters removed. New:
  a pocket `puck_d = 59` + `puck_clear = 0.6` across and `puck_h = 18` deep in the top, so the
  puck's face is flush with the base top; a hole `plug_pass_d = 20` through the pocket floor for
  the plug and switch; a `cord_w = 7` slot from the centre to the back of the pocket for a cord
  that leaves the puck's edge. Cord channel, tie pocket and feet unchanged.
- **Placeholders** until a puck is measured: `puck_d`, `puck_h` (listings say 18 mm and 8 mm),
  `plug_pass_d`. A test keeps them marked.
- **Tight spot:** at the middle of each face the wall between pocket and groove is 2.2 mm
  (`shade_d / 2 - t_max - groove_clear - (puck_d + puck_clear) / 2`). A test holds it at 1.6 mm
  or more; a puck over about 60 mm needs a deeper shade (`SHADE_D`).
- **Fit test:** `puck_ring` (top 6 mm of the pocket) replaces `socket_ring`.
- **Light model:** `bulb_z`, `bulb_len` removed. `falloff()` is now a disc `light_d = 50` across
  at `light_z = 8` (the base top, equal to `collar_bottom`), sending and receiving by cosine,
  plus an even share `bounce = 0.5` for light scattered round inside the shade:
  `(direct / max + bounce) / (1 + bounce)`. `falloff_comp = 0.25` unchanged.
- **Known weakness:** light from the base reaches the top of a 130 mm shade at a shallow angle,
  so the top is dimmer than with a bulb at mid-height. `bounce` is a guess, and the tone test
  held in front of the puck does not show this gradient; only a lit shade will.
- Checks: 62 tests pass; `make check` passes (shade clears base and puck). Pictures re-rendered.

## 2026-12-14: a caption on the back

- **Change** (2026-12-14): "Summer 2025" low on the back face.
- New parameters `back_text = ""` (none) and `back_w = 120`. The caption sits in the name zone
  (z 10 to 26) centred on the back face, in the same style as the name: band `t_band = 2.2`,
  letters `t_min = 0.6`, same font, same 1.2 mm stroke rule. The Makefile passes
  `BACK ?= Summer 2025`; `BACK=` leaves the back plain.
- The back face straddles the seam of the unrolled map, so `back_columns()` runs its columns on
  across the seam. Arc length keeps increasing to the right for someone standing behind the
  lamp, so the caption is not mirrored; a test compares it with the text as drawn.
- The front columns are unchanged (tested).
- `preview.sheet` now shows front, back and unrolled wall, so the caption can be checked.
- Checks: 68 tests pass; `make check` passes.

## 2026-12-15: first tone test, and sharpening for the inside relief

- **Result** (2026-12-15): the tone test looked good held relief towards the viewer, and
  muddy and blurry held relief towards the light, which is how the lamp shows it. Filament:
  Bambu PLA Matte, Ivory White (2026-12-15); nozzle and layer height not yet recorded.
- **Cause, as I understand it:** light spreads sideways inside the wall. With the relief on the
  light's side the pattern is set first and then smeared by the plastic in front of it; the blur
  grows with the wall thickness, so dark (thick) areas suffer most.
- **Change:** `sharpen = 1.0`, `sharpen_mm = 0.8`: an unsharp mask on the brightness map before
  it becomes thickness (`tone.prepare(sharpen, sharpen_px)`). New `t_dark` (default `t_max`):
  the darkest wall in the picture, separate from the collar and rim, so the picture can be made
  thinner without touching the groove fit.
- Both values are guesses. Two test pieces of the same window were written to settle them:
  A, sharpening only (`t_min 0.6`, `t_dark 2.8`); B, sharpening and thinner walls (`t_min 0.4`,
  `t_dark 2.0`; two 0.2 mm walls at the thinnest, so a 0.2 nozzle only).
- The lit preview does not model the wall's blur, so it shows the sharpening at full strength.
- Checks: 71 tests pass; `make check` passes.

## 2026-12-15: background removed

- **Change** (2026-12-15): the whole background goes; only
  the people stay.
- New `bg_plain = 0.0` (0..1) and `bg_level` (default: the brightness that maps to `t_plain`,
  from the new `tone.brightness_of`). With a mask, everything outside it is blended to that flat
  tone before sharpening. At 1 the background wall equals the plain wall, so the picture has no
  frame: the people stand on the same glow as the rest of the shade.
- The Makefile passes `BG_PLAIN ?= 1` whenever the photo has a mask; `BG_PLAIN=0` keeps the
  background. The stand-in pictures are unchanged (default 0).
- Seen in the lit preview: the people read clearly against the plain wall. Edges follow
  the mask from `make mask`; not yet judged on a print.
- Checks: 74 tests pass; `make check` passes. Shade and tone tests rebuilt.

## 2026-12-15: second tone test failed; relief side becomes an option

- **Result** (2026-12-15): test B (`t_min 0.4`, `t_dark 2.0`, sharpening, plain background,
  relief inside, Matte Ivory White) was still blurry, stringy, and left gaps where the wall was
  thinnest. So `t_min = 0.4` does not print in this filament, and sharpening plus thinner walls
  did not rescue the inside relief.
- **What others do:** the lamp generators found (3d-lithophane.com, Machinist Central) put the
  relief on the outside with a smooth bore towards the light.
- **Change:** `relief = "inside" | "outside"` (`make RELIEF=outside`). Outside: the bore is the
  smooth surface, `t_max` in from the outline, and the wall grows outwards from it by its
  thickness, never past the outline. Collar and groove fit are the same either way.
- Test piece C: relief outside, `t_min 0.6`, `t_dark 2.8`, `sharpen 0`, plain background: the
  first test's proven settings with the background removed.
- Default stays "inside" until decided. Checks: 76 tests pass.

## 2026-12-15: relief outside is the design

- **Result** (2026-12-15): test piece C (relief outside, `t_min 0.6`, `t_dark 2.8`,
  `sharpen 0`, plain background, Matte Ivory White) "looks good".
- **Decision:** defaults are now `relief = "outside"`, `sharpen = 0.0` (Makefile `RELIEF ?= outside`).
  The plain-when-unlit idea is given up; `RELIEF=inside` remains as an option. A test pins the
  proven settings.
- Shade rebuilt from the photo: 64.7 cm3, 150 x 70 x 130 mm. Pictures re-rendered.
- Still not checked on a print: the overall tone (`tau`), and how evenly the puck lights the
  full height. Checks: 77 tests pass; `make check` passes.

## 2026-12-15: a print file for the shade, seam painted up one pointed end

- **Asked for**: a 3MF of the shade with the seam painted, aligned for anything not painted.
- **Why a seam at all:** each layer is two closed loops (outside and bore); vase mode would remove
  the seam but prints one wall, and the picture needs 0.6 to 2.8 mm.
- **New:** `print_file.py` and `make print` -> `out/shade_print.3mf` (git-ignored, made from the
  photo). Seam enforcer (`paint_seam="4"` on the triangles) on the strip `|y| <= SEAM_HALF_W = 1.0`
  at the +x end: 11,219 of 1,444,526 triangles, outside and bore.
- **Settings embedded** (`PROCESS_SET` over Bambu's P2S 0.2 nozzle / 0.10mm Standard / PLA Matte):
  `seam_position = aligned`, `enable_support = 0`, `brim_type = outer_only`, `brim_width = 5`,
  `wall_loops = 8`, `outer_wall_speed = 40`, `inner_wall_speed = 60`, textured PEI.
- **Checked by slicing** (`make print-check`, Bambu Studio 2.9.2 CLI): 20 h 45 min, 83.4 g, 1300
  layers; 2597 outer-wall starts on 1299 layers, none more than 2 mm from the painted end's centre
  line. Control: with the -x end painted instead, every start moved to that end, so the paint is
  what places them.
- **Not known:** the layer height and speeds test piece C was printed with. If they differ from
  these, the picture's tone may differ from the test.
- Checks: 84 tests pass.

## 2026-12-15: the print file defaults to the 0.4 mm nozzle

- **Correction** (2026-12-15): the tone tests, including test C, were printed with the
  0.4 mm nozzle, not the 0.2 as this log assumed. So the 0.4 mm nozzle is the proven one, and the
  earlier `t_min = 0.4` failure was one 0.42 mm line trying to make a 0.4 mm wall.
- **Change:** `print_file.py` `SETUPS`, `NOZZLE = "0.4"` (`make print NOZZLE=0.2` for the other).
  0.4: Bambu's "0.12mm High Quality @BBL P2S", "Bambu PLA Matte @BBL P2S", `wall_loops = 4`;
  the other overrides as before.
- **Sliced** (`make print-check`): 0.4 nozzle / 0.12 mm: 8 h 35 min, 84.9 g, 1083 layers, 2161
  outer-wall starts, none more than 2 mm from the painted end's centre line. Also sliced for
  comparison: 0.4 / 0.08 mm 12 h 49 min; 0.2 / 0.10 mm 20 h 45 min at 40/60 mm/s walls,
  15 h 08 min at 60/150, 13 h 43 min at stock 100/150 (flow-capped at 2 mm3/s).
- The seam reader now counts every outer-wall loop (two loops can share one feature label).
- **Not known:** the layer height test C was printed with.
- Checks: 88 tests pass.

## 2026-12-17: print files for the base and the fit tests

- **Asked for**: a 3MF for the rest of the parts, besides the shade.
- **New:** `make print-base` -> `lamp_base_print.3mf` (the base) and `lamp_tests_print.3mf`
  (`lamp_puck_ring.stl` and `lamp_groove_end.stl` side by side). `print_file.py` gained
  `pack_plate` (several parts, 10 mm apart, centred) and the `base` setup: Bambu's "Bambu Lab P2S
  0.4 nozzle", "0.20mm Standard @BBL P2S", "Bambu PLA Wood @BBL P2S", `enable_support = 0`,
  `seam_position = aligned`, textured PEI. No seam paint on these.
- **Sliced** (Bambu Studio 2.9.2 CLI): base 1 h 27 min, 68.2 g; tests 28 min, 19.4 g.
- **Still placeholders:** `puck_d`, `puck_h`, `plug_pass_d`. The base file is built from them, so
  it is to be rebuilt after the puck is measured and the puck ring fits.
- Checks: 91 tests pass.

## 2026-12-17: the base's seam goes up the back, with a scarf joint

- **Asked for**: the nicest seam possible on the base.
- **Where:** the back centre (+y), straight above the cord exit: unseen from the front and both
  ends, and on a smooth curve, which is where a scarf joint works. The pointed ends (radius 14 mm
  here) were the alternative; a seam there shows from the side. `seam_faces(end="+y")`,
  `make print-base` packs the base with `--seam +y` (60 triangles painted).
- **Settings added to the `base` setup:** `filament_scarf_seam_type = external` (Bambu's wood
  profile supplies scarf height 10%, gap 15%, length 10 mm), `outer_wall_speed = 60` (stock 200).
- **Sliced** (Bambu Studio 2.9.2 CLI): 1 h 45 min, 68.2 g. The outside wall starts within 1.4 mm
  of the back's centre line on every layer from z 4.4 to 24.0, with Z-ramped (scarf) moves there.
  Below 4.4 mm the cord channel opens the outline and the start sits inside the channel. The
  `seams` report also counts the feet and the walls of the pocket, groove and holes, which are
  out of sight.
- The fit tests keep the plain seam. Checks: 93 tests pass.

## 2026-12-17: the scarf joint moved to the process settings

- The base setup first set `filament_scarf_seam_type = external`. Bambu Studio reloads the filament
  presets when a project is opened with an AMS, which reset it to `none` in a saved project.
- Now set at process level, which survives that: `override_filament_scarf_seam_setting = 1`,
  `seam_slope_type = external`, `seam_slope_start_height = 10%`, `seam_slope_gap = 15%`,
  `seam_slope_min_length = 10`. Sliced: same seam position, scarf moves present.

## 2026-12-17: a cap for the top of the shade

- **Asked for**: a cap that inserts into the top of the shade, so the lamp does not shine
  on the ceiling. Approved as: Rosewood like the base, 2 mm overhang, lift-off plug.
- **Considered:** a lid flush with the shade's outline (shows any fit slop at the edge); an insert
  sunk below the rim (needs a ledge inside the shade, so a reprint of the shade); an ivory cap
  (glows, still lights the ceiling).
- **Shape** (`part="cap"` in `lamp_base.scad`): the shade's outline grown by `cap_over = 2`,
  `cap_t = 3` thick, `cap_chamfer = 1` on the top edge. A plug ring `cap_plug_w = 2` wide stands
  `cap_plug_h = 5` into the rim (the rim is `t_max` thick for its top 3 mm), `cap_clear = 0.2`
  each side, with a 0.6 lead-in at its free end. Printed top face down, plug up, no supports.
  `shade_h = 130` is now in the scad file too and is checked against `layout.py`.
- **Checks:** `part="check"` now includes the cap on the shade (empty: pass; with
  `-D cap_clear=-0.3` it fails, as it should). The real shade's opening measures 32.2 mm from the
  middle to the wall against the plug's 32.0. 97 tests pass.
- **Fit test:** `part="cap_end"`, one pointed end, added to `lamp_tests_print.3mf`. Not yet printed.
- **Print file:** `lamp_cap_print.3mf`, the base's setup, seam painted up the back (`--seam +y`).
  Sliced (Bambu Studio 2.9.2 CLI): 33 min, 22.4 g; tests plate now 44 min. Outer-wall starts are
  at the back but for two layers of the plug's inside wall, which are out of sight.
- **Heat:** base, shade and cap now close the lamp. Fine for a USB LED puck of a few watts, to be
  confirmed by an hour lit; one more reason never to fit a mains bulb.

## 2026-12-18: "Summer 2025" on the front, the back plain

- **Asked for**: the band under the picture reads "Summer 2025" in place of a
  name, and the back carries nothing.
- Makefile: new `NAME ?= Summer 2025`, passed as `--name`; `BACK ?=` (empty). The script's own
  default `name` is unchanged. Baskerville SemiBold as before.
- Shade rebuilt and `out/shade_print.3mf` repacked (0.4 mm nozzle, 0.12 mm, seam painted up the
  +x end). Sliced: 8 h 20 min, 83.3 g; 2161 outer-wall starts on 1083 layers, all within 2 mm of
  the painted end's centre line. README pictures regenerated from the stand-in.
