# Fit review for the OpenSCAD deck

Review base [b085bbd](https://github.com/reyeZERO/Swtchflip/commit/b085bbde2ae33a341a32c5a4174b6afcdfcf3535). The source of dimensions for the main build remains [params.scad](../cad/params.scad). Use the [printable worksheet](../reference/Mariko-checklist.pdf) alongside the [measurement IDs](MEASUREMENT_CHECKLIST.md).

## Control spacing

[Section fits](../reference/Joycon-sections.csv) come from two independent Joy-Con top shell scans. Units assumed mm. Each section intersects the mesh at a constant Z. Circle fits use the resulting edge points at depths of 0.35, 0.55, 0.75 and 0.95 below the maximum Z. Coordinates belong to each scan. X runs along the shell and Y across it. RMS measures fit residual, not calibration accuracy.

| Dimension at 0.55 depth | Left scan | Right scan | Main CAD |
|---|---:|---:|---:|
| Long-axis stick to cluster center | 27.98 | 27.98 | 27.90 left, 27.79 right |
| Stick opening | 15.53 | 15.51 | 15.50 |
| Opposing button centers along shell | 15.02 | 14.97 | 15.40 ABXY |
| Opposing button centers across shell | 15.82 | 15.78 | 15.40 ABXY |

The main deck already approximates the scanned stick spacing. Check contact and membrane centers before changing the pitch. The [separate Python prototype](../prototypes/flip-a1/) uses 30 mm spacing and custom contacts. Its carrier cannot be installed in the main deck.

## Shell checks

Run from the repository root with trimesh, numpy, shapely and manifold3d installed.

```sh
python tools/sweep.py stl 109 28
python tools/internal.py stl cad/params.scad
```

- All seven individual meshes were watertight. At sampled angles up to 160 degrees the lid and deck reported zero intersection. At 161 degrees the modeled stop overlaps by 0.172 cubic mm. This does not establish hinge strength or flex life.
- The battery and shifted I/O boxes each reported zero intersection with the shell. The main battery reservation is 75.5 × 76 × 6.6 mm. Confirm lead exit and uncompressed pack dimensions.
- The unperforated PCB and Side-B proxies reported 5.66 and 176.50 cubic mm respectively. Removing circular regions at A (166.1, 63.8) and E (145.7, 22.7) from those proxies left 0.00 cubic mm at report precision. The excluded radii were 0.955 mm for the PCB and 2.505 mm for Side-B, including 0.005 mm numerical allowance.
- Check both locating holes against real hardware before committing to bosses. Registration error on the order of 1–2 mm can exceed the available radial fit. Verify fan ears and lead exit on the actual V2 fan, plus shield height with installed chip and insulation.
