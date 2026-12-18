# yarn-bowl

A weighted yarn bowl with two faces. On the knitter's side, a long scoop from the rim ends in a
swirl that catches the yarn, with two holes beside it to park the needles between sessions. On
the opposite side, a serif capital L is inlaid in a second colour. The outside is carved like a
gouged wooden bowl, the rim and a pinstripe below it print in a second colour, and 8.5 oz of
steel is sealed inside the floor so the bowl stays put when the yarn is pulled.

| | |
|---|---|
| <img src="img/bowl.png" width="430"> | <img src="img/front.png" width="430"> |
| The working side: scoop, swirl and the two needle holes. The corners where the scoop meets the rim are rounded over. | The other side: the inlaid L, 50 mm tall, in a smooth field where the carving fades out. |
| <img src="img/inside.png" width="430"> | <img src="img/inlay.png" width="430"> |
| From above. The opening is 158 mm; the inside is 181 mm at its widest. | The inlay as it prints, standing up, beside the fit-test patch with its pocket. |
| <img src="img/weights.png" width="430"> | <img src="img/bottom.png" width="430"> |
| The print at the pause, 5.6 mm up: six open channels, the near three loaded with weights. | The underside: eight recesses for stick-on feet, four shown with their feet on. |

> **Status: not yet sliced or printed.** The model and print files are checked as geometry (no
> loose pieces, weight channels sealed), but print time, filament use, the weight fit and the
> support blocker are all unproven. Print the test pieces first.

## Size

| | |
|---|---|
| Across | 191 mm (7.5 in); 190 mm over the carving |
| Tall | 119 mm |
| Opening | 158 mm |
| Inside | 181 mm wide, about 112 mm deep |
| Wall / floor | 5 mm (3.5 mm at the deepest carving, 3.4 mm behind the inlay) / 6.8 mm |
| Needle holes | two, 14 mm |

It fits a 256 mm bed with room to spare.

## What you need

| | |
|---|---|
| Filament 1 | the body: bowl and base |
| Filament 2 | the rim and the 1 mm pinstripe below it |
| Inlay filament | the L: about a gram. It is a separate print, so it can be any colour, decided after the bowl is made |
| Glue | gel superglue, a few dots |
| Weights | 34 quarter-ounce (7 g) stick-on steel wheel-weight segments, each 16.4 × 19 × 3 mm: 8.5 oz (241 g) in all. They come in strips; cut them into singles or short runs. |
| Feet | eight stick-on rubber feet, 12 mm across and 2 mm tall |
| Sandpaper | 220, 400 and 600 grit, 1000 optional, for the slot and swirl edges |

Measure one weight before you print. The channels are 20 mm wide and 3.8 mm deep, sized from the
seller's listing rather than from a weight in hand. If yours differ, change `weight_seg`,
`weight_w` and `weight_h` in `yarn_bowl.scad` and rebuild.

## Printing

Open `yarn_bowl.3mf` in a **new** Bambu Studio project (Studio does not reload a file that has
changed on disk). It is one object in four parts, with no print settings embedded:

| Part | What | Filament |
|---|---|---|
| `yarn_bowl.stl` | the bowl above the floor | 1 |
| `yarn_bowl_base.stl` | the floor: weight channels and foot recesses | 1 |
| `yarn_bowl_accent.stl` | rim and pinstripe | 2 |
| `yarn_bowl_block.stl` | support blocker over the base | none |

1. Print upright, as the file loads, at **0.2 mm layers** with a 0.2 mm first layer. The pause
   height below depends on both.
2. Turn **supports on**. The roof of the slot and the tongue of wall inside the swirl hang in
   mid-air and need them. The
   blocker part is there to keep supports out of the weight channels and foot recesses.
3. Slice, then check the preview before printing: scrub through the first 34 layers and make
   sure the six channels are empty. If there is support in them, the blocker did not load;
   stop and fix that first, because support in a channel cannot be removed once the roof is on.
4. Add the pause (next section).
5. The colour changes are whole layers: the pinstripe is layers 541 to 545 and the rim starts at
   layer 571.

### The pause, and putting the weights in

The channels are open from z = 1.8 to z = 5.6 mm. The printer has to stop after layer 28, before
it bridges over them.

1. In the **Preview** tab, drag the vertical layer slider on the right down to **layer 29**
   (it should read 5.80 mm, the top of that layer).
2. Right-click the slider handle and choose **Add Pause**. Slice again if Studio asks.
3. Start the print. It stops with the channels open, as in the picture above.
4. Press the weights in, sticky side down, one layer deep:

   | Row | Segments |
   |---|---|
   | the two centre channels | 8 each |
   | the two next out | 6 each |
   | the two outer channels | 3 each |

   That is 34. Run a finger across the top: **nothing may stand above the printed surface**, or
   the nozzle will hit it. A 3 mm segment in a 3.8 mm channel leaves 0.8 mm for tape and
   clearance. Don't knock the bed or the print while you do this.
5. Resume. The next six layers bridge 20 mm across each channel and seal the steel in.

### The inlay

<img src="img/inlay_support.png" width="380">

Open **`yarn_bowl_inlay_print.3mf`**. It is the L (rose) and a modelled support (grey) as one
object, with its settings embedded: P2S, 0.2 mm layers, **Super Tack plate**, slicer supports
**off**, brim **off**, four walls, a slow outer wall and seams at the back. Sliced with Bambu
PLA Silk+ it comes to **31 minutes and 4.5 g**, with no slicer support in the G-code. For
another colour or material, change the filament in Studio and nothing else.

The carving fades out in a smooth oval around the letter, as a carver would leave a field for
an inlay, so the letter's face is smooth and it is an even 1.5 mm thick. It is cut from the
bowl's own wall, so it carries the wall's curve, and it prints standing on its foot so its
layers line up with the bowl's. It is 46 mm wide and 50 mm tall. The support never touches its front:

- two strips stand beside the stem, under the overhanging top serifs, 0.4 mm clear of the
  letter's edges and one layer below the serifs;
- a plate behind the stem joins them, with a gusset and a pad for the bed;
- five small tabs tie the plate to the **back** of the stem, which is the glue face.

After printing, rock the support backwards: the tabs snap, and the strips fall away from under
the serifs. Shave the five tab stubs off the back with a knife so the letter sits flat.
`yarn_bowl_inlay.stl` and `yarn_bowl_inlay_support.stl` are the two parts on their own.

The pocket is 0.15 mm larger all round and 1.6 mm deep. Press the letter in dry first.
It should go in with light finger pressure and sit flush. Being separate, it can be tried in
several colours and pried out again; glue only the one you keep, with a few dots of gel
superglue on the pocket floor. If the fit is wrong, change `inlay_gap` and reprint the letter,
not the bowl.

### After printing

- Break the supports out of the slot and the swirl and sand their edges: 220, then 400, then 600, and 1000 if
  you want them glassy. Yarn catches on anything rough, so this is the step that matters.
- Stick the eight feet into the recesses underneath. They are 0.6 mm deep, so a 2 mm foot stands
  1.4 mm proud.

`yarn_bowl_inlay_print_fine.3mf` is the same letter and support at 0.08 mm layers for a smoother
face: 1 h 17 min, 4.6 g.

## Smooth variant

| | |
|---|---|
| <img src="img/smooth.png" width="430"> | <img src="img/smooth_front.png" width="430"> |
| The working side, no carving. | The inlay side. |

`yarn_bowl_smooth.3mf` is the same bowl with a plain, smooth outside: same slot, swirl, needle
holes, weights, feet and inlay pocket, and the same four parts and print steps. It is exactly
191 mm across and uses a little more plastic (the body is 296 cm³ against 247 cm³). The inlay
is the same part for both bowls, since the carved bowl is smooth round the letter too, so
`yarn_bowl_inlay_print.3mf` serves either. The slot test and the inlay fit test are cut from
the carved bowl, but the slot, the pocket and the pause are identical, so they stand for both.

## Test pieces

Print these before the bowl. All are cut from the real model, so they always match it.

| | |
|---|---|
| <img src="img/slot_test.png" width="400"> | <img src="img/texture_test.png" width="300"> |
| `yarn_bowl_slot_test.3mf`: the wall with the scoop, the swirl, both needle holes and one weight pocket, floor to rim. 76 × 152 × 119 mm. | `yarn_bowl_texture_test.stl`: a slice of the plain carved wall, upright as the bowl prints. 71 × 52 × 119 mm; add a brim. |

The slot test has the same four parts as the bowl, so it rehearses everything: supports and the
blocker, the pause at layer 29 with one weight in its pocket, both colour changes, breaking the
supports out and sanding the swirl. Check that a weight drops in below the surface, that yarn
runs down the scoop and stays in the eye of the swirl when pulled, and that your needles sit in
the holes.

`yarn_bowl_inlay_test.stl` is the patch of wall round the L's pocket, 55 × 62 mm, printed
standing up with a brim. Print it in the bowl's filament, print the inlay, and try the fit and
the colours before the bowl exists.

<img src="img/sanding_test.png" width="430">

**`yarn_bowl_sanding_test_print.3mf`** is just the swirl, 50 × 12 × 46 mm, carved and smooth side by
side, for trying supports, sanding and finishes. The patch stands as the bowl prints and
its layers fall at the bowl's own heights at 0.20 mm, so the overhangs are the bowl's. The settings are
embedded: P2S, Bambu PLA Wood, textured PEI, 0.20 mm, four walls, a 5 mm brim, and
supports on at **Bambu's default settings**, which print as organic trees. The swirl's tongue stands
on its support alone for 28 layers, so check in the preview that it is held if you change them. If a
support sticks, cut it up; don't pry against the tongue.
Sliced, the pair takes **1 h 7 min and 19 g**. The sandpaper threads in from the open left edge.
`yarn_bowl_sanding_test.stl` (carved) and `yarn_bowl_sanding_test_smooth.stl` are the pieces alone,
with no settings.

The texture test shows how the carving looks in your filament at the bowl's own layer
orientation.

## Sanding bow

<img src="img/sanding_bow.png" width="400">

`sanding_bow.stl` is a small bow that holds a strip of sandpaper taut, for sanding inside the
slot. Print it flat (86 × 131 × 10 mm, with four wedges, two of them spare). PETG is best; PLA
works. Cut the paper into strips 6 mm wide and about 90 mm long, thread an end through the slot
in each tip and push a wedge in beside it. It is unprinted, so the wedge grip is untested.

## Building

```sh
make            # the four part STLs and the inlay
make print      # yarn_bowl.3mf, yarn_bowl_smooth.3mf, yarn_bowl_inlay_print.3mf (needs Bambu Studio)
make smooth     # just the smooth variant
make check-sanding  # slice the sanding test file and list its settings
make check-inlay  # slice the inlay file: time, grams, bed, and that no slicer support appears
make tests      # slot test 3MF, texture test and inlay fit test STLs
make tools      # sanding_bow.stl
make images     # README pictures -> img/*.png, from render.scad
```

The carved wall is slow: allow about 15 minutes for each print file. Any single part:

```sh
openscad --backend=manifold -D 'part="base"' -o out.stl yarn_bowl.scad
```

`part` is `full`, `bowl`, `base`, `block`, `accent`, `inlay`, `inlay_support`, `inlay_test`, `whole_body`, `slot_test_bowl`,
`slot_test_base`, `slot_test_block`, `slot_test_accent`, `texture_test`, or one of the views and
checks listed at the end of the file. `texture` is `carved`, `ripple`, `flutes`, `facets`,
`twist`, `diamonds` or `none`. `inlay_font` takes any installed typeface. `slot_style = "script"`
brings back the first design, where the slot itself was a script L. `supports = true` adds built-in break-away fins under the slot
roofs, for printing with slicer supports off; they have never been printed.

The overall proportions were inspired by the JL3D yarn bowl. Nothing here is derived from its
files. Decisions and parameter values are logged in [DESIGN.md](DESIGN.md).
