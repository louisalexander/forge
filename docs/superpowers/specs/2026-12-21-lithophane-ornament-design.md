# Lithophane ornament: design

Date: 2026-12-21. Status: awaiting approval.

## Intent

A Christmas-tree ornament built on the lithophane lamp: a small white lantern that shows a photo
of two people when it is lit from inside. It runs on its own battery, lights up when someone walks
past the tree, and can be controlled from Home Assistant. The owner printed the lamp
(`lithophane-lamp/`) and it came out well; this is the same idea at tree size.

The work is split between two agents. This design covers the printed ornament and the hardware
requirements. Another agent designs the electronics and writes the program, working inside the
space and the rules this project publishes.

## Goals

- A lantern in the lamp's shape (a pointed oval seen from above), about 60 x 40 mm and about
  100 mm tall, hanging from a loop on its cap.
- The owner's photo (two people embracing, already black and white) on the front face; the back a
  plain glow.
- As light as the parts allow: about 45 g all in, 48 g at most.
- All electronics on one removable carrier (the sled), so the shell does not change when the
  electronics do.
- A published envelope, `lithophane-ornament/ELECTRONICS.md`, that the electronics agent can
  design within without reading the model.
- A normal forge project: parametric, checks, fit tests, preview images, README, `DESIGN.md`.

## Non-goals

- The program for the ESP32, and the choice of ESPHome, Zigbee or anything else. The other agent's.
- The circuit: which pins, which transistor, boost converter or not. The other agent's, within the
  requirements below.
- A name band on the front. The picture takes the whole face. A caption on the back stays
  available (`BACK=`), off by default.
- Print files for other printers. Bambu P2S only, like the lamp.

## Anti-goals

- Anything in the shade that casts a shadow on the picture.
- A lithium cell that can be charged faster than it is rated for, or parts hot enough to soften
  PLA. This hangs on a tree.
- The owner's photo, or anything made from it, in git.
- A shell that has to be reprinted because a part was swapped.

## What the owner decided

| Decision | As decided |
|---|---|
| Shape | A small lantern: the lamp's oval, hollow, light inside (option 1 of three) |
| Picture | Two people; the photo he supplied (a tall black-and-white photo of an embrace) |
| Light | Addressable RGB LEDs driven by an ESP32 (C6 or S3 "or something"), not a tea light |
| LED board | The round 8-LED board from his Freenove kit, 32 x 32 mm |
| Trigger | Someone walking past the tree |
| Modes | Motion-only on battery; always on when a USB cable is plugged in |
| Control | From Home Assistant |
| Split | He has another agent for the electronics and code; this project gives it spatial limits |
| Controller | The Seeed XIAO ESP32-C6 he owns. Fixed: the shell is built round it |
| Motion sensor | AM312, ordered 2026-12-21 (he wrote "am32s3"; read as AM312) |
| USB-C port | Pointing down, through the floor |
| Structure | Shell and sled, envelope first (option 1 of three, below) |

Everything else in this document is the designer's call and is marked so where it matters.

## Approaches

How the work is split with the electronics agent:

1. **Shell and sled, envelope first (chosen).** The shell (shade, base, cap) is fixed now. The
   electronics ride on a printed sled that goes into the base from below. The envelope is
   published; the model carries stand-in blocks for the likely parts and a check that they fit.
   When real parts are chosen only the sled changes, and the shade can be printed meanwhile.
2. **Envelope only, mounting later.** Publish the cavity, model an empty base, add mounts when the
   electronics are final. Less rework, but nothing proves the parts fit until late.
3. **Electronics first.** Tightest fit, but the opposite of what was asked and it stalls the model.

Where the light goes was settled the same way: the LED board lies flat at the top of the base and
shines up into an empty shade, as the lamp's puck does. A straight 8-LED stick (51 mm) was
considered and dropped: flat, it forces a 70 x 40 mm ornament; upright in the shade, it shadows
the picture. The owner's 32 mm round board fits a 60 x 40 mm oval.

## The ornament

Frame, as in the lamp: z up, front towards -y, +x the viewer's right. z = 0 is the underside of
the base.

```
        loop
    ┌──────────┐  z ≈ 100   cap: 2 mm lid, plug into the shade's rim, glued
    │          │
    │  picture │            shade: white PLA, 70 tall, walls 0.6 to 2.8
    │          │            empty inside
    │          │
    ├──────────┤  z = 28    shade stands on the base over a spigot, glued
    │  LED board, facing up │
    │  sensor ◉  board, cell│ base: 28 tall, 1.2 walls, open underneath
    └──────────┘  z = 0     sled: the floor plate and everything on it
         ▲ USB-C, from below
```

### Parts

| Part | Material | Notes |
|---|---|---|
| Shade | white PLA (the lamp's) | From `litho.py`. Outline 60 x 40 mm, `tip_r` 5, 70 tall. |
| Base | any PLA | Same outline as the shade, flush with it. 28 tall, 1.2 mm wall, no floor. A spigot ring stands up into the shade's collar. |
| Cap | the base's material | Lid flush with the shade, plug into the rim (the lamp's cap, scaled), with a hanging loop on top. |
| Sled | white PLA | The base's floor plate with the carrier standing on it. Held by two M2 screws. |

The designer's calls, with reasons:

- **Base flush with the shade, shade on a spigot.** The lamp's base is wider than its shade and
  has a groove. Here the base wall is at the shade's outline, so the cavity is as large as the
  outline allows (57.6 x 37.6 mm inside) and the 32 mm LED board passes through it. It is also
  lighter. The spigot is 1.2 thick, 4 tall, `spigot_clear = 0.2` from the bore, and it is
  interrupted across the middle of the front and the back (about x = -18 to 18), leaving four
  tabs towards the pointed ends. A full ring would overlap the 32 mm LED board; the bore itself
  (34.4 mm deep) clears the board by 1.2 mm a side. Fit-tested.
- **Two glued joints, one screwed.** The ornament hangs from the cap, so the load runs cap ->
  shade -> base. Cap-to-shade and shade-to-base are glued (cyanoacrylate, a few drops). The sled
  comes out of the bottom on two M2 x 6 screws into bosses in the two pointed ends of the base,
  which are too narrow for parts anyway. Pilot 1.7, clearance 2.3: the values fitted in
  `trim-kit-case`, to be confirmed in this material with a fit test.
- **USB-C from below (the owner's choice).** The controller stands upright on the sled with its
  port through the floor plate. A cable then hangs straight down under the hanging point, so the
  ornament stays level and keeps facing the room, which the motion sensor needs. This sets the
  base height: the controller's top edge is at about z = 22.5; the LED board (5.5 thick, its two
  connectors on its back at the +-x edges, clear of the controller) sits on posts with its circuit
  board just above the controller and its face at about z = 27; the base is 28 tall. The builder
  confirms these with the fit check and may add a millimetre.
- **Sensor through a slot, not a hole.** The sensor's dome has to poke out of the front of the
  base, and the sled goes in from below. So the front wall has a U-shaped slot open to the bottom
  edge, and the sled carries an upstand that closes the slot under the dome.
- **Hanging loop centred**, on the cap. The ornament will hang slightly off plumb if the parts on
  the sled are off-centre; the envelope asks for the centre of mass within 3 mm of the axis.
- **No name band.** The picture gets the height. Shade bands bottom-up: collar 6, margin 2,
  picture 56, margin 3, rim 3 = 70. The rim's lead-in must stay clear of the picture.

### The picture

- Picture area 54 mm wide (along the front face) by 56 mm tall, feather 5 mm at the sides.
- The photo is in the owner's Photos library (the path is in the conversation); it is copied to
  `lithophane-ornament/photo/` at build time and never committed. Its background is already
  blank, so no people mask to start with; `make mask` remains if the preview wants one.
- The photo is tall (2:3) and the area is nearly square, so it is cropped to the two heads: from
  the top of his hair to about her shoulder. `CROP` and `make preview` set it, as in the lamp.
- At this size his face is about 25 mm across. The bold shapes (hair, glasses, the white sweater)
  carry it.
- Wall thickness, tone and relief side as the lamp: 0.6 to 2.8 mm, relief outside. The plain back
  is thinned to `t_plain = 0.9` to save about 3 g (the lamp uses 1.2); if the back shows the LEDs
  as bright spots, go back to 1.2.
- Light model: `light_z` = the LED board's face, `light_d = 26` (the ring of LEDs), other values
  as the lamp. A guess until one is lit.
- Print: the lamp's shade settings and painted seam, scaled. About 2 h and 18 g, to be confirmed
  by slicing.

### Reusing the lamp's scripts

The ornament does not copy `litho.py` and its modules. Its Makefile runs
`../lithophane-lamp/litho.py` with its own sizes. `Params` already takes the outline, height and
band heights as options. Three things the lamp's scripts need, each added without changing what the
lamp builds (its tests must still pass, and its outputs must not change):

- the side feather (`FEATHER_S`, fixed at 12 mm) becomes an option;
- a way to have no name band (`name_band_h = 0` or an empty name), if it does not work already;
- the gap under the picture (`zones()` fixes it at 3 mm and gives the top margin whatever is
  left) becomes an option, so the bands above come out as listed.

The cap, base, sled, stand-ins and checks are a new `ornament.scad` in the new folder, with the
`outline2d()` module from `lamp_base.scad` (copied: OpenSCAD has no clean way to share it and
projects are self-contained). A test keeps the numbers shared with the Makefile in step, as the
lamp's `test_params_sync.py` does.

This is a deliberate exception to "each project is self-contained": two copies of the tone and
mesh code would drift.

## Weight budget

Estimates, to be replaced by sliced and weighed numbers.

| | g |
|---|---|
| Shade | 18 |
| Base | 7 |
| Cap | 4 |
| Sled, screws | 4 |
| Electronics, wires included | 12 or less |
| **Total** | **45** (limit 48) |

If the sliced parts come out over the limit, the shade gets shorter first (each 5 mm is about
1.3 g), then the electronics allowance is cut. Walls are not thinned.

## The electronics envelope (`ELECTRONICS.md`)

This is the document the electronics agent works from. It is generated in part from the model, so
the numbers cannot drift: `make envelope` echoes the cavity and interface dimensions from
`ornament.scad` into a table, and `img/envelope.png` is a dimensioned render of the cavity with
the stand-in parts. Its content:

### Assumed parts (stand-ins in the model)

| Part | Stand-in size, mm | Source | Status |
|---|---|---|---|
| Controller: Seeed XIAO ESP32-C6 | 21 x 17.8 x 5, USB-C on a short edge | Seeed wiki, CNX Software | published sizes; the owner has one. **Fixed.** |
| LED board: Freenove 8-LED round board | 32 across, 5.5 thick overall; two 3-pin connectors on the back, on opposite edges, each 7.25 wide and centred on its edge, inside the outline | measured by the owner | measured; mounting holes, if any, not measured, so it is held by clips at its rim |
| Motion sensor: AM312 | dome about 10 across; 12 across x 25 long with pins | retailer listings | **placeholder** until the ordered sensors arrive: dome diameter and body length to be measured, then the slot fit-tested |
| Cell: one protected lithium-polymer cell | 30 x 12 x 4 (about 150 mAh, 4 g) | typical size | the other agent chooses, within the largest cell the fit check passes; `ELECTRONICS.md` publishes that size. A 35 x 25 x 5 cell does not fit and is too heavy. |
| Room for a boost board | 12 x 10 x 4 | typical | optional |

### Space

- The cavity: the shade's outline shrunk by 1.2 mm (57.6 x 37.6 mm at its widest, pointed at both
  ends), from the top of the floor plate (z = 1.2) to the underside of the LED board (about
  z = 21 under its connectors, z = 23.5 elsewhere). The two pointed ends beyond x = +-22 belong to the screw bosses.
- The LED board is held on posts at the top of the sled, LEDs up, centred, connectors towards
  +-x, its face at about z = 27 (1 mm under the top of the base). Nothing may stand above the LED board's face.
- Everything is fastened to the sled. Nothing is fastened to the base or the shade.

### Fixed interfaces (the shell is built round these)

| Interface | Where |
|---|---|
| Sensor dome | Front of the base (-y), on the centre line, axis horizontal, centre at about z = 9, dome standing about 3 mm proud of the wall |
| USB-C port | Through the floor plate, pointing down, behind the sensor; a recess round it takes a cable's plug body up to 12 x 7 mm |
| LED board | Flat, centred, facing up, at the top of the base, connectors towards +-x |
| Controller | XIAO ESP32-C6, upright, port down, behind the sensor |
| Screws | Two M2, at x = +-25 |

If the other agent needs one of these moved, that is a change to the shell and comes back here.

### Requirements on the electronics

- **Mass:** 12 g or less, wires included. Centre of mass within 3 mm of the vertical axis.
- **Cell:** one lithium-polymer cell with its own protection circuit. The charge current of the
  chosen controller board must be confirmed (sources give 100 mA and 350 mA for the XIAO
  ESP32-C6) and must not exceed the cell's rated charge current. No cell is chosen before that.
- **Heat:** continuous power in the base 0.5 W or less (about 100 mA from USB), so the closed PLA
  shell stays well under its softening point. Brightness limited in the program to hold this.
- **Sleep:** the LED board's supply is switched off in sleep (each WS2812-type LED draws about
  0.6 mA while dark). Target under 150 uA asleep, sensor included.
- **LED supply:** the WS2812B datasheet gives 3.7 V minimum, and a lithium cell spends much of its
  charge below that. Decide between running direct from the cell and a boost board; room for one
  is reserved.
- **Wake:** the sensor's output goes to a pin that can wake the controller from deep sleep (on the
  XIAO ESP32-C6: GPIO0 to GPIO2 only).
- **Cable sensing:** the controller must know when USB power is present (on the XIAO the 5 V pin
  is dead on battery, so a divider from it to an input works).
- **Radio:** keep the cell and wiring off the controller's antenna end.
- **Assembly:** soldered wires, no pin headers left standing; everything removable on the sled
  without unsoldering from the shell.

### Behaviour the owner asked for (context for the program, not designed here)

- On battery: dark and asleep; lights when someone walks past; goes dark again.
- On a USB cable: always on, charging.
- Controlled from Home Assistant.
- Proposed and not yet confirmed by the owner: warm white, about a 1 s fade up, 30 s hold after
  the last movement.

### What the electronics agent sends back

A parts list with each part's measured or datasheet size and mass; where each sits on the sled
(position and orientation in the frame above); how each is held (screw holes, clips, tape); the
wire runs; and the total mass. The sled is then modelled round that.

## Checks and tests

- `make check`: stand-in shade against base, spigot, cap and sled; stand-in parts against the
  cavity and each other; the LED board passing up through the base. Empty intersections pass.
- pytest, as in the lamp: shared numbers in step; the shade is a closed solid; the picture is the
  right way round; band heights add up; the bore clears the LED board's light.
- Fit tests (small prints): the spigot and a slice of collar; one end of the cap; a screw boss
  with the sled's end; the sensor slot with its upstand. Labelled as the repo does.
- The lamp's own tests and `make check` still pass, and its stand-in shade is unchanged byte for
  byte, after the three additions to its scripts.

## Project housekeeping (repo rules)

- New folder `lithophane-ornament/`: `ornament.scad`, `Makefile`, `render.scad`, `make images`
  into `img/`, `README.md` with the pictures at the top, `DESIGN.md` with a dated first entry,
  `ELECTRONICS.md`, tests, print files for base, cap, sled and fit tests.
- README pictures use the lamp's drawn stand-in picture, never the owner's photo. `photo/` and
  `out/` are git-ignored, as in the lamp.
- Root `README.md`: a row and thumbnail. `CLAUDE.md`: the build commands.
- `lithophane-lamp/README.md` still says "not yet printed". The owner reports it printed well:
  correct the status note (the puck sizes stay marked as placeholders unless he gives measurements).
- Tree supports, if any part needs supports (the owner's standing preference). None should.

## Left to the builder

- The sled's carrier shape, until the electronics agent's layout comes back: for now, mounts for
  the stand-ins in a plausible arrangement (sensor front centre, controller upright behind it,
  cell beside or behind, LED board on posts).
- Exact spigot, plug, boss and slot dimensions; the loop's shape (it must print without support,
  cap upside down or loop-up, builder's choice).
- How `make envelope` writes the table.
- Print settings beyond "the lamp's, scaled".

## Open risks

- The sensor is not measured yet. The slot depends on it; the slot's fit test waits for it.
- How evenly eight LEDs on a 26 mm ring light a 70 mm shade from below is unproven; the lamp
  suggests it works.
- 45 g is heavy for a thin branch.
- The sensor needs a clear view of the room; branches across the dome will blind it.

## Open questions (raised after the first mock-up, not yet decided)

- **A Mount Baker theme on the base.** Three ways were put to the owner: the base's top edge as
  the mountain's skyline in front of the lit shade (the designer's pick; the shade then sits in a
  shallow groove, about 2 g more); a raised relief on the base wall in one colour; the same relief
  in two colours (a filament swap on every layer). The outline would come from public elevation
  data. Which of the three, and from which side the mountain is seen, are the owner's to choose.
- **Which photo.** The owner may switch to a second photo: a night scene, the couple small under
  the Milky Way. Simulated at this size the couple are about 12 mm tall in a crop and read as
  silhouettes; the stars do not print; the plain wall would need to be dark and thick to match.
  Options put to him: the embrace alone, the night scene alone, or the embrace on the front and
  the night scene on the back (the skyline then stays low all round).

Both change the shell, so the design is not approved until they are settled.
