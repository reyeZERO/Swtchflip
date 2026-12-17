# Swtchflip

**A 3D-printable clamshell ("flip") shell for a modded Nintendo Switch.** It turns a Switch V1 (HAC-001, Erista) or V2 (HAC-001(-01), Mariko) mainboard with a Picofly/HWFLY RP2040 modchip into a folding handheld: the screen sits in a lid and the controls sit on a deck below it.

![Overview](renders/_overview.png)

> **Status: Rev A.2 (Reell TI-C5M hinge), layout-verified, not yet test-printed.** The plan-view layout comes from an X-ray of the console, to about ±1 mm. Several heights are still estimates, so print the deck halves as a **fit test** before committing to a full build. The measurements still needed are in [`docs/MEASUREMENT_CHECKLIST.md`](docs/MEASUREMENT_CHECKLIST.md).

---

## Contents

| Folder / file | What it is |
|---|---|
| [`stl/`](stl/) | Print-ready STL for each part. GitHub shows them in a 3D viewer when you click one. |
| [`stl/assembly/`](stl/assembly/) | Whole-device previews (`assembly_closed.stl`, `assembly_open_150.stl`), TI-C5M stand-in models (`ti_mock_*.stl`, not for printing), plus [`swtchflip_all_parts.3mf`](stl/assembly/swtchflip_all_parts.3mf), which has every part named and laid flat in print orientation. The 3MF is a container, not a single plate: arrange it per plate in your slicer. |
| [`cad/params.scad`](cad/params.scad) | **Every dimension lives here.** Change a value and re-export. |
| [`cad/flip_shell.scad`](cad/flip_shell.scad) | The geometry (OpenSCAD). Choose a part with `-D part="..."`. |
| [`DESIGN.md`](DESIGN.md) | Full engineering document: verified vs. assumed, coordinate tables, Z-stack, hinge, assembly order, BOM and risks. |
| [`docs/PRINTING.md`](docs/PRINTING.md) | Materials, slicer settings, orientation and heat-set inserts. |
| [`docs/ASSEMBLY.md`](docs/ASSEMBLY.md) | Step-by-step build order. |
| [`docs/MEASUREMENT_CHECKLIST.md`](docs/MEASUREMENT_CHECKLIST.md) | Caliper checklist for the dimensions that have no public CAD. |
| [`reference/`](reference/) | X-ray board registration image plus the measured hole and feature tables (CSV). |
| [`renders/`](renders/) | Rendered views. |
| [`tools/`](tools/) | Check scripts: watertightness, lid-swing collision sweep and internal-parts clearance. |

## Parts

| Part | STL | Size (mm) | Qty | Material | Print orientation |
|---|---|---|---|---|---|
| Deck Bottom: floor, walls, ports, vents, battery bay | [`deck_bottom.stl`](stl/deck_bottom.stl) | 178 × 114 × 16.0 | 1 | CF-PETG | floor down |
| Deck Top: control face, stick wells, board bosses, hinge cradles | [`deck_top.stl`](stl/deck_top.stl) | 178 × 114 × 22.6 | 1 | PETG | face down |
| Lid Back: knuckles, FPC rotors, magnet pockets | [`lid_back.stl`](stl/lid_back.stl) | 178 × 114 × 10.0 | 1 | CF-PETG | outer face down |
| Lid Bezel: frames the 6.2" glass | [`lid_bezel.stl`](stl/lid_bezel.stl) | 178 × 104 × 5.4 | 1 | PETG | visible face down |
| D-pad | [`dpad.stl`](stl/dpad.stl) | 25.7 × 25.7 × 4.6 | 1 | PETG | flat |
| Button cap (A/B/X/Y) | [`btn_cap.stl`](stl/btn_cap.stl) | 9.3 × 9.3 × 4.2 | 4 | PETG | flat, 0.12 mm layers |
| Stick cradle | [`stick_cradle.stl`](stl/stick_cradle.stl) | 24 × 24 × 3.0 | 2 | PETG | flat |
| TI-C5M saddle caps (L + R in one file) | [`ti_caps.stl`](stl/ti_caps.stl) | 12–13 × 10 × 5 each | 2 | CF-PETG | flat face down |
| **TI-C5M fit coupon: print first** | [`ti_coupon.stl`](stl/ti_coupon.stl) | 35 × 16 × 10 | 1 | same as lid/deck | as exported |

Not modelled yet (planned, see `DESIGN.md` §7): shoulder and trigger levers, Joy-Con carriers, rail-dock clamps, exhaust shroud, I/O shelf clamp and side-button caps.

## Key specs

- **Closed size:** 178 × 114 × 33 mm (22 deck + 1 bumper + 10 lid).
- **Hinge:** 2 × **Reell TI-C5M-0.15-02** torque inserts (0.30 N·m total, 30k cycles). The housing is pressed into the lid; the shaft end drops into a deck saddle closed by a screw-on cap. The **160° stop** is the flex-rotor tongue landing flat on the cradle wall, about 36 mm of contact, and is collision-checked from 0° to 160°. A clock-spring FPC pass-through runs in the middle knuckles. Details are in `DESIGN.md` §6.
- **Catch:** 4 × N52 Ø6 × 3 magnets.
- **Cooling:** the OEM fan and fin block, with a Ø30 floor intake and rear-wall exhaust louvres.
- **Modchip:** a 2.4 mm relief under the rear shield (Picofly/HWFLY at the eMMC connector), checked by an `assert`.
- **Fasteners:** M2 brass heat-set inserts throughout. The two deck halves join with 7 × M2 × 16 from below.
- **V1 / V2:** same outline, holes, battery (HAC-003) and Joy-Con geometry. A V2 needs the **V2 CPU flex** for the modchip, and 2017 vs 2019 fans differ. Details are in `DESIGN.md` §2a.

## Bill of materials (short)

| Item | Qty |
|---|---|
| M2 × 4.0 brass heat-set inserts | 31 |
| M2 screws: × 16 cap / × 8 cap / × 6 flat / × 10–12 pan / × 4 | 7 / 2 / 6 / 8 / 8 |
| Reell TI-C5M-0.15-02 torque insert | 2 |
| N52 magnets Ø6 × 3 | 4 (+2 spare) |
| Extension FPCs (LCD, touch, ALS), ~120 mm, RA copper ≤ 0.12 mm | 3 |
| PETG ~200 g + CF-PETG ~150 g | — |

The full BOM is in [`DESIGN.md` §9](DESIGN.md#9-bill-of-materials).

## Rebuilding the STLs

Needs OpenSCAD 2021.01 or newer. The checks need Python 3 with `trimesh`, `manifold3d`, `shapely` and `numpy`.

```sh
cd cad
for p in deck_bottom deck_top lid_back lid_bezel dpad btn_cap stick_cradle ti_caps ti_coupon; do
  openscad -o ../stl/$p.stl -D "part=\"$p\"" flip_shell.scad
done
# Each render prints GATE lines and stops with an assert if a clearance is violated.

cd ..
openscad -o stl/assembly/ti_mock_housing.stl -D 'part="ti_mock_housing"' cad/flip_shell.scad
openscad -o stl/assembly/ti_mock_shaft.stl   -D 'part="ti_mock_shaft"'   cad/flip_shell.scad
python3 tools/sweep.py stl 109 28 stl/assembly # watertight + lid sweep 0-180° incl. TI-C5M bodies
python3 tools/internal.py stl cad/params.scad # battery / board / I/O vs shell
```

Coordinates: the origin is the deck's front-left-bottom corner. +X runs to the right, +Y toward the hinge and +Z up. Full tables are in `DESIGN.md` §3 and §5.

## Fit review

See the [scan comparison and clearance checks](docs/FIT_REVIEW.md) and [printable Mariko worksheet](reference/Mariko-checklist.pdf). The [alternate Python prototype](prototypes/flip-a1/) uses a different footprint. Keep its parts separate from the main OpenSCAD build.

## Contributing measurements

Open an issue, or edit [`docs/MEASUREMENT_CHECKLIST.md`](docs/MEASUREMENT_CHECKLIST.md) with your caliper readings. Each value maps to a `VERIFY Mxx` tag in `cad/params.scad`.

## License and credits

[CC BY-SA 4.0](LICENSE). The Joy-Con control geometry is derived from Neybao's `joycon-l-r-v2` (CC BY-SA 4.0), so this project is shared under the same license.

Not affiliated with or endorsed by Nintendo. "Nintendo Switch" is a trademark of Nintendo. This is a replacement enclosure; it contains no Nintendo firmware or software.
