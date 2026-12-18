# Yarn bowl: STLs, the two-colour print file for the whole bowl, and the slot test piece.
SCAD = yarn_bowl.scad
OSC  = openscad --backend=manifold --export-format=binstl
.PHONY: all print tests tools images clean check-inlay check-inlay-fine check-sanding smooth

# the bowl in parts: the base with the weight channels and the bowl above it (dark wood, filament 1),
# the pale rim and pinstripe (filament 2), and a support blocker over the base
all: yarn_bowl.stl yarn_bowl_base.stl yarn_bowl_accent.stl yarn_bowl_block.stl

yarn_bowl.stl: $(SCAD)
	$(OSC) -D 'part="bowl"' -o $@ $<
yarn_bowl_base.stl: $(SCAD)
	$(OSC) -D 'part="base"' -o $@ $<
yarn_bowl_accent.stl: $(SCAD)
	$(OSC) -D 'part="accent"' -o $@ $<
yarn_bowl_block.stl: $(SCAD)
	$(OSC) -D 'part="block"' -o $@ $<

# the whole bowl as one object, no print settings embedded
print: yarn_bowl.3mf
yarn_bowl.3mf: yarn_bowl.stl yarn_bowl_base.stl yarn_bowl_accent.stl yarn_bowl_block.stl
	python3 pack_plate.py $@ "YarnBowl=yarn_bowl.stl@1,yarn_bowl_base.stl@1,yarn_bowl_accent.stl@2,yarn_bowl_block.stl@blocker"

# the smooth variant: the same bowl with no carving (texture="none"). The inlay is the same part:
# the carved bowl is smooth round the letter too, so one inlay fits both.
SMOOTH = -D 'texture="none"'
smooth: yarn_bowl_smooth.3mf
yarn_bowl_smooth.stl: $(SCAD)
	$(OSC) $(SMOOTH) -D 'part="bowl"' -o $@ $<
yarn_bowl_smooth_base.stl: $(SCAD)
	$(OSC) $(SMOOTH) -D 'part="base"' -o $@ $<
yarn_bowl_smooth_accent.stl: $(SCAD)
	$(OSC) $(SMOOTH) -D 'part="accent"' -o $@ $<
yarn_bowl_smooth.3mf: yarn_bowl_smooth.stl yarn_bowl_smooth_base.stl yarn_bowl_smooth_accent.stl yarn_bowl_block.stl
	python3 pack_plate.py $@ "YarnBowlSmooth=yarn_bowl_smooth.stl@1,yarn_bowl_smooth_base.stl@1,yarn_bowl_smooth_accent.stl@2,yarn_bowl_block.stl@blocker"
print: yarn_bowl_smooth.3mf

# slot test piece: a wall sector with the whole L slot and the needle holes, floor to rim, in the same parts
tests: yarn_bowl_slot_test.3mf yarn_bowl_texture_test.stl
# texture test: a slice of the plain wall, floor to rim, one colour
yarn_bowl_texture_test.stl: $(SCAD)
	$(OSC) -D 'part="texture_test"' -o $@ $<
yarn_bowl_slot_test.stl: $(SCAD)
	$(OSC) -D 'part="slot_test_bowl"' -o $@ $<
yarn_bowl_slot_test_base.stl: $(SCAD)
	$(OSC) -D 'part="slot_test_base"' -o $@ $<
yarn_bowl_slot_test_accent.stl: $(SCAD)
	$(OSC) -D 'part="slot_test_accent"' -o $@ $<
yarn_bowl_slot_test_block.stl: $(SCAD)
	$(OSC) -D 'part="slot_test_block"' -o $@ $<
yarn_bowl_slot_test.3mf: yarn_bowl_slot_test.stl yarn_bowl_slot_test_base.stl yarn_bowl_slot_test_accent.stl yarn_bowl_slot_test_block.stl
	python3 pack_plate.py $@ "SlotTest=yarn_bowl_slot_test.stl@1,yarn_bowl_slot_test_base.stl@1,yarn_bowl_slot_test_accent.stl@2,yarn_bowl_slot_test_block.stl@blocker"

# the L inlay (accent colour, printed standing up) and a patch of wall with its pocket to try the fit
tests: yarn_bowl_inlay_test.stl
all: yarn_bowl_inlay.stl
yarn_bowl_inlay.stl: $(SCAD)
	$(OSC) -D 'part="inlay"' -o $@ $<
yarn_bowl_inlay_test.stl: $(SCAD)
	$(OSC) -D 'part="inlay_test"' -o $@ $<

# the modelled support for the inlay, and the inlay's own print file: inlay and support as one
# object, with P2S / Super Tack / no slicer supports / no brim embedded (print_profile.py).
# Bambu Studio's CLI merges the profiles into project settings first (it segfaults on a 3MF
# that has none, hence the seed).
all: yarn_bowl_inlay_support.stl
yarn_bowl_inlay_support.stl: $(SCAD)
	$(OSC) -D 'part="inlay_support"' -o $@ $<
BAMBU ?= /Applications/BambuStudio.app/Contents/MacOS/BambuStudio
.build/print/project_settings.config: print_profile.py yarn_bowl_inlay.stl
	python3 print_profile.py .build/print
	$(BAMBU) --slice 0 --outputdir $(CURDIR)/.build/print/seed \
		--load-settings ".build/print/machine.json;.build/print/process.json" \
		--load-filaments ".build/print/filament.json" \
		--export-3mf seed.3mf yarn_bowl_inlay.stl > .build/print/seed.log 2>&1
	python3 print_profile.py --project .build/print/seed/seed.3mf $@
print: yarn_bowl_inlay_print.3mf
yarn_bowl_inlay_print.3mf: yarn_bowl_inlay.stl yarn_bowl_inlay_support.stl .build/print/project_settings.config pack_plate.py
	python3 pack_plate.py --settings .build/print/project_settings.config $@ "Inlay=yarn_bowl_inlay.stl@1,yarn_bowl_inlay_support.stl@1"
# the same inlay at 0.08 mm layers (0.08mm High Quality), for a smoother face
FINE = 0.08mm High Quality @BBL P2S
.build/print_fine/project_settings.config: print_profile.py yarn_bowl_inlay.stl
	INLAY_PROCESS="$(FINE)" python3 print_profile.py .build/print_fine
	$(BAMBU) --slice 0 --outputdir $(CURDIR)/.build/print_fine/seed \
		--load-settings ".build/print_fine/machine.json;.build/print_fine/process.json" \
		--load-filaments ".build/print_fine/filament.json" \
		--export-3mf seed.3mf yarn_bowl_inlay.stl > .build/print_fine/seed.log 2>&1
	python3 print_profile.py --project .build/print_fine/seed/seed.3mf $@
print: yarn_bowl_inlay_print_fine.3mf
yarn_bowl_inlay_print_fine.3mf: yarn_bowl_inlay.stl yarn_bowl_inlay_support.stl .build/print_fine/project_settings.config pack_plate.py
	python3 pack_plate.py --settings .build/print_fine/project_settings.config $@ "InlayFine=yarn_bowl_inlay.stl@1,yarn_bowl_inlay_support.stl@1"
check-inlay-fine: yarn_bowl_inlay_print_fine.3mf
	@mkdir -p .build/print_fine/slice
	@$(BAMBU) --slice 0 --outputdir $(CURDIR)/.build/print_fine/slice $< > .build/print_fine/slice.log 2>&1; echo "slicer exit $$?"
	@grep -m1 -h "total estimated time\|model printing time" .build/print_fine/slice/*.gcode || true
	@grep -m1 -h "total filament weight\|filament used \[g\]" .build/print_fine/slice/*.gcode || true
	@grep -m1 -h "^; layer_height = " .build/print_fine/slice/*.gcode || true
	@echo "support lines in g-code: $$(grep -c 'FEATURE: Support' .build/print_fine/slice/*.gcode)"
# slice the inlay print file and report time, filament and whether any slicer support appeared
check-inlay: yarn_bowl_inlay_print.3mf
	@mkdir -p .build/print/slice && rm -f .build/print/slice/*
	@$(BAMBU) --slice 0 --outputdir $(CURDIR)/.build/print/slice $< > .build/print/slice.log 2>&1; echo "slicer exit $$?"
	@grep -m1 -h "total estimated time\|model printing time" .build/print/slice/*.gcode || true
	@grep -m1 -h "total filament weight\|filament used \[g\]" .build/print/slice/*.gcode || true
	@grep -m1 -h "curr_bed_type" .build/print/slice/*.gcode || true
	@echo "support lines in g-code: $$(grep -c 'FEATURE: Support' .build/print/slice/*.gcode)"

# sanding test: just the swirl, for trying supports, sanding and finishes; carved and smooth
tests: yarn_bowl_sanding_test.stl yarn_bowl_sanding_test_smooth.stl
yarn_bowl_sanding_test.stl: $(SCAD)
	$(OSC) -D 'part="sanding_test"' -o $@ $<
yarn_bowl_sanding_test_smooth.stl: $(SCAD)
	$(OSC) $(SMOOTH) -D 'part="sanding_test"' -o $@ $<

# both sanding tests on one plate with their settings: PLA Wood, brim, supports on at
# Bambu's default support settings
SAND = .build/print_sanding
$(SAND)/project_settings.config: print_profile.py yarn_bowl_sanding_test_smooth.stl
	PRINT_JOB=sanding python3 print_profile.py $(SAND)
	$(BAMBU) --slice 0 --outputdir $(CURDIR)/$(SAND)/seed \
		--load-settings "$(SAND)/machine.json;$(SAND)/process.json" \
		--load-filaments "$(SAND)/filament.json" \
		--export-3mf seed.3mf yarn_bowl_sanding_test_smooth.stl > $(SAND)/seed.log 2>&1
	PRINT_JOB=sanding python3 print_profile.py --project $(SAND)/seed/seed.3mf $@
tests: yarn_bowl_sanding_test_print.3mf
yarn_bowl_sanding_test_print.3mf: yarn_bowl_sanding_test.stl yarn_bowl_sanding_test_smooth.stl $(SAND)/project_settings.config pack_plate.py
	python3 pack_plate.py --gap 25 --settings $(SAND)/project_settings.config $@ "SandingCarved=yarn_bowl_sanding_test.stl@1" "SandingSmooth=yarn_bowl_sanding_test_smooth.stl@1"
check-sanding: yarn_bowl_sanding_test_print.3mf
	@mkdir -p $(SAND)/slice
	@$(BAMBU) --slice 0 --outputdir $(CURDIR)/$(SAND)/slice $< > $(SAND)/slice.log 2>&1; echo "slicer exit $$?"
	@grep -h -m1 "total estimated time" $(SAND)/slice/*.gcode
	@grep -h -m1 "total filament weight" $(SAND)/slice/*.gcode
	@grep -h -E "^; (curr_bed_type|filament_settings_id|support_type|support_style|brim_type|brim_width|layer_height|wall_loops|enable_support|support_interface_top_layers|support_interface_spacing|support_object_xy_distance|support_threshold_angle|support_top_z_distance) =" $(SAND)/slice/*.gcode
	@echo "support lines in g-code: $$(grep -c 'FEATURE: Support' $(SAND)/slice/*.gcode)"

# sanding bow for the slot: the frame and four wedges on one plate, printed flat
tools: sanding_bow.stl
sanding_bow.stl: sanding_bow.scad
	$(OSC) -D 'part="plate"' -o $@ $<

# README images: the bowl views are drawn from the built parts
images: img/smooth.png img/smooth_front.png img/bowl.png img/front.png img/inlay.png img/inlay_support.png img/inside.png img/weights.png img/bottom.png img/slot_test.png img/texture_test.png img/sanding_test.png img/sanding_bow.png
IMG = openscad --backend=manifold --render --colorscheme=Tomorrow --viewall --autocenter
PARTS = yarn_bowl.stl yarn_bowl_base.stl yarn_bowl_accent.stl

img/bowl.png: render.scad $(SCAD) $(PARTS)
	@mkdir -p img
	$(IMG) -D 'view="bowl"' --camera=0,0,0,72,0,0,0 --imgsize=1000,820 -o $@ $<
img/front.png: render.scad $(SCAD) $(PARTS)
	@mkdir -p img
	$(IMG) -D 'view="front"' --camera=0,0,0,72,0,0,0 --imgsize=1000,820 -o $@ $<
SMOOTH_PARTS = yarn_bowl_smooth.stl yarn_bowl_smooth_base.stl yarn_bowl_smooth_accent.stl
img/smooth.png: render.scad $(SCAD) $(SMOOTH_PARTS)
	@mkdir -p img
	$(IMG) -D 'view="bowl"' -D 'variant="_smooth"' --camera=0,0,0,72,0,0,0 --imgsize=1000,820 -o $@ $<
img/smooth_front.png: render.scad $(SCAD) $(SMOOTH_PARTS)
	@mkdir -p img
	$(IMG) -D 'view="front"' -D 'variant="_smooth"' --camera=0,0,0,72,0,0,0 --imgsize=1000,820 -o $@ $<
img/inlay.png: render.scad $(SCAD) yarn_bowl_inlay.stl yarn_bowl_inlay_test.stl
	@mkdir -p img
	$(IMG) -D 'view="inlay"' --camera=0,0,0,70,0,70,0 --imgsize=900,700 -o $@ $<
img/inlay_support.png: $(SCAD)
	@mkdir -p img
	$(IMG) -D 'part="inlay_view"' --camera=0,0,0,62,0,28,0 --imgsize=900,760 -o $@ $<
img/sanding_test.png: render.scad $(SCAD) yarn_bowl_sanding_test.stl yarn_bowl_sanding_test_smooth.stl
	@mkdir -p img
	$(IMG) -D 'view="sanding_test"' --camera=0,0,0,70,0,12,0 --imgsize=1000,600 -o $@ $<
img/inside.png: render.scad $(SCAD) $(PARTS)
	@mkdir -p img
	$(IMG) -D 'view="inside"' --camera=0,0,0,38,0,0,0 --imgsize=1000,860 -o $@ $<
img/weights.png: render.scad $(SCAD) yarn_bowl_base.stl
	@mkdir -p img
	$(IMG) -D 'view="weights"' --camera=0,0,0,40,0,20,0 --imgsize=1000,760 -o $@ $<
img/bottom.png: render.scad $(SCAD) yarn_bowl_base.stl
	@mkdir -p img
	$(IMG) -D 'view="bottom"' --camera=0,0,0,35,0,20,0 --imgsize=1000,760 -o $@ $<
img/slot_test.png: render.scad $(SCAD) yarn_bowl_slot_test.stl yarn_bowl_slot_test_base.stl yarn_bowl_slot_test_accent.stl
	@mkdir -p img
	$(IMG) -D 'view="slot_test"' --camera=0,0,0,75,0,10,0 --imgsize=900,820 -o $@ $<
img/texture_test.png: render.scad $(SCAD) yarn_bowl_texture_test.stl
	@mkdir -p img
	$(IMG) -D 'view="texture_test"' --camera=0,0,0,75,0,20,0 --imgsize=760,820 -o $@ $<
img/sanding_bow.png: sanding_bow.scad
	@mkdir -p img
	$(IMG) -D 'part="view"' --camera=0,0,0,40,0,20,0 --imgsize=900,760 -o $@ $<

clean:
	rm -f *.stl *.3mf
