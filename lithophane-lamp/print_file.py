#!/usr/bin/env python3
"""The lamp's parts as Bambu Studio projects: print settings embedded, the shade's seam painted.

  python print_file.py profiles OUTDIR [--setup 0.4|0.2|base]  -> OUTDIR/machine.json, process.json, filament.json
  python print_file.py project SEED.3mf OUT.config [--setup ...]  -> the project settings Bambu Studio merged, tidied
  python print_file.py pack OUT.3mf A.stl [B.stl ...] --settings OUT.config --machine OUTDIR/machine.json [--seam +x|+y]
  python print_file.py seams PLATE.gcode --machine OUTDIR/machine.json   (after slicing: where the seams are)

With --seam (the shade), the seam is a seam-painting enforcer on the triangles of a narrow strip up the +x pointed end, on
the outside and in the bore, so both outer walls of every layer start there, off the picture and
the caption. Anything not painted falls back to `seam_position = aligned`.

Profiles are the ones Bambu Studio ships (P2S and Bambu PLA Matte; 0.4 mm nozzle at 0.12 mm layers,
or 0.2 mm nozzle at 0.10 mm: SETUPS) with inheritance resolved and the overrides laid over them; Bambu Studio's CLI merges them into
project settings by slicing a small seed part (see the Makefile).
"""
import argparse
import json
import os
import re
import zipfile
from pathlib import Path

import numpy as np

PROFILES = "/Applications/BambuStudio.app/Contents/Resources/profiles/BBL"
COMMON = {
    "seam_position": "aligned",        # the system default, stated: it covers whatever is not painted
    "enable_support": "0",             # the picture's small ledges print without; support would scar it
    "brim_type": "outer_only",         # a tall thin tube on a narrow footprint
    "brim_width": "5",
    "outer_wall_speed": "40",          # slow and even: speed changes show in a lithophane
    "inner_wall_speed": "60",
    "curr_bed_type": "Textured PEI Plate",
}
# wall_loops: walls only, no infill, up to t_max 2.8 (2 x 4 x 0.42 = 3.4 mm; 2 x 8 x 0.22 = 3.5 mm)
SETUPS = {
    "0.4": {"machine": "Bambu Lab P2S 0.4 nozzle", "process": "0.12mm High Quality @BBL P2S",
            "filament": "Bambu PLA Matte @BBL P2S", "process_set": dict(COMMON, wall_loops="4"), "seam_end": "+x"},
    "0.2": {"machine": "Bambu Lab P2S 0.2 nozzle", "process": "0.10mm Standard @BBL P2S 0.2 nozzle",
            "filament": "Bambu PLA Matte @BBL P2S 0.2 nozzle", "process_set": dict(COMMON, wall_loops="8"), "seam_end": "+x"},
    # The base and its fit tests: everyday settings, wood-fill PLA (0.4 mm nozzle or larger).
    "base": {"machine": "Bambu Lab P2S 0.4 nozzle", "process": "0.20mm Standard @BBL P2S",
             "filament": "Bambu PLA Wood @BBL P2S",
             "process_set": {"seam_position": "aligned", "enable_support": "0",
                             "outer_wall_speed": "60",      # even flow at the seam and a cleaner face
                             # A scarf joint: the loop's start and end taper over each other instead
                             # of butting. Set here, overriding the filament's own scarf settings,
                             # because Bambu Studio reloads filament presets when it syncs the AMS.
                             "override_filament_scarf_seam_setting": "1",
                             "seam_slope_type": "external",
                             "seam_slope_start_height": "10%",   # the three values Bambu's wood
                             "seam_slope_gap": "15%",            # profile uses for its own scarf
                             "seam_slope_min_length": "10",
                             "curr_bed_type": "Textured PEI Plate"},
             "seam_end": "+y"},                              # the back, straight above the cord
}
NOZZLE = "0.4"        # the tone tests were printed with it (2026-12-15)

SEAM_HALF_W = 1.0     # mm either side of the long axis: the painted strip is 2 mm wide


def seam_faces(v, f, half_w=SEAM_HALF_W, end="+x"):
    """True for the triangles to paint: a strip half_w either side of the centre line, at the
    +x end (the shade's pointed end) or the +y end (the base's back, above the cord)."""
    c = np.asarray(v)[np.asarray(f)].mean(axis=1)
    along, across = (0, 1) if end == "+x" else (1, 0)
    return (np.abs(c[:, across]) <= half_w) & (c[:, along] > 0)


def read_stl(path):
    """Binary STL -> vertices (n, 3) and faces (m, 3), shared vertices merged."""
    raw = Path(path).read_bytes()
    rec = np.frombuffer(raw, offset=84, count=int(np.frombuffer(raw, "<u4", 1, 80)[0]),
                        dtype=[("n", "<f4", 3), ("v", "<f4", (3, 3)), ("attr", "<u2")])
    v, inv = np.unique(rec["v"].reshape(-1, 3), axis=0, return_inverse=True)
    return v.astype(np.float64), inv.reshape(-1, 3).astype(np.int32)


def bed_of(machine):
    pts = [tuple(float(n) for n in p.split("x")) for p in json.load(open(machine))["printable_area"]]
    xs, ys = [p[0] for p in pts], [p[1] for p in pts]
    return min(xs), max(xs), min(ys), max(ys)


NS = ('xmlns="http://schemas.microsoft.com/3dmanufacturing/core/2015/02" '
      'xmlns:BambuStudio="http://schemas.bambulab.com/package/2021" '
      'xmlns:p="http://schemas.microsoft.com/3dmanufacturing/production/2015/06" requiredextensions="p"')
HEAD = f'<?xml version="1.0" encoding="UTF-8"?>\n<model unit="millimeter" xml:lang="en-US" {NS}>\n'
RELS = ('<?xml version="1.0" encoding="UTF-8"?>\n'
        '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">\n'
        ' <Relationship Target="%s" Id="rel-1" '
        'Type="http://schemas.microsoft.com/3dmanufacturing/2013/01/3dmodel"/>\n</Relationships>\n')
TYPES = ('<?xml version="1.0" encoding="UTF-8"?>\n'
         '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">\n'
         ' <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>\n'
         ' <Default Extension="model" ContentType="application/vnd.ms-package.3dmanufacturing-3dmodel+xml"/>\n'
         '</Types>\n')


GAP = 10.0            # mm between parts on a plate


def pack_plate(out, parts, settings, bed, gap=GAP):
    """Write the 3MF. parts: (name, vertices, faces, paint or None), laid left to right, `gap` apart,
    the group centred on the bed; a part's `paint` triangles carry a seam enforcer.
    Returns each part's (tx, ty) on the bed."""
    parts = [(n, np.asarray(v, dtype=np.float64), np.asarray(f), p) for n, v, f, p in parts]
    boxes = [(v.min(axis=0), v.max(axis=0)) for _, v, _, _ in parts]
    total = sum(hi[0] - lo[0] for lo, hi in boxes) + gap * (len(parts) - 1)
    deep = max(hi[1] - lo[1] for lo, hi in boxes)
    if total > bed[1] - bed[0] or deep > bed[3] - bed[2]:
        raise SystemExit(f"does not fit: {total:.1f} x {deep:.1f} mm on a bed of "
                         f"{bed[1] - bed[0]:.0f} x {bed[3] - bed[2]:.0f}")
    meshes, comps, items, cfg, inst, placed = [], [], [], [], [], []
    pos = (bed[0] + bed[1]) / 2 - total / 2
    for k, ((name, v, f, paint), (lo, hi)) in enumerate(zip(parts, boxes), start=1):
        tx, ty = pos - lo[0], (bed[2] + bed[3]) / 2 - (lo[1] + hi[1]) / 2
        pos += hi[0] - lo[0] + gap
        placed.append((tx, ty))
        paint = np.zeros(len(f), bool) if paint is None else np.asarray(paint)
        verts = "".join(f'     <vertex x="{x:.5f}" y="{y:.5f}" z="{z:.5f}"/>\n' for x, y, z in v.tolist())
        # paint_seam is Bambu Studio's per-triangle seam painting; "4" is an enforcer on the whole triangle
        tris = "".join(f'     <triangle v1="{a}" v2="{b}" v3="{c}"{" paint_seam=\"4\"" if q else ""}/>\n'
                       for (a, b, c), q in zip(f.tolist(), paint.tolist()))
        meshes.append(f'  <object id="{k}" type="model">\n   <mesh>\n    <vertices>\n{verts}    </vertices>\n'
                      f'    <triangles>\n{tris}    </triangles>\n   </mesh>\n  </object>\n')
        oid = 1000 + k
        comps.append(f'  <object id="{oid}" type="model">\n   <components>\n'
                     f'    <component p:path="/3D/Objects/object_1.model" objectid="{k}" '
                     'transform="1 0 0 0 1 0 0 0 1 0 0 0"/>\n   </components>\n  </object>\n')
        items.append(f'  <item objectid="{oid}" transform="1 0 0 0 1 0 0 0 1 '
                     f'{tx:.4f} {ty:.4f} {-lo[2]:.4f}" printable="1"/>\n')
        cfg.append(f'  <object id="{oid}">\n    <metadata key="name" value="{name}"/>\n'
                   f'    <metadata key="extruder" value="1"/>\n    <part id="{k}" subtype="normal_part">\n'
                   f'      <metadata key="name" value="{name}"/>\n'
                   '      <metadata key="matrix" value="1 0 0 0 0 1 0 0 0 0 1 0 0 0 0 1"/>\n'
                   '      <metadata key="extruder" value="1"/>\n'
                   f'      <mesh_stat face_count="{len(f)}" edges_fixed="0" degenerate_facets="0" '
                   'facets_removed="0" facets_reversed="0" backwards_edges="0"/>\n    </part>\n  </object>\n')
        inst.append(f'    <model_instance>\n      <metadata key="object_id" value="{oid}"/>\n'
                    '      <metadata key="instance_id" value="0"/>\n'
                    f'      <metadata key="identify_id" value="{k}"/>\n    </model_instance>\n')
    objects = (f'{HEAD} <metadata name="BambuStudio:3mfVersion">1</metadata>\n <resources>\n'
               f'{"".join(meshes)} </resources>\n <build/>\n</model>\n')
    main = (f'{HEAD} <metadata name="Application">BambuStudio-02.00.00.00</metadata>\n'
            ' <metadata name="BambuStudio:3mfVersion">1</metadata>\n'
            f' <metadata name="Title">{Path(out).stem}</metadata>\n <resources>\n{"".join(comps)}'
            f' </resources>\n <build>\n{"".join(items)} </build>\n</model>\n')
    config = ('<?xml version="1.0" encoding="UTF-8"?>\n<config>\n' + "".join(cfg) +
              '  <plate>\n    <metadata key="plater_id" value="1"/>\n'
              '    <metadata key="plater_name" value=""/>\n    <metadata key="locked" value="false"/>\n'
              + "".join(inst) + '  </plate>\n</config>\n')
    with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
        z.writestr("[Content_Types].xml", TYPES)
        z.writestr("_rels/.rels", RELS % "/3D/3dmodel.model")
        z.writestr("3D/3dmodel.model", main)
        z.writestr("3D/_rels/3dmodel.model.rels", RELS % "/3D/Objects/object_1.model")
        z.writestr("3D/Objects/object_1.model", objects)
        z.writestr("Metadata/model_settings.config", config)
        z.writestr("Metadata/project_settings.config", Path(settings).read_text())
    return placed


def pack(out, v, f, paint, settings, bed, name="shade"):
    """One part centred on the bed."""
    return pack_plate(out, [(name, v, f, paint)], settings, bed)[0]


def _load(kind, name):
    d = json.load(open(f"{PROFILES}/{kind}/{name}.json"))
    if "inherits" in d:
        base = _load(kind, d["inherits"])
        base.update(d)
        d = base
    return d


def _flat(kind, name, overrides=()):
    d = _load(kind, name)
    d.pop("inherits", None)
    d["from"] = "system"
    for k, val in dict(overrides).items():          # some keys hold one entry per extruder variant
        d[k] = [val] * len(d[k]) if isinstance(d.get(k), list) else val
    return d


def profiles(outdir, setup=NOZZLE):
    u = SETUPS[setup]
    os.makedirs(outdir, exist_ok=True)
    for fname, data in (("machine.json", _flat("machine", u["machine"])),
                        ("process.json", _flat("process", u["process"], u["process_set"])),
                        ("filament.json", _flat("filament", u["filament"], u.get("filament_set", ())))):
        json.dump(data, open(f"{outdir}/{fname}", "w"), indent=1, sort_keys=True)
    print(f"{outdir}: {u['machine']} / {u['process']} / {u['filament']}")


def project(seed, out, setup=NOZZLE):
    """The project settings Bambu Studio's CLI merged, with the overrides marked as changed."""
    d = json.loads(zipfile.ZipFile(seed).read("Metadata/project_settings.config"))
    diff = d.get("different_settings_to_system", [""] * 3)
    diff[0] = ";".join(sorted(SETUPS[setup]["process_set"]))
    d["different_settings_to_system"] = diff
    json.dump(d, open(out, "w"), indent=1, sort_keys=True)
    print(f"{out}: project settings")


def seam_starts(gcode):
    """(z, x, y) of the nozzle where each outer-wall loop begins, from Bambu Studio G-code text.

    A loop begins at the first move that lays plastic under "Outer wall" after a travel, or after
    any feature but this wall's own "Overhang wall" stretch. (A loop that itself begins with an
    overhang stretch is not counted.)
    """
    out, x, y, z = [], 0.0, 0.0, 0.0
    feature, fresh = "", True                  # fresh: the next plastic laid starts something new
    for line in gcode.splitlines():
        if line.startswith(("G1 ", "G0 ")):
            code = line.split(";")[0]
            xy = dict(re.findall(r" ([XY])(-?[\d.]+)", code))
            if xy:
                if re.search(r" E\.?\d", code) is None:        # a travel, or a wipe (E negative)
                    fresh = True
                else:
                    if fresh and feature == "Outer wall":
                        out.append((z, x, y))
                    fresh = False
                x, y = float(xy.get("X", x)), float(xy.get("Y", y))
        elif line.startswith("; Z_HEIGHT:"):
            z = float(line.split(":")[1])
        elif line.startswith("; FEATURE:"):
            new = line.split(":", 1)[1].strip()
            if not {new, feature} <= {"Outer wall", "Overhang wall"}:
                fresh = True
            feature = new
    return np.array(out).reshape(-1, 3)


def seams(gcode, machine, tol=2.0, end="+x"):
    """Report a sliced shade: time, grams, and how many outer walls start away from the painted end."""
    text = Path(gcode).read_text()
    s = seam_starts(text)
    bed = bed_of(machine)
    cx, cy = (bed[0] + bed[1]) / 2, (bed[2] + bed[3]) / 2
    u, w = (s[:, 1] - cx, s[:, 2] - cy) if end == "+x" else (s[:, 2] - cy, s[:, 1] - cx)
    off = (np.abs(w) > tol) | (u < 0)          # u: along the painted end's axis, w: across it
    for key in ("total estimated time", "total filament weight [g]", "total filament length [mm]"):
        m = re.search(re.escape(key) + r"\s*[:=]\s*([^\n;]+)", text)
        print(f"{key}: {m.group(1).strip() if m else '?'}")
    print(f"outer walls: {len(s)} starts on {len(np.unique(s[:, 0]))} layers; "
          f"{int(off.sum())} more than {tol:g} mm from the painted end's centre line "
          f"({u[~off].min():.1f} to {u[~off].max():.1f} mm out from the middle)")
    if off.any():
        zs = s[off, 0]
        print(f"  away from it: z {zs.min():.1f} to {zs.max():.1f}; first few (z, x, y): {s[off][:5].tolist()}")
    return int(off.sum())


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    sub = ap.add_subparsers(dest="cmd", required=True)
    pf = sub.add_parser("profiles")
    pf.add_argument("outdir")
    pr = sub.add_parser("project")
    pr.add_argument("seed")
    pr.add_argument("out")
    for q in (pf, pr):
        q.add_argument("--setup", "--nozzle", default=NOZZLE, choices=sorted(SETUPS))
    pk = sub.add_parser("pack")
    pk.add_argument("out")
    pk.add_argument("stl", nargs="+")
    pk.add_argument("--settings", required=True)
    pk.add_argument("--machine", required=True)
    pk.add_argument("--seam", choices=["+x", "+y"], help="paint the seam up that end of every part")
    sm = sub.add_parser("seams")
    sm.add_argument("gcode")
    sm.add_argument("--machine", required=True)
    sm.add_argument("--end", default="+x", choices=["+x", "+y"])
    a = ap.parse_args(argv)
    if a.cmd == "seams":
        return seams(a.gcode, a.machine, end=a.end)
    if a.cmd == "profiles":
        return profiles(a.outdir, a.setup)
    if a.cmd == "project":
        return project(a.seed, a.out, a.setup)
    parts = []
    for path in a.stl:
        v, f = read_stl(path)
        parts.append((Path(path).stem, v, f, seam_faces(v, f, end=a.seam) if a.seam else None))
    placed = pack_plate(a.out, parts, a.settings, bed_of(a.machine))
    for (name, v, f, paint), (tx, ty) in zip(parts, placed):
        note = (f", {int(paint.sum())} painted for the seam ({a.seam} end, {2 * SEAM_HALF_W:g} mm strip)"
                if paint is not None else "")
        print(f"{a.out}: {name}: {len(f)} triangles{note}; placed at {tx:.1f}, {ty:.1f}")


if __name__ == "__main__":
    main()
