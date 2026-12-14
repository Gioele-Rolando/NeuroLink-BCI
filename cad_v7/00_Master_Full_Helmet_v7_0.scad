// Copyright (c) 2026 Gioele Rolando (@Gioele-Rolando)
// NeuroLink BCI v7.0 | Licensed under CC BY-NC-SA 4.0
// https://github.com/Gioele-Rolando/NeuroLink-BCI

// ============================================================================
// 00_Master_Full_Helmet_v7_0.scad
// NeuroLink BCI v7.0 - Complete Headset Showcase (Low-Profile Snap Stack,
// Wire-Channeled Bay, Strut Clips, 4x Stabilizer Comfort Octabolts & Watch Bay)
// ============================================================================

view_mode     = "assembled"; // "assembled" | "quick_release" | "bay_open" | "exploded_stack" | "accessories"
show_lipo_pod = true;
show_helmet   = true;
slide_up_mm   = 0.0;

use <../cad_v4/01_Pogo_Eholder_Definitivo_v6_1.scad>
use <04_Component_Bay_v7_0_WirePro.scad>
use <05_QuickSlide_LowProfile_SnapStack_v7_0.scad>
use <08_Ergo_Ear_Clip_v7_0.scad>
use <09_Biometric_Watch_Bay_v7_0.scad>
use <10_Ultracortex_Cable_Clip_and_Stabilizer_v7_0.scad>

// Exact verified OpenBCI Ultracortex Mark IV Medium coordinates
p8_pos = [-0.428, 112.897, 51.901];
p8_nrm = [-0.014152, 0.966451, 0.256459];

fp1_pos = [-26.59, -114.29, 42.62]; fp1_nrm = [-0.2095, -0.9654, 0.1553];
fp2_pos = [ 26.73, -113.88, 42.43]; fp2_nrm = [ 0.1958, -0.9724, 0.1273];
c3_pos  = [-85.49,   16.94, 91.81]; c3_nrm  = [-0.8848,  0.0798, 0.4592];
oz_pos  = [ -0.40,  112.90, 36.10]; oz_nrm  = [-0.0230,  0.9997, 0.0050];
poz_pos = [ -0.30,  101.00, 77.50]; poz_nrm = [-0.0060,  0.8770, 0.4810];

// 4 Head-Stabilizer Octabolt positions (Front-Center Fpz, Back-Center/High CPz, Left T3, Right T4)
stb_f_pos = [ 0.0,  -118.0,  46.0]; stb_f_nrm = [ 0.0,   -0.985, 0.174];
stb_l_pos = [-88.0,   -8.0,  64.0]; stb_l_nrm = [-0.955, -0.050, 0.292];
stb_r_pos = [ 88.0,   -8.0,  64.0]; stb_r_nrm = [ 0.955, -0.050, 0.292];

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

module active_electrode_v7(roll_cap = 0) {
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

module stabilizer_octabolt_v7() {
    color("#475569", 0.90)
        translate([0, 0, -5.5])
        rotate([90, 0, 0])
            import("../ultracortex_m4_official/M4_Hardware_09_Octabolt.STL");
    color("#10b981")
        translate([0, 0, -10.0])
            import("../stl_v7/10b_Stabilizer_Comfort_Tip_v7.stl");
}

module nape_stack_v7(slide_y = 0, ex = 0) {
    bh = 37.5;
    // 1. Minimum-Height Quick-Slide Open-Portal Bridge on Plane 8 (w = 0 .. 37.5)
    color("#f59e0b")
        translate([0, 0, bh + ex * 6])
        rotate([0, 180, 0])
            import("../stl_v7/05_QuickSlide_Bridge_LowProfile_v7.stl");

    translate([0, slide_y, 0]) {
        // 2. Universal Snap Sled Plate (w = 37.5 .. 40.3)
        color("#10b981")
            translate([0, 0, bh + 2.8 + ex * 20])
            rotate([0, 180, 0])
                import("../stl_v7/06_Universal_Snap_Sled_v7.stl");

        lipo_z = show_lipo_pod ? 11.0 : 0.0;
        if (show_lipo_pod) {
            // 3. Snap-Claw LiPo Vault v7.0 (w = 40.3 .. 51.3)
            translate([0, 0, bh + 2.8 + ex * 36]) {
                color("#0ea5e9", 0.90)
                    import("../stl_v7/07_LiPo_Snap_Vault_v7.stl");
                color("#94a3b8") translate([-24, -17, 1.8]) cube([48, 34, 7.2]);
                color("#eab308") translate([-22,  10, 2.2]) cube([6, 8, 2.5]);
                color("#18181b") translate([27.5, -4, 3.0]) cube([4.2, 8, 5.0]);
            }
        }

        // 4. Wire-Channeled Component Bay v7.0 Base + PCBs + Lid (w = 51.3 .. 67.9)
        translate([0, 0, bh + 2.8 + lipo_z + ex * (show_lipo_pod ? 56 : 36)]) {
            color("#334155")
                import("../stl_v7/04a_Component_Bay_v7_Base.stl");
            preview_electronics_v7(ex * 0.6);
            color("#0284c7", 0.78)
                translate([0, 0, 16.6 + ex * 26])
                rotate([0, 180, 0])
                    import("../stl_v7/04b_Component_Bay_v7_Lid.stl");
        }
    }
}

if (view_mode == "bay_open") {
    color("#334155") import("../stl_v7/04a_Component_Bay_v7_Base.stl");
    preview_electronics_v7(0);
    color("#38bdf8", 0.50)
        translate([0, 42.0, 44.0])
        rotate([-12, 180, 0])
            import("../stl_v7/04b_Component_Bay_v7_Lid.stl");
} else if (view_mode == "exploded_stack") {
    nape_stack_v7(slide_y = 0, ex = 0.85);
} else if (view_mode == "accessories") {
    // Showcase Travel Accessories: Clips + Stabilizer Comfort Tips + Ear Clips + Watch Bay
    translate([-58,  26, 0]) color("#f97316") strut_cable_clip_v7();
    translate([-32,  26, 0]) color("#10b981") import("../stl_v7/10b_Stabilizer_Comfort_Tip_v7.stl");
    translate([-50,  -4, 0]) color("#ec4899") single_ear_clip_v7("A1");
    translate([-50, -34, 0]) color("#f43f5e") single_ear_clip_v7("A2");
    translate([ 35,   0, 0]) {
        color("#0284c7", 0.90) rotate([0, 180, 0]) translate([0, 0, -8.4]) import("../stl_v7/09b_Biometric_Watch_Top_Bezel.stl");
        color("#1e293b") rotate([0, 180, 0]) import("../stl_v7/09a_Biometric_Watch_Saddle_Base.stl");
    }
} else {
    sy = (view_mode == "quick_release") ? 58.0 : slide_up_mm;
    if (show_helmet) {
        color("#1e293b", 0.92) {
            import("../ultracortex_m4_official/M4_Medium_Front.stl");
            import("../ultracortex_m4_official/M4_Medium_Back.stl");
        }
    }
    orient_to_normal(fp1_pos, fp1_nrm, 15)  active_electrode_v7();
    orient_to_normal(fp2_pos, fp2_nrm, -15) active_electrode_v7();
    orient_to_normal(c3_pos,  c3_nrm, -10)  active_electrode_v7();
    orient_to_normal(oz_pos,  oz_nrm, 180)  active_electrode_v7();
    orient_to_normal(poz_pos, poz_nrm, 180) active_electrode_v7();

    // 3 visible Comfort Stabilizers (4th fits rear empty ring!)
    orient_to_normal(stb_f_pos, stb_f_nrm, 0) stabilizer_octabolt_v7();
    orient_to_normal(stb_l_pos, stb_l_nrm, 0) stabilizer_octabolt_v7();
    orient_to_normal(stb_r_pos, stb_r_nrm, 0) stabilizer_octabolt_v7();

    orient_to_normal(p8_pos, p8_nrm, 0) nape_stack_v7(slide_y = sy, ex = 0);

    // Strut cable clips snapped along temple & parietal struts
    color("#f97316") translate([-52, -78, 86]) rotate([45, 30, 15])  import("../stl_v7/10a_Ultracortex_Strut_Cable_Clip_v7.stl");
    color("#f97316") translate([ 52, -78, 86]) rotate([45, -30, -15]) import("../stl_v7/10a_Ultracortex_Strut_Cable_Clip_v7.stl");

    // Compliant Ear Clips A1 & A2
    color("#ec4899") translate([-86, 12, 6]) rotate([90, 0, 20])  import("../stl_v7/08_Ergo_Ear_Clip_v7.stl");
    color("#f43f5e") translate([ 86, 12, 6]) rotate([90, 0, 160]) import("../stl_v7/08_Ergo_Ear_Clip_v7.stl");

    // Biometric Watch Bay near forearm zone
    translate([-156, 36, 18]) rotate([180, 0, 25]) {
        color("#1e293b") import("../stl_v7/09a_Biometric_Watch_Saddle_Base.stl");
        color("#0284c7", 0.85) translate([0, 0, -8.4]) import("../stl_v7/09b_Biometric_Watch_Top_Bezel.stl");
    }
}
