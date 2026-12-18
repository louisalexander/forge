# Lithophane lamp: the shade from a photo (Python), the base (OpenSCAD), README pictures.
PY = .venv/bin/python
OSC = openscad --backend=manifold
.DEFAULT_GOAL := all
# The shade's outline; the base follows the same numbers.
SHADE_W ?= 150
SHADE_D ?= 70
TIP_R   ?= 6
# The photo (kept out of git, with everything made from it: photo/ and out/).
PHOTO ?= photo/family.jpg
# The people mask belongs to its photo: photo/family.jpg -> photo/family_mask.png (make mask).
MASK  ?= $(basename $(PHOTO))_mask.png
# The tone test's window: mm along the front face (0 = middle), then mm up the shade. Put two faces in it.
TONE  ?= -10,60,58,106
# The part of the photo to use: left, top, right, bottom as fractions. These two are set for the
# photo this lamp was made for; for another photo pass CROP= (empty, the whole photo) and your own TONE.
CROP  ?= 0.12,0.27,0.92,0.654
# The words in the band under the picture on the front face.
NAME ?= Summer 2025
# A caption low on the back face, in a band like the name's. Empty leaves the back plain.
BACK ?=
# 1: everything in the photo but the people becomes the plain wall (needs the mask). 0 keeps the background.
BG_PLAIN ?= 1
# Which side the picture's relief is on: inside (the unlit lamp looks plain) or outside (crisper).
RELIEF ?= outside
LITHO_ARGS ?=
LITHO = $(PY) litho.py shade --shade-w $(SHADE_W) --shade-d $(SHADE_D) --tip-r $(TIP_R) --relief $(RELIEF) --name "$(NAME)" $(if $(BACK),--back-text "$(BACK)") $(LITHO_ARGS)
FROM_PHOTO = --photo $(PHOTO) $(if $(wildcard $(MASK)),--mask $(MASK) --bg-plain $(BG_PLAIN)) $(if $(CROP),--crop $(CROP))
FORCE:
.PHONY: venv test standin shade tone-test preview mask all tests check images print print-check print-base
venv:
	python3 -m venv .venv
	$(PY) -m pip install -q -r requirements.txt
test:
	$(PY) -m pytest tests -q

# The stand-in shade (a drawn picture, no real person): full detail, and a coarse one for OpenSCAD.
standin:
	$(LITHO) --standin -o .build/shade_standin.stl
	$(LITHO) --standin --pitch 1.0 -o .build/shade_render.stl

# The real shade, and a one-hour slice of its front face to check tone before the long print.
shade:
	$(LITHO) $(FROM_PHOTO) -o out/shade.stl
tone-test:
	$(LITHO) $(FROM_PHOTO) --tone-test=$(TONE) -o out/tone_test.stl

# A simulated lit picture of the real shade, to judge crop and tone before printing anything.
preview:
	$(LITHO) $(FROM_PHOTO) --preview out/preview.png

# ---- Bambu Studio print files (P2S), settings from print_file.py ----
# Bambu Studio's CLI merges each setup's profiles into project settings by slicing a small seed part.
# NOZZLE, for the shade: 0.4 (what the tone tests were printed with; about 8.5 h) or 0.2 (finer lines; 14 to 21 h).
NOZZLE ?= 0.4
BAMBU ?= /Applications/BambuStudio.app/Contents/MacOS/BambuStudio
.build/print/%/project_settings.config: print_file.py
	$(PY) print_file.py profiles .build/print/$* --setup $*
	@mkdir -p .build/print/$*/seed
	$(BAMBU) --slice 0 --outputdir $(CURDIR)/.build/print/$*/seed \
		--load-settings ".build/print/$*/machine.json;.build/print/$*/process.json" \
		--load-filaments ".build/print/$*/filament.json" \
		--export-3mf seed.3mf lamp_groove_end.stl > .build/print/$*/seed.log 2>&1
	$(PY) print_file.py project .build/print/$*/seed/seed.3mf $@ --setup $*
.PRECIOUS: .build/print/%/project_settings.config
PACK = $(PY) print_file.py pack $@ --settings .build/print/$(1)/project_settings.config --machine .build/print/$(1)/machine.json

# The shade (out/shade_print.3mf, kept out of git): seam painted up one pointed end, PLA Matte.
# Run `make shade` first.
print: out/shade_print.3mf
out/shade_print.3mf: .build/print/$(NOZZLE)/project_settings.config FORCE
	$(call PACK,$(NOZZLE)) out/shade.stl --seam +x
# Slice it and report time, grams and where the outer walls start (they should all be at the painted end).
print-check:
	@mkdir -p .build/print/$(NOZZLE)/check
	$(BAMBU) --slice 0 --outputdir $(CURDIR)/.build/print/$(NOZZLE)/check out/shade_print.3mf > .build/print/$(NOZZLE)/check.log 2>&1
	$(PY) print_file.py seams .build/print/$(NOZZLE)/check/plate_1.gcode --machine .build/print/$(NOZZLE)/machine.json

# The base, the cap, and the three fit tests on one plate: 0.4 mm nozzle, 0.20 mm layers, Bambu PLA Wood.
print-base: lamp_base_print.3mf lamp_cap_print.3mf lamp_tests_print.3mf
lamp_cap_print.3mf: lamp_cap.stl .build/print/base/project_settings.config
	$(call PACK,base) lamp_cap.stl --seam +y
lamp_base_print.3mf: lamp_base.stl .build/print/base/project_settings.config
	$(call PACK,base) lamp_base.stl --seam +y
lamp_tests_print.3mf: lamp_puck_ring.stl lamp_groove_end.stl lamp_cap_end.stl .build/print/base/project_settings.config
	$(call PACK,base) lamp_puck_ring.stl lamp_groove_end.stl lamp_cap_end.stl

# The people mask (macOS): lets the script soften the background without touching the faces.
mask:
	swift mask.swift $(PHOTO) $(MASK)

# ---- base and fit tests (OpenSCAD) ----
DEFS = -D shade_w=$(SHADE_W) -D shade_d=$(SHADE_D) -D tip_r=$(TIP_R)
all: lamp_base.stl lamp_cap.stl
tests: lamp_puck_ring.stl lamp_groove_end.stl lamp_cap_end.stl
# Always rebuilt (a second or two each): the outline comes from the command line, not from a file.
lamp_%.stl: lamp_base.scad FORCE
	$(OSC) $(DEFS) --export-format=binstl -D 'part="$*"' -o $@ $<

# The shade standing in its groove must share no volume with the base, the LED puck or the cap:
# "Current top level object is empty." Uses the coarse stand-in shade.
CHECK_DEFS ?=
check: lamp_base.scad
	@mkdir -p .build
	@$(LITHO) --standin --pitch 1.0 -o .build/shade_render.stl >/dev/null
	@rm -f .build/check.stl
	@$(OSC) $(DEFS) $(CHECK_DEFS) -D 'part="check"' -o .build/check.stl $< 2>&1 | \
		grep -E 'top level object is empty|Top level object is a|WARNING|ERROR' || true
	@test ! -s .build/check.stl && echo "check: PASS (shade clears base, LED puck and cap)" || \
		(echo "check: FAIL -- see .build/check.stl"; exit 1)

# ---- README pictures: all from the drawn stand-in, straight from the source ----
SHOT = $(OSC) $(DEFS) --autocenter --viewall --imgsize=900,700 --colorscheme=Tomorrow
images:
	mkdir -p img .build
	$(LITHO) --standin --preview img/lit.png
	$(LITHO) --standin --pitch 0.5 -o .build/shade_img.stl
	$(SHOT) --camera=0,0,0,74,0,22,0  -D 'view="lamp"'  -o img/lamp.png render.scad
	$(SHOT) --camera=0,0,0,66,0,200,0 -D 'view="inside"' -o img/inside.png render.scad
	$(SHOT) --camera=0,0,0,55,0,205,0 -D 'view="base"'  -o img/base.png render.scad
	$(SHOT) --camera=0,0,0,50,0,25,0  -D 'view="under"' -o img/under.png render.scad
	$(SHOT) --camera=0,0,0,55,0,30,0  -D 'view="tests"' -o img/tests.png render.scad
	$(SHOT) --camera=0,0,0,55,0,30,0  -D 'view="cap"'   -o img/cap.png render.scad
