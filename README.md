# Swtchflip: a clamshell shell for a modded Nintendo Switch

A 3D-printable, parametric flip ("clamshell") shell for a Nintendo Switch V1 (HAC-001) or V2 (HAC-001(-01), Mariko) mainboard with a Picofly/HWFLY RP2040 modchip.

![overview](renders/_overview.png)

- **Design document:** [`DESIGN.md`](DESIGN.md) covers what is verified vs. assumed, the coordinate tables, Z-stack, hinge, assembly, BOM and the measurements still needed.
- **CAD:** [`cad/params.scad`](cad/params.scad) is the single source of truth and [`cad/flip_shell.scad`](cad/flip_shell.scad) holds the geometry (OpenSCAD 2021.01+).
- **Print files:** `stl/` holds the Rev A.1 parts (fit-test prints; PETG or CF-PETG).
- **Reference:** `reference/` holds the X-ray board registration and the measured hole and feature tables.
- **Checks:** `tools/` holds the checks: `sweep.py` (watertightness plus the lid collision sweep from 0° to 180°) and `internal.py` (internal parts vs. shell).

```sh
cd cad
openscad -o ../stl/deck_top.stl -D 'part="deck_top"' flip_shell.scad   # prints GATE lines, asserts on clearance violations
cd .. && python3 tools/sweep.py stl 109 28 && python3 tools/internal.py stl cad/params.scad
```

Status: **Rev A.1, layout-verified, not yet test-printed.** Several Z-heights are still assumed; see `DESIGN.md` §10.

The Joy-Con control geometry is derived from Neybao's `joycon-l-r-v2` (CC BY-SA 4.0).
