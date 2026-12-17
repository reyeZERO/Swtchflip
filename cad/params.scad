// =====================================================================
//  Switch "Flip" clamshell — MASTER PARAMETERS  (Rev A, layout model)
//  Units: mm.  Global origin: outer FRONT-LEFT-BOTTOM corner of the deck.
//  +X = right (user view, deck open), +Y = toward hinge (rear), +Z = up.
//  Values tagged  // VERIFY Mxx  must be measured (see DESIGN.md §10)
//  before cutting final CAD. Values tagged // MEAS are measured from the
//  Drive reference files (Joy-Con v2 STEP/STL, PCB photo).
// =====================================================================

$fn = 48;

// ---------- FDM fit rules (PETG / CF-PETG, 0.4 nozzle) ---------------
fit_slide   = 0.20;   // sliding / mating fits (per side)
fit_button  = 0.30;   // button wells, perimeter gaps (per side)
fit_snap    = 0.40;   // snap deflection clearance
snap_leadin = 1.20;   // snap lead-in chamfer
wall        = 2.00;   // outer structural walls (min 1.6)
wall_min    = 1.60;
rib         = 1.20;   // internal ribs (3 perimeters @0.4)

// ---------- Global envelope -----------------------------------------
W          = 178.0;   // deck & lid width   (driven by glass + board ends)
D          = 114.0;   // deck & lid depth   (glass 100 + bezel + hinge towers)
deck_h     = 22.0;    // deck height        (recompute after M05/M06/M07)
lid_h      = 10.0;    // lid height
bumper     = 1.0;     // closed-lid standoff (silicone bumpers)
r_plan     = 9.0;     // plan-view corner radius
r_edge     = 3.0;     // vertical edge fillet
split_z    = 16.0;    // Deck Bottom / Deck Top parting plane

// ---------- Deck Z stack (bottom-up) ---------------------------------
floor_t    = 1.8;
face_t     = 1.6;
sideB_gap  = 2.6;     // floor -> tallest Side-B part (= modchip relief + intake plenum)
sideB_h    = 5.0;     // shield + heatsink + fan stack on Side-B     // VERIFY M06
pcb_t      = 1.0;     // VERIFY M06
board_z    = floor_t + sideB_gap + sideB_h;   // underside of mainboard (=9.0)
board_top  = board_z + pcb_t;                 // (=10.4)

// ---------- OEM layout frame (from the X-ray, Rev A.1) ---------------
// The OEM console interior is kept in its OEM arrangement (front view = deck top view).
// console frame: x from console centreline (+right), y DOWN from console top edge, mm.
// X-ray scale 6.07 px/mm (±1 %), from 239 mm overall width / 102 mm Joy-Con height.
function con2deck(p) = [W/2 + p[0], 103.8 - p[1]];   // console top edge -> deck Y 103.8

// ---------- Mainboard (HAC-CPU-20 photo, REGISTERED to the X-ray) -------
// Photo scale 23.39 px/mm: USB-C<->fan-arc vector matches the X-ray in length and
// direction (-0.6°); 7 of 10 holes land within 0.9–2.2 mm of real X-ray posts.
// (Rev A used 19.4 px/mm, which was 17 % wrong.)  M01 = closed; one caliper check optional.
px_per_mm  = 23.39;
board_x0   = 0;  board_y0 = 0;        // board data below is already in DECK coords
// [id, deckX, deckY, role]  role: "top" = Deck-Top boss (screw from Side-B, OEM path)
//                                 "pin" = floor locating pin (under a Joy-Con carrier)
// xray: post seen in X-ray within Δ mm
board_holes = [
  ["A",166.1,63.8,"pin"],   // xray 1.2
  ["B",135.0,79.3,"top"],   // xray 1.2   (top tab / game-card flex)
  ["C",121.4,42.7,"top"],   // xray 1.8   (heatsink)
  ["D", 85.5,43.4,"top"],   // no post seen — optional; abuts battery edge (boss Ø5)
  ["E",145.7,22.7,"pin"],   // no post seen; under R Joy-Con carrier
  ["F",122.1,11.1,"top"],   // xray 0.9   (heatsink)
  ["G", 95.6, 7.2,"top"],   // xray 1.8   (USB-C)
  ["H", 82.2, 7.2,"top"],   // xray 1.6   (USB-C)
  ["I", 80.3, 4.2,"top"],   // xray 2.2   (clipped by front wall)
  ["J", 54.8, 7.9,"top"] ]; // no post seen — optional
board_poly = [ [167.8,65.4],[168.1,33.9],[167.2,33.1],[167.2,23.8],[165.9,22.6],[157.1,22.4],[156.3,18.8],[146.5,18.1],[145.0,15.9],[145.1,7.3],[143.4,4.6],[113.6,4.3],[111.7,5.7],[101.2,5.7],[99.4,5.3],[98.8,4.0],[96.6,3.9],[94.8,2.9],[94.0,3.2],[94.4,6.1],[93.8,6.7],[93.9,8.4],[94.7,8.6],[93.7,10.6],[93.8,11.3],[94.5,11.4],[93.9,12.8],[92.8,12.7],[93.1,11.9],[92.1,11.5],[85.9,11.3],[86.0,10.5],[89.5,10.6],[88.9,10.2],[85.0,10.3],[85.8,10.9],[85.6,12.4],[83.3,13.0],[83.1,11.0],[84.7,10.3],[83.6,10.2],[84.1,3.5],[83.2,2.9],[77.7,3.0],[77.5,5.0],[76.8,5.5],[66.8,5.5],[65.4,5.1],[64.7,3.9],[56.9,3.9],[56.2,5.2],[55.3,5.6],[48.6,5.6],[42.7,9.9],[42.7,12.4],[45.6,16.4],[64.1,16.5],[65.3,17.5],[83.6,18.0],[83.7,45.2],[107.8,45.8],[113.9,47.6],[118.6,50.3],[122.2,53.7],[125.3,58.3],[128.6,59.0],[128.6,68.0],[127.8,68.7],[127.5,77.4],[128.0,78.5],[132.9,81.1],[137.0,81.3],[137.8,71.2],[136.8,64.8],[137.7,63.8],[152.1,63.8],[153.2,62.7],[155.3,62.7],[157.0,64.8],[163.3,64.8],[164.7,65.7] ];
soc_zone    = [118.6, 14.3, 22.7, 24.2];   // [x,y,w,d] SoC BGA (deck)
shield_zone = [ 95.6,  9.3, 23.6, 35.5];   // RAM / shield frame (deck)

// ---------- Other OEM modules (from the X-ray, deck coords) ----------
battery_env = [7.0, 18.8, 75.5, 76.0];    // [x,y,w,d] HAC-003 74.5 x 70.8 (+1.0 clearance); X-ray cell 68.5x65.4 + PCM. Right edge 82.5 < board edge 83.6
battery_t   = 6.6;                         // HAC-003 nominal 6.0 + 0.6 swell/foam allowance  // VERIFY M05 (gate: <= 8.6 under the L stick)
io_module   = [129.0, 66.0, 36.0, 36.0];  // game-card reader + 3.5 jack daughterboard (OEM pos.)
io_shift_y  = 8.0;                         // moved toward the rear wall so slot & jack reach it  // VERIFY M10 flex slack
io_h        = 4.5;                         // VERIFY M10
io_z0       = 2.8;                         // module sits on a floor shelf (off-board, own flex) -> clears R Joy-Con stack

// ---------- Inserts / fasteners (Ruthex-type brass heat-set) ---------
ins_M2   = [3.2, 4.0, 6.0];   // [hole Ø, depth, boss OD]
ins_M25  = [3.6, 5.7, 6.8];
clr_M2   = 2.4;  head_M2 = 4.2;   // clearance hole / cap-head counterbore
pin_d    = 1.9;                    // board locating pin (A, J) — VERIFY M04

// ---------- Joy-Con geometry (MEASURED from Neybao v2 STEP/STL) -------
// Joy-Con local frame: u along length from bottom end, v from OUTER edge
jc_len   = 100.3;  jc_wid = 33.1;  jc_skin = 1.05;           // MEAS
btn_d    = 7.86;   btn_pitch = 7.70;                         // MEAS
stick_hole = 15.50;                                          // MEAS
home_d   = 8.50;   capture_sq = 6.60; plus_sq = 5.75;        // MEAS
minus_slot = [1.95, 5.75];                                   // MEAS
// [u,v]
L_stick=[75.08,17.71]; L_dpad=[47.18,17.62]; L_capture=[28.27,23.20]; L_minus=[90.40,27.81];
R_abxy =[75.00,17.64]; R_stick=[47.21,17.72]; R_home  =[28.48,23.45]; R_plus =[90.36,27.66];
jc_shell_screws = [[4.82,29.34],[12.12,5.85],[96.94,30.30],[81.27,3.96]]; // both sides MEAS
jc_y0  = 8.0;   // u=0 at this deck Y
jc_xin = wall + 1.0;  // outer edge of Joy-Con footprint from deck side face

// ---------- Analog-stick wells --------------------------------------
stick_P    = 7.0;   // stick-top height above native Joy-Con face  // VERIFY M08
lid_clear  = 0.8;   // min air gap stick-top -> glass when closed
bezel_lip  = 1.2;   // lid bezel lip: glass sits this far above the lid underside
stick_R    = stick_P - (bumper + bezel_lip) + lid_clear;   // module recess below deck face (5.6)
well_floor_d = stick_hole + 2.0;             // 17.5 (cap skirt clearance)
well_angle = 45;                             // printable face-down w/o supports
well_top_d = well_floor_d + 2*stick_R/tan(well_angle);   // ≈ 31.1

// ---------- Display (lid) -------------------------------------------
glass_w = 171.0;  glass_d = 100.0;  glass_t = 1.1;   // VERIFY M02
lcd_w   = 152.0;  lcd_d   =  88.0;  lcd_t   = 2.8;   // VERIFY M03
active_w = 137.3; active_d = 77.2;                    // 6.2" 16:9 (computed)
glass_y0  = 2.4;   // glass front edge from lid front (lid closed frame)

// ---------- Hinge ----------------------------------------------------
hinge_r   = lid_h/2;                    // 5.0  knuckle radius
axis_y    = D - hinge_r;                // 109.0
axis_z    = deck_h + bumper + lid_h/2;  // 28.0
open_stop = 160;                        // hard stop (deg)
flex_id   = 6.4;                        // flex-barrel bore (>= 4.5 req.)
// Reell TI-C5M-0.15-02 torque insert x2 (sales drawing TI-C5M rev P, sheets 2 & 4).
// Housing (zinc, pressed into the LID knuckle): Ø5 x 10 body + anti-rotation tab 2 wide reaching 7.7 from the axis.
// Shaft end (-02 single fin, dropped into a capped DECK saddle): Ø5 x 6.2, fin 3.6 wide reaching 3.7 from the axis.
// 360° free rotation, no stop -> the 160° stop is the flex-rotor tongue against the cradle window (see flip_shell.scad).
ti_d         = 5.0;    ti_len  = 10.0;  ti_total = 16.2;   // housing Ø, housing length, overall length
ti_tab_w     = 2.0;    ti_tab_r = 7.7;  ti_shoulder_r = 3.7; // tab width, tab tip from axis, Ø5-wide shoulder depth
ti_fin_w     = 3.6;    ti_fin_r = 3.7;                       // shaft-end fin width and tip radius
ti_bore      = 5.05;   // Reell D2 (housing bore) - same for shaft-end slip bore in the printed saddle
ti_tab_slot  = 1.8;    // Reell L3 = 1.7 (Delrin press) / 1.9 (die-cast); 1.8 for FDM  // VERIFY with test coupon
ti_fin_slot  = 3.6;    // fin key slot width (Reell L7 = 3.2 Delrin press); radial drop-in -> line fit  // VERIFY coupon
ti_fin_depth = 3.8;    // key-slot depth from axis (fin 3.7 + 0.1)
ti_shaft_pocket = 7.0; // Reell L6
ti_tab_ang   = 160;    // tab direction in the lid (closed frame, from +Y toward +Z): into the lid plate, clear of the bezel split
ti_torque    = 0.15;   // N·m nominal each, ±30 %  -> pair 0.21–0.39 N·m vs 0.186 N·m required
// knuckle segments along X: [x0, x1, owner, kind]
knuckles = [
  [ 37.0,  49.0, "deck", "ti"   ],  // TI-C5M L shaft-end saddle + screw-on cap (M2 at X 39.5)
  [ 49.3,  60.0, "lid",  "ti"   ],  // TI-C5M L housing (pressed in from the X 49.3 face)
  [ 60.3,  84.0, "deck", "flexA"],  // LCD eDP extension FPC (clock-spring sleeve) + 160° stop
  [ 84.3,  93.7, "lid",  "spine"],
  [ 94.0, 112.0, "deck", "flexB"],  // touch + ALS FPCs + 160° stop
  [112.3, 127.7, "lid",  "ti"   ],  // TI-C5M R housing (pressed in from the X 127.7 face)
  [128.0, 141.0, "deck", "ti"   ]   // TI-C5M R shaft-end saddle + screw-on cap (M2 at X 138.5)
];
ti_cap_screw_off = 2.5;   // cap screw X offset from the outer end of a deck TI knuckle

// ---------- Ports & cooling (deck coords; from X-ray, Rev A.1) --------
usbc_x   = W/2 + 0.0;  usbc_z = board_z + pcb_t/2;            // X from X-ray; Z VERIFY M09
usbc_cut = [9.6, 4.0];  usbc_relief = [13.0, 7.0, 1.2];
gc_x     = W/2 + 62.0;  gc_z = io_z0 + 2.0;   gc_cut = [24.0, 3.6];  // slot X from X-ray; Z VERIFY M10
jack_x   = W/2 + 43.5;  jack_z = io_z0 + 2.75;   jack_d = 6.5;       // X from X-ray
// Power / Vol-/Vol+ : OEM top-left collides with the L shoulder -> moved to LEFT SIDE wall
pwr_side = true;  pwr_y = [92.0, 82.0, 74.0];  pwr_z = 8.0;  pwr_cap = [5.0, 2.6];  // VERIFY M11 flex
pwr_x    = [44.0, 52.0, 60.0];   // (unused when pwr_side)
exhaust  = [W/2 - 5.0, 42.0, 3.6, 8.6];          // fin block X −5..+37 (console) ; Z VERIFY M07
intake_c = con2deck([12.3, 34.3]);  intake_d = 30.0;   // blower hub, impeller Ø27.1
sd_door  = [145.5, 44.5, 20.0, 16.0];            // CANDIDATE from X-ray only — VERIFY M12
speaker  = [con2deck([-65.6, 91.7]), con2deck([64.8, 90.3])];  spk_box=[17,11,3.5];  // OEM pos.
spk_floor = true;     // OEM speakers stay in place and fire down through floor grilles
shoulder_upper_z = [16.0, 19.8];  shoulder_lower_z = [10.0, 14.0];  // ZR/ZL and R/L both ABOVE the low game-card slot
magnets  = [[9,7],[W-9,7]];  mag_d = 6.1; mag_h = 3.1;           // N52 Ø6x3; lid side sits behind glass in Lid Back

// ---------- Modchip keep-out (Picofly / Hwfly RP2040) ----------------
modchip_zone = [90.6, 4.3, 55.7, 45.5];   // SoC + RAM shield + 5 mm, floor side: no ribs/bosses
modchip_h    = 2.0;   // chip + wires height                   // VERIFY M14
kapton       = 0.40;
modchip_relief = max(1.8, modchip_h + kapton);  // must be <= sideB_gap
wire_r_min   = 1.0;   // channel bend radius
assert(modchip_relief <= sideB_gap, "sideB_gap too small for modchip");
