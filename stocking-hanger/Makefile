SCAD = stocking_hanger.scad
OPENSCAD ?= openscad
SC = $(OPENSCAD) --backend=manifold

all: images stocking_hanger.stl tests

stocking_hanger.stl: $(SCAD)
	$(SC) -D 'part="hanger"' -o $@ $<

# Fit test: a 6 mm slice of the real clip, so it prints in a couple of minutes. Hang it on the
# mantle it is cut for and check the grip before committing to a full-width one. To try another
# mantle, pass it in: make stocking_hanger_grip_test.stl MANTLE=19.05
MANTLE ?=
MFLAG = $(if $(MANTLE),-D mantle=$(MANTLE),)

tests: stocking_hanger_grip_test.stl

stocking_hanger_grip_test.stl: $(SCAD)
	$(SC) -D 'part="grip_test"' $(MFLAG) -o $@ $<

# The hook tip must not come within print_clear of the arm or the clamp, or the two fuse in the
# print. Shrinking `mantle` pulls the hook in towards the clamp, so this is the check that
# matters whenever the clip is re-cut. Must come out empty.
check: $(SCAD)
	@mkdir -p .build
	@rm -f .build/tip_check.stl
	@$(SC) -D 'part="tip_check"' $(MFLAG) -o .build/tip_check.stl $(SCAD) 2>&1 | \
		grep -E 'top level object is empty|Top level object is a' || true
	@test ! -s .build/tip_check.stl && echo "check: PASS (tip is clear)" || \
		(echo "check: FAIL -- see .build/tip_check.stl"; exit 1)

# README images
images: img/hanger.png img/mantle.png img/parts.png img/grip_test.png
IMG = $(SC) --render --colorscheme=Tomorrow --viewall --autocenter

img/hanger.png: render.scad $(SCAD)
	@mkdir -p img
	$(IMG) -D 'view="hanger"' --camera=0,0,0,62,0,24,0 --imgsize=900,760 -o $@ $<

img/mantle.png: render.scad $(SCAD)
	@mkdir -p img
	$(IMG) -D 'view="mantle"' --camera=0,0,0,68,0,28,0 --imgsize=900,700 -o $@ $<

img/parts.png: render.scad $(SCAD)
	@mkdir -p img
	$(IMG) --projection=o -D 'view="parts"' --camera=0,0,0,0,0,0,0 --imgsize=760,780 -o $@ $<

img/grip_test.png: render.scad $(SCAD)
	@mkdir -p img
	$(IMG) -D 'view="test"' --camera=0,0,0,62,0,24,0 --imgsize=760,660 -o $@ $<

clean:
	rm -f *.stl
	rm -rf .build

.PHONY: all tests check images clean
