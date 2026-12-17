v="";
module dt() color("#5a6b7d") import("../stl/deck_top.stl");
module db() color("#3c4654") import("../stl/deck_bottom.stl");
module lb() color("#5a6b7d") import("../stl/lid_back.stl");
module lz() color("#22262c") import("../stl/lid_bezel.stl");
module lid() { lb(); lz(); }
module rot(a) translate([0,109,28]) rotate([-a,0,0]) translate([0,-109,-28]) children();
if (v=="closed") { db(); dt(); lid(); }
else if (v=="open") { db(); dt(); rot(150) lid(); }
else if (v=="exploded") { db(); translate([0,0,18]) dt(); translate([0,0,50]) lid(); }
else if (v=="db_in") db();
else if (v=="db_under") rotate([180,0,0]) db();
else if (v=="dt_plan") dt();
else if (v=="dt_under") rotate([180,0,0]) dt();
else if (v=="hinge") { db(); dt(); rot(160) lid(); }
