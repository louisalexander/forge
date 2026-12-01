# stocking-hanger

A sprung clip that hangs over the front edge of a mantelpiece, with a spiral hook underneath for
a Christmas stocking. No screws, no adhesive, no hardware: it holds on by spring alone, so it
comes off in January without leaving a mark.

| | |
|---|---|
| <img src="img/hanger.png" width="420"> | <img src="img/mantle.png" width="420"> |
| The clip as it prints, flat on the bed. | On the mantle: the arm lies on top, the clamp wraps the front edge, the hook spirals underneath. |
| <img src="img/parts.png" width="330"> | <img src="img/grip_test.png" width="420"> |
| The centreline is three tangent elements — straight arm (grey), clamp arc (red), hook arc (green). | The 6 mm grip test: the same clip, a slice of it, for trying the fit before a full print. |

## What it is

Everything is one ribbon of constant thickness, extruded flat. The centreline is three elements,
each tangent to the next:

1. a **straight arm** that lies on top of the mantle,
2. the **clamp**, an arc of `clamp_r` that wraps the front edge and carries on `alpha` degrees
   past the half turn, so the return leg starts rising back towards the arm,
3. the **hook**, an arc of `hook_r` curving the *other* way. It keeps rising for a moment — that
   rise is what grips — then falls away and spirals round to the free tip.

Because the last two curve in opposite directions, the narrowest point of the clip is not at the
mouth but part way in, on top of the hook arc. That is the grip, and it is deliberately
**narrower than the mantle**: sliding the clip on springs it open, and the spring load is what
holds it there.

## Sizing it to your mantle

Set one parameter. Everything else follows:

```sh
make                              # the default, an 18.35 mm mantle (the one measured)
make MANTLE=25.4                  # 1 in
make MANTLE=19.05                 # 3/4 in
```

| | default (measured) | 1 in |
|---|---|---|
| `mantle` | 18.350 mm | 25.400 mm |
| mouth, at the half turn | 18.950 mm | 26.000 mm |
| relaxed grip | 15.530 mm | 22.580 mm |
| `preload` (mantle − grip) | 2.820 mm | 2.820 mm |
| `clamp_r` | 10.975 mm | 14.500 mm |
| `alpha` past the half turn | 31.72° | 29.48° |
| overall, depth × height | 44.0 × 45.4 mm | 47.5 × 52.4 mm |

`hook_r` is **not** tied to the mantle: changing `mantle` moves the hook closer to the arm but
does not resize it, so the stocking end of the clip stays the same whatever edge it hangs on.

The two knobs worth touching are `preload` (how hard it grips — see the design log before raising
it on a small clip) and `arm` (how far back the arm reaches over the mantle, 30 mm by default).

## Printing

`stocking_hanger.stl` — 44.0 × 45.4 × 20 mm, 8.1 cm³. About **23 min and 7.3 g** on a P2S at
0.20 mm.

Print it **flat on the bed, exactly as the STL comes out**. The clip bends in the plane of the
profile, so printed flat the spring load runs along the extrusions. Stood on end it would be
pulling the layer lines apart, which is how these snap. No supports, no brim needed.

PLA works and is stiff. PETG is the safer choice if you want to take it on and off a lot, or if
you have sized it for a thin mantle — a smaller `clamp_r` means a tighter bend radius carrying
the same spread, so the strain in the clamp goes up as the clip gets smaller.

Four or five fit a plate; print one of each stocking.

## Fit test

`stocking_hanger_grip_test.stl` is the real clip cut down to a 6 mm slice — **7 min and 2.4 g**.
Print one, hang it on the actual mantle and check:

- it takes a firm push to seat, and does not slide off under a gentle tug;
- the arm sits flat on the mantle rather than tipping up at the back;
- the clip springs back when you take it off, with no whitening at the clamp.

Too loose, raise `preload`; too hard to fit, lower it. Then build the full-width one.

Because the test is an `intersection()` of the real part, it always matches the current design.

```sh
make stocking_hanger_grip_test.stl MANTLE=19.05
```

## Checks

```sh
make check            # tip clearance; "PASS" means the result is empty
make check MANTLE=12.7
```

Shrinking `mantle` pulls the hook in towards the clamp, so the one thing that can go wrong when
re-cutting the clip is the free tip ending up close enough to the clamp to fuse in the print.
`part="tip_check"` intersects a disc of `band/2 + print_clear` at the tip with the arm and clamp;
it has to come out empty. It passes down to a 1/2 in mantle with room to spare (at the default
size the real clearance is between 5 and 6 mm, against a `print_clear` of 1.2).

`stocking_hanger.scad` also asserts at build time that the mouth is wider than the mantle, that
the requested grip is reachable, and that neither radius is smaller than half the ribbon.

## Building

```sh
make            # images, stocking_hanger.stl, the grip test
make images     # README pictures -> img/*.png, from render.scad
make check
make clean
```

Any single part:

```sh
openscad --backend=manifold -D 'part="hanger"' -o out.stl stocking_hanger.scad
```

`part` is `hanger`, `grip_test` or `tip_check`.
