# yarn-bowl

A weighted yarn bowl whose yarn slot is a script capital L. The yarn drops in through a long
scoop from the rim and rests in the loops of the letter. Two holes beside the scoop park the
needles between sessions. The outside is carved like a gouged wooden bowl, the rim and a
pinstripe below it print in a second colour, and 8.5 oz of steel is sealed inside the floor so
the bowl stays put when the yarn is pulled.

| | |
|---|---|
| <img src="img/bowl.png" width="430"> | <img src="img/inside.png" width="430"> |
| The slot side: scoop, L and the two needle holes. The corners where the scoop meets the rim are rounded over. | From above. The opening is 158 mm; the inside is 181 mm at its widest. |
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
| Wall / floor | 5 mm (3.5 mm at the deepest carving) / 6.8 mm |
| Needle holes | two, 14 mm |

It fits a 256 mm bed with room to spare.

## What you need

| | |
|---|---|
| Filament 1 | the body: bowl and base |
| Filament 2 | the rim and the 1 mm pinstripe below it |
| Weights | 34 quarter-ounce (7 g) stick-on steel wheel-weight segments, each 16.4 × 19 × 3 mm: 8.5 oz (241 g) in all. They come in strips; cut them into singles or short runs. |
| Feet | eight stick-on rubber feet, 12 mm across and 2 mm tall |
| Sandpaper | 220, 400 and 600 grit, 1000 optional, for the slot edges |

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
2. Turn **supports on**. The loops and the roof of the slot hang in mid-air and need them. The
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

### After printing

- Break the supports out of the slot and sand its edges: 220, then 400, then 600, and 1000 if
  you want them glassy. Yarn catches on anything rough, so this is the step that matters.
- Stick the eight feet into the recesses underneath. They are 0.6 mm deep, so a 2 mm foot stands
  1.4 mm proud.

## Test pieces

Print these before the bowl. Both are cut from the real model, so they always match it.

| | |
|---|---|
| <img src="img/slot_test.png" width="400"> | <img src="img/texture_test.png" width="300"> |
| `yarn_bowl_slot_test.3mf`: the wall with the whole L, both needle holes and one weight pocket, floor to rim. 76 × 152 × 119 mm. | `yarn_bowl_texture_test.stl`: a slice of the plain carved wall, upright as the bowl prints. 71 × 52 × 119 mm; add a brim. |

The slot test has the same four parts as the bowl, so it rehearses everything: supports and the
blocker, the pause at layer 29 with one weight in its pocket, both colour changes, breaking the
supports out and sanding the L. Check that a weight drops in below the surface, that yarn runs
through the slot without catching, and that your needles sit in the holes.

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
make            # the four part STLs
make print      # yarn_bowl.3mf
make tests      # slot test 3MF, texture test STL
make tools      # sanding_bow.stl
make images     # README pictures -> img/*.png, from render.scad
```

The carved wall is slow: allow about 15 minutes for each print file. Any single part:

```sh
openscad --backend=manifold -D 'part="base"' -o out.stl yarn_bowl.scad
```

`part` is `full`, `bowl`, `base`, `block`, `accent`, `whole_body`, `slot_test_bowl`,
`slot_test_base`, `slot_test_block`, `slot_test_accent`, `texture_test`, or one of the views and
checks listed at the end of the file. `texture` is `carved`, `ripple`, `flutes`, `facets`,
`twist`, `diamonds` or `none`. `supports = true` adds built-in break-away fins under the slot
roofs, for printing with slicer supports off; they have never been printed.

The overall proportions were inspired by the JL3D yarn bowl. Nothing here is derived from its
files. Decisions and parameter values are logged in [DESIGN.md](DESIGN.md).
