# lithophane-lamp

A table lamp whose shade is a lithophane: a thin white print where the wall thickness sets the
brightness, so a photo appears when the light inside is on. The relief is on the outside of the
shade and the inside is smooth, the usual way round for a lithophane lamp and the crisper one
(`RELIEF=inside` hides the relief instead, at the cost of a softer picture). Seen from above the shade is a pointed
oval. The photo covers the front face with a name glowing in a band under it, and the back face
is a plain glow, with room for a short caption low down (a date, say). The shade stands in a groove in a matching base that holds a round USB LED puck
(the kind sold as "LED Lamp Kit 001"), shining up into the shade. A cap in the base's material plugs into the top of the shade, so the lamp does not light the ceiling.

The shade is built by a script from any photo. The pictures here use a drawn stand-in, not a
real photo.

| | |
|---|---|
| <img src="img/lit.png" width="430"> | <img src="img/lamp.png" width="430"> |
| Simulated with the light on: the lamp from the front, from behind (plain), and the whole wall laid flat. | The lamp as printed, unlit, the cap on: the picture shows as a faint relief. |
| <img src="img/base.png" width="430"> | <img src="img/under.png" width="430"> |
| The base from behind, the LED puck lifted out of its pocket. The shade drops into the groove round it. | Underneath: the hole the plug passes down through, the cord channel out the back, a pocket for a cable tie, four foot recesses. |
| <img src="img/inside.png" width="430"> | <img src="img/tests.png" width="430"> |
| From behind with the back of the shade cut away: the inside is smooth. Below it, the LED puck flush in the base. | The fit tests: the puck ring, one end of the groove with a matching end of collar, and (front) one end of the cap. |
| <img src="img/cap.png" width="430"> | |
| The cap as printed: top face on the bed, the plug that goes into the shade's rim pointing up. | |

> **Status: not yet printed.** The geometry is checked (the shade is a closed solid, it clears the
> base, the puck and the cap, and the picture is the right way round), but the tone of a real print, the groove
> fit, the cap fit and the puck fit are unproven. The puck sizes in `lamp_base.scad` are placeholders until
> one has been measured, and how evenly a puck in the base lights a shade this tall is a guess. Print the test pieces first.

## Size

| | |
|---|---|
| Shade | 150 mm point to point, 70 mm front to back, 130 mm tall |
| Base | 166 × 86 mm, 24 mm tall |
| Cap | 154 × 74 mm, 3 mm thick; its plug goes 5 mm into the shade |
| Lamp | 146 mm tall on its base, 149 mm with the cap |
| Shade wall | 0.6 mm (brightest) to 2.8 mm (darkest); 1.2 mm on the plain back |
| Picture | 150 × 96 mm on the front face; faces belong in the middle 120 mm |
| Under the rim | the wall thickens to the rim over its last 2 mm, at 39° so it prints without support |
| Name band | 16 mm tall, under the picture |

`make SHADE_W=170` (and the same on the other targets) makes a wider lamp. The base follows the
shade, and so does the picture: it is as wide as the shade, with faces in the middle, 30 mm less.

## What you need

| | |
|---|---|
| Shade filament | white PLA, about 80 g |
| Base filament | PLA or PETG, any colour (the one pictured is a rosewood wood-fill PLA) |
| Light | a round 5 V USB LED puck, warm white, about 59 mm across and 3 W, on a cord with a switch: Bambu Lab LED Lamp Kit 001 (MH001) or a copy. Not the RGB version. |
| USB charger | any 5 V one |
| Feet | four stick-on rubber feet, 10 mm across |
| Cable tie | one small one, for strain relief under the base |

The puck runs on 5 V and stays cool. Use it exactly as it was bought: nothing here needs wiring.

## Making your own shade

```sh
make venv                                  # once: a Python environment with numpy and Pillow
mkdir photo && cp ~/Pictures/us.jpg photo/family.jpg
make mask                                  # macOS only, optional: finds the people -> photo/family_mask.png
make preview CROP=                         # out/preview.png: the whole photo, as the lit shade should look
make preview CROP=0.13,0.13,0.69,0.61      # use part of the photo: left, top, right, bottom as fractions
make shade                                 # out/shade.stl
```

`photo/` and `out/` are ignored by git, so a family photo and the shade made from it stay on your
disk.

What the script does with the photo:

- Crops it to the picture's shape without stretching, and turns it grey.
- With a mask, softens and lightens the background so the people stand out. Without one, the
  background is left alone.
- Tones down a bright sky and lifts local contrast on the faces.
- Chooses the wall thickness so that brightness through white PLA follows the photo. The light
  comes from the base, so the bottom of the picture gets more of it than the top: the wall is made
  a little thicker low down and a little thinner high up to even that out.
- Fades the edges of the picture into the plain wall.

Options worth knowing (`.venv/bin/python litho.py shade --help` lists all of them; pass them
through `make` with `LITHO_ARGS="..."`):

| Option | Default | What it changes |
|---|---|---|
| `--name` | Alexander (`make` passes `NAME`, "Summer 2025") | the words in the band under the picture |
| `--back-text` | none (`make` passes `BACK`, empty) | a caption low on the back face, in a band like the name's; `make shade BACK="2025"` adds one |
| `--back-w` | 120 | width of that band, in mm |
| `--bg-soften` | 0.6 | how far the background is blurred and lightened (needs a mask) |
| `--bg-plain` | 0 (`make` passes `BG_PLAIN`, 1, when there is a mask) | how far everything but the people is replaced by one flat tone: at 1 the background is gone and the people stand on the plain glow. `--bg-level` sets the tone (default: the plain wall's) |
| `--relief` | outside (`make RELIEF=inside`) | which side the picture is on. Outside: the usual way, and crisp. Inside: the unlit lamp looks plain, but in a test print the picture was blurry |
| `--sky-pull` | 0.5 | how far a bright sky is toned down |
| `--local-contrast` | 0.5 | extra contrast on fine detail |
| `--sharpen` | 0 | extra edge contrast, to make up for the blur of light spreading inside the wall (worth trying with the relief inside); `--sharpen-mm` (0.8) is the size of detail it acts on |
| `--t-dark` | 2.8 (`t_max`) | the darkest wall in the picture; thinner is crisper but has less contrast. The collar and rim stay at `t_max` |
| `--tau` | 1.0 | how fast your white filament dims the light, in mm; set it from the tone test |
| `--falloff-comp` | 0.25 | how far the light's fall-off up the shade is evened out; more costs contrast |
| `--bounce` | 0.5 | how much light is taken to scatter round inside the shade, against the direct light; a guess until a shade has been lit |

A name too long for the band is shrunk to fit. If its strokes would come out under 1.2 mm the
script stops and says so.

## Printing

| Part | File | How |
|---|---|---|
| Shade | `out/shade_print.3mf` (`make shade`, then `make print`) | A Bambu Studio project: open it with File > Open Project and print. White PLA, standing up as modelled, walls only, slow walls, brim, no supports, seam painted up one pointed end. Set up for a P2S with the 0.4 mm nozzle at 0.12 mm layers in Bambu PLA Matte: sliced at 8 h 35 min and 85 g. `make print NOZZLE=0.2` gives 0.10 mm layers on the 0.2 mm nozzle: 20 h 45 min. Details below. `out/shade.stl` is the bare mesh for any other slicer or printer. |
| Base | `lamp_base_print.3mf` (or `lamp_base.stl`) | A Bambu Studio project for a P2S: 0.4 mm nozzle, 0.20 mm layers, Bambu PLA Wood, flat on the bed, no supports, outer wall at 60 mm/s. The seam is painted up the back, straight above the cord, with a scarf joint (the loop's ends taper over each other); below 4.4 mm it sits out of sight inside the cord channel. Sliced at 1 h 45 min and 68 g. Wood-fill PLA needs a 0.4 mm nozzle or larger and a dry spool. Measure the puck and print the fit tests first: the pocket sizes are still placeholders. |
| Cap | `lamp_cap_print.3mf` (or `lamp_cap.stl`) | The base's settings and filament. Top face down on the textured plate, plug up, no supports, seam painted up the back. Sliced at 33 min and 22 g. It lifts off by hand; nothing is glued. Try `lamp_cap_end.stl` in the shade's rim first. Use it only with an LED puck: with the cap on, the lamp is a closed box. |

### The shade's print file and its seam

Every layer of the shade is two closed loops, one round the outside and one round the bore, so
each has a seam: a faint darker line when the lamp is lit. Spiral vase mode has no seam but prints
a single wall, and the picture needs walls from 0.6 to 2.8 mm. So the seam is put where it shows
least: `make print` paints a seam enforcer on a 2 mm strip up the +x pointed end, outside and in
the bore, and `seam_position = aligned` covers anything not painted.

| Setting (`print_file.py`) | Value | Why |
|---|---|---|
| base profiles | P2S 0.4 nozzle, 0.12mm High Quality, Bambu PLA Matte (`NOZZLE=0.2`: 0.2 nozzle, 0.10mm Standard) | as shipped with Bambu Studio |
| `seam_position` | aligned | for anything the paint does not cover |
| `enable_support` | off | the picture's small ledges print without it; ignore the "floating regions" warning |
| `brim_type` / `brim_width` | outer only / 5 mm | a tall thin tube on a narrow footprint |
| `wall_loops` | 4 (0.2 nozzle: 8) | walls only, no infill, up to the thickest wall |
| `outer_wall_speed` / `inner_wall_speed` | 40 / 60 mm/s | slow and even |

`make print-check` slices the file with Bambu Studio's command line and reports the time, the
grams and where every outer-wall loop starts. For this shade on the 0.4 mm nozzle: 2161 starts on
1083 layers, all within 2 mm of the painted end's centre line. The 0.4 mm nozzle is the default
because the tone tests were printed with it; the 0.2 mm nozzle draws finer lines but takes 14 to
21 hours depending on wall speed (Bambu's Matte PLA profile caps it at 2 mm3/s). If your tone test
used a different layer height, change it in Bambu Studio after opening the file: the painted seam
belongs to the object and stays. Opening `out/shade.stl` instead gives Bambu Studio's everyday
settings (infill, no seam paint), which spoil a lithophane.

## Test pieces

Print these before the long shade print.

`lamp_tests_print.3mf` holds the puck ring, the groove end and the cap end on one plate with the base's
settings (44 min). `make print-base` rebuilds it and the print files of the base and the cap.

| File | What it tells you |
|---|---|
| `out/tone_test.stl` (`make tone-test TONE=-10,60,58,106`) | A slice of your real shade's front face: `TONE` is its window, in mm along the face from the middle and mm up the shade. Choose it so two faces are inside. Hold it in front of the puck: if faces look flat or blotchy, change `--tau` and `--local-contrast` and try again. About an hour. Use a brim. |
| `lamp_puck_ring.stl` | The top 6 mm of the puck pocket. The puck should drop in without force and without rattle. Measure the puck first and set `puck_d` and `puck_h`; adjust `puck_clear` (0.6 mm). |
| `lamp_groove_end.stl` | One end of the base's groove and the matching end of the shade's collar. The collar should drop in without force and without rattle. Adjust `groove_clear` (0.2 mm). |
| `lamp_cap_end.stl` | One pointed end of the cap. Its plug should slide into the top of the shade (or into the collar piece above, which has the rim's thickness) without force, and not slide about. Adjust `cap_clear` (0.2 mm). |

## Assembly

1. Stick the four feet into their recesses.
2. Feed the puck's plug and switch down through the hole in the pocket floor (`plug_pass_d`,
   20 mm) and pull the cord through.
3. Stick the puck into the pocket with its tape, light side up. If its cord leaves from the edge,
   turn that to the back, over the slot.
4. Lay the cord in the channel under the base. Put a cable tie round the cord so its head sits in
   the pocket there: a pull on the cord then stops at the tie and cannot lift the puck.
5. Drop the shade into the groove, picture to the front.
6. Set the cap on the shade, plug down. After the first hour lit, check that the cap and the base are no more than warm.

## Building

```sh
make venv          # once
make               # lamp_base.stl, lamp_cap.stl
make tests         # lamp_puck_ring.stl, lamp_groove_end.stl, lamp_cap_end.stl
make print-base    # lamp_base_print.3mf, lamp_cap_print.3mf, lamp_tests_print.3mf (Bambu Studio projects)
make test          # pytest: outline, tone, layout, mesh, preview, shared numbers
make check         # the stand-in shade in its groove must not touch base, puck or cap
make images        # README pictures, from the stand-in
```

The design decisions and their reasons are in [DESIGN.md](DESIGN.md).
