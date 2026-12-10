// Copyright (c) 2026 Gioele Rolando (@Gioele-Rolando)
// NeuroLink BCI v4.2 | Licensed under CC BY-NC-SA 4.0
// https://github.com/Gioele-Rolando/NeuroLink-BCI

// ============================================================================
// 00_Master_Full_Helmet_v4_2.scad
// NeuroLink BCI v4.2 - Complete Ultracortex Mark IV Assembly & Studio Views
// Renders:
//   - "assembled": Complete helmet + 4 active electrodes + rear Nape Stack + cables
//   - "exploded":  Full radial/axial explosion of helmet, electrodes & rear bay
//   - "electrode_detail": Close-up side-by-side Closed vs Exploded Active Electrode v4.1+v6.1
//   - "bay_detail": Component Bay v4.2 open w/ 5 real PCBs, 100uF cap, 7 Duponts + Lid above
//   - "nape_stack": Side-exploded Plane 8 -> Spider Mount -> Future LiPo Pod -> Component Bay -> Lid
// Use ALWAYS with OpenSCAD `--preview` (never `--render`) for fast ~2s renders.
// ============================================================================

view_mode     = "assembled";
explode       = 0.0;    // 0.0 .. 1.0
show_lipo_pod = true;
show_helmet   = true;

use <01_Pogo_Eholder_Definitivo_v6_1.scad>

// Exact verified OpenBCI Ultracortex Mark IV Medium coordinates
p8_pos = [-0.43, 114.20, 51.40];
p8_nrm = [-0.0144, 0.9665, 0.2564];

fp1_pos = [-26.59, -114.29, 42.62]; fp1_nrm = [-0.2095, -0.9654, 0.1553];
fp2_pos = [ 26.73, -113.88, 42.43]; fp2_nrm = [ 0.1958, -0.9724, 0.1273];
c3_pos  = [-85.49,   16.94, 91.81]; c3_nrm  = [-0.8848,  0.0798, 0.4592];
poz_pos = [  0.24,  104.40, 78.96]; poz_nrm = [ 0.0010,  0.9771, 0.2127];

// Orthonormal basis placement helper: +Z_local = nrm, +Y_local ~ up (+Z world)
module orient_to_normal(pos, nrm, roll_deg=0) {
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

// Smooth spline cable helper
module cable_tube(pts, d=2.1, col="#ec4899") {
    color(col)
    for (i = [0 : len(pts)-2]) {
        hull() {
            translate(pts[i]) sphere(d=d, $fn=10);
            translate(pts[i+1]) sphere(d=d, $fn=10);
        }
    }
}

// Internal 5 PCBs + 100uF + 7 Dupont Mockups in Component Bay v4.2 local XY frame (floor at Z=1.2)
module component_bay_pcbs(ex=0) {
    fz = 1.2 + 0.6 + ex * 18; // double-sided foam tape height above 1.2 mm floor

    // 1. CJMCU-1220 #1 (CH1-CH2) @ [-12.6, 25.2] (20x22x1.6 + chip)
    translate([-12.6, 25.2, fz]) {
        color("#059669") translate([-10, -11, 0]) cube([20, 22, 1.6]);
        color("#111827") translate([-2.8, -2.8, 1.6]) cube([5.6, 5.6, 1.2]);
        color("#cbd5e1") translate([-9, 9, 1.6]) cube([18, 1.6, 1.8]);
    }
    // 2. CJMCU-1220 #2 (CH3-CH4) @ [12.6, 25.2]
    translate([12.6, 25.2, fz]) {
        color("#059669") translate([-10, -11, 0]) cube([20, 22, 1.6]);
        color("#111827") translate([-2.8, -2.8, 1.6]) cube([5.6, 5.6, 1.2]);
        color("#cbd5e1") translate([-9, 9, 1.6]) cube([18, 1.6, 1.8]);
    }
    // 3. Bare MPU-9250 @ [0.0, 1.5] (26x15x1.6, desoldered header)
    translate([0.0, 1.5, fz]) {
        color("#1d4ed8") translate([-13, -7.5, 0]) cube([26, 15, 1.6]);
        color("#0f172a") translate([-2, -2, 1.6]) cube([3.6, 3.6, 1.0]);
        color("#eab308") for (k=[-4:4]) translate([k*2.54, 5.5, 1.6]) cylinder(h=0.5, d=1.2, $fn=12);
    }
    // 4. ESP32-S3 SuperMini @ [-12.5, -26.85] (18x23.5, centered USB-C)
    translate([-12.5, -26.85, fz]) {
        color("#0f172a") translate([-9, -11.75, 0]) cube([18, 23.5, 1.6]);
        color("#dc2626") translate([-4, 4.5, 1.6]) cube([8, 6.2, 2.2]); // antenna
        color("#94a3b8") translate([-4.5, -12.4, 1.6]) cube([9.0, 7.2, 3.2]); // USB-C
        color("#e2e8f0") translate([-5, -4, 1.6]) cube([10, 8, 2.4]);
    }
    // 5. HC-5509 Charger @ [13.2, -25.10] (20x27, +1.5mm offset USB-C)
    translate([13.2, -25.10, fz]) {
        color("#7c2d12") translate([-10, -13.5, 0]) cube([20, 27, 1.6]);
        color("#94a3b8") translate([1.5 - 4.5, -14.1, 1.6]) cube([9.0, 7.2, 3.2]); // USB-C +1.5 mm
        color("#334155") translate([-2.5, -2.0, 1.6]) cube([5, 5, 2.5]); // inductor
    }
    // 6. 100 uF + 1.65V VREF star junction @ [0.2, -25.5]
    translate([0.2, -25.5, fz + 2.2])
        rotate([90, 0, 0]) color("#3b82f6") cylinder(h=6.5, d=4.8, center=true, $fn=18);

    // 7. 7x Drop-in Dupont Connectors (black plastic headers seated at Z=9.5 mm)
    color("#18181b") {
        for (ly = [19.8, 6.6, -6.6, -19.8])
            translate([-41.5, ly - 5.0, 9.5 + ex*14]) cube([13.8, 10.0, 2.7]);
        translate([27.7, 19.0 - 2.8, 9.5 + ex*14]) cube([13.8, 5.6, 2.7]);
        translate([27.7,  1.0 - 5.0, 9.5 + ex*14]) cube([13.8, 10.0, 2.7]);
        translate([27.7, -18.0 - 5.0, 9.5 + ex*14]) cube([13.8, 10.0, 2.7]);
    }
}

// Copper/bronze conical spring visible through Octabolt vertical slots (h=11.0 mm, Ø5.0 -> Ø7.0 mm)
module conical_spring_v42(h=11.0, d_bot=5.0, d_top=7.0, turns=6.5, wire=0.60) {
    color("#d97706")
    for (i = [0 : 1 : turns*16 - 1]) {
        t0 = i / (turns*16);
        t1 = (i + 1) / (turns*16);
        r0 = (d_bot + (d_top - d_bot)*t0) / 2;
        r1 = (d_bot + (d_top - d_bot)*t1) / 2;
        a0 = t0 * turns * 360;
        a1 = t1 * turns * 360;
        hull() {
            translate([r0*cos(a0), r0*sin(a0), t0*h]) sphere(d=wire, $fn=10);
            translate([r1*cos(a1), r1*sin(a1), t1*h]) sphere(d=wire, $fn=10);
        }
    }
}

// Complete Active Electrode Unit (1:1 Physical Match to User Photos: NO external Cap Lock!)
// Local Z=0 at helmet socket center (ring Z=-3.2..+3.2 mm), +Z outward
module active_electrode_v4(ex=0, ch_col="#ec4899") {
    // 1. M4_Hardware_09_Octabolt (charcoal): ~2.3 mm inside node, ~13.6 mm exposed threads, octahead +18..+23.7
    color("#27303f", 0.96)
    translate([0, 0, -5.5 + ex*6])
    rotate([90, 0, 0])
        import("../ultracortex_m4_official/M4_Hardware_09_Octabolt.STL");

    // 2. 6-Pin Gold Pogo Header (~1.2 mm collar + ~3.8 mm bright gold needles below Eholder nose)
    translate([0, 0, -10.3 - ex*34])
        pogo_6p_mockup();

    // 3. Real User 01_Pogo_Eholder_v6_1 (stl/a.stl, matte charcoal, protrudes 4.5 mm out bottom of Octabolt)
    color("#1e293b")
    translate([0, 0, -10.0 - ex*18])
        import("../stl_v4/01_Pogo_Eholder_v6_1.stl");

    // 4. Conical Spring (copper/bronze): seated INSIDE Octabolt slotted bore (+11.2..+22.2 at ex=0)
    translate([0, 0, 11.2 + ex*26])
        conical_spring_v42();

    // 5. WCMCU-333 Cap v4.1 Base (friction-fit straight onto Octabolt hex head, zero gap)
    color("#1e2430")
    translate([0, 0, 16.8 + ex*40])
        import("../stl_v4/02a_WCMCU333_Cap_v4_1_Base.stl");

    // 6. WCMCU-333 PCB + Flush 4-Socket Black Female Dupont Header ([▪ ▪ ▪ ▪] at +X=13.55 mm)
    translate([0, 0, 27.5 + ex*54]) {
        color("#1d4ed8") translate([-7.5, -6.5, 0]) cube([15, 13, 1.5]);
        color("#0f172a") translate([-1.5, -1.5, 1.5]) cube([3, 3, 1.0]); // INA333 IC
        // Flush female Dupont housing (2.54x10.16 mm face flush at X=+13.55)
        color("#111827") translate([3.45, -5.05, -0.3]) cube([10.10, 10.10, 2.60]);
        // 4 gold pin contacts inside flush window face
        color("#eab308")
        for (ky = [-1.5, -0.5, 0.5, 1.5])
            translate([13.20, ky*2.54 - 0.45, 0.55]) cube([0.42, 0.90, 0.90]);
    }

    // 7. WCMCU-333 Cap v4.1 Lid (sinks flush onto Base @ +35.8..+37.3)
    color("#2d3748")
    translate([0, 0, 37.3 + ex*70])
    rotate([0, 180, 0])
        import("../stl_v4/02b_WCMCU333_Cap_v4_1_Lid.stl");

    // Cable pigtail only shown when assembled
    if (ex < 0.25)
        cable_tube([[13.5, 0, 28.8], [21.5, 0, 28.8], [27.0, -3.5, 22.0]], d=2.0, col=ch_col);
}

// Complete Nape Stack on Plane 8 (Spider Mount -> Optional LiPo Pod -> Component Bay v4.2 -> PCBs -> Lid)
module nape_stack_v42(ex=0) {
    bay_cy = -14.0; // Matches Spider Mount downward drop to clear POz Cap!

    // 1. Helmet Spider Mount (flat on Plane 8, 6.1 mm incl standoffs)
    color("#f59e0b")
    translate([0, 0, ex*12])
        import("../stl_v4/05_Helmet_Spider_Mount.stl");

    // 2. Optional Future LiPo Pod (sandwiched on the 4 M3 corners shifted bay_cy=-14)
    lipo_offset = show_lipo_pod ? 11.4 : 0.0;
    if (show_lipo_pod) {
        translate([0, bay_cy, 6.1 + ex*30]) {
            color("#0ea5e9", 0.90)
                import("../stl_v4/06_Future_LiPo_Pod_Base.stl");
            // LiPo 3.7V pack + SR250 + SS12D00 mockup inside pod
            color("#94a3b8") translate([-24, -17, 1.4]) cube([48, 34, 8.2]);
            color("#eab308") translate([-22, 10, 2.0]) cube([6, 8, 2.5]); // SR250
            color("#18181b") translate([26.8, -4, 3.0]) cube([4.2, 8, 5.0]); // SS12D00 switch
        }
    }

    // 3. Component Bay v4.2 Base (04a)
    z_bay = 6.1 + lipo_offset + ex*(show_lipo_pod ? 56 : 36);
    translate([0, bay_cy, z_bay]) {
        color("#334155")
            import("../stl_v4/04a_Component_Bay_Base.stl");

        // 4. 5 Real PCBs + 100uF + 7 Duponts inside Base
        component_bay_pcbs(ex=ex);

        // 5. Component Bay v4.2 Lid (04b flipped face-outward)
        color("#0284c7", 0.80)
        translate([0, 0, 12.6 + 1.2 + ex*34])
        rotate([0, 180, 0])
            import("../stl_v4/04b_Component_Bay_Lid.stl");
    }
}

// ============================================================================
// SCENE SELECTOR
// ============================================================================
if (view_mode == "electrode_detail") {
    // Left: Closed Active Electrode | Right: Exploded Full 8-Part Stack
    translate([-32, 0, 0]) active_electrode_v4(ex=0.0, ch_col="#ec4899");
    translate([ 32, 0, 0]) active_electrode_v4(ex=0.85, ch_col="#ec4899");
} else if (view_mode == "bay_detail") {
    // Open Component Bay v4.2 + 5 PCBs + hovered translucent Lid
    color("#334155") import("../stl_v4/04a_Component_Bay_Base.stl");
    component_bay_pcbs(ex=explode*0.45);
    color("#38bdf8", 0.55)
    translate([0, 0, 28 + explode*20])
    rotate([0, 180, 0])
        import("../stl_v4/04b_Component_Bay_Lid.stl");
} else if (view_mode == "nape_stack") {
    nape_stack_v42(ex=max(explode, 0.70));
} else {
    // Full Helmet Scene ("assembled" or "exploded")
    ex = (view_mode == "exploded") ? max(explode, 0.75) : explode;

    if (show_helmet) {
        color("#1e293b", 0.92) {
            translate([0, -ex*18, 0]) import("../ultracortex_m4_official/M4_Medium_Front.stl");
            translate([0,  ex*18, 0]) import("../ultracortex_m4_official/M4_Medium_Back.stl");
        }
    }

    // 4 Active Electrodes with real Octabolt + Pogo Eholder v6.1 + Inverted Spring + Cap v4.1 + Lock v1
    orient_to_normal(fp1_pos, fp1_nrm, 15)  translate([0, 0, ex*12]) active_electrode_v4(ex=ex*0.65, ch_col="#ec4899");
    orient_to_normal(fp2_pos, fp2_nrm, -15) translate([0, 0, ex*12]) active_electrode_v4(ex=ex*0.65, ch_col="#38bdf8");
    orient_to_normal(c3_pos,  c3_nrm,  -10) translate([0, 0, ex*12]) active_electrode_v4(ex=ex*0.65, ch_col="#22c55e");
    orient_to_normal(poz_pos, poz_nrm, 0)   translate([0, 0, ex*12]) active_electrode_v4(ex=ex*0.65, ch_col="#f59e0b");

    // Rear Nape Stack on Plane 8 (roll=0 puts USB-C upright at bottom & NEUROLINK right-side UP)
    orient_to_normal(p8_pos, p8_nrm, 0) nape_stack_v42(ex=ex*0.65);

    // 2 Ear Clips & Cable Strut Clips
    color("#a855f7") translate([-82 - ex*15, 22, 4]) rotate([0, 0, 20]) import("../stl_v4/07_Ear_Clip.stl");
    color("#a855f7") translate([ 82 + ex*15, 22, 4]) rotate([0, 0, 160]) import("../stl_v4/07_Ear_Clip.stl");
    color("#06b6d4") translate([-48, 86 + ex*10, 68]) rotate([30, 0, 20]) import("../stl_v4/08_Strut_Cable_Clip.stl");
    color("#06b6d4") translate([ 48, 86 + ex*10, 68]) rotate([30, 0, -20]) import("../stl_v4/08_Strut_Cable_Clip.stl");

    // Color-coded Cable Management harness to Component Bay v4.2 side Duponts (shifted -14mm on Plane 8)
    if (ex < 0.25) {
        // CH1 Fp1 -> Left Bay CH1 (wearer left -X)
        cable_tube([[-32, -142, 47], [-82, -70, 56], [-94, 25, 62], [-66, 98, 56], [-41, 126, 56]], col="#ec4899");
        // CH2 Fp2 -> Left Bay CH2 (wearer right -> loops around vertex/nape to Left CH2)
        cable_tube([[32, -142, 46], [84, -68, 56], [92, 28, 60], [54, 102, 54], [-10, 122, 58], [-41, 124, 44]], col="#38bdf8");
        // CH3 C3 -> Left Bay CH3
        cable_tube([[-111, 19, 105], [-92, 64, 88], [-64, 102, 56], [-41, 122, 32]], col="#22c55e");
        // CH4 POz -> Left Bay CH4
        cable_tube([[0, 133, 85], [-28, 124, 60], [-41, 120, 20]], col="#f59e0b");
        // Ear Ref A1 -> Right EAR
        cable_tube([[-80, 22, 4], [-72, 68, 22], [-48, 102, 40], [38, 122, 55]], col="#a855f7");
        // BIO (GSR + Temp) -> Right BIO
        cable_tube([[42, 122, 38], [68, 92, 22], [74, 42, -15]], col="#14b8a6");
    }
}
