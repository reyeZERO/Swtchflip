# Printing guide (Rev A.1)

## Materials
| Part | Material | Why |
|---|---|---|
| Deck Bottom, Lid Back | **CF-PETG** | Stiffness: they carry the hinges, screw columns and battery. |
| Deck Top, Lid Bezel, D-pad, button caps, stick cradles | **PETG** | Finish on visible faces; better layer bonding on the small parts. |

PLA is not recommended: the area near the fan and SoC runs warm and PLA creeps around the heat-set inserts.

## Slicer settings
| Setting | Value |
|---|---|
| Layer height | 0.20 mm (0.12 mm for button caps and the D-pad) |
| Perimeters | 4–5 (walls are 1.6–2.0 mm) |
| Top / bottom layers | 5 / 5 |
| Infill | 25–35 % gyroid |
| PETG | 240 °C nozzle / 80 °C bed |
| CF-PETG | 250–260 °C, **hardened nozzle** |
| Supports | None needed in the listed orientations (wells are 45°, bridges ≤ 8.6 mm) |
| Seam | Aligned to the rear (hinge side) |

## Orientation
| Part | Face on the bed |
|---|---|
| Deck Bottom | floor (outside) down |
| Deck Top | control face down, on a textured PEI sheet for the finish |
| Lid Back | outer face down |
| Lid Bezel | visible face down |
| Small parts | flat |

`stl/assembly/swtchflip_revA1_all_parts.3mf` already has the Deck Top and Lid Bezel flipped face-down.

## Fit test first
Before a full build, print the **Deck Bottom** at 100 % and check it against your real hardware:
- mainboard on the bosses, plus pins A/E through the holes
- battery in its bay (75.5 × 76 pocket, 6.6 mm allowance)
- game-card/jack module on its shelf pads
- USB-C, card slot and jack lined up with the wall openings

Record anything that's off in [`MEASUREMENT_CHECKLIST.md`](MEASUREMENT_CHECKLIST.md), update `cad/params.scad` and re-export.

## Fits and tolerances
- Sliding and clearance fits: 0.2 mm per side, already in the model.
- Heat-set insert holes: Ø3.2 for M2 × 4.0 inserts.
- If your printer over-extrudes, calibrate it rather than scaling the parts: scaling moves the board-hole positions.

## Heat-set inserts
- 29 × M2 × 4.0 brass inserts.
- Iron at 220–230 °C (PETG), pressed flush.
- Push each one in until it is flush, then flatten it with the flat tip so it sits square.
- Fit all the inserts **before** gluing the magnets.

## Estimated filament
PETG ~200 g + CF-PETG ~150 g, including the fit-test reprint.
