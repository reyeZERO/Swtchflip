# Switch "Flip" Clamshell Shell: Rev A.2 Design Package

> **Rev A.2:** hinge changed to 2 × Reell TI-C5M-0.15-02 torque inserts with screw-on saddle caps; the 160° stop moved to the flex-cradle tongue (§6).

**For:** Nintendo Switch HAC-001 (v1, Erista) or HAC-001(-01) (v2, Mariko) with a Picofly / Hwfly RP2040 modchip
**Style target:** Retroid Pocket Flip 2–type clamshell (rounded slab, recessed sticks, full-width lid)
**Material:** PETG / CF-PETG, FDM 0.4 mm nozzle
**Status:** **Rev A.1, internal layout anchored to a real X-ray.**
- Board, battery, fan, exhaust, USB-C, game card, jack and speakers are now positioned from measured data, not estimates.
- Still open: Z-heights (thickness of parts) and the display panel.
- Don't print the final deck in CF-PETG until the P0 items in §10 are closed. A PETG fit-check print of Deck Bottom is now worthwhile.

### What changed from Rev A (because of the new X-ray)

| | Rev A (photo estimate) | **Rev A.1 (X-ray registered)** |
|---|---|---|
| PCB photo scale | 19.4 px/mm (guess) | **23.39 px/mm**, verified (§5.2) |
| Mainboard size | ~152 × 94 mm | **~126 × 78 mm** |
| Battery | assumed stacked on the board | **beside the board** (left half). The Z-stack is no longer additive |
| USB-C | X 69.0 | **X 89.0** (console centreline) |
| Exhaust louvres | X 62.6–114.6 | **X 84–126** |
| Fan intake | (88.1, 72.2) Ø34 | **(101.3, 69.5) Ø30** |
| Game card + jack | X 118 / 134, on the board | **separate daughterboard**, X 151 / 132.5, moved 8 mm rearward onto a low floor shelf |
| Power / Vol | rear wall (clashed with L shoulder) | **left side wall** |
| Speakers | face grilles (relocated) | **OEM positions, firing down through floor grilles** |
| ZL/ZR windows | below L/R | **Z 10–14**, above the low game-card slot |
| Locating pins | A, J | **A, E** (both under the R Joy-Con column) |

> Files in this package
> - `cad/params.scad`: every dimension as a named parameter (single source of truth)
> - `cad/flip_shell.scad`: parametric OpenSCAD model with parts, assemblies and clearance gates
> - `stl/*.stl`: Rev A.1 layout STLs (watertight, for fit prints)
> - `renders/*.png`: assembly, plan and hinge views
> - `reference/xray_board_registration.jpg`: board outline and holes overlaid on the X-ray
> - `reference/xray_measurements.csv`, `reference/pcb_holes_registered.csv`: measured data

---

## 0. What is verified vs. assumed

| Item | Status | How |
|---|---|---|
| Joy-Con button / stick / Home / Capture / ± geometry | **Measured** | Sliced `joycon-l-r-v2.stl` (Neybao) at the face plane |
| Joy-Con shell-screw pattern (4 per side) | **Measured** | Same file |
| OEM internal layout in plan view (battery, fan, fins, USB-C, card/jack module, speakers, buttons) | **Measured, ±1 mm** | `nintendoswitch-xray-aug282018-1.jpg`: deskewed 2.44°, scale 6.07 px/mm ±1 %, checked against USB-C width (9 mm vs 8.94 spec) and the Joy-Con stick position (±1 mm vs STL) |
| Mainboard outline and 10 holes | **Registered, ±1–2 mm** | PCB photo registered to the X-ray by USB-C notch + fan-cut-out arc. 7 of 10 holes land within 0.9–2.2 mm of real X-ray screw posts |
| Lid kinematics 0→160° collision-free; stop at 160° | **Verified** | Mesh boolean sweep of the exported STLs |
| Part halves don't overlap; all STLs watertight | **Verified** | Mesh boolean check |
| Internals vs shell (battery box, I/O module, PCB slab, Side-B 5 mm volume under the board outline) | **Verified, 0 mm³** apart from the intended locating pins A/E (Ø1.9 shank through the hole, Ø5 standoff inside the hole-pad keep-out) | Mesh boolean check of board_poly + module boxes against deck_top ∪ deck_bottom |
| Modchip Z-relief, stick-over-battery, R Joy-Con-over-I/O, slot-to-shoulder web | **Enforced** | `assert` + `GATE` echoes on every render (§4.3) |
| Z-heights (battery, Side-B stack, stick module, I/O module), display panel | **Assumed**, marked `VERIFY Mxx` | X-ray is a plan view: no thickness information |

---

## 1. Reference check: "Swicht project" Drive folder

| File | Read? | Extracted |
|---|---|---|
| *Switch Flip 2 Shell Project — Reference & LLM Prompt* (Doc) + `.md` copy | ✅ | The `.md` has the same text as the Doc. Constraints adopted: modchip ≥ 1.80 mm Z, wire R ≥ 1.0, Kapton 0.40, hinge bore ≥ 4.5, 1.8–2.2 kgf·cm torque, 0.20/0.30/0.40 fits, 1.2 lead-in |
| **`nintendoswitch-xray-aug282018-1.jpg`** (new) | ✅ | **Full OEM plan-view layout** (front view, Joy-Cons attached), see `reference/xray_measurements.csv` |
| `switch pcb 1.jpeg` | ✅ | HAC-CPU-20, Side-B (APU side). Outline and 10 holes, **now registered to the X-ray** |
| `nintendo-switch-joycon-shells_v2-model_files.zip` | ✅ | Joy-Con geometry. License CC BY-SA 4.0 (Neybao) |
| `links teardown.txt` (new) | ✅ | **Empty file (0 bytes)**: paste the links in and I'll use them |
| `Joycon/` scans (8 STLs, 62–113 MB) (new) | ❌ | Over the 10 MB connector limit. Decimate to ≤ 180k triangles (~9 MB) to share |
| `SwitchLite(3rdparty)/` Front/BackScan (125 MB each) (new) | ❌ | Same limit. Styling reference only |
| RetroSix wiki | ❌ | Blocked by this session's network policy. No rail pinout reproduced from memory; Rev A.1 needs none (rail-dock clamp, §4.4) |

---

## 2. Architecture

**OEM interior kept in its OEM arrangement.** The console interior (173 × 101.6 mm) is placed in the deck exactly as the X-ray shows it, viewed from the screen side. The deck face replaces the LCD and mid-frame.
- Mapping: `deck X = 89 + x_console`, `deck Y = 103.8 − y_console`.
- OEM top edge (fins, card, jack) → deck **rear** wall. OEM bottom edge (USB-C) → deck **front** wall.

**Plan-view zones (deck coords):**

| Zone | X | Y | Contents |
|---|---|---|---|
| L Joy-Con column | 3–36 | 8–108 | sits **over the battery's left part** |
| Battery | 11–83 | 18.8–94.8 | flat on the floor (no ribs) |
| Mainboard | 42.7–168.1 | 2.9–81.3 | Side-A up, Side-B (SoC/heatsink) down, on Deck-Top bosses |
| Fan + fins | 81–126 | 50–103 | in the board's cut-out; intake through the floor, exhaust through the rear wall |
| Game-card + jack daughterboard | 129–165 | 74–110 | moved 8 mm rearward, on a floor shelf at Z 2.8 |
| R Joy-Con column | 142–175 | 8–108 | over the board's right edge and the I/O module |
| Speakers | (23.4, 12.1), (153.8, 13.5) | | OEM positions, fire down through the floor |

**Envelope:** 178 × 114 mm footprint; 22.0 deck + 1.0 bumper + 10.0 lid = **33.0 mm closed**.

---

## 2a. V1 (HAC-001) vs V2 (HAC-001(-01) Mariko) compatibility

User-supplied notes (Dec 2026), applied to this revision:

| Item | V1 vs V2 | Effect on this shell |
|---|---|---|
| Outer chassis, mainboard outline, ports, mounting holes | Same | One `board_holes` / `board_poly` set serves both boards. KreativDax's BitBuilt board scans can be used to re-trace the holes and keep-outs. |
| 6.2" LCD/digitizer footprint | Same | Same lid. Aftermarket V2 digitizers with no number printed on the ribbon may need touch calibration in Hekate once the modchip runs. |
| HAC-003 battery | Same, ~74.5 × 70.8 × 6.0 mm | Pocket widened to 75.5 × 76 at X 7.0; `battery_t` = 6.6. L-stick gate margin goes from 1.6 to 3.0 mm. |
| Joy-Con rails, PCBs, stick modules | Same | Wesk's BitBuilt Joy-Con scans, the GrabCAD joystick STEP and the Printables rail STEP apply unchanged. |
| Picofly/HWFLY | Chip at the eMMC connector under the rear shield on both. V2 needs the **V2 CPU flex**. | Modchip relief is 2.4 mm (`modchip_h` 2.0 + Kapton 0.4) inside `sideB_gap` 2.6, which falls within the recommended 1.5–2.5 mm relief. |
| Cooling fan | **Model-specific** (2017 vs 2019 replacement fans) | Do not finalise fan bosses or the cable exit until the ear positions of your actual fan are measured (new item **M16**). |

## 3. Coordinate system & global parameters

Origin: the outer **front-left-bottom corner of the deck**. +X right (user view), +Y toward the hinge, +Z up. The lid is modelled closed in the same frame. Open pose = rotate about the hinge axis by −θ around X.

| Parameter | Value |
|---|---|
| `W × D` (deck = lid) | 178.0 × 114.0 |
| `deck_h` / `lid_h` / `bumper` | 22.0 / 10.0 / 1.0 |
| plan corner R / edge fillet | 9.0 / 3.0 |
| `split_z` (Deck Bottom ↔ Deck Top) | 16.0 |
| outer wall / floor / face / ribs | 2.0 / 1.8 / 1.6 / 1.2 |
| hinge axis (Y, Z) | (109.0, 28.0) |
| fits: slide / button / snap | 0.20 / 0.30 / 0.40 per side, snap lead-in 1.2 |

---

## 4. Z-stack

### 4.1 Mainboard zone (X 42.7–168, Y 3–81)

| Layer | Z from | Z to | Note |
|---|---|---|---|
| Floor | 0.0 | 1.8 | |
| Side-B gap (modchip relief + intake plenum) | 1.8 | 4.4 | 2.6 ≥ chip 2.0 + Kapton 0.4 (assert) |
| Side-B stack (shield, heatsink, fan) | 4.4 | 9.4 | VERIFY M06 |
| PCB | 9.4 | 10.4 | |
| Side-A components | 10.4 | 20.4 | 10.0 available. **The battery is no longer here** |
| Face | 20.4 | 22.0 | |

### 4.2 Battery zone (X 11–83, Y 19–95)
The battery lies flat on the floor: Z 1.8 → 1.8 + `battery_t` (6.6 = HAC-003 nominal 6.0 + 0.6 swell/foam allowance, VERIFY M05). Pocket 75.5 × 76 at X 7.0–82.5, which leaves 1.1 mm to the board edge at X 83.6.

### 4.3 Clearance gates (computed on every render)

| Gate | Formula | Now | Limit |
|---|---|---|---|
| L stick module over battery | (22 − 5.6 − `stick_mod_h` 5.0) − (1.8 + `battery_t` 8.0) | **1.6 mm** | ≥ 0.5 → battery ≤ 9.1 mm thick, or stick module ≤ 6.1 mm |
| R Joy-Con stack over I/O module | (22 − 1.6 − `jc_stack` 5.5) − (2.8 + `io_h` 4.5) | **7.6 mm** | ≥ 0.3 |
| Rear-wall web, game-card slot → ZR window | 10.0 − (4.8 + 1.8) | **3.4 mm** | ≥ 1.2 |
| Modchip relief | 2.6 − (2.0 + 0.4) | **0.2 mm** | ≥ 0 (assert) |

If you change any VERIFY value in `params.scad`, the render fails loudly when a gate is violated.

### 4.4 Joy-Con integration
Each Joy-Con keeps its own PCB, stick module, membranes and rail board. The console rail boards and the Joy-Con rail contacts are mated face-to-face in printed **rail-dock clamps**, so nothing is hard-wired.
**Bench gate (P0):** each Joy-Con must work on the rail **without its cell** (BQ2407x power-path). If one doesn't, its cell must fit beside the column.

---

## 5. Dimension & coordinate tables (deck frame)

### 5.1 Controls (measured Joy-Con geometry)
Left `X = 3.0 + v`, right `X = 175.0 − v`, `Y = 8.0 + u`.

| Feature | Deck X | Deck Y | Opening |
|---|---|---|---|
| L stick | 20.71 | 83.08 | Ø15.50 + 0.3; **well Ø17.5 → Ø28.7, 45°, depth 5.6** |
| D-pad centre | 20.62 | 55.18 | one-piece cross 23.26 × 7.46 (+0.3), R1.0 |
| Capture | 26.20 | 36.27 | □ 6.60 |
| − | 30.81 | 98.40 | 1.95 × 5.75 |
| ABXY centre | 157.36 | 83.00 | 4 × Ø7.86 @ ±7.70: X (157.36, 90.70), B (157.36, 75.30), A (165.06, 83.00), Y (149.66, 83.00) |
| R stick | 157.28 | 55.21 | as L |
| Home | 151.55 | 36.48 | Ø8.50 |
| + | 147.34 | 98.36 | □ 5.75 |
| Carrier screws L | 32.34 / 8.85 / 33.30 / 6.96 | 12.82 / 20.12 / 104.94 / 89.27 | Ø4.4 bosses, pilot Ø2.5 |
| Carrier screws R | 145.66 / 169.15 / 144.70 / 171.04 | same | |
| Shoulders (rear wall) | L: 9–31, R: 147–169 | | **L/R window Z 16.0–19.8; ZL/ZR window Z 10.0–14.0** |

### 5.2 Mainboard mounting (registered to the X-ray)
Registration: USB-C notch → X-ray USB-C (x = 0). Board fan-cut-out arc → X-ray fan housing (centre offset matches to 0.6 mm and −0.6°). Result: **23.39 px/mm**.

| Hole | Deck X | Deck Y | X-ray post within | Mount |
|---|---|---|---|---|
| A | 166.1 | 63.8 | 1.2 mm | floor locating pin Ø1.9 (under R Joy-Con) |
| B | 135.0 | 79.3 | 1.2 mm | Deck-Top boss Ø6, M2 insert, screw from Side-B |
| C | 121.4 | 42.7 | 1.8 mm | Deck-Top boss (heatsink screw path) |
| D | 85.5 | 43.4 | none seen | optional boss Ø5 (at the battery edge) |
| E | 145.7 | 22.7 | none seen | floor locating pin (under R Joy-Con) |
| F | 122.1 | 11.1 | 0.9 mm | Deck-Top boss (heatsink) |
| G | 95.6 | 7.2 | 1.8 mm | Deck-Top boss |
| H | 82.2 | 7.2 | 1.6 mm | Deck-Top boss |
| I | 80.3 | 4.2 | 2.2 mm | Deck-Top boss, D-shaped at the front wall |
| J | 54.8 | 7.9 | none seen | optional boss |

SoC footprint: X 118.6–141.3, Y 14.3–38.5. RAM / shield frame: X 95.6–119.2, Y 9.3–44.8.

### 5.3 Ports

| Port | Wall | X | Z | Cut-out | Source / gate |
|---|---|---|---|---|---|
| USB-C | front | **89.0** | 9.9 | 9.6 × 4.0 R2 + 13 × 7 × 1.2 relief | X: X-ray. Z: M09 |
| Game card | rear | **151.0** | 4.8 | 24.0 × 3.6 + spring door | X: X-ray. Z: module on shelf, M10 |
| 3.5 mm jack | rear | **132.5** | 5.55 | Ø6.5 | X-ray, M10 |
| Power / Vol− / Vol+ | **left side** | Y 92 / 82 / 74 | 8.0 | 5.0 × 2.6 caps +0.3 | relocated; flex length M11 |
| microSD | floor | 145.5–165.5 | — | 20 × 16 door | **X-ray candidate only**, M12 |
| Speakers | floor | 23.4 / 153.8 | — | 7 slots 1.3 × 8 at 2.4 pitch | X-ray, OEM positions |

### 5.4 Cooling

| Feature | Value |
|---|---|
| Exhaust | rear wall louvres **X 84–126**, Z 3.6–8.6 (fin Z = M07), 1.6 slots / 1.2 ribs. Below the hinge sweep |
| Intake | floor grille **Ø30 at (101.3, 69.5)** = blower hub, impeller Ø27.1. 2.6 mm plenum + 1.2 mm feet |
| Duct | printed fin-to-louvre shroud with 0.6 mm foam gasket |

### 5.5 Modchip (Picofly / Hwfly RP2040)

| Rule | Value |
|---|---|
| Floor-side keep-out (no ribs / bosses) | **X 90.6–146.3, Y 4.3–49.8** (SoC + RAM shield + 5 mm) |
| Z relief | 2.6 mm ≥ chip 2.0 + Kapton 0.4, ≥ 1.80 Doc minimum (assert) |
| Wire channels | 3.0 × 1.5 floor grooves, R1.0 fillets |
| Isolation | 0.4 Kapton. Chip on 0.5 VHB, never wedged by the floor |
| Service | remove Deck Bottom only |

### 5.6 Lid (unchanged; still awaiting M02/M03)
Glass 171 × 100 × 1.1 at Y 2.4. LCD 152 × 88 × 2.8. Bezel lip 1.2. Split at lid underside + 5.4. 6 × M2 bezel screws. LCD/touch FPC exits the OEM bottom edge → toward the hinge.

### 5.7 Inserts & fasteners

| Use | Insert | Screw |
|---|---|---|
| Board → Deck Top (B, C, F, G, H, I + optional D, J) | M2 × 4 (hole 3.2, boss 6.0) | M2 × 10/12 pan from Side-B (OEM path) |
| Deck Bottom → Deck Top (7×) | M2 × 4 | M2 × 16 cap, Ø4.2 × 1.2 counterbore |
| Bezel → Lid Back (6×) | M2 × 4 | M2 × 6 flat |
| Friction-hinge leaves | M2 × 4 or M2.5 × 5.7 (hole 3.6, boss 6.8) | per datasheet |

---

## 6. Hinge: Reell TI-C5M torque inserts (Rev A.2)

Source: Reell sales drawing **TI-C5M rev P** (sheets 2 and 4, dimensions in mm) and the TI-C5M application and installation guide. Product page: https://reell.com/product-listings/ti-c5m.

| X range | Owner | Function |
|---|---|---|
| 37.0–49.0 | deck | **TI-C5M L shaft-end saddle** (Ø5.05 bore + 3.6 fin key slot pointing −Z) + screw-on cap, M2 at X 39.5 |
| 49.3–60.0 | lid | **TI-C5M L housing** pocket (pressed in from the X 49.3 face) |
| 60.3–84.0 | deck | flex cradle A: LCD eDP extension FPC + **160° stop face** |
| 84.3–93.7 | lid | spine |
| 94.0–112.0 | deck | flex cradle B: touch + ALS + **160° stop face** |
| 112.3–127.7 | lid | **TI-C5M R housing** pocket (pressed in from the X 127.7 face) |
| 128.0–141.0 | deck | **TI-C5M R shaft-end saddle** + screw-on cap, M2 at X 138.5 |

### 6.1 Part: TI-C5M-0.15-02 (× 2)

| Feature | Value (drawing) | Used as |
|---|---|---|
| Housing | Ø5 × 10, zinc die-cast, anti-rotation tab 2 wide, 10.2 overall height (tab tip 7.7 from axis) | `ti_d`, `ti_len`, `ti_tab_w`, `ti_tab_r` |
| Shaft end (-02 single fin) | Ø5 × 6.2, fin 3.6 wide reaching 3.7 from the axis; 16.2 overall | `ti_fin_w`, `ti_fin_r`, `ti_total` |
| Torque | 0.15 / 0.25 / 0.30 N·m (±30 / ±30 / ±25 %) | **0.15 chosen** |
| Rotation / life | 360° free (**no stop**); 30,000 cycles of ±135° | stop is in the shell (§6.3) |
| Limits | not rated for axial force; customer parts aligned within **0.10 mm** | knuckle stack takes axial load |
| Delrin mounting (sheet 4) | housing bore D2 5.05 ± 0.05; tab slot L3 1.7; shaft bore D1 4.6; fin slot L7 3.2 × L8 3.5; shaft pocket L6 7; wall ≥ 1.25 | basis for FDM fits |

### 6.2 Torque check
- Lid ~155 g with its CG ~54 mm from the axis → gravity 0.082 N·m; a 1 N touch tap at the screen centre adds 0.104 N·m. **Required: 0.186 N·m.**
- 2 × TI-C5M-0.15: nominal **0.30 N·m**; worst case −30 % = **0.21 N·m** ≥ 0.186 (13 % margin). The 0.25 grade would give 0.50 N·m, which is too stiff for a handheld.
- Opening force at the lid front edge (109 mm from the axis): ~2.8 N nominal. The deck (~0.35 kg, CG ~57 mm from the axis) gives ~0.20 N·m, so opening it one-handed lifts the deck. Use two hands, like most stiff clamshells.

### 6.3 160° stop (new)
The TI-C5M spins freely, so the stop is printed. Small knuckle lugs would see ~85 MPa under a 10 N abuse push, so instead the cradle window in both flex cradles is cut as the **exact swept path of the lid's rotor tongue** from −3° to 160°.
- At 160° the tongue's top face lands flat on the cradle wall along the full length of both cradles, about 36 mm in total.
- Under the 1 N·m abuse case that is about 240 N over ~65 mm², roughly **4 MPa** in PETG.
- The insert is never the stop.
- Sweep: 0.000 mm³ from 0° to 160°, then 4.4 mm³ per degree past 160° (a hard face stop; the old lugs gave 0.17).

### 6.4 Mounting in this shell
- **Housing → lid knuckle:**
  - Pocket: Ø5.05 bore, a Ø5-wide shoulder to 3.7, then a tab slot `ti_tab_slot` = 1.8 to 8.0 from the axis.
  - The tab points at 160° (closed frame), into the solid lid plate. That leaves ≥ 1.27 mm to the lid top skin and ~1.6 mm to the bezel split.
  - Press it in axially from the gap face, pushing on the face Reell marks (the shaft-side shoulder).
  - The tab gives 0.1 mm of press per side (checked by mesh: ~4 mm³ overlap per tab side).
- **Shaft end → deck saddle:**
  - The fin drops **radially** into a key slot (3.6 × 3.8 deep, pointing −Z into the solid pedestal).
  - A screw-on half-cylinder cap (`ti_caps`, M2 × 8 into an insert) closes the saddle from above.
  - Torque goes through the fin into the pedestal; the cap only holds the shaft down.
  - With the shaft dropped in radially instead of pressed axially, the interleaved knuckles can go together with no axial sliding.
- **Fits are printer-dependent:** print `stl/ti_coupon.stl` first.
  - Left block = lid tab slot. Right block = saddle with key slot.
  - Tune `ti_tab_slot` (firm press, no cracking) and `ti_fin_slot` (no rotational play) in `params.scad` before printing the lid and deck.
- **Alignment (≤ 0.10 mm):**
  - Both inserts sit on the same axis: the lid holds the housings and the deck holds the shafts.
  - Ream both lid pockets in one pass with a Ø5.05 reamer, or print them at 0.12 mm layers.
- **Flex pass-through (unchanged):** clock-spring, Ø6.4 deck cradle, Ø4.4 lid rotor with tongue, FPC ~1.25 turns, RA copper ≤ 0.12 mm.
- **Catch:** 2 × N52 Ø6 × 3 magnet pairs + Ø5 × 1 bumpers.

---

## 7. Part breakdown & print setup

| # | Part | Material | Orientation | Notes |
|---|---|---|---|---|
| 1 | Deck Bottom (floor, walls to Z 16, ports, louvres, speaker + intake grilles, pins A/E, battery bay, I/O shelf) | CF-PETG | floor down | bridges ≤ 8.6 mm |
| 2 | Deck Top (face, wells, board bosses, hinge cradles) | PETG | face down on textured PEI | wells at 45° need no support |
| 3 | Lid Back (+ knuckles, rotors, magnet pockets, TI-C5M housing pockets) | CF-PETG | outer face down | teardrop bores |
| 3a | TI-C5M saddle caps (2, `ti_caps.stl`) | CF-PETG | flat face down | |
| 3b | TI-C5M fit coupon (`ti_coupon.stl`) | same as lid/deck | as exported | print first |
| 4 | Lid Bezel | PETG | visible face down | |
| 5–12 | D-pad, button caps (+0.55 stem), shoulder + trigger levers, stick cradles, Joy-Con carriers (Neybao-derived, CC BY-SA), rail-dock clamps, exhaust shroud, I/O-module shelf clamp, side-button caps | PETG | flat | |

Slicer: 0.20 mm layers (0.12 for caps), 4–5 perimeters, 5 top/bottom layers, 25–35 % gyroid. PETG 240 °C / bed 80 °C. CF-PETG 250–260 °C with a hardened nozzle. Inserts at 220–230 °C, pressed flush and plated flat.

---

## 8. Assembly sequence
1. **Bench gates:** Joy-Cons on the rail without cells. Modchip boots (Hekate/RCM). Dead-short checks.
2. Fit the inserts, then glue the magnets (polarity marked).
3. **Deck Top face-down:** D-pad and caps, membranes, Joy-Con carriers, stick cradles and modules, shoulder and trigger levers.
4. Rail-dock clamps: console rail boards ↔ Joy-Con rail boards.
5. **Mainboard Side-A down** onto the Deck-Top bosses. Fit the heatsink and fan, then screw in from Side-B (OEM path).
6. **Deck Bottom on the bench:**
   - battery flat in its bay (foam + strap)
   - speakers into their floor pockets
   - game-card/jack module onto its shelf, then reconnect its flex to tab B
   - power/volume flex to the left-wall caps
7. Modchip: wires in the channels, Kapton applied, chip inside the keep-out.
8. Lid: glass into the bezel (0.15 mm tape), LCD in, lid back on (6 × M2).
9. Hinge:
   - Press both TI-C5M housings into the lid knuckles (from the inner faces at X 49.3 / 127.7).
   - Rotate each shaft so its fin points down when the lid is closed.
   - Route the FPCs through the cradles (1.25 turns on the rotors).
   - Lower the lid so both fins drop into the deck saddle key slots, then screw on the two caps (M2 × 8).
   - Cycle 0–160° 20×, then connect the FPCs.
10. Join the decks (pins A/E align), 7 × M2 × 16 from below (perimeter screws at (8,8), (170,8), (8,100), (170,100), (37,6), (45,106), (124,106); the front edge between X 43 and 145 is left to the mainboard edge and USB-C, and rear-right X 129–165 to the card/jack module, which sits on four 2.8 mm shelf pads), add feet. Functional test: touch, sticks, Joy-Con attach, fan airflow, card, jack, speakers.

---

## 9. Bill of materials

| Item | Spec | Qty |
|---|---|---|
| Brass heat-set inserts | M2 × 4.0 (hole 3.2) | 31 |
| Screws | M2 × 16 cap / M2 × 6 flat / M2 × 10–12 pan / M2 × 4 | 7 / 6 / 8 / 8 |
| Torque inserts | **Reell TI-C5M-0.15-02** (0.15 N·m, single-fin shaft end) | 2 |
| Cap screws for TI saddles | M2 × 8 cap + M2 × 4.0 insert | 2 |
| Magnets | N52 Ø6 × 3 axial | 4 (+2) |
| Bumpers | silicone Ø5 × 1.0 | 4 |
| Extension FPCs | LCD eDP, touch, ALS: per OEM connector (M03), ~120 mm, RA Cu ≤ 0.12 mm | 3 |
| Flex extensions | game-card daughterboard (+8 mm), power/vol flex (to the side wall): only if OEM slack is short (M10, M11) | as needed |
| Kapton, EVA foam 0.5, VHB 0.5, display tape 0.15, thermal pad 0.5 | | — |
| Filament | PETG ~200 g + CF-PETG ~150 g | — |

---

## 10. Remaining measurements

**Closed by the X-ray:** M01 (board scale / holes), and the plan-view X positions of M07 (fan, fins), M09 (USB-C), M10 (card, jack), M11 (buttons) and M13 (speakers). The battery plan size from M05 is also closed.

| ID | Pri | Still needed | Why |
|---|---|---|---|
| **M02** | P0 | Glass W × D × T, black-border width | lid size |
| **M03** | P0 | LCD W × D × T, FPC exit edge, connector pitch/pins, FPC widths | lid bay, FPC spec |
| **M05** | P1 | **Battery thickness: 6.0 nominal supplied; confirm with calipers** | gate L-stick (≤ 9.1 mm passes) |
| **M06** | P0 | Side-B stack height (shield + heatsink + fan), PCB thickness | `board_z` |
| **M08** | P0 | Stick-module body height, stick-top height above the face | wells, gate |
| M10 | P1 | Game-card/jack module height; flex slack for the 8 mm shift | shelf, slot Z |
| M11 | P1 | Power/vol flex length to reach the left side wall | side buttons |
| M12 | P1 | Confirm the microSD location (X-ray candidate only) | floor door |
| M07z / M09z | P1 | Fin-block Z band; USB-C centre height above the PCB | louvre, port Z |
| M14 | P1 | Your modchip L × W × H | assert |
| M15 | P1 | Joy-Con internal stack (face → PCB underside), screw sizes | `jc_stack`, carriers |
| M01b | P2 | Erista hole pattern vs this Mariko board (same housing, so expected equal) | v1 support |

All of these are plain calipers readings except M03. Typing the numbers in chat is enough.

---

**M18 (P0, before printing lid/deck):** TI-C5M coupon result: final `ti_tab_slot` and `ti_fin_slot`.

**M16 (P0, V2 builds):** fan mounting-ear positions and cable exit on your actual fan (2017 and 2019 fans differ).

## 11. Risks & open issues
1. **Stick module and battery thickness (M05/M08):** the gate now has 3.0 mm margin with the HAC-003 6.0 mm figure (+0.6 allowance); the stick height is still assumed.
2. **Flex slack** for the game-card module shift and the side-wall power/vol buttons (M10/M11). Fallback: short FPC extensions.
3. Joy-Con operation without cells: not yet tested.
4. No lid-close sleep (the Switch has no lid sensor).
5. FPC fatigue: custom RA-copper flex is mandatory.
6. Thermal: underside intake. Validate a docked/OC load at ≤ OEM temperature + 3 °C.
7. The printed hinge stop is a locator only. Rely on the hinge's steel stop.

## 12. Regenerating
```
cd cad
openscad -o ../stl/deck_top.stl -D 'part="deck_top"' flip_shell.scad
# parts: deck_bottom deck_top lid_back lid_bezel dpad btn_cap stick_cradle
# views: assembly_closed assembly_open exploded   (-D open_angle=120)
# every render prints GATE lines and fails on a violated clearance
```

*Joy-Con-derived geometry © Neybao, CC BY-SA 4.0.*
