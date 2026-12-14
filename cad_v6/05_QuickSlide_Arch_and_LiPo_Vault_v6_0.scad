// Copyright (c) 2026 Gioele Rolando (@Gioele-Rolando)
// NeuroLink BCI v6.0 | Licensed under CC BY-NC-SA 4.0
// https://github.com/Gioele-Rolando/NeuroLink-BCI

// ============================================================================
// 05_QuickSlide_Arch_and_LiPo_Vault_v6_0.scad
// NeuroLink Ultracortex Mark IV - Heavy-Duty Quick-Slide Rear Mount & LiPo Vault v6.0
//
// Solves the Back Octabolt (Oz & POz) conflict with armored structural stiffness:
//   - Part A: 05_QuickSlide_Bridge_Mount_v6.stl (flat rear face Z=0, bridge_h=42.0)
//       * Bolts permanently to exact Plane 8 M3 bosses: (±24.25, +24.55) & (±17.63, -24.55)
//       * 48.2 x 40.0 mm open portal over Oz & 100% open top above POz (ZERO conflict!)
//       * 12.8 x 6.2 mm 45-deg female dovetail channels + 6.0 x 5.4 mm mid-bar +
//         5.2 x 5.4 mm lower cross-bar + bottom-center thumb-release latch w/ over-travel
//         backstop limiting flex to 2.0 mm (cannot snap off in PLA!).
//       * Beefy Ø7.4 mm swept columns + triangular side gussets landing on outer flanks
//         (+5.6 mm) of 4x Ø9.0 x 4.0 mm self-supporting helmet feet (straight screwdriver access!).
//
//   - Part B: 06_QuickSlide_Sled_Plate_v6.stl (flat @ Z=0, plate_t=3.2 mm)
//       * Rigid X-truss + perimeter H-frame with 4 captive M3 hex-nut traps @ (±30.5, ±29.5)
//       * Dual 49 mm 45-deg male dovetail rails + ramped bottom click detent tooth.
//
//   - Part C: 07_LiPo_Safety_Vault_v6.stl (flat @ Z=0, pod_d=12.2 mm)
//       * 2.0 mm armored walls, 1.8 mm solid floor with Velcro battery-tie slots,
//         isolated SR250 PPTC pocket, SS12D00 slide switch + protective side guard ears
//         (prevents accidental bump OFF), and 4x Ø8.2 mm M3 sandwich pillars @ (±30.5, ±29.5).
// ============================================================================

part = "preview_stack";
// "bridge_mount"    -> 05_QuickSlide_Bridge_Mount_v6.stl
// "sled_plate"      -> 06_QuickSlide_Sled_Plate_v6.stl
// "lipo_vault"      -> 07_LiPo_Safety_Vault_v6.stl
// "print_mount_set" -> Bridge + Sled side-by-side on A1 bed
// "preview_stack"   -> Assembled in Plane 8 coords (Z=0 helmet bosses, +Z outward)

$fn = 36;
eps = 0.05;

// Exact Measured Ultracortex M4 Medium Plane 8 Bosses
p8_top_x = 24.25;
p8_bot_x = 17.63;
p8_y     = 24.55;

// Universal Component Bay / LiPo Vault 4-Corner M3 Pattern
bay_x = 30.50;
bay_y = 29.50;

// Heavy-Duty Quick-Slide Bridge Geometry
bridge_h    = 42.0;   // Plane 8 -> rear mating face (rail back @ w=35.8? Wait: Oz Cap r=14.5 ends |X|=14.5! Rail |X|=24.1..36.9 clears Oz laterally AND axially!)
rail_x      = 30.50;
rail_w      = 12.8;   // Inner edge |X| = 24.1 -> 48.2 mm open Oz portal!
rail_t      = 6.2;    // Heavy plate thickness (2.1 mm solid backing above 4.1 mm dovetail roof!)
rail_y_top  = 32.0;
rail_y_bot  = -42.0;
dt_stop_y   = -25.0;  // Positive bottom stop for Sled male rails (Y=-24.5..+24.5)

// 45-deg Self-Supporting Dovetail Profile
dt_neck_f   = 6.0;
dt_wide_f   = 9.2;
dt_depth_f  = 2.5;
dt_clr_xy   = 0.35;
dt_clr_z    = 0.32;

dt_neck_m   = dt_neck_f - 2*dt_clr_xy; // 5.3 mm
dt_wide_m   = dt_wide_f - 2*dt_clr_xy; // 8.5 mm
dt_depth_m  = dt_depth_f - dt_clr_z;   // 2.18 mm

// ============================================================================
// 2D DOVETAIL PROFILES (extruded w/ rotate([90,0,0]) -> +Y_2d maps to +Z_3d!)
// ============================================================================
module female_dovetail_v6_2d() {
    dw = (dt_wide_f - dt_neck_f) / 2; // 1.6 mm (45 deg)
    polygon([
        [-dt_neck_f/2, -eps],
        [ dt_neck_f/2, -eps],
        [ dt_wide_f/2,  dw],
        [ dt_wide_f/2,  dt_depth_f],
        [ 3.0,          dt_depth_f + (dt_wide_f/2 - 3.0)], // z = 4.1 mm (< rail_t 6.2)
        [-3.0,          dt_depth_f + (dt_wide_f/2 - 3.0)],
        [-dt_wide_f/2,  dt_depth_f],
        [-dt_wide_f/2,  dw]
    ]);
}

module male_dovetail_v6_2d() {
    dw = (dt_wide_m - dt_neck_m) / 2; // 1.6 mm (45 deg -> ZERO supports!)
    polygon([
        [-dt_neck_m/2, -eps],
        [ dt_neck_m/2, -eps],
        [ dt_neck_m/2,  0.32],
        [ dt_wide_m/2,  0.32 + dw],
        [ dt_wide_m/2,  dt_depth_m],
        [-dt_wide_m/2,  dt_depth_m],
        [-dt_wide_m/2,  0.32 + dw],
        [-dt_neck_m/2,  0.32]
    ]);
}

// ============================================================================
// PART A: 05_QuickSlide_Bridge_Mount_v6 (Printed flat rear face @ Z=0, ZERO supports)
// ============================================================================
module quickslide_bridge_mount_v6() {
    foot_d = 9.0;
    foot_t = 4.0;

    difference() {
        union() {
            // 1. Two Heavy Vertical Dovetail Receiver Rails @ X = ±30.5 (flat Z=0..6.2)
            for (sx = [-1, 1]) {
                translate([sx * rail_x, (rail_y_top + rail_y_bot)/2, rail_t/2])
                    cube([rail_w, rail_y_top - rail_y_bot, rail_t], center = true);
            }

            // 2. Mid-Corridor Rigid Cross-Beam @ Y = +6.0 (6.0 x 5.4 mm, cleanly between Oz & POz!)
            translate([0, 6.0, 5.4/2])
                cube([2*rail_x, 6.0, 5.4], center = true);

            // 3. Lower Rigid Cross-Beam @ Y = -39.4 (5.2 x 5.4 mm, cleanly below Oz portal!)
            translate([0, -39.4, 5.4/2])
                cube([2*rail_x, 5.2, 5.4], center = true);

            // 4. Cantilevered Thumb-Release Latch (11.0 x 9.6 x 1.35 mm, <1.6% PLA strain)
            translate([0, -43.0, 1.35/2])
                cube([11.0, 9.6, 1.35], center = true);
            // Textured Thumb Pad @ Y = -46.8 (clear between both USB-C ports)
            translate([0, -46.8, 3.0/2])
                cube([12.6, 3.0, 3.0], center = true);
            // Integrated Over-Travel Backstop Arch (flat Z=3.4..5.4 connected via 45-deg side knees
            // at X = ±9.0 -> limits downward tongue flex to 2.05 mm so thumb press can never snap it!)
            for (sx = [-1, 1]) {
                hull() {
                    translate([sx * 9.0, -40.5, 5.4/2]) cube([3.6, 4.0, 5.4], center = true);
                    translate([sx * 7.2, -45.2, 4.4])   cube([3.2, 3.2, 2.0], center = true);
                }
            }
            translate([0, -45.2, 4.4])
                cube([16.0, 3.2, 2.0], center = true);

            // 5. 4 Beefy Ø7.4 mm Swept Truss Columns + Full Gusset Webs (Z=0 -> bridge_h=42.0)
            //    Every column lands cleanly on the OUTER flank (+5.6 mm) of its Ø9.0 M3 foot pad!
            for (sx = [-1, 1]) {
                // Upper Column -> Top Helmet Boss (±24.25, +24.55)
                hull() {
                    translate([sx * rail_x, 24.55, rail_t - 0.5])
                        cube([7.8, 13.0, 1.0], center = true);
                    translate([sx * 30.2, 24.55, 19.0])
                        cylinder(d = 7.4, h = 1.0, center = true);
                }
                hull() {
                    translate([sx * 30.2, 24.55, 19.0])
                        cylinder(d = 7.4, h = 1.0, center = true);
                    translate([sx * (p8_top_x + 5.6), p8_y, bridge_h - foot_t])
                        cylinder(d = 6.2, h = foot_t);
                }
                // 45-deg self-supporting M3 Helmet Foot Pad
                hull() {
                    translate([sx * (p8_top_x + 5.6), p8_y, bridge_h - foot_t - 9.2])
                        cylinder(d = 5.8, h = 0.6);
                    translate([sx * p8_top_x, p8_y, bridge_h - foot_t])
                        cylinder(d = foot_d, h = foot_t);
                    translate([sx * (p8_top_x + 5.6), p8_y, bridge_h - foot_t])
                        cylinder(d = 6.2, h = foot_t);
                }

                // Lower Column -> Bottom Helmet Boss (±17.63, -24.55)
                hull() {
                    translate([sx * rail_x, -29.5, rail_t - 0.5])
                        cube([7.8, 13.0, 1.0], center = true);
                    translate([sx * 28.4, -28.0, 19.0])
                        cylinder(d = 7.4, h = 1.0, center = true);
                }
                hull() {
                    translate([sx * 28.4, -28.0, 19.0])
                        cylinder(d = 7.4, h = 1.0, center = true);
                    translate([sx * (p8_bot_x + 5.6), -p8_y, bridge_h - foot_t])
                        cylinder(d = 6.2, h = foot_t);
                }
                hull() {
                    translate([sx * (p8_bot_x + 5.6), -p8_y, bridge_h - foot_t - 9.2])
                        cylinder(d = 5.8, h = 0.6);
                    translate([sx * p8_bot_x, -p8_y, bridge_h - foot_t])
                        cylinder(d = foot_d, h = foot_t);
                    translate([sx * (p8_bot_x + 5.6), -p8_y, bridge_h - foot_t])
                        cylinder(d = 6.2, h = foot_t);
                }

                // Wide Side Diagonal Gusset Webs (Z=0..19 mm)
                hull() {
                    translate([sx * rail_x, 11.0, rail_t - 0.5])
                        cube([5.8, 7.0, 1.0], center = true);
                    translate([sx * 30.2, 24.55, 19.0])
                        cylinder(d = 5.8, h = 1.0, center = true);
                }
                hull() {
                    translate([sx * rail_x, -38.5, rail_t - 0.5])
                        cube([5.8, 6.0, 1.0], center = true);
                    translate([sx * 28.4, -28.0, 19.0])
                        cylinder(d = 5.8, h = 1.0, center = true);
                }
            }
        }

        // ---- Subtractions ----
        // S1. Female 45-deg Dovetail Tracks (open @ Y=+32, hard stop @ Y=-25.0)
        for (sx = [-1, 1]) {
            translate([sx * rail_x, rail_y_top + 2.0, 0])
                rotate([90, 0, 0])
                linear_extrude(height = (rail_y_top + 2.0) - dt_stop_y)
                    female_dovetail_v6_2d();
            translate([sx * rail_x, rail_y_top, 1.2])
                rotate([45, 0, 0])
                    cube([dt_wide_f + 1.0, 2.2, 2.2], center = true);
            // Clearance recess for Sled M3 corner nut area
            translate([sx * bay_x, -bay_y, -eps])
                cylinder(d = 7.8, h = 1.0);
        }

        // S2. Latch Detent Catch Window @ (0, -42.5)
        translate([0, -42.5, -eps])
            cube([6.4, 2.7, 2.2], center = true);

        // S3. 4 Exact Plane 8 Helmet M3 Holes (straight-in screwdriver access!)
        for (sx = [-1, 1]) {
            translate([sx * p8_top_x, p8_y, bridge_h - 16.0])
                cylinder(d = 3.4, h = 17.0);
            translate([sx * p8_top_x, p8_y, bridge_h - 16.0])
                cylinder(d = 6.4, h = 16.0 - foot_t);

            translate([sx * p8_bot_x, -p8_y, bridge_h - 16.0])
                cylinder(d = 3.4, h = 17.0);
            translate([sx * p8_bot_x, -p8_y, bridge_h - 16.0])
                cylinder(d = 6.4, h = 16.0 - foot_t);
        }
    }
}

// ============================================================================
// PART B: 06_QuickSlide_Sled_Plate_v6 (Printed flat @ Z=0, plate_t=3.2 mm)
// Rigid X-truss backplate with 4 captive M3 hex-nut traps @ (±30.5, ±29.5).
// ============================================================================
module quickslide_sled_plate_v6() {
    plate_t  = 3.2;
    rail_y0  = -24.5;
    rail_y1  =  24.5;
    rail_len = rail_y1 - rail_y0;

    difference() {
        union() {
            // 1. Armored X-Truss + H-Frame Plate (3.2 mm thick)
            for (sx = [-1, 1]) {
                hull() {
                    translate([sx * bay_x,  bay_y, 0]) cylinder(d = 9.6, h = plate_t);
                    translate([sx * bay_x, -bay_y, 0]) cylinder(d = 9.6, h = plate_t);
                }
            }
            // Top & Bottom cross-bars
            translate([0,  bay_y, plate_t/2]) cube([2*bay_x, 6.2, plate_t], center = true);
            translate([0, -bay_y, plate_t/2]) cube([2*bay_x, 6.2, plate_t], center = true);
            // Diagonal X-brace for massive torsional rigidity
            for (sx = [-1, 1]) {
                hull() {
                    translate([-sx * (bay_x - 3),  bay_y - 3, 0]) cylinder(d = 5.4, h = plate_t);
                    translate([ sx * (bay_x - 3), -bay_y + 3, 0]) cylinder(d = 5.4, h = plate_t);
                }
            }
            // Lower V-tab carrying snap detent tooth @ (0, -42.5)
            hull() {
                translate([-13, -bay_y, 0]) cylinder(d = 5.2, h = plate_t);
                translate([  0, -42.5,  0]) cylinder(d = 7.4, h = plate_t);
                translate([ 13, -bay_y, 0]) cylinder(d = 5.2, h = plate_t);
            }

            // 2. Two 45-deg Male Dovetail Rails (Y = -24.5 .. +24.5, clear of M3 nuts!)
            for (sx = [-1, 1]) {
                translate([sx * rail_x, rail_y1, plate_t])
                    rotate([90, 0, 0])
                    linear_extrude(height = rail_len)
                        male_dovetail_v6_2d();
            }

            // 3. Ramped Click-Lock Detent Nib @ (0, -42.5)
            translate([0, -42.5, plate_t])
                rotate([0, 90, 0])
                linear_extrude(height = 5.6, center = true)
                polygon([
                    [ 0.0, -1.6],
                    [-1.3, -0.55],
                    [-1.3,  0.55],
                    [ 0.0,  1.6]
                ]);
        }

        // S1. 4 Corner M3 Clearance Holes + Deep Captive Hex-Nut Traps (6.5 mm AF x 2.4 mm)
        for (sx = [-1, 1], sy = [-1, 1]) {
            translate([sx * bay_x, sy * bay_y, -eps])
                cylinder(d = 3.4, h = plate_t + 2*eps);
            translate([sx * bay_x, sy * bay_y, plate_t - 2.3])
                cylinder(d = 6.5, h = 2.5, $fn = 6);
        }
    }
}

// ============================================================================
// PART C: 07_LiPo_Safety_Vault_v6 (Printed flat @ Z=0, pod_d=12.2 mm)
// Solid 2.0 mm walls, 1.8 mm floor, isolated SR250 bay, protected switch ears.
// ============================================================================
module lipo_safety_vault_v6() {
    pod_w     = 58.0;
    pod_h     = 46.0;
    pod_d     = 12.2;  // 1.8 mm floor + 10.4 mm cell cavity (fits 803048 / 603450 LiPo)
    wall      = 2.0;
    pod_floor = 1.8;

    difference() {
        union() {
            // 1. Armored Rounded LiPo Vault (58 x 46 x 12.2 mm)
            hull() {
                for (sx = [-1, 1], sy = [-1, 1])
                    translate([sx * (pod_w/2 - 4.5), sy * (pod_h/2 - 4.5), 0])
                        cylinder(h = pod_d, r = 4.5);
            }

            // 2. Heavy Radial M3 Sandwich Wing Arms reaching (±30.5, ±29.5)
            for (sx = [-1, 1], sy = [-1, 1]) {
                hull() {
                    translate([sx * (pod_w/2 - 5.5), sy * (pod_h/2 - 5.5), 0])
                        cylinder(h = 4.2, d = 8.2);
                    translate([sx * bay_x, sy * bay_y, 0])
                        cylinder(h = pod_d, d = 8.2);
                }
                translate([sx * bay_x, sy * bay_y, 0])
                    cylinder(h = pod_d, d = 8.2);
            }

            // 3. Protective Side Guard Ears flanking +X SS12D00 Switch (45-deg self-supporting taper)
            for (sy = [-1, 1]) {
                hull() {
                    translate([pod_w/2 - 1.5, sy * 6.8, pod_floor + 0.6])
                        cube([2.0, 2.2, 1.2], center = true);
                    translate([pod_w/2 + 1.0, sy * 6.8, pod_floor + 5.8])
                        cube([2.8, 2.2, 6.2], center = true);
                }
            }
        }

        // S1. Internal LiPo + SR250 Cavity (54.0 x 42.0 x 10.4 mm)
        translate([-(pod_w/2 - wall), -(pod_h/2 - wall), pod_floor])
            cube([pod_w - 2*wall, pod_h - 2*wall, pod_d]);

        // S2. Velcro Battery Strap Anchor Slots in Solid Floor (keeps cell immobilized)
        for (sy = [-12.0, 12.0]) {
            translate([-14.0, sy - 1.5, -eps])
                cube([28.0, 3.0, pod_floor + 2*eps]);
        }

        // S3. SS12D00 ON/OFF Slide Switch Cutout on +X Wall
        translate([pod_w/2 - wall - 0.5, -5.1, pod_floor + 2.2])
            cube([wall + 1.5, 10.2, 6.4]);

        // S4. 4 Corner M3 Through-Holes @ (±30.5, ±29.5)
        for (sx = [-1, 1], sy = [-1, 1])
            translate([sx * bay_x, sy * bay_y, -eps])
                cylinder(h = pod_d + 2*eps, d = 3.4);
    }

    // Internal SR250 Resettable Polyfuse Pocket Wall (isolates PTC from pouch)
    translate([-18.5, 7.0, pod_floor])
        cube([1.6, 13.0, 5.5]);
}

// ============================================================================
// PART DISPATCH
// ============================================================================
if (part == "bridge_mount") {
    quickslide_bridge_mount_v6();
} else if (part == "sled_plate") {
    quickslide_sled_plate_v6();
} else if (part == "lipo_vault") {
    lipo_safety_vault_v6();
} else if (part == "print_mount_set") {
    translate([-44, 0, 0]) quickslide_bridge_mount_v6();
    translate([ 44, 0, 0]) quickslide_sled_plate_v6();
} else if (part == "preview_stack") {
    color("#f59e0b")
        translate([0, 0, bridge_h])
        rotate([0, 180, 0])
            quickslide_bridge_mount_v6();

    color("#10b981")
        translate([0, 0, bridge_h + 3.2])
        rotate([0, 180, 0])
            quickslide_sled_plate_v6();

    color("#0ea5e9", 0.85)
        translate([0, 0, bridge_h + 3.2])
            lipo_safety_vault_v6();
}
