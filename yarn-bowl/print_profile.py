#!/usr/bin/env python3
"""Flat Bambu Studio profiles for the yarn bowl's inlay and sanding test on a P2S (0.4 nozzle).

  python3 print_profile.py OUTDIR                   -> OUTDIR/machine.json, process.json, filament.json
  python3 print_profile.py --project SEED.3mf OUT   -> OUT: SEED's merged project settings, tidied

PRINT_JOB=sanding picks the sanding test's settings; without it they are the inlay's.

Starts from the profiles Bambu Studio ships, with inheritance resolved, and applies the overrides
below. Bambu Studio's CLI merges these into the project settings that pack_plate.py embeds.
Same pipeline as freezer-bin/print_profile.py.
"""
import json
import os
import sys
import zipfile

PROFILES = "/Applications/BambuStudio.app/Contents/Resources/profiles/BBL"
MACHINE = "Bambu Lab P2S 0.4 nozzle"
# the bowl's layer height by default; INLAY_PROCESS picks another preset (the fine file uses 0.08 mm)
PROCESS = os.environ.get("INLAY_PROCESS", "0.20mm Standard @BBL P2S")
FILAMENT = "Bambu PLA Silk+ @BBL P2S"            # swap in Studio for another colour or material

PROCESS_SET = {
    # The support is modelled (part="inlay_support"): slicer supports would add contact on the
    # letter's front, which is the one face that shows.
    "enable_support": "0",
    # A brim would fuse to the bottom edge of the front. The modelled support has its own pad.
    "brim_type": "no_brim",
    "curr_bed_type": "Supertack Plate",
    # The letter is 1.5 mm thick: all walls, and slow on the outside for the silk finish.
    "wall_loops": "4",
    "outer_wall_speed": "60",
    "inner_wall_speed": "100",
    # The file loads with the letter's front towards the front of the plate, so "back" puts every
    # seam on the glue face or the support.
    "seam_position": "back",
}
MACHINE_SET = {}

if os.environ.get("PRINT_JOB") == "sanding":
    FILAMENT = "Bambu PLA Wood @BBL P2S"
    PROCESS_SET = {
        # Supports on, everything else about them at Bambu's defaults for this preset.
        "enable_support": "1",
        # the patch stands on a 5 mm wall
        "brim_type": "outer_only",
        "brim_width": "5",
        "curr_bed_type": "Textured PEI Plate",
        "wall_loops": "4",                       # 1.7 mm of solid wall to sand into
        "seam_position": "back",                 # the inside of the bowl
    }


def load(kind, name):
    d = json.load(open(f"{PROFILES}/{kind}/{name}.json"))
    if "inherits" in d:
        base = load(kind, d["inherits"])
        base.update(d)
        d = base
    return d


def flat(kind, name, overrides):
    d = load(kind, name)
    d.pop("inherits", None)
    d["from"] = "system"
    for k, v in overrides.items():
        old = d.get(k)
        d[k] = [v] * len(old) if isinstance(old, list) else v
    return d


def project(seed, out):
    """Take the project settings Bambu Studio's CLI merged, and mark what differs from system."""
    d = json.loads(zipfile.ZipFile(seed).read("Metadata/project_settings.config"))
    diff = d.get("different_settings_to_system", [""] * 3)
    diff[0] = ";".join(sorted(PROCESS_SET))
    diff[-1] = ";".join(sorted(MACHINE_SET))
    d["different_settings_to_system"] = diff
    json.dump(d, open(out, "w"), indent=1, sort_keys=True)
    print(f"{out}: project settings for {FILAMENT}")


def main():
    if sys.argv[1] == "--project":
        return project(sys.argv[2], sys.argv[3])
    outdir = sys.argv[1]
    os.makedirs(outdir, exist_ok=True)
    for fname, data in (
        ("machine.json", flat("machine", MACHINE, MACHINE_SET)),
        ("process.json", flat("process", PROCESS, PROCESS_SET)),
        ("filament.json", flat("filament", FILAMENT, {})),
    ):
        json.dump(data, open(f"{outdir}/{fname}", "w"), indent=1, sort_keys=True)
    print(f"{outdir}: machine.json, process.json, filament.json ({FILAMENT})")


if __name__ == "__main__":
    main()
