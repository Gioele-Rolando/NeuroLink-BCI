// Copyright (c) 2026 Gioele Rolando (@Gioele-Rolando)
// NeuroLink BCI v8.0 | Licensed under CC BY-NC-SA 4.0
// https://github.com/Gioele-Rolando/NeuroLink-BCI

// ============================================================================
// 00_Master_Full_Helmet_v8_0.scad
// NeuroLink BCI v8.0 - Flagship Assembly Scene
// ============================================================================

view_mode     = "assembled";
show_lipo_pod = true;
show_helmet   = true;
slide_up_mm   = 0.0;

use <../cad_v4/01_Pogo_Eholder_Definitivo_v6_1.scad>
use <04_Component_Bay_v8_0_WirePro.scad>
use <05_QuickSlide_LowProfile_SnapStack_v8_0.scad>
use <08_Clinical_Comfort_Ear_Clip_v8_0.scad>
use <09_NeuroBand_Biometric_Bracelet_v8_0.scad>
use <10_Ultracortex_Cable_Clip_and_Stabilizer_v8_0.scad>

p8_pos = [-0.428, 112.897, 51.901];
p8_nrm = [-0.014152, 0.966451, 0.256459];

fp1_pos = [-26.59, -114.29, 42.62]; fp1_nrm = [-0.2095, -0.9654, 0.1553];
fp2_pos = [ 26.73, -113.88, 42.43]; fp2_nrm = [ 0.1958, -0.9724, 0.1273];
c3_pos  = [-85.49,   16.94, 91.81]; c3_nrm  = [-0.8848,  0.0798, 0.4592];
oz_pos  = [ -0.40,  112.90, 36.10]; oz_nrm  = [-0.0230,  0.9997, 0.0050];
poz_pos = [ -0.30,  101.00, 77.50]; poz_nrm = [-0.0060,  0.8770, 0.4810];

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

module active_electrode_v8(roll_cap = 0) {
    color("#334155", 0.96)
        translate([0, 0, -5.5]) rotate([90, 0, 0])
            import("../ultracortex_m4_official/M4_Hardware_09_Octabolt.STL");
    translate([0, 0, -10.3]) pogo_6p_mockup();
    color("#1e293b") translate([0, 0, -10.0]) import("../stl_v4/01_Pogo_Eholder_v6_1.stl");
    rotate([0, 0, roll_cap]) {
        color("#0f172a") translate([0, 0, 16.8]) import("../stl_v4/02a_WCMCU333_Cap_v4_1_Base.stl");
        color("#475569") translate([0, 0, 37.3]) rotate([0, 180, 0]) import("../stl_v4/02b_WCMCU333_Cap_v4_1_Lid.stl");
    }
}

module stabilizer_octabolt_v8() {
    color("#475569", 0.90)
        translate([0, 0, -5.5]) rotate([90, 0, 0])
            import("../ultracortex_m4_official/M4_Hardware_09_Octabolt.STL");
    color("#10b981")
        translate([0, 0, -10.0])
            import("../stl_v8/10b_Stabilizer_Comfort_Tip_v8.stl");
}

module nape_stack_v8(slide_y = 0, ex = 0) {
    bh = 37.5;
    color("#f59e0b")
        translate([0, 0, bh + ex * 6]) rotate([0, 180, 0])
            import("../stl_v8/05_QuickSlide_Bridge_LowProfile_v8.stl");

    translate([0, slide_y, 0]) {
        color("#10b981")
            translate([0, 0, bh + 2.8 + ex * 20]) rotate([0, 180, 0])
                import("../stl_v8/06_Universal_Snap_Sled_v8.stl");

        lipo_z = show_lipo_pod ? 11.0 : 0.0;
        if (show_lipo_pod) {
            translate([0, 0, bh + 2.8 + ex * 36]) {
                color("#0ea5e9", 0.90) import("../stl_v8/07_LiPo_Snap_Vault_v8.stl");
                color("#94a3b8") translate([-24, -17, 1.8]) cube([48, 34, 7.2]);
                color("#eab308") translate([-22,  10, 2.2]) cube([6, 8, 2.5]);
                color("#18181b") translate([27.5, -4, 3.0]) cube([4.2, 8, 5.0]);
            }
        }

        translate([0, 0, bh + 2.8 + lipo_z + ex * (show_lipo_pod ? 56 : 36)]) {
            color("#334155") import("../stl_v8/04a_Component_Bay_v8_Base.stl");
            preview_electronics_v7(ex * 0.6);
            color("#0284c7", 0.78)
                translate([0, 0, 16.6 + ex * 26]) rotate([0, 180, 0])
                    import("../stl_v8/04b_Component_Bay_v8_Lid.stl");
        }
    }
}

if (view_mode == "bay_open") {
    color("#334155") import("../stl_v8/04a_Component_Bay_v8_Base.stl");
    preview_electronics_v7(0);
    color("#38bdf8", 0.50)
        translate([0, 42.0, 44.0]) rotate([-12, 180, 0])
            import("../stl_v8/04b_Component_Bay_v8_Lid.stl");
} else if (view_mode == "assembled") {
    sy = slide_up_mm;
    if (show_helmet) {
        color("#1e293b", 0.92) {
            import("../ultracortex_m4_official/M4_Medium_Front.stl");
            import("../ultracortex_m4_official/M4_Medium_Back.stl");
        }
    }
    orient_to_normal(fp1_pos, fp1_nrm, 15)  active_electrode_v8();
    orient_to_normal(fp2_pos, fp2_nrm, -15) active_electrode_v8();
    orient_to_normal(c3_pos,  c3_nrm, -10)  active_electrode_v8();
    orient_to_normal(oz_pos,  oz_nrm, 180)  active_electrode_v8();
    orient_to_normal(poz_pos, poz_nrm, 180) active_electrode_v8();

    orient_to_normal(stb_f_pos, stb_f_nrm, 0) stabilizer_octabolt_v8();
    orient_to_normal(stb_l_pos, stb_l_nrm, 0) stabilizer_octabolt_v8();
    orient_to_normal(stb_r_pos, stb_r_nrm, 0) stabilizer_octabolt_v8();

    orient_to_normal(p8_pos, p8_nrm, 0) nape_stack_v8(slide_y = sy, ex = 0);

    color("#38bdf8") translate([-84, 12, 6]) rotate([90, 0, 20])  import("../stl_v8/08_Clinical_Comfort_Ear_Clip_v8.stl");
    color("#94a3b8") translate([ 84, 12, 6]) rotate([90, 0, 160]) import("../stl_v8/08_Clinical_Comfort_Ear_Clip_v8.stl");

    translate([-156, 36, 18]) rotate([180, 0, 25]) {
        color("#1e293b") import("../stl_v8/09a_NeuroBand_Skin_Saddle_v8.stl");
        color("#0284c7", 0.85) translate([0, 0, -6.2]) import("../stl_v8/09b_NeuroBand_Crown_Bezel_v8.stl");
    }
}
