// Copyright (c) 2026 Gioele Rolando (@Gioele-Rolando)
// NeuroLink BCI v4.2 | Licensed under CC BY-NC-SA 4.0
// https://github.com/Gioele-Rolando/NeuroLink-BCI

// ============================================================================
// 03_Octabolt_Cap_Lock_v1.scad
// NeuroLink Ultracortex Mark IV - Anti-Pop C-Fork Clip for WCMCU-333 Cap v4.1
//
// Orientation aligned to extracted 02a_WCMCU333_Cap_v4_1_Base.stl:
//   - Cap skirt 25.00 x 25.00 mm (Z=0..8.5 mm), Cap body 27.10 x 21.00 mm (Z=9.5..19.0 mm)
//   - Cap 4P Dupont cable notch faces +X (+13.55 mm)
//   - Therefore Octabolt_Cap_Lock_v1 has its SOLID BACK WALL at -X and its OPEN MOUTH at +X:
//       * Slide from -X toward +X over the Cap + Octabolt collar
//       * Upper roof grips OVER the Cap roof (even with Lid v4.1 closed)
//       * Lower C-fork slides UNDER the Octabolt flange / Cap skirt rim
//       * +X stays 100% open for the 4P Dupont connector & cable!
// ============================================================================

part = "cap_lock"; // "cap_lock" | "preview_locked"

$fn = 48;

// Exact parameters matching 02a_WCMCU333_Cap_v4_1_Base & M4_Hardware_09_Octabolt
bolt_thread_d = 18.20;
bolt_clr      = 0.50;
cap_skirt_af  = 25.00;
cap_body_l    = 27.10;
cap_body_w    = 21.00;
cap_total_h   = 20.80; // covers Base + Lid lip comfortably
fit_xy        = 0.20;
fit_z         = 0.20;

back_t        = 2.20;
side_t        = 2.00;
roof_t        = 2.00;
fork_t        = 2.80;

inner_w       = cap_skirt_af + 2*fit_xy; // 25.40 mm Y clearance
inner_h       = cap_total_h + fit_z;     // 21.00 mm Z interior
outer_w       = inner_w + 2*side_t;      // 29.40 mm
back_x        = -(cap_body_l/2 + fit_xy + back_t); // -15.95 mm
front_x       = 10.20;
total_x       = front_x - back_x;

module octabolt_cap_lock() {
    fork_slot_d = bolt_thread_d + 2*bolt_clr; // 19.20 mm around Octabolt barrel

    // Printable upside down on roof OR upright depending on slicer; frame here is functional Z=0 at fork bottom:
    //   fork spans Z = 0 .. fork_t (2.80 mm)
    //   cap body spans Z = fork_t .. fork_t + inner_h
    //   top roof spans Z = fork_t + inner_h .. fork_t + inner_h + roof_t
    difference() {
        union() {
            // 1. Back spine (-X solid wall linking top roof to bottom U-fork)
            translate([back_x, -outer_w/2, 0])
                cube([back_t, outer_w, fork_t + inner_h + roof_t]);

            // 2. Top C-roof with short retaining lips (grips Cap roof without hitting +X Dupont)
            translate([back_x, -outer_w/2, fork_t + inner_h])
                cube([total_x, outer_w, roof_t]);

            // 3. Upper side guide cheeks (left/right Y rails gripping Cap upper shoulders)
            for (sy = [-1, 1])
                translate([back_x, sy > 0 ? inner_w/2 : -(inner_w/2 + side_t), fork_t + inner_h - 4.80])
                    cube([total_x, side_t, 4.80 + roof_t]);

            // 4. Lower C-fork arms sliding under Octabolt hex/skirt flange
            translate([back_x, -outer_w/2, 0])
                cube([total_x, outer_w, fork_t]);

            // 5. Side finger pull-ears flush at back spine (-X) for tool-free removal & flat Z=0 printing
            for (sy = [-1, 1])
                translate([back_x, sy > 0 ? outer_w/2 - 0.1 : -(outer_w/2 + 2.5), fork_t + inner_h/2 - 3.5])
                    cube([4.8, 2.6, 7.0]);
        }

        // Open the bottom fork U-slot toward +X for the Octabolt barrel (Ø19.20 mm)
        translate([0, 0, -0.1])
            cylinder(h=fork_t + 0.2, d=fork_slot_d);
        translate([0, -fork_slot_d/2, -0.1])
            cube([front_x + 1.0, fork_slot_d, fork_t + 0.2]);

        // Smooth chamfer entry tips on both fork prongs & upper rails (+X mouth)
        for (sy = [-1, 1]) {
            translate([front_x - 1.2, sy * (outer_w/2 - side_t/2), -0.1])
                rotate([0, 0, sy * 20])
                cube([3.5, 3.0, fork_t + inner_h + roof_t + 0.2], center=false);
        }

        // Weight relief cutouts in top roof (hex-style) to keep filament under 3.8 g
        translate([-4.0, 0, fork_t + inner_h - 0.1])
            cylinder(h=roof_t + 0.2, d=12.0, $fn=6);

        // Front-most chamfer relief on top roof above Dupont +X notch (X > +8.5 mm)
        translate([8.6, -5.8, fork_t + inner_h - 0.2])
            cube([3.0, 11.6, roof_t + 0.4]);
    }
}

if (part == "cap_lock") {
    // Print flat on the -X back spine so both fork and roof build vertically with 0 overhangs!
    translate([(fork_t + inner_h + roof_t)/2, 0, 0])
        rotate([0, -90, 0])
        translate([-back_x, 0, 0])
            octabolt_cap_lock();
} else if (part == "preview_locked") {
    // Show Lock slipped around real WCMCU-333 Cap v4.1 Base + Lid
    color("#f59e0b", 0.92)
    translate([0, 0, -fork_t])
        octabolt_cap_lock();
    color("#10b981")
        import("../stl_v4/02a_WCMCU333_Cap_v4_1_Base.stl");
    color("#34d399")
    translate([0, 0, 19.0])
        rotate([0, 180, 0])
        import("../stl_v4/02b_WCMCU333_Cap_v4_1_Lid.stl");
}
