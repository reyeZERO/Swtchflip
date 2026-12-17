# Caliper measurement checklist

These are the dimensions that have no public CAD. Fill them in during one teardown. Each ID matches a `VERIFY Mxx` tag in [`cad/params.scad`](../cad/params.scad).

Tools: digital calipers (0.01 mm), a feeler gauge, and a flat steel rule. Measure each value 3 times and write down the median. Unless noted, measure with the part loose, not installed.

**Priority:** P0 blocks the final print. P1 is needed for a perfect fit. P2 is a cross-check.

## Display: LCD / digitizer stack (M02, M03), P0
| # | Measurement | Current value in CAD | Your value |
|---|---|---|---|
| M02a | Cover glass width (long edge) | 171.0 | |
| M02b | Cover glass depth (short edge) | 100.0 | |
| M02c | Glass + digitizer thickness | 1.1 | |
| M02d | Black border width: top / bottom / left / right | — | |
| M03a | LCD module width | 152.0 | |
| M03b | LCD module depth | 88.0 | |
| M03c | LCD module thickness (incl. backlight frame) | 2.8 | |
| M03d | Total stack, glass face to LCD back, with adhesive | 3.9 | |
| M03e | Which edge the LCD FPC exits from, and its offset from the left glass edge | bottom edge | |
| M03f | LCD FPC width, connector pitch and pin count | — | |
| M03g | Touch FPC width, exit position and connector pitch/pins | — | |
| M03h | Panel part number printed on the ribbon (if any) | — | |

## Midframe lip (M17), P1
| # | Measurement | Your value |
|---|---|---|
| M17a | Height of the lip the glass sits on (from LCD face to glass underside) | |
| M17b | Lip width all around | |
| M17c | Adhesive tape thickness under the glass | |

## Heatpipe / fin block / fan (M06, M07z, M16)
| # | Measurement | Pri | Current value in CAD | Your value |
|---|---|---|---|---|
| M06a | PCB thickness | P0 | 1.0 | |
| M06b | Side-B stack height: PCB face to top of shield + heatsink + fan | P0 | 5.0 | |
| M07a | Fin block: L × W × H | P1 | — | |
| M07b | Fin block Z band (bottom and top of fins above the PCB face) | P1 | — | |
| M07c | Heatpipe diameter or flattened thickness, and its bend position | P1 | — | |
| M16a | Fan outer frame L × W × H | P0 | — | |
| M16b | Fan mounting ears: hole positions (X, Y from a corner) and hole Ø | P0 | — | |
| M16c | Fan cable exit side and position, cable length to the connector | P0 | — | |
| M16d | Fan revision: 2017 or 2019 (part number on the label) | P0 | — | |

## Battery and controls (M05, M08, M14, M15)
| # | Measurement | Pri | Current value in CAD | Your value |
|---|---|---|---|---|
| M05 | HAC-003 battery L × W × T, plus the PCM/flex position | P1 | 74.5 × 70.8 × 6.0 (pocket 75.5 × 76 × 6.6) | |
| M08a | Stick module body height (PCB to top of the housing) | P0 | — | |
| M08b | Stick-top height above the native Joy-Con face | P0 | 7.0 | |
| M14 | Your modchip L × W × H, incl. wires | P1 | H 2.0 | |
| M15a | Joy-Con stack: face to PCB underside | P1 | 5.5 | |
| M15b | Joy-Con shell screw size and length | P1 | — | |

## Ports and modules (M09z, M10, M11, M12), P1
| # | Measurement | Current value in CAD | Your value |
|---|---|---|---|
| M09z | USB-C centre height above the PCB face | 0.5 | |
| M10a | Game-card/jack module height | 4.5 | |
| M10b | Flex slack available for the 8 mm module shift | — | |
| M11 | Power/volume flex length to reach the left side wall | — | |
| M12 | microSD slot position on the board (X, Y from the USB-C centre) | candidate only | |

## Hinge fit (M18), P0, before printing the lid and deck
| # | Measurement | Current value in CAD | Your value |
|---|---|---|---|
| M18a | `ti_coupon` "H": tab slot width that gives a firm press with no cracking | 1.8 | |
| M18b | `ti_coupon` "S": fin slot width with zero rotational play | 3.6 | |
| M18c | Measured TI-C5M housing Ø and tab width (calipers) | 5.0 / 2.0 | |

## Cross-check (M01b), P2
| # | Measurement | Your value |
|---|---|---|
| M01b | Erista (V1) vs Mariko (V2) mounting holes: confirm they are identical on your board | |

When done, paste the values into an issue or chat. They go straight into `cad/params.scad`.
