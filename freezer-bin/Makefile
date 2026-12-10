SCAD = freezer_bin.scad
OPENSCAD ?= openscad
SC = $(OPENSCAD) --backend=manifold

all: images freezer_bin.stl freezer_bin_mini.stl freezer_bin_low.stl \
     freezer_bin_divider.stl freezer_bin_low_divider.stl tests print

freezer_bin.stl: $(SCAD)
	$(SC) -D 'part="bin"' -o $@ $<

# The mini: a 112 mm bin exported lying on its back, which is the only orientation two of them
# fit a 256 x 256 bed in. See the header of freezer_bin.scad for what that is and is not worth.
freezer_bin_mini.stl: $(SCAD)
	$(SC) -D mini=true -D 'part="back_down"' -o $@ $<

# The low bin: a second design in this project (freezer_bin_low.scad), a shallow symmetric bin
# that parks in front of the full-size one. Bottom down, as exported -- it does not stack and has
# no flange, so there is no orientation trick here.
freezer_bin_low.stl: freezer_bin_low.scad
	$(SC) -D 'part="bin"' -o $@ $<

# The low bin's divider: a flat plate that presses into its side walls' own holes. Flat on the
# bed, label up, no supports.
freezer_bin_low_divider.stl: freezer_bin_low.scad
	$(SC) -D 'part="divider"' -o $@ $<

# Fit tests: the back-right corner of the rim and of the floor, each in its printed orientation.
# Print one of each and check that the top piece's flange takes the bottom piece without slop.
tests: freezer_bin_stack_test_top.stl freezer_bin_stack_test_bottom.stl freezer_bin_cold_test.stl \
       freezer_bin_break_test.stl freezer_bin_break_test_coarse.stl \
       freezer_bin_front_test.stl freezer_bin_front_test_plain.stl

freezer_bin_stack_test_top.stl: $(SCAD)
	$(SC) -D 'part="stack_test_top"' -o $@ $<

freezer_bin_stack_test_bottom.stl: $(SCAD)
	$(SC) -D 'part="stack_test_bottom"' -o $@ $<

# Break test: the back corner in its printed orientation. One is the bin as it ships; the other is
# the runner-up, kept so the choice can still be checked by hand rather than on paper. See README.
BT = $(SC) -D 'part="break_test"'

freezer_bin_break_test.stl: $(SCAD)
	$(BT) -o $@ $<

# The alternative that was not taken: fewer, bigger holes, fatter webs, a 2.4 mm wall. Pinned to
# hex, because that is the piece the 2026-11-23 entry weighed; it is a cell-size comparison, and
# letting it follow wall_pattern would turn it into a two-variable one.
freezer_bin_break_test_coarse.stl: $(SCAD)
	$(BT) -D 'wall_pattern="hex"' -D hex_af=24 -D hex_web=7.2 -D wall=2.4 -o $@ $<

# Front break test: the front corner in its printed orientation, the load case that broke the
# second full-size print. Two pieces, identical but for the inside corner fillets, so how much
# the fillets actually buy gets settled by hand rather than on paper. See README.
FBT = $(SC) -D 'part="front_break_test"'

freezer_bin_front_test.stl: $(SCAD)
	$(FBT) -o $@ $<

# The same corner without the fillets, which is what the bin had when it broke there.
freezer_bin_front_test_plain.stl: $(SCAD)
	$(FBT) -D corner_fill=0 -o $@ $<

# Cold test: a small bin with every feature at full size. Print two, load them, freeze them,
# then try the stack, the rail and the walls cold. See README.
freezer_bin_cold_test.stl: $(SCAD)
	$(SC) -D cold_test=true -D 'part="bin"' -o $@ $<

# A bin and the bin stacked on it must not share any volume: "Current top level object is empty."
# Run for the full-size bin and for the mini, which reshapes the flange and so has to re-prove it.
check: check-bin check-mini check-low check-divider check-low-divider

# The low bin's reach check: nothing of it may stand above the big bin's mouth surface anywhere a
# hand goes in, or the reason it exists is gone. The reference curve is the big bin's numbers
# written out as literals inside freezer_bin_low.scad -- see the comment there.
# Every stop, because a tab that misses its hole only shows up at the stop it misses. The assert
# inside freezer_bin_low.scad covers the case this cannot see -- a row with NO hole, where the tab
# degenerates to nothing and the intersection passes vacuously. See the comment there.
check-low-divider: freezer_bin_low.scad
	@mkdir -p .build
	@for k in -1 0 1; do \
		$(SC) -D 'part="divider_check"' -D div_stop_k=$$k -o .build/low_divider_check.stl $< 2>&1 \
		| grep -q 'top level object is empty' \
		&& echo "check low divider stop $$k: PASS (no interference)" \
		|| echo "check low divider stop $$k: FAIL"; \
	done

check-low: freezer_bin_low.scad
	@mkdir -p .build
	@rm -f .build/reach_check.stl
	@$(SC) -D 'part="reach_check"' -o .build/reach_check.stl freezer_bin_low.scad 2>&1 | \
		grep -E 'top level object is empty|Top level object is a' || true
	@test ! -s .build/reach_check.stl && echo "check low: PASS (reach clear)" || \
		(echo "check low: FAIL -- see .build/reach_check.stl"; exit 1)

# Every depth stop, because a tab that misses its hole only shows up at the stop it misses.
check-divider: $(SCAD)
	@for k in -1 0 1 2; do \
		$(SC) -D 'part="divider_check"' -D div_stop_k=$$k -o .build/divider_check.stl $< 2>&1 \
		| grep -q 'top level object is empty' \
		&& echo "check divider stop $$k: PASS (no interference)" \
		|| echo "check divider stop $$k: FAIL"; \
	done

check-bin: $(SCAD)
	@$(MAKE) --no-print-directory stack-check NAME=bin FLAGS=
check-mini: $(SCAD)
	@$(MAKE) --no-print-directory stack-check NAME=mini FLAGS="-D mini=true"

stack-check:
	@mkdir -p .build
	@rm -f .build/stack_check_$(NAME).stl
	@$(SC) $(FLAGS) -D 'part="stack_check"' -o .build/stack_check_$(NAME).stl $(SCAD) 2>&1 | \
		grep -E 'top level object is empty|Top level object is a' || true
	@test ! -s .build/stack_check_$(NAME).stl && echo "check $(NAME): PASS (no interference)" || \
		(echo "check $(NAME): FAIL -- see .build/stack_check_$(NAME).stl"; exit 1)

# Bambu Studio print files: the bin, and the two cold-test bins, with the P2S / SUNLU PETG 2.0
# settings from print_profile.py. Bambu Studio's CLI merges the profiles into project settings
# first (it segfaults on a 3MF that has none, hence the seed).
BAMBU ?= /Applications/BambuStudio.app/Contents/MacOS/BambuStudio

.build/print/project_settings.config: print_profile.py freezer_bin_stack_test_top.stl
	python3 print_profile.py .build/print
	$(BAMBU) --slice 0 --outputdir $(CURDIR)/.build/print/seed \
		--load-settings ".build/print/machine.json;.build/print/process.json" \
		--load-filaments ".build/print/filament.json" \
		--export-3mf seed.3mf freezer_bin_stack_test_top.stl > .build/print/seed.log 2>&1
	python3 print_profile.py --project .build/print/seed/seed.3mf $@

# The divider: a flat plate that presses into the side walls' own holes. Nothing on the bin
# changed to accept it, so a divider printed later still fits a bin printed today.
freezer_bin_divider.stl: $(SCAD)
	$(SC) -D 'part="divider"' -o $@ $<

print: freezer_bin_print.3mf freezer_bin_mini_print.3mf freezer_bin_low_print.3mf \
       freezer_bin_low_divider_print.3mf \
       freezer_bin_cold_test_print.3mf \
       freezer_bin_break_test_print.3mf freezer_bin_front_test_print.3mf \
       freezer_bin_divider_print.3mf

# Two dividers, one column: 203.8 x 123.6 each, so they only fit the bed stacked in Y.
freezer_bin_divider_print.3mf: freezer_bin_divider.stl .build/print/project_settings.config pack_plate.py
	python3 pack_plate.py $@ --machine .build/print/machine.json --cols 1 \
		--settings .build/print/project_settings.config \
		freezer_bin_divider.stl freezer_bin_divider.stl

# One per plate: 200 mm wide means two will not sit side by side on a 256 bed.
# Two dividers, one column: 203.8 mm wide each, so they only fit the bed stacked in Y.
freezer_bin_low_divider_print.3mf: freezer_bin_low_divider.stl .build/print/project_settings.config pack_plate.py
	python3 pack_plate.py $@ --machine .build/print/machine.json --cols 1 \
		--settings .build/print/project_settings.config \
		freezer_bin_low_divider.stl freezer_bin_low_divider.stl

freezer_bin_low_print.3mf: freezer_bin_low.stl .build/print/project_settings.config pack_plate.py
	python3 pack_plate.py $@ --machine .build/print/machine.json \
		--settings .build/print/project_settings.config freezer_bin_low.stl

freezer_bin_print.3mf: freezer_bin.stl .build/print/project_settings.config pack_plate.py
	python3 pack_plate.py $@ --machine .build/print/machine.json \
		--settings .build/print/project_settings.config freezer_bin.stl

# Two minis, one column, front to back: --cols 1 is what stacks them up the bed in Y rather
# than laying them out in X. The STL is already on its back, so no orientation happens here.
freezer_bin_mini_print.3mf: freezer_bin_mini.stl .build/print/project_settings.config pack_plate.py
	python3 pack_plate.py $@ --machine .build/print/machine.json --cols 1 \
		--settings .build/print/project_settings.config \
		freezer_bin_mini.stl freezer_bin_mini.stl

BT_STL = freezer_bin_break_test.stl freezer_bin_break_test_coarse.stl

freezer_bin_break_test_print.3mf: $(BT_STL) .build/print/project_settings.config pack_plate.py
	python3 pack_plate.py $@ --machine .build/print/machine.json --cols 2 \
		--settings .build/print/project_settings.config $(BT_STL)

FT_STL = freezer_bin_front_test.stl freezer_bin_front_test_plain.stl

freezer_bin_front_test_print.3mf: $(FT_STL) .build/print/project_settings.config pack_plate.py
	python3 pack_plate.py $@ --machine .build/print/machine.json --cols 2 \
		--settings .build/print/project_settings.config $(FT_STL)

freezer_bin_cold_test_print.3mf: freezer_bin_cold_test.stl .build/print/project_settings.config pack_plate.py
	python3 pack_plate.py $@ --machine .build/print/machine.json \
		--settings .build/print/project_settings.config \
		freezer_bin_cold_test.stl freezer_bin_cold_test.stl

# README images
images: img/bin.png img/stack.png img/joint.png img/cold_test.png img/break_test.png \
        img/break_test_coarse.png img/front_corner.png img/front_plan.png \
        img/front_plan_plain.png img/mouth.png img/back_corner.png img/back_corner_mini.png \
        img/divider.png img/divider_in.png \
        img/mini.png img/mini_plate.png img/mini_section.png \
        img/low.png img/low_mouth.png img/pair.png img/pair_section.png \
        img/low_divider.png img/low_divider_in.png
IMG = $(SC) --render --colorscheme=Tomorrow --viewall --autocenter

img/bin.png: render.scad $(SCAD)
	@mkdir -p img
	$(IMG) -D 'view="bin"' --camera=0,0,0,64,0,28,0 --imgsize=900,800 -o $@ $<

img/stack.png: render.scad $(SCAD)
	@mkdir -p img
	$(IMG) -D 'view="stack"' --camera=0,0,0,72,0,28,0 --imgsize=760,1000 -o $@ $<

img/joint.png: render.scad $(SCAD)
	@mkdir -p img
	$(IMG) --projection=o -D 'view="joint"' --camera=0,0,0,90,0,0,0 --imgsize=620,780 -o $@ $<

img/cold_test.png: render.scad $(SCAD)
	@mkdir -p img
	$(IMG) -D cold_test=true -D 'view="bin"' --camera=0,0,0,64,0,28,0 --imgsize=760,660 -o $@ $<

# Both corners on the same camera, so they compare directly.
BTCAM = --camera=0,0,0,62,0,212,0 --imgsize=760,660

img/break_test.png: render.scad $(SCAD)
	@mkdir -p img
	$(IMG) -D 'view="break"' $(BTCAM) -o $@ $<

# Pinned to hex: this piece is the cell-size alternative the 2026-11-23 entry weighed and did
# not take, and it stays exactly that piece rather than drifting into a coarse diamond.
img/break_test_coarse.png: render.scad $(SCAD)
	@mkdir -p img
	$(IMG) -D 'view="break"' -D 'wall_pattern="hex"' -D hex_af=24 -D hex_web=7.2 -D wall=2.4 \
		$(BTCAM) -o $@ $<

# The front break test piece: the corner the second print broke at, with the scoop that replaces
# the notch. Both halves of the pair look like this from outside -- the fillets are internal.
img/front_corner.png: render.scad $(SCAD)
	@mkdir -p img
	$(IMG) -D 'view="front"' --camera=0,0,0,60,0,330,0 --imgsize=820,700 -o $@ $<

# The only difference between the two pieces, in plan section at z = 30. Fixed camera, not
# --viewall, so the pair lines up pixel for pixel and the wall thickness compares directly.
FPCAM = --projection=o --camera=79,-101,31,0,0,0,110 --imgsize=560,560

img/front_plan.png: render.scad $(SCAD)
	@mkdir -p img
	$(SC) --render --colorscheme=Tomorrow -D 'view="front_plan"' $(FPCAM) -o $@ $<

img/front_plan_plain.png: render.scad $(SCAD)
	@mkdir -p img
	$(SC) --render --colorscheme=Tomorrow -D 'view="front_plan"' -D corner_fill=0 $(FPCAM) -o $@ $<

# The divider: as it prints, and two of them clicked into the side walls' own holes.
img/divider.png: render.scad $(SCAD)
	@mkdir -p img
	$(IMG) -D 'view="divider_part"' --camera=0,0,0,56,0,20,0 --imgsize=860,540 -o $@ $<

img/divider_in.png: render.scad $(SCAD)
	@mkdir -p img
	$(IMG) -D 'view="divider"' --camera=0,0,0,60,0,26,0 --imgsize=820,700 -o $@ $<

# The front elevation, orthographic, which is where the lip's top edge shows its true shape.
# Explicit camera, not --viewall: viewall fits the bounding sphere, and from the front that
# sphere is set by the 246 mm depth we are looking straight down, so the bin comes out tiny.
img/mouth.png: render.scad $(SCAD)
	@mkdir -p img
	$(SC) --render --colorscheme=Tomorrow --projection=o -D 'view="mouth"' \
		--camera=0,0,78,90,0,0,482 --imgsize=820,640 -o $@ $<

# Where the side panel meets the back panel. Orthographic at 45 degrees to the corner, so both
# walls are at the same scale and the two honeycombs can be compared without perspective doing
# the arguing. Same camera for the bin and the mini.
BCCAM = --projection=o --camera=0,0,0,72,0,225,0 --imgsize=780,620

img/back_corner.png: render.scad $(SCAD)
	@mkdir -p img
	$(IMG) -D 'view="back_corner"' $(BCCAM) -o $@ $<

img/back_corner_mini.png: render.scad $(SCAD)
	@mkdir -p img
	$(IMG) -D mini=true -D 'view="back_corner"' $(BCCAM) -o $@ $<

# The mini: as a bin, as the plate has it, and in centre section, which is the only view that
# shows the raked lip and the flush back flange.
img/mini.png: render.scad $(SCAD)
	@mkdir -p img
	$(IMG) -D mini=true -D 'view="bin"' --camera=0,0,0,52,0,24,0 --imgsize=860,720 -o $@ $<

img/mini_plate.png: render.scad $(SCAD)
	@mkdir -p img
	$(IMG) -D mini=true -D 'view="mini_plate"' --camera=0,0,0,70,0,206,0 --imgsize=860,760 -o $@ $<

# Explicit camera, not --viewall: the section is 118 across and 249 tall, and --viewall fits the
# bounding sphere, which leaves half the frame empty on something that thin.
img/mini_section.png: render.scad $(SCAD)
	@mkdir -p img
	$(SC) --render --colorscheme=Tomorrow --projection=o -D mini=true \
		-D 'view="mini_section"' --camera=91,59,124.5,90,0,90,710 --imgsize=470,900 -o $@ $<

# The low bin. Every view that shows it depends on both sources: render.scad `use`s the two files.
LOW = render.scad $(SCAD) freezer_bin_low.scad

img/low.png: $(LOW)
	@mkdir -p img
	$(IMG) -D 'view="low"' --camera=0,0,0,60,0,28,0 --imgsize=900,640 -o $@ $<

# One end, orthographic, on the same footing as img/mouth.png: the same curve at the same heights.
# Explicit camera for the reason given there.
img/low_mouth.png: $(LOW)
	@mkdir -p img
	$(SC) --render --colorscheme=Tomorrow --projection=o -D 'view="low_mouth"' \
		--camera=0,0,39,90,0,0,330 --imgsize=820,380 -o $@ $<

img/pair.png: $(LOW)
	@mkdir -p img
	$(IMG) -D 'view="pair"' --camera=0,0,0,62,0,32,0 --imgsize=1000,800 -o $@ $<

# The pair on the centre plane, from the side. Explicit camera: the section is 391 long and 156
# tall, and --viewall would fit the sphere round the long axis and leave it a thin line.
img/pair_section.png: $(LOW)
	@mkdir -p img
	$(SC) --render --colorscheme=Tomorrow --projection=o -D 'view="pair_section"' \
		--camera=0,-70,72,90,0,90,640 --imgsize=1000,440 -o $@ $<

img/low_divider.png: $(LOW)
	@mkdir -p img
	$(IMG) -D 'view="low_divider_part"' --camera=0,0,0,56,0,20,0 --imgsize=860,460 -o $@ $<

img/low_divider_in.png: $(LOW)
	@mkdir -p img
	$(IMG) -D 'view="low_divider_in"' --camera=0,0,0,56,0,28,0 --imgsize=900,640 -o $@ $<

clean:
	rm -f *.stl *.3mf
	rm -rf .build

.PHONY: all tests check images print clean
