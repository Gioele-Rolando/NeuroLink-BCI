// Copyright (c) 2026 Gioele Rolando (@Gioele-Rolando)
// NeuroLink BCI v6.0 | Licensed under CC BY-NC-SA 4.0
// https://github.com/Gioele-Rolando/NeuroLink-BCI

// ============================================================================
// 00_Master_Full_Helmet_v6_0.scad
// NeuroLink BCI v6.0 Structural Pro - Complete Headset, Quick-Slide Bridge,
// Compliant Ear Clips & Biometric Watch Bay Showcase
//
// Modes:
//   - "assembled"           : Ultracortex M4 + Oz/POz/Fp1/Fp2/C3 + v6.0 Bridge + LiPo Vault + Bay
//   - "quick_release"       : Sled + LiPo Vault + Bay slid UP 58 mm off Bridge (open Oz/POz portal!)
//   - "bay_open"            : Armored Bay v6.0 Base + 5 real PCBs + 7 Duponts + Lid above
//   - "exploded_stack"      : Exploded Bridge -> Sled -> LiPo Vault -> Bay Base -> PCBs -> Lid
//   - "ear_and_watch"       : Side-by-side showcase of Compliant Ear Clips A1/A2 & Watch Bay
// ============================================================================

view_mode     = "assembled";
show_lipo_pod = true;
show_helmet   = true;
slide_up_mm   = 0.0;

use <../cad_v4/01_Pogo_Eholder_Definitivo_v6_1.scad>
use <04_Component_Bay_v6_0_Pro.scad>
use <05_QuickSlide_Arch_and_LiPo_Vault_v6_0.scad>
use <08_Ergo_Ear_Clip_v6_0.scad>
use <09_Biometric_Watch_Bay_v6_0.scad>

// Exact verified OpenBCI Ultracortex Mark IV Medium coordinates (measured from M4_Medium_Back.stl)
p8_pos = [-0.428, 112.897, 51.901];
p8_nrm = [-0.014152, 0.966451, 0.256459];

fp1_pos = [-26.59, -114.29, 42.62]; fp1_nrm = [-0.2095, -0.9654, 0.1553];
fp2_pos = [ 26.73, -113.88, 42.43]; fp2_nrm = [ 0.1958, -0.9724, 0.1273];
c3_pos  = [-85.49,   16.94, 91.81]; c3_nrm  = [-0.8848,  0.0798, 0.4592];
oz_pos  = [ -0.40,  112.90, 36.10]; oz_nrm  = [-0.0230,  0.9997, 0.0050];
poz_pos = [ -0.30,  101.00, 77.50]; poz_nrm = [-0.0060,  0.8770, 0.4810];

module orient_to_normal(pos, nrm, roll_deg = 0) {
    zn = nrm / norm(nrm);
    ref = abs(zn[2]) < 0.92 ? [0, 0, 1] : [0, 1, 0];
    raw_x = cross(ref, zn);
    xn = raw_x / norm(raw_x);
    yn = cross(zn, xn);
    M = [
        [xn[0], yn[0], zn[0], pos[0]],
        [xn[1], yn[1], zn[1], pos[1]],
        [xn[2], yn[2], zn[2], pos[2]],
        [0,     0,     0,     1    ]
    ];
    multmatrix(M) rotate([0, 0, roll_deg]) children();
}

module active_electrode_v6(roll_cap = 0) {
    color("#334155", 0.96)
        translate([0, 0, -5.5])
        rotate([90, 0, 0])
            import("../ultracortex_m4_official/M4_Hardware_09_Octabolt.STL");
    translate([0, 0, -10.3])
        pogo_6p_mockup();
    color("#1e293b")
        translate([0, 0, -10.0])
            import("../stl_v4/01_Pogo_Eholder_v6_1.stl");
    rotate([0, 0, roll_cap]) {
        color("#0f172a")
            translate([0, 0, 16.8])
                import("../stl_v4/02a_WCMCU333_Cap_v4_1_Base.stl");
        color("#475569")
            translate([0, 0, 37.3])
            rotate([0, 180, 0])
                import("../stl_v4/02b_WCMCU333_Cap_v4_1_Lid.stl");
    }
}

module nape_stack_v6(slide_y = 0, ex = 0) {
    bh = 42.0;
    // 1. Armored Quick-Slide Open-Portal Bridge on Plane 8 (w = 0 .. 42.0)
    color("#f59e0b")
        translate([0, 0, bh + ex * 6])
        rotate([0, 180, 0])
            import("../stl_v6/05_QuickSlide_Bridge_Mount_v6.stl");

    translate([0, slide_y, 0]) {
        // 2. X-Truss Quick-Slide Sled Plate (w = 42.0 .. 45.2)
        color("#10b981")
            translate([0, 0, bh + 3.2 + ex * 22])
            rotate([0, 180, 0])
                import("../stl_v6/06_QuickSlide_Sled_Plate_v6.stl");

        lipo_z = show_lipo_pod ? 12.2 : 0.0;
        if (show_lipo_pod) {
            // 3. Armored LiPo Safety Vault v6.0 (w = 45.2 .. 57.4)
            translate([0, 0, bh + 3.2 + ex * 38]) {
                color("#0ea5e9", 0.90)
                    import("../stl_v6/07_LiPo_Safety_Vault_v6.stl");
                color("#94a3b8") translate([-24, -17, 1.8]) cube([48, 34, 8.4]);
                color("#eab308") translate([-22,  10, 2.2]) cube([6, 8, 2.5]);
                color("#18181b") translate([27.5, -4, 3.2]) cube([4.2, 8, 5.0]);
            }
        }

        // 4. Component Bay v6.0 Pro Base + 5 PCBs + 7 Duponts + Armored Snap Lid
        translate([0, 0, bh + 3.2 + lipo_z + ex * (show_lipo_pod ? 58 : 38)]) {
            color("#334155")
                import("../stl_v6/04a_Component_Bay_v6_Base.stl");
            preview_electronics_v6(ex * 0.6);
            color("#0284c7", 0.78)
                translate([0, 0, 15.2 + ex * 26])
                rotate([0, 180, 0])
                    import("../stl_v6/04b_Component_Bay_v6_Lid.stl");
        }
    }
}

if (view_mode == "bay_open") {
    color("#334155") import("../stl_v6/04a_Component_Bay_v6_Base.stl");
    preview_electronics_v6(0);
    color("#38bdf8", 0.55)
        translate([0, 0, 34.0])
        rotate([0, 180, 0])
            import("../stl_v6/04b_Component_Bay_v6_Lid.stl");
} else if (view_mode == "exploded_stack") {
    nape_stack_v6(slide_y = 0, ex = 0.85);
} else if (view_mode == "ear_and_watch") {
    // Left: Top Watch Bezel (right-side up showing gold GSR traces, BIO 6P & semi-strap)
    translate([-28, 0, 0]) {
        color("#0284c7", 0.90) rotate([0, 180, 0]) translate([0, 0, -8.4]) import("../stl_v6/09b_Biometric_Watch_Top_Bezel.stl");
        color("#1e293b") rotate([0, 180, 0]) import("../stl_v6/09a_Biometric_Watch_Saddle_Base.stl");
        color("#b91c1c") translate([0, -0.2, 6.4]) cube([19.8, 61.6, 1.4], center = true);
        color("#eab308") for (ix = [-6.0 : 2.0 : 6.0]) translate([ix, 9.8, 7.2]) cube([0.9, 38.0, 0.3], center = true);
        color("#334155", 0.55)
            difference() {
                translate([0, 0, -22.0]) rotate([90, 0, 0]) cylinder(r = 29.0, h = 21.0, center = true, $fn = 48);
                translate([0, 0, -22.0]) rotate([90, 0, 0]) cylinder(r = 26.8, h = 23.0, center = true, $fn = 48);
                translate([-35, -14, -2]) cube([70, 28, 12]);
            }
    }
    // Right: Inverted Saddle Base showing open MAX30102 dome aperture + NTC well + 22mm lugs
    translate([32, 0, 0]) {
        color("#1e293b") import("../stl_v6/09a_Biometric_Watch_Saddle_Base.stl");
        color("#dc2626") translate([0, -6.0, 2.0]) cube([15.0, 20.5, 1.4], center = true);
        color("#eab308") translate([0, -6.0, 3.2]) cube([3.2, 5.2, 0.8], center = true);
        color("#111827") translate([0, -22.5, 3.6]) sphere(d = 3.2, $fn = 18);
    }
    translate([86,  14, 0]) color("#ec4899") single_ear_clip_v6("A1");
    translate([86, -14, 0]) color("#f43f5e") single_ear_clip_v6("A2");
} else {
    sy = (view_mode == "quick_release") ? 58.0 : slide_up_mm;
    if (show_helmet) {
        color("#1e293b", 0.92) {
            import("../ultracortex_m4_official/M4_Medium_Front.stl");
            import("../ultracortex_m4_official/M4_Medium_Back.stl");
        }
    }
    orient_to_normal(fp1_pos, fp1_nrm, 15)  active_electrode_v6();
    orient_to_normal(fp2_pos, fp2_nrm, -15) active_electrode_v6();
    orient_to_normal(c3_pos,  c3_nrm, -10)  active_electrode_v6();
    orient_to_normal(oz_pos,  oz_nrm, 180)  active_electrode_v6();
    orient_to_normal(poz_pos, poz_nrm, 180) active_electrode_v6();

    orient_to_normal(p8_pos, p8_nrm, 0) nape_stack_v6(slide_y = sy, ex = 0);

    // Compliant Ear Clips A1 & A2
    color("#ec4899") translate([-86, 12, 6]) rotate([90, 0, 20]) import("../stl_v6/08_Ergo_Ear_Clip_v6.stl");
    color("#f43f5e") translate([ 86, 12, 6]) rotate([90, 0, 160]) import("../stl_v6/08_Ergo_Ear_Clip_v6.stl");

    // Biometric Watch Bay near forearm zone
    translate([-158, 36, 18]) rotate([180, 0, 25]) {
        color("#1e293b") import("../stl_v6/09a_Biometric_Watch_Saddle_Base.stl");
        color("#0284c7", 0.85) translate([0, 0, -8.4]) import("../stl_v6/09b_Biometric_Watch_Top_Bezel.stl");
    }
}
