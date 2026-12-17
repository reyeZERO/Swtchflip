// =====================================================================
//  Switch "Flip" clamshell — Rev A parametric LAYOUT model
//  OpenSCAD >= 2021.01.   Select part with  -D 'part="deck_top"'  etc.
//  Parts: deck_bottom | deck_top | lid_back | lid_bezel | dpad | btn_cap |
//         stick_cradle | assembly_closed | assembly_open | exploded
//  NOTE: this is a dimensionally-driven layout/fit model. Port & board
//  positions are PROVISIONAL until the DESIGN.md §10 measurements are in.
// =====================================================================
include <params.scad>

part = "assembly_open";
open_angle = open_stop;

// ---------------- primitives ----------------------------------------
module torus(R, r) rotate_extrude($fn=48) translate([R,0]) circle(r, $fn=24);

// rounded box: plan radius rp, edge fillet re, from z=0..h
module rbox(w, d, h, rp=r_plan, re=r_edge) {
  hull() for (x=[rp, w-rp], y=[rp, d-rp]) translate([x,y,0]) {
    translate([0,0,re]) torus(rp-re, re);
    translate([0,0,h-re]) torus(rp-re, re);
  }
}
module rbox_flat(w,d,h,rp=r_plan) hull() for (x=[rp,w-rp], y=[rp,d-rp]) translate([x,y,0]) cylinder(r=rp,h=h);

// Joy-Con (u,v) -> deck (x,y)
function jcL(p) = [jc_xin + p[1], jc_y0 + p[0]];
function jcR(p) = [W - jc_xin - p[1], jc_y0 + p[0]];
function bxy(h) = [board_x0 + h[1], board_y0 + h[2]];

module insert_boss(ins, h) difference() {           // boss rising +Z from z=0
  cylinder(d=ins[2], h=h);
  translate([0,0,h-ins[1]]) cylinder(d=ins[0], h=ins[1]+0.01);
}

// ---------------- deck shell ----------------------------------------
module deck_shell() difference() {
  rbox(W, D, deck_h);
  translate([wall, wall, floor_t]) rbox(W-2*wall, D-2*wall, deck_h-floor_t-face_t, r_plan-wall, max(0.5,r_edge-wall));
}

// face (top) openings — cut through face plate
module face_cutouts() {
  // analog stick wells: 45° dish, floor dia well_floor_d, depth stick_R
  for (s=[jcL(L_stick), jcR(R_stick)]) translate([s[0], s[1], deck_h-stick_R]) {
    cylinder(d1=well_floor_d, d2=well_top_d+0.02, h=stick_R+0.01);
    translate([0,0,-10]) cylinder(d=stick_hole+2*fit_button, h=10.1);
  }
  // D-pad cross (one-piece printed D-pad)
  translate([jcL(L_dpad)[0], jcL(L_dpad)[1], deck_h-face_t-1]) {
    a = 2*btn_pitch + btn_d + 2*fit_button;  b = btn_d - 0.4 + 2*fit_button;
    linear_extrude(face_t+2) offset(r=1.0) offset(delta=-1.0) union() { square([a,b],center=true); square([b,a],center=true); }
  }
  // ABXY
  for (o=[[0,btn_pitch],[0,-btn_pitch],[btn_pitch,0],[-btn_pitch,0]])
    translate([jcR(R_abxy)[0]+o[0], jcR(R_abxy)[1]+o[1], deck_h-face_t-1]) cylinder(d=btn_d, h=face_t+2);
  // Home (round), Capture (square), + (square), − (slot)
  translate([jcR(R_home)[0], jcR(R_home)[1], deck_h-face_t-1]) cylinder(d=home_d, h=face_t+2);
  translate([jcL(L_capture)[0], jcL(L_capture)[1], deck_h]) cube([capture_sq, capture_sq, 2*face_t+2], center=true);
  translate([jcR(R_plus)[0], jcR(R_plus)[1], deck_h]) cube([plus_sq, plus_sq, 2*face_t+2], center=true);
  translate([jcL(L_minus)[0], jcL(L_minus)[1], deck_h]) cube([minus_slot[1], minus_slot[0], 2*face_t+2], center=true);
  // speaker grilles (slots)
  if (!spk_floor) for (s=speaker) for (i=[-3:3]) translate([s[0]+i*2.6, s[1], deck_h]) cube([1.4, spk_box[1]-3, 2*face_t+2], center=true);
}

// wall openings (ports + cooling) — through outer walls
module wall_cutouts() {
  // USB-C (front wall) + plug overmold relief
  translate([usbc_x, 0, usbc_z]) {
    hull() for (s=[-1,1]) translate([s*(usbc_cut[0]/2-usbc_cut[1]/2),-1,0]) rotate([-90,0,0]) cylinder(d=usbc_cut[1], h=wall+2);
    hull() for (s=[-1,1]) translate([s*(usbc_relief[0]/2-usbc_relief[1]/2),-1,0]) rotate([-90,0,0]) cylinder(d=usbc_relief[1], h=1+usbc_relief[2]);
  }
  // Game card slot, 3.5 mm jack, power/vol (rear wall)
  translate([gc_x-gc_cut[0]/2, D-wall-1, gc_z-gc_cut[1]/2]) cube([gc_cut[0], wall+2, gc_cut[1]]);
  translate([jack_x, D-wall-1, jack_z]) rotate([-90,0,0]) cylinder(d=jack_d, h=wall+2);
  if (pwr_side) for (y=pwr_y) translate([-1, y-pwr_cap[0]/2-fit_button, pwr_z-pwr_cap[1]/2-fit_button]) cube([wall+2, pwr_cap[0]+2*fit_button, pwr_cap[1]+2*fit_button]);
  else for (x=pwr_x) translate([x-pwr_cap[0]/2-fit_button, D-wall-1, pwr_z-pwr_cap[1]/2-fit_button]) cube([pwr_cap[0]+2*fit_button, wall+2, pwr_cap[1]+2*fit_button]);
  // Exhaust louvres (rear wall, aligned to heatsink fin block)
  for (x=[exhaust[0]+1 : 2.8 : exhaust[0]+exhaust[1]-1.6]) translate([x, D-wall-1, exhaust[2]]) cube([1.6, wall+2, exhaust[3]-exhaust[2]]);
  // Shoulder buttons L/ZL, R/ZR (rear corners)
  for (x=[jc_xin+6, W-jc_xin-6-22]) {
    translate([x, D-wall-1, shoulder_upper_z[0]]) cube([22, wall+2, shoulder_upper_z[1]-shoulder_upper_z[0]]);   // L / R
    translate([x, D-wall-1, shoulder_lower_z[0]]) cube([22, wall+2, shoulder_lower_z[1]-shoulder_lower_z[0]]);   // ZL / ZR (below game-card slot)
  }
}

module floor_cutouts() {
  // fan intake grille (hex-ish slot array inside circle)
  translate([intake_c[0], intake_c[1], -1]) intersection() {
    cylinder(d=intake_d, h=floor_t+2);
    for (i=[-8:8]) translate([i*2.6-0.7, -intake_d/2, 0]) cube([1.4, intake_d, floor_t+2]);
  }
  // microSD access door opening
  translate([sd_door[0], sd_door[1], -1]) cube([sd_door[2], sd_door[3], floor_t+2]);
  // floor-firing speaker grilles under the OEM speaker positions
  if (spk_floor) for (sp=speaker) for (i=[-3:3]) translate([sp[0]+i*2.4, sp[1], 0]) cube([1.3, spk_box[1]-3, 2*floor_t+2], center=true);
  // perimeter screw clearance + counterbores
  for (p=perim_screws()) translate([p[0], p[1], -1]) { cylinder(d=clr_M2, h=floor_t+3); cylinder(d=head_M2, h=1+1.2); }
}

// Front edge X 43-145 is the mainboard edge + USB-C; rear-right X 129-165 is the game-card/jack module.
function perim_screws() = [[8,8],[W-8,8],[8,D-14],[W-8,D-14],[37,6],[45,D-8],[124,D-8]];

// ---------------- DECK BOTTOM ---------------------------------------
module deck_bottom() {
  difference() {
    union() {
      intersection() { deck_shell(); translate([-1,-1,-1]) cube([W+2, D+2, split_z+1]); }
      // floor ribs (skip modchip keep-out & intake)
      intersection() {
        translate([wall, wall, 0]) cube([W-2*wall, D-2*wall, floor_t+sideB_gap-0.4]);
        difference() {
          union() {
            for (x=[20:24:W-20]) translate([x-rib/2, 0, 0]) cube([rib, D, 10]);
            for (y=[20:24:D-20]) translate([0, y-rib/2, 0]) cube([W, rib, 10]);
          }
          translate([modchip_zone[0], modchip_zone[1], -1]) cube([modchip_zone[2], modchip_zone[3], 20]);
          translate([intake_c[0], intake_c[1], -1]) cylinder(d=intake_d+4, h=20);
          translate([sd_door[0]-2, sd_door[1]-2, -1]) cube([sd_door[2]+4, sd_door[3]+4, 20]);   // keep microSD door clear
          translate([battery_env[0], battery_env[1], -1]) cube([battery_env[2], battery_env[3], 20]); // battery sits flat on the floor
          translate([io_module[0]-1, io_module[1]+io_shift_y-1, -1]) cube([io_module[2]+2, io_module[3]+2, 20]); // I/O module shelf
          for (sp=speaker) translate([sp[0]-spk_box[0]/2-1, sp[1]-spk_box[1]/2-1, -1]) cube([spk_box[0]+2, spk_box[1]+2, 20]);
        }
      }
      // locating pins for holes A and J (under Joy-Con carriers)
      for (h=board_holes) if (h[3]=="pin") translate([bxy(h)[0], bxy(h)[1], 0]) {
        cylinder(d=5.0, h=board_z);   // stays inside the PCB mounting-hole pad keep-out
        cylinder(d=pin_d, h=board_z+pcb_t+0.6);
      }
      // I/O (game-card + jack) module shelf pads, top at io_z0
      for (x=[io_module[0]+3, io_module[0]+io_module[2]-3], y=[io_module[1]+io_shift_y+3, io_module[1]+io_shift_y+io_module[3]-6])
        translate([x-2.5, y-2.5, 0]) cube([5, 5, io_z0]);
      // perimeter screw columns (to split plane)
      for (p=perim_screws()) translate([p[0], p[1], 0]) cylinder(d=6.0, h=split_z);
      // magnets are in Deck Top (face side)
    }
    wall_cutouts();
    floor_cutouts();
    for (p=perim_screws()) translate([p[0], p[1], floor_t]) cylinder(d=clr_M2, h=split_z);
  }
}

// ---------------- DECK TOP ------------------------------------------
module deck_top() {
  difference() {
   union() {
    difference() {
    union() {
      intersection() { deck_shell(); translate([-1,-1,split_z]) cube([W+2, D+2, deck_h]); }
      // mainboard bosses (mid-frame role): hang from face to board_top, insert from below
      intersection() {   // clip bosses to the cavity so edge holes (I) don't enter the Deck-Bottom wall
        translate([wall+0.01, wall+0.01, 0]) cube([W-2*wall-0.02, D-2*wall-0.02, deck_h]);
        for (h=board_holes) if (h[3]=="top") translate([bxy(h)[0], bxy(h)[1], board_top]) difference() {
          cylinder(d=ins_M2[2], h=deck_h-face_t-board_top+0.01);
          translate([0,0,-0.01]) cylinder(d=ins_M2[0], h=ins_M2[1]);
        }
      }
      // perimeter insert bosses (meet Deck Bottom columns at split plane)
      for (p=perim_screws()) translate([p[0], p[1], split_z]) cylinder(d=ins_M2[2], h=deck_h-split_z-0.5);
      // Joy-Con carrier mount bosses (4 per side, at OEM shell-screw positions)
      for (s=jc_shell_screws) {
        translate([jcL(s)[0], jcL(s)[1], deck_h-face_t-6]) cylinder(d=ins_M2[2]-0.8, h=6);
        translate([jcR(s)[0], jcR(s)[1], deck_h-face_t-6]) cylinder(d=ins_M2[2]-0.8, h=6);
      }
      // magnet cups (face is only 1.6 thick; magnet is 3.0 with 0.4 skin)
      for (m=magnets) translate([m[0], m[1], deck_h-face_t-(mag_h+0.4-face_t)-1.0]) cylinder(d=mag_d+2.4, h=mag_h+0.4-face_t+1.0+0.01);
      // stick well shells (45° cone wall, 1.6 thick)
      for (s=[jcL(L_stick), jcR(R_stick)]) translate([s[0], s[1], deck_h-stick_R-face_t])
        cylinder(d1=well_floor_d+2*face_t, d2=well_top_d+2*face_t, h=stick_R+face_t-0.01);
    }
    face_cutouts();
    wall_cutouts();
    for (p=perim_screws()) translate([p[0], p[1], split_z-0.01]) cylinder(d=ins_M2[0], h=ins_M2[1]);
    for (s=jc_shell_screws) for (q=[jcL(s), jcR(s)]) translate([q[0], q[1], deck_h-face_t-6.01]) cylinder(d=2.5, h=4.0); // M1.4/M1.6 self-tap pilot or M2 insert after M15
    for (m=magnets) translate([m[0], m[1], deck_h-mag_h-0.4]) cylinder(d=mag_d, h=mag_h); // 0.4 skin left on face
    lid_clearance_from_deck();
    }
    deck_knuckles();   // added after the lid-sweep cut so the cradle stop faces survive
   }
    // flex-cable pass-through slots from towers into deck interior
    for (k=knuckles) if (k[3]=="flexA" || k[3]=="flexB")
      translate([k[0]+1.5, axis_y-1.2, deck_h-face_t-1]) cube([k[1]-k[0]-3, 2.4, axis_z-deck_h+face_t+1]);
  }
}

// sector in the hinge YZ plane, angle measured from +Y toward +Z, extruded along X
module yz_sector(x0, len, r, a0, a1) translate([x0, axis_y, axis_z]) rotate([90,0,90])
  linear_extrude(len) polygon(concat([[0,0]], [for (a=[a0:5:a1]) [r*cos(a), r*sin(a)]], [[r*cos(a1), r*sin(a1)]]));

module deck_knuckles() for (k=knuckles) if (k[2]=="deck") difference() {
  isflex = (k[3]=="flexA" || k[3]=="flexB");
  union() {
    translate([k[0], axis_y, axis_z]) rotate([0,90,0]) cylinder(r=hinge_r, h=k[1]-k[0]);
    translate([k[0], axis_y-hinge_r, deck_h-0.5]) cube([k[1]-k[0], 2*hinge_r, axis_z-deck_h+0.5 - (isflex ? 1.4 : 0)]);
  }
  if (k[3]=="ti") {
    // upper half is the separate screw-on cap (part "ti_caps"); saddle keeps the lower half
    translate([k[0]-1, axis_y-hinge_r-1, axis_z]) cube([k[1]-k[0]+2, 2*hinge_r+2, hinge_r+2]);
    ti_shaft_cut(k);
    translate([ti_screw_x(k), axis_y, axis_z-ins_M2[1]-0.5]) cylinder(d=ins_M2[0], h=ins_M2[1]+0.51);   // M2 insert
  } else {
    // clock-spring bore
    translate([k[0]-1, axis_y, axis_z]) rotate([0,90,0]) cylinder(d=flex_id, h=k[1]-k[0]+2);
  }
  // clock-spring cradle window = swept path of the lid rotor tongue 0..open_stop.
  // The window's far edge is the 160° STOP: the tongue's top face lands flat on it over the full cradle length.
  if (isflex) {
    tongue_sweep(k[0]+wall_min, k[1]-k[0]-2*wall_min);
    translate([k[0]+wall_min, axis_y-hinge_r-1, axis_z-1.4]) cube([k[1]-k[0]-2*wall_min, hinge_r+1, 1.4]);
  }
}

// ---- Reell TI-C5M helpers -------------------------------------------------
function ti_left(k)    = (k[0] < W/2);
function ti_screw_x(k) = ti_left(k) ? k[0]+ti_cap_screw_off : k[1]-ti_cap_screw_off;
// shaft-end pocket in a deck TI knuckle: Ø bore + fin key slot pointing -Z, open at the gap face
module ti_shaft_cut(k) {
  x0 = ti_left(k) ? k[1]-ti_shaft_pocket : k[0]-0.01;
  translate([x0, axis_y, axis_z]) rotate([0,90,0]) cylinder(d=ti_bore, h=ti_shaft_pocket+0.01);
  translate([x0, axis_y-ti_fin_slot/2, axis_z-ti_fin_depth]) cube([ti_shaft_pocket+0.01, ti_fin_slot, ti_fin_depth]);
}
// housing pocket in a lid TI knuckle (closed frame): Ø bore + Ø5-wide shoulder + tab slot toward ti_tab_ang
module ti_housing_profile(bore, slot, extra) rotate(ti_tab_ang) union() {
  circle(d=bore, $fn=48);
  translate([0,-bore/2]) square([ti_shoulder_r, bore]);
  translate([0,-slot/2]) square([ti_tab_r+extra, slot]);
}
module ti_housing_cut(k) {
  x0 = ti_left(k) ? k[0]-0.01 : k[1]-ti_len;
  translate([x0, axis_y, axis_z]) rotate([90,0,90]) linear_extrude(ti_len+0.01) ti_housing_profile(ti_bore, ti_tab_slot, 0.3);
}
// screw-on caps for the deck TI saddles (print flat side down)
module ti_caps() for (k=knuckles) if (k[2]=="deck" && k[3]=="ti") difference() {
  intersection() {
    translate([k[0], axis_y, axis_z]) rotate([0,90,0]) cylinder(r=hinge_r, h=k[1]-k[0]);
    translate([k[0]-1, axis_y-hinge_r-1, axis_z]) cube([k[1]-k[0]+2, 2*hinge_r+2, hinge_r+1]);
  }
  ti_shaft_cut(k);
  translate([ti_screw_x(k), axis_y, axis_z-1]) cylinder(d=clr_M2, h=hinge_r+2);
  translate([ti_screw_x(k), axis_y, axis_z+hinge_r-2.0]) cylinder(d=head_M2, h=3);   // M2 x 8 cap head counterbore
}
// TI-C5M mock (for checks/renders): housing rides with the lid, shaft end with the deck
module ti_mock_housing() for (k=knuckles) if (k[2]=="lid" && k[3]=="ti") {
  x0 = ti_left(k) ? k[0] : k[1]-ti_len;
  translate([x0, axis_y, axis_z]) rotate([90,0,90]) linear_extrude(ti_len) ti_housing_profile(ti_d, ti_tab_w, 0);
}
module ti_mock_shaft() for (k=knuckles) if (k[2]=="deck" && k[3]=="ti") {
  len = ti_total-ti_len;
  x0 = ti_left(k) ? k[1]+0.3-len : k[0]-0.3;
  translate([x0, axis_y, axis_z]) rotate([0,90,0]) cylinder(d=ti_d, h=len);
  translate([x0, axis_y-ti_fin_w/2, axis_z-ti_fin_r]) cube([len, ti_fin_w, ti_fin_r]);
}
// fit-test coupon: print in the same material/settings as the lid & deck, then try both TI-C5M press fits
// left block = lid housing pocket (tab slot), right block = deck shaft-end saddle (fin key slot, open top like the real saddle)
module ti_coupon() {
  difference() {
    translate([-8,-11,0]) cube([16,16,ti_len]);
    translate([0,0,-0.01]) linear_extrude(ti_len+0.02) rotate(-90-ti_tab_ang) ti_housing_profile(ti_bore, ti_tab_slot, 0.3);
    translate([-7,3.5,ti_len-0.6]) linear_extrude(0.61) text(str("H ", ti_tab_slot), size=2.2);
  }
  translate([20,0,0]) difference() {
    translate([-7,-7,0]) cube([14,10,ti_shaft_pocket+1]);
    translate([0,0,1]) cylinder(d=ti_bore, h=ti_shaft_pocket+1, $fn=48);
    translate([-ti_fin_slot/2,-ti_fin_depth,1]) cube([ti_fin_slot, ti_fin_depth, ti_shaft_pocket+1]);
    translate([-ti_bore/2, 0, 1]) cube([ti_bore, 5, ti_shaft_pocket+1]);   // open top (saddle)
    translate([-6.5,-6.9,ti_shaft_pocket+0.4]) linear_extrude(0.61) text(str("S ", ti_fin_slot), size=2.2);
  }
}
// swept volume of the rotor tongue from -3° (closed-side clearance) to open_stop, clipped to the cradle (r <= hinge_r+1)
module tongue_sweep(x0, len) translate([x0, axis_y, axis_z]) rotate([90,0,90]) linear_extrude(len) intersection() {
  circle(r=hinge_r+1, $fn=64);
  union() for (a=[-3:4:open_stop-1]) hull() {
    rotate(-a) tongue2d(0.3);
    rotate(-min(a+4, open_stop)) tongue2d(0.3);
  }
}
// tongue section (closed frame, Y->x, Z->y); c = clearance on every face except the leading (top) face
module tongue2d(c) translate([-(hinge_r+0.29)-c-2, -0.8-c]) square([hinge_r+0.29+2+c, 2.6+c]);

module stop_sector(r0, r1, ang, h) linear_extrude(h)   // true annular sector 0..ang (any angle)
  polygon(concat([for (a=[0:2:ang]) [r1*cos(a), r1*sin(a)]], [[r1*cos(ang), r1*sin(ang)], [r0*cos(ang), r0*sin(ang)]],
                 [for (a=[ang:-2:0]) [r0*cos(a), r0*sin(a)]]));

// lid sweep clearance cut in the deck (rear edge under lid-owned knuckles)
module lid_clearance_from_deck() for (k=knuckles) if (k[2]=="lid")
  translate([k[0]-0.3, axis_y, axis_z]) rotate([0,90,0]) cylinder(r=hinge_r+0.6, h=k[1]-k[0]+0.6);

// ---------------- LID ------------------------------------------------
lz0 = deck_h + bumper;          // lid underside (glass side) when closed
bezel_h = bezel_lip + glass_t + lcd_t + 0.3;   // split height of the lid

module lid_body() difference() {
  union() {
    intersection() { translate([0,0,lz0]) rbox(W, D, lid_h); translate([-1,-1,0]) cube([W+2, axis_y+0.01, 100]); }
    for (k=knuckles) if (k[2]=="lid") translate([k[0], axis_y, axis_z]) rotate([0,90,0]) cylinder(r=hinge_r, h=k[1]-k[0]);
  }
  // (flex rotors are added after the notch cut — see lid_rotors())
  // notches for deck knuckles
  for (k=knuckles) if (k[2]=="deck") {
    translate([k[0]-0.3, axis_y, axis_z]) rotate([0,90,0]) cylinder(r=hinge_r+0.3, h=k[1]-k[0]+0.6);
    translate([k[0]-0.3, axis_y-hinge_r-0.3, lz0-1]) cube([k[1]-k[0]+0.6, 2*hinge_r+1, lid_h+2]);
  }
  // knuckle bores: spine keeps the flex bore, TI knuckles get the TI-C5M housing pocket
  for (k=knuckles) if (k[2]=="lid") {
    if (k[3]=="ti") ti_housing_cut(k);
    else translate([k[0]-1, axis_y, axis_z]) rotate([0,90,0]) cylinder(d=flex_id, h=k[1]-k[0]+2);
  }
}

// flex rotors: lid-fixed Ø4.4 spindle inside each deck cradle + radial tongue to the lid.
// FPC wraps ~1.25 turns in the 1.0 mm annulus (clock-spring), exits via rotor slot.
module lid_rotors() for (k=knuckles) if (k[3]=="flexA" || k[3]=="flexB") {
  x0 = k[0]+wall_min+fit_slide;  len = k[1]-k[0]-2*(wall_min+fit_slide);
  difference() {
    union() {
      translate([x0, axis_y, axis_z]) rotate([0,90,0]) cylinder(d=4.4, h=len);
      translate([x0, axis_y-hinge_r-0.29, axis_z-0.8]) cube([len, hinge_r+0.29, 2.6]);          // tongue
      translate([x0, axis_y-hinge_r-2.0, lz0+bezel_h+0.05]) cube([len, 2.0, axis_z+1.8-(lz0+bezel_h+0.05)]); // root (above bezel zone)
    }
    translate([x0+1.0, axis_y-hinge_r-2, axis_z-0.35]) cube([len-2.0, hinge_r+2, 0.7]);   // FPC slot 0.7 wide
  }
}

module lid_back() union() { lid_back_shell(); lid_rotors(); }
module lid_back_shell() difference() {
  lid_body();
  translate([-1,-1,lz0-1]) cube([W+2, axis_y-hinge_r-0.31+1, bezel_h+1]);   // bezel volume
  // LCD bay + cable bay toward hinge
  translate([(W-lcd_w)/2-fit_slide, glass_y0+(glass_d-lcd_d)/2-fit_slide, lz0+bezel_h-0.01]) cube([lcd_w+2*fit_slide, lcd_d+2*fit_slide, 1.5]);
  translate([60.3, glass_y0+glass_d-2, lz0+bezel_h-0.01]) cube([51.4, axis_y-hinge_r-glass_y0-glass_d+2, 2.5]);
  for (m=magnets) translate([m[0], m[1], lz0+bezel_h-0.01]) cylinder(d=mag_d, h=mag_h);
  for (p=bezel_screws()) translate([p[0], p[1], lz0+bezel_h-0.01]) cylinder(d=ins_M2[0], h=ins_M2[1]);
}

module lid_bezel() difference() {
  intersection() { lid_body(); translate([-1,-1,lz0-1]) cube([W+2, axis_y-hinge_r-0.31+1, bezel_h+1]); }
  // visible window (glass minus lip) and glass + LCD pockets
  translate([(W-glass_w)/2+bezel_lip, glass_y0+bezel_lip, lz0-1]) rbox_flat(glass_w-2*bezel_lip, glass_d-2*bezel_lip, bezel_lip+2, 3);
  translate([(W-glass_w)/2-fit_slide, glass_y0-fit_slide, lz0+bezel_lip]) cube([glass_w+2*fit_slide, glass_d+2*fit_slide, glass_t+0.01]);
  translate([(W-lcd_w)/2-fit_slide, glass_y0+(glass_d-lcd_d)/2-fit_slide, lz0+bezel_lip+glass_t-0.01]) cube([lcd_w+2*fit_slide, lcd_d+2*fit_slide, lcd_t+0.4]);
  for (p=bezel_screws()) translate([p[0], p[1], lz0-1]) { cylinder(d=clr_M2, h=bezel_h+2); cylinder(d=head_M2, h=1+1.0); }
}
function bezel_screws() = [[4.2,30],[4.2,75],[W-4.2,30],[W-4.2,75],[W/2-50,axis_y-hinge_r-3.2],[W/2+50,axis_y-hinge_r-3.2]];

// ---------------- small parts ---------------------------------------
module dpad() {   // one-piece cross; pivot nub on underside; flange retains under face
  a = 2*btn_pitch + btn_d; b = btn_d - 0.4;
  linear_extrude(face_t+1.4) offset(r=1.0) offset(delta=-1.0) union() { square([a,b],center=true); square([b,a],center=true); }
  translate([0,0,-1.0]) linear_extrude(1.0) offset(r=1.2) union() { square([a,b],center=true); square([b,a],center=true); } // flange
  translate([0,0,-1.6]) cylinder(d=2.0, h=0.6);   // pivot nub
  for (o=[[btn_pitch,0],[-btn_pitch,0],[0,btn_pitch],[0,-btn_pitch]]) translate([o[0],o[1],-1.5]) cylinder(d=3.0, h=0.5); // dome actuators
}
module btn_cap(d=btn_d-2*fit_button, stem_add=0.55) {   // +0.55 = face_t - jc_skin
  cylinder(d=d, h=face_t+1.2);
  translate([0,0,-0.8]) cylinder(d=d+2.0, h=0.8);
  translate([0,0,-0.8-stem_add]) cylinder(d=3.0, h=stem_add);
}
module stick_cradle() difference() {    // lowers the stick module by stick_R below face
  translate([-12,-12,0]) cube([24, 24, 3]);
  translate([0,0,-1]) cylinder(d=well_floor_d-1, h=5);
  for (s=[-1,1]) translate([s*9.5, s*9.5, -1]) cylinder(d=2.0, h=5);
}

// ---------------- assemblies ----------------------------------------
module lid_parts() { color("DimGray") lid_back(); color("SlateGray") lid_bezel(); color("Silver") ti_mock_housing(); }
module glass_mock() color([0.1,0.2,0.35,0.6]) translate([(W-glass_w)/2, glass_y0, lz0+bezel_lip]) cube([glass_w, glass_d, glass_t]);
module board_mock() {
  color([0.1,0.5,0.2,0.6]) translate([0,0,board_z]) linear_extrude(pcb_t) polygon(board_poly);
  color([0.75,0.75,0.3,0.6]) translate([battery_env[0], battery_env[1], floor_t]) cube([battery_env[2], battery_env[3], battery_t]);
  color([0.5,0.3,0.6,0.6]) translate([io_module[0], io_module[1]+io_shift_y, io_z0]) cube([io_module[2], io_module[3]-1, io_h]);
}
// ---- clearance gates (echoed on every render) ----
stick_mod_h = 5.0;   // Joy-Con stick-module body height  // VERIFY M08
jc_stack    = 5.5;   // face underside -> Joy-Con PCB underside (buttons/membranes/PCB)  // VERIFY M15
gate_L_stick = (deck_h - stick_R - stick_mod_h) - (floor_t + battery_t);   // L stick over battery
gate_R_io    = (deck_h - face_t - jc_stack) - (io_z0 + io_h);          // R Joy-Con over I/O module
echo(str("GATE  L-stick over battery margin = ", gate_L_stick, " mm   (need >= 0.5)"));
echo(str("GATE  R Joy-Con over I/O module margin = ", gate_R_io, " mm   (need >= 0.3)"));
gate_slot_web = shoulder_lower_z[0] - (gc_z + gc_cut[1]/2);
echo(str("GATE  rear-wall web game-card slot -> ZR window = ", gate_slot_web, " mm (need >= 1.2)"));
assert(gate_L_stick >= 0.5 && gate_R_io >= 0.3 && gate_slot_web >= 1.2, "clearance gate failed — see GATE echoes");
module deck_parts() { color("Gainsboro") deck_bottom(); color("WhiteSmoke") deck_top(); color("WhiteSmoke") ti_caps(); color("Silver") ti_mock_shaft(); board_mock(); }
module open_lid(a) translate([0,axis_y,axis_z]) rotate([-a,0,0]) translate([0,-axis_y,-axis_z]) children();

if (part=="deck_bottom") deck_bottom();
else if (part=="deck_top") deck_top();
else if (part=="lid_back") lid_back();
else if (part=="lid_bezel") lid_bezel();
else if (part=="dpad") dpad();
else if (part=="ti_caps") ti_caps();
else if (part=="ti_coupon") ti_coupon();
else if (part=="ti_mock_housing") ti_mock_housing();
else if (part=="ti_mock_shaft") ti_mock_shaft();
else if (part=="btn_cap") btn_cap();
else if (part=="stick_cradle") stick_cradle();
else if (part=="assembly_closed") { deck_parts(); lid_parts(); glass_mock(); }
else if (part=="assembly_open") { deck_parts(); open_lid(open_angle) { lid_parts(); glass_mock(); } }
else if (part=="exploded") {
  color("Gainsboro") deck_bottom(); board_mock();
  translate([0,0,25]) color("WhiteSmoke") deck_top();
  translate([0,0,55]) color("SlateGray") lid_bezel();
  translate([0,0,70]) color("DimGray") lid_back();
}
