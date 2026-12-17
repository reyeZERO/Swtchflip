// Render views from the exported STLs. Run from tools/:  openscad -o out.png -D 'v="open"' views.scad
v="";
module dt() color("#5a6b7d") import("../stl/deck_top.stl");
module db() color("#3c4654") import("../stl/deck_bottom.stl");
module cap() color("#d08a2e") import("../stl/ti_caps.stl");
module lb() color("#5a6b7d") import("../stl/lid_back.stl");
module lz() color("#22262c") import("../stl/lid_bezel.stl");
module tih() color("#c9ccd1") import("../stl/assembly/ti_mock_housing.stl");
module tis() color("#e0b030") import("../stl/assembly/ti_mock_shaft.stl");
module deck() { db(); dt(); cap(); tis(); }
module lid() { lb(); lz(); tih(); }
module rot(a) translate([0,109,28]) rotate([-a,0,0]) translate([0,-109,-28]) children();
if (v=="closed") { deck(); lid(); }
else if (v=="open") { deck(); rot(150) lid(); }
else if (v=="exploded") { db(); translate([0,0,18]) { dt(); tis(); } translate([0,0,30]) cap(); translate([0,0,50]) lid(); }
else if (v=="db_in") db();
else if (v=="db_under") rotate([180,0,0]) db();
else if (v=="dt_plan") dt();
else if (v=="dt_under") rotate([180,0,0]) dt();
else if (v=="hinge") { deck(); rot(160) lid(); }
else if (v=="hinge_detail") { deck(); rot(100) lid(); }
else if (v=="hinge_parts") { dt(); translate([0,0,9]) cap(); tis(); translate([0,0,16]) tih(); }
