# forge

Parametric 3D-printing projects: OpenSCAD sources, build scripts, and print-ready STL / 3MF files.
Designed and printed on a Bambu Lab P2S (0.4 mm nozzle, AMS).

## Projects

| &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp; | Project | What it is | Print this |
|---|---|---|---|
| <img src="trim-kit-case/img/closed.png" width="220"> | [trim-kit-case](trim-kit-case/) | Hinged case for the Bambu Lab trimming tool kit: 10 snap-in blade seats, a handle clip, a hidden hinge stop that lets it stand open, a magnet latch and two-colour inlays. | `trim_case_print.3mf` (body and lid on one plate, P2S / PETG Matte settings included) |
| <img src="lens-wipe-box/img/tower.png" width="140"> | [lens-wipe-box](lens-wipe-box/) | Desk dispenser tower for individually wrapped lens wipes (plus an earlier box). You pull the bottom wipe out of the front. | `lens_wipe_tower.stl`, `lens_wipe_tower_lid.stl`, `lens_wipe_tower_weight.stl`, `lens_wipe_tower_weight_cover.stl` |
| <img src="desk-dial-pod/img/pod_back.png" width="220"> | [desk-dial-pod](desk-dial-pod/) | Round pod for a 1.28" round display and a XIAO ESP32S3, off the edge of a monitor at eye level. Slides onto a Command-strip bracket; two-colour accent ring round the window. | `desk_dial_pod.3mf` (whole plate, P2S profile included) |
| <img src="desk-dial-knob/img/assembly.png" width="220"> | [desk-dial-knob](desk-dial-knob/) | A rotary-encoder knob in a round head on a neck, gel-taped under a desk. A NeoPixel lights a thin ring of colour at the knob's base. | `desk_dial_knob_housing.3mf`, or the `desk_dial_kh_*.stl` parts |
| <img src="desk-accent-case/img/stacked.png" width="220"> | [desk-accent-case](desk-accent-case/) | Slim case for a XIAO ESP32S3 and an 8-LED stick, stuck under a monitor's edge to light the stand plate. | `desk_accent.3mf`, or `desk_accent_stacked_*.stl` |
| <img src="freezer-bin/img/bin.png" width="220"> | [freezer-bin](freezer-bin/) | Open-front stackable bin with a graded field of round holes and a solid floor, as deep as a P2S bed will take. Stacked, the front of every bin stays open and a melt is caught rather than poured onto the bin below. A shallow second bin parks in front of it without blocking the reach. | `freezer_bin_print.3mf` (373 g, 8 h 54 m in SUNLU PETG 2.0, P2S profile included); `freezer_bin_divider_print.3mf` for two press-in dividers (90 g, 1 h 48 m); `freezer_bin_mini_print.3mf` for two shorter bins on one plate (607 g, 14 h 04 m); `freezer_bin_low_print.3mf` for the low bin (171 g, 4 h 11 m) and `freezer_bin_low_divider_print.3mf` for two of its dividers (25 g, 39 m); `freezer_bin_cold_test_print.3mf` to freeze first |
| <img src="stocking-hanger/img/hanger.png" width="220"> | [stocking-hanger](stocking-hanger/) | Sprung clip for the front edge of a mantelpiece, with a spiral hook underneath for a stocking. Holds by spring alone — no screws, no adhesive. One parameter cuts it for any mantle thickness. | `stocking_hanger.stl` (18.35 mm mantle, 7.3 g, 23 m); `make MANTLE=25.4` for 1 in |
| <img src="yarn-bowl/img/bowl.png" width="220"> | [yarn-bowl](yarn-bowl/) | Weighted yarn bowl: a scoop from the rim ends in a swirl that catches the yarn, with two needle holes beside it; a serif L, printed separately, is inlaid on the far side. Carved outside, second-colour rim. 8.5 oz of steel weights go into the floor at a print pause. Not yet printed. | `yarn_bowl.3mf` (four parts: bowl, base, rim, support blocker; no settings embedded; pause at layer 29 for the weights); `yarn_bowl_smooth.3mf` for the same bowl without the carving; `yarn_bowl_inlay_print.3mf` for the L with its support (31 m, 4.5 g, Super Tack, settings included); `yarn_bowl_slot_test.3mf`, `yarn_bowl_inlay_test.stl` and `yarn_bowl_texture_test.stl` first |
| <img src="lithophane-lamp/img/lit.png" width="220"> | [lithophane-lamp](lithophane-lamp/) | Table lamp with a lithophane shade: a script turns a photo and a name into a pointed-oval shade that shows the picture when the light is on. Matching base for a round USB LED puck (LED Lamp Kit 001), and a cap for the top. Not yet printed. | `lamp_base_print.3mf` (`lamp_base.stl`), `lamp_cap_print.3mf` (`lamp_cap.stl`); the shade is built from your own photo with `make shade`; `lamp_tests_print.3mf` (puck ring, groove end and cap end) first |

Each project folder has a `README.md` (pictures, printing, hardware), a `DESIGN.md` (intent, decisions, fit-test results) and a `Makefile`.

## Printing

Download the 3MF or STL from the project folder and open it in Bambu Studio (or any slicer).
Each project has small fit-test pieces. Print them first if your printer or filament differs from
the one these were tuned on.

STL and 3MF files are stored with [Git LFS](https://git-lfs.com). To clone them, run
`git lfs install` once before `git clone`. Downloading single files from the GitHub web page works without it.

## Building from source

Requirements:
- [OpenSCAD](https://openscad.org) 2025 or later, with the manifold backend.
- Python 3, plus [pytest](https://pytest.org) for the desk-dial projects' `make test`.
- For `lithophane-lamp`: numpy and Pillow, installed into a local environment by `make venv`.
- Bambu Studio, for the `trim-kit-case`, `freezer-bin` and `yarn-bowl` inlay print files.

```sh
cd trim-kit-case && make          # print file and two-colour halves
cd trim-kit-case && make tests    # fit-test pieces
cd lens-wipe-box && make
cd desk-dial-pod && make && make test     # STLs; geometry checks (needs pytest)
cd desk-dial-knob && make && make test
cd desk-accent-case && make
cd freezer-bin && make && make check     # STLs, print 3MFs, cold test; stacking interference check
cd stocking-hanger && make && make check # STL and grip test; tip clearance check
cd yarn-bowl && make print && make tests # yarn_bowl.3mf, slot and texture tests (slow: carved wall)
cd lithophane-lamp && make venv && make && make test   # base STL; pytest (numpy, Pillow)
cd lithophane-lamp && make shade PHOTO=photo/family.jpg # the shade from your own photo -> out/shade.stl
```

## License

[CC BY-NC-SA 4.0](LICENSE): free to print, share and remix for **non-commercial** use, with
credit, and remixes must use the same licence. **No commercial use** (selling prints, files or kits,
or using the designs in a product) without a separate licence from the author. For commercial
licensing, contact [@louisalexander](https://github.com/louisalexander).
