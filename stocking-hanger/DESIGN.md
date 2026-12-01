# Stocking hanger: design log

A sprung clip for the front edge of a mantelpiece, with a spiral hook underneath for a stocking.

## Provenance

This started from a downloaded model — a 1 in mantle hanger, supplied as an STL and a Bambu
project — which hung on the right edge but was cut for a 1 in mantle, where ours is 18.35 mm.

Nothing here is derived from that mesh. The reference files stay on the local disk, as with
`freezer-bin`. What is in this repo is a fresh parametric model: the reference was *measured*,
the construction behind it worked out, and that construction written from scratch with the mantle
thickness as the input. The measuring is written up below because it is the reason the parameters
are what they are.

A caveat worth stating plainly: the construction turned out to be simple enough that this model,
built at `mantle = 25.4`, lands within 0.014 mm of the reference outline. It is a reimplementation
rather than a copy, but it is a close one.

## 2026-11-30: reading the reference

The reference is a straight prism: every vertex sits exactly on one profile outline, extruded
20 mm, with a ribbon exactly 3.000 mm thick. So the whole design is a 2D centreline plus a
thickness.

Pulling the centreline out and plotting its curvature against arc length gave three flat runs and
nothing else:

| arc length | radius | element |
|---|---|---|
| 0 – 30.0 mm | ∞ | straight arm |
| 30.0 – 83.3 mm | +14.500 | clamp arc |
| 83.3 – 147.3 mm | −11.919 | hook arc |

Circle fits on the boundary confirmed it to the fourth decimal:

- clamp centre (25.0395, −34.4932), outer R **16.000**, inner R **13.000**, max residual 0.0000;
- hook centre offset from it by exactly (−13.000, +23.000), outer R **13.4189**, inner R
  **10.4199**, so `hook_r` = **11.9194**;
- distance between the two centres 26.4200 against `clamp_r + hook_r` = 26.4194 — the arcs are
  **externally tangent** to 0.0006 mm, which is why the curvature steps rather than blends;
- the arm cap and the hook tip are both plain r = 1.5 semicircles;
- the hook tip finishes at **0.0006°** from the hook centre, i.e. exactly level with it.

Two relations fell out, and both are exact on the reference:

- **mouth** `= 2 * clamp_r - band` = 26.000, against a 25.4 mantle: a clearance of **0.600**;
- the clamp carries **29.4767°** past the half turn, and the hook arc sweeps **299.4773°**
  = 270 + 29.4767. So the carry-past and the hook's tail are the same number, which is what puts
  the tip level with the hook centre.

### The grip, in closed form

The narrowest point of the clip is the top of the hook arc, not the mouth. With the clamp
carried `alpha` past the half turn, the hook centre lands at

    hook_c = clamp_c + (clamp_r + hook_r) * [cos(-90 - alpha), sin(-90 - alpha)]

and the clear gap between the underside of the arm and the top of the hook arc is

    grip = clamp_r - hook_r - band + (clamp_r + hook_r) * cos(alpha)

That gives 22.5802 against 22.582 measured off the mesh — agreement to 0.002 mm. Inverted,

    alpha = acos((grip + band + hook_r - clamp_r) / (clamp_r + hook_r))

which is what the model actually does: you give it the mantle and the preload, and it solves for
the carry-past that lands the grip exactly there. `clamp_r` comes from the mouth rule,
`clamp_r = (mantle + mouth_clear + band) / 2`.

Measured preload on the reference: 25.4 − 22.582 = **2.8198**, taken as `preload = 2.82`.

### Validation

Built at `mantle = 25.4`, the model reproduces the reference outline to a **maximum deviation of
0.0135 mm, mean 0.0017 mm** — faceting, nothing more. Echoed values against measured:

| | model | measured |
|---|---|---|
| `clamp_r` | 14.5 | 14.500 |
| `alpha` | 29.4774° | 29.4767° |
| hook sweep | 299.477° | 299.4773° |
| `hook_c` | (−13.0005, −37.4994) | (−13.0005, −37.5001) |
| `grip` | 22.580 | 22.582 |

That is the real check on the reverse engineering: the construction is right, not merely close.

## 2026-11-30: cutting it for the measured mantle, 18.35 mm

The brief started as "2/3 in", which is where the first cut was made, but the mantle was then
measured properly: **18.35 mm**. That is the default now. 2/3 in (16.933) was a stand-in for a
number nobody had taken yet, and it is not worth keeping as a default that fits nothing in
particular — `MANTLE=` covers anyone who wants a nominal size.

From the two rules:

- `clamp_r` = (18.35 + 0.6 + 3) / 2 = **10.975** (was 14.5 on the 1 in reference)
- `grip` = 18.35 − 2.82 = **15.53**
- `alpha` = **31.721°** (was 29.4774°)
- `hook_r` stays **11.9194** — the brief was to keep the hook the size it was, and nothing in the
  re-cut touches it. Measured back off the STL: hook arc inner 10.4194, outer 13.4194.

Measured back off the built STL: grip **15.5303** at x = −12.20 (target 15.53, so +0.0003 of
faceting), mouth **18.9500**, ribbon **3.0000 mm** on all three elements (arm y −1.5..1.5, clamp
9.4750/12.4750, hook 10.4194/13.4194), outline simple and the solid watertight with Euler number
2. Overall 43.97 × 45.37 × 20 mm, 8138 mm³; **22 min 44 s and 7.28 g** sliced on the P2S profile
the reference project carried, and 7 min 21 s / 2.39 g for the 6 mm grip test.

Holding `preload` at 2.82 is the deliberate choice here: the spring interference that made the
reference grip a 1 in mantle is exactly the interference this one has on an 18.35 mm mantle, so
it should feel much the same going on.

### What gets stiffer, and why that is the thing to watch

It will not *feel* quite the same, because the clamp is now a tighter bend carrying the same
spread. `clamp_r` drops from 14.5 to 10.975, and a C-clip's stiffness goes roughly as 1/R³, so
expect something like **2.3× the force** to seat it, with the strain concentrated in the clamp.
That is the reason the README steers towards PETG for small sizes, and the reason `preload` is
exposed rather than baked in: on a 1/2 in clip, dropping it is the right first move.

This is inherent, not a flaw in the construction. The gap *is* the clamp diameter, so there is no
way to close the gap without tightening the bend.

### The check that matters

Shrinking `mantle` moves the hook group towards the clamp. The failure mode is the free tip
ending up close enough to the clamp to weld to it in the print, which would quietly turn the
spring into a ring. `part="tip_check"` intersects a disc of `band/2 + print_clear` at the tip
with the arm and the clamp, and has to come out empty.

It passes at 1 in, 3/4 in, 18.35 mm and 1/2 in. Confirmed it is not a vacuous check by raising
`print_clear`: empty at 1.2, 3.0 and 5.0, non-empty at 6.0. So the real clearance at the default
size is between 5 and 6 mm, against the 1.2 asked for. (A thinner mantle pulls the tip in, so
this is the number to re-check after any change to `mantle`.)

### Orientation

Printed flat, as the STL comes out: the profile in the bed plane, the 20 mm width as height. The
clip bends in the plane of the profile, so the spring load runs along the extrusions instead of
across the layer lines. The reference project used the same orientation, and it is the one thing
about this part that is not worth second-guessing — on end, it would snap at the clamp.

## Open

- Not yet printed or hung on a real mantle. `preload = 2.82` is inherited from the reference's
  1 in geometry and has not been tested at 18.35 mm; the grip test exists so that costs 7 minutes
  rather than a failed part.
- `arm = 30` is the reference's length and was not questioned. A deeper mantle might want more,
  and nothing in the model stops it.
