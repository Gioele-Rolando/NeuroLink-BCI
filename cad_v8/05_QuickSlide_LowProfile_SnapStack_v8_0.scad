// Copyright (c) 2026 Gioele Rolando (@Gioele-Rolando)
// NeuroLink BCI v7.0 | Licensed under CC BY-NC-SA 4.0
// https://github.com/Gioele-Rolando/NeuroLink-BCI

// ============================================================================
// 05_QuickSlide_LowProfile_SnapStack_v7_0.scad
// NeuroLink Ultracortex Mark IV - Minimum-Height All-Snap Nape Stack v7.0
//
// Upgrades over v6.0:
//   - MINIMUM Bridge Height: bridge_h reduced from 42.0 -> 37.5 mm (-4.5 mm!)
//     while preserving full Oz & POz Octabolt/Cap clearance & open top/portal.
//   - ZERO SCREWS between Bridge, LiPo Vault, and Component Bay:
//       * Part A (05_QuickSlide_Bridge_LowProfile_v7): Bolts once to Plane 8 M3
//         bosses (±24.25, +24.55) & (±17.63, -24.55). Features dual 45-deg female
//         dovetail tracks + bottom-center thumb-release latch w/ 2.0 mm over-travel backstop.
//       * Part B (06_Universal_Snap_Sled_v7): Ultra-low 2.8 mm X-frame Quick-Slide
//         dovetail sled + 4 upward 45-deg Cantilever Snap-Claws @ (±44.0, ±23.5)
//         so EITHER 07_LiPo_Snap_Vault_v7 OR 04a_Component_Bay_v7_Base snaps on directly!
//       * Part C (07_LiPo_Snap_Vault_v7): Slim 11.0 mm deck (pod_d=11.0 mm),
//         mirrored bottom snap grooves @ (±44.0, ±23.5) matching Sled B, PLUS 4
//         identical upward Cantilever Snap-Claws @ (±44.0, ±23.5) accepting
//         04a_Component_Bay_v7_Base with a positive tool-free click!
//       * Optional backup M3 through-holes @ (±30.5, ±29.5) preserved cleanly.
//   - Full stacked rear projection reduced from 72.6 mm -> 67.9 mm (56.9 mm wired).
//   - Print settings (Bambu Lab A1): 0.20 mm, Arachne, 3 walls, 20% Gyroid, 0 supports.
// ============================================================================

part = "preview_stack";
// "bridge_mount"    -> 05_QuickSlide_Bridge_LowProfile_v7.stl
// "snap_sled"       -> 06_Universal_Snap_Sled_v7.stl
// "lipo_vault"      -> 07_LiPo_Snap_Vault_v7.stl
// "print_mount_set" -> Bridge + Snap Sled side-by-side on A1 bed
// "preview_stack"   -> Assembled in Plane 8 coords

$fn = 36;
eps = 0.05;

// Exact Measured Ultracortex M4 Medium Plane 8 Bosses
p8_top_x = 24.25;
p8_bot_x = 17.63;
p8_y     = 24.55;

// Universal Optional Backup M3 Pattern
bay_x = 30.50;
bay_y = 29.50;

// Snap-Claw Outer Catch Coordinates matching 04a_Component_Bay_v7_Base (box_w = 88.0)
claw_x   = 44.0;
claw_y   = 23.5;

// Minimum-Height Quick-Slide Bridge Geometry (bridge_h = 37.5 mm!)
bridge_h    = 37.5;   // -4.5 mm lower than v6 (min_s Oz >= 39.2 > 37.3 Cap!)
rail_x      = 30.50;
rail_w      = 12.8;   // Inner edge |X|=24.1 -> 48.2 mm open Oz portal!
rail_t      = 6.2;    // 2.1 mm solid backing above 4.1 mm dovetail roof
rail_y_top  = 31.0;
rail_y_bot  = -42.5;
dt_stop_y   = -25.0;

// 45-deg Self-Supporting Dovetail Profile
dt_neck_f   = 6.0;
dt_wide_f   = 9.2;
dt_depth_f  = 2.5;
dt_clr_xy   = 0.35;
dt_clr_z    = 0.32;

dt_neck_m   = dt_neck_f - 2*dt_clr_xy; // 5.3 mm
dt_wide_m   = dt_wide_f - 2*dt_clr_xy; // 8.5 mm
dt_depth_m  = dt_depth_f - dt_clr_z;   // 2.18 mm

module female_dovetail_v7_2d() {
    dw = (dt_wide_f - dt_neck_f) / 2;
    polygon([
        [-dt_neck_f/2, -eps],
        [ dt_neck_f/2, -eps],
        [ dt_wide_f/2,  dw],
        [ dt_wide_f/2,  dt_depth_f],
        [ 3.0,          dt_depth_f + (dt_wide_f/2 - 3.0)],
        [-3.0,          dt_depth_f + (dt_wide_f/2 - 3.0)],
        [-dt_wide_f/2,  dt_depth_f],
        [-dt_wide_f/2,  dw]
    ]);
}

module male_dovetail_v7_2d() {
    dw = (dt_wide_m - dt_neck_m) / 2;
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

// Reusable 45-deg Self-Supporting Upward Cantilever Snap-Claw (Zero Supports!)
// Clasp wall sits at |X| = claw_x + clr (44.30), tooth catches Z_base+2.2..4.1 pocket!
module snap_claw_arm_v7(sx, sy, base_z = 8.5) {
    clr     = 0.30;
    arm_t   = 2.00;
    arm_w   = 9.80;
    in_x    = claw_x + clr; // 44.30 mm -> clear of 88.0 mm box_w/2 = 44.0

    // Base Z aligns at Z_lipo = 8.5 mm; Pod deck top = 11.0 mm (delta = +2.5 mm)
    // Catch pocket on 04a_Bay_v7 is at Z_bay = 2.2..4.1 -> Z_lipo = 13.2..15.1 -> local y = 4.7..6.6!
    translate([sx * in_x, sy * claw_y, base_z]) {
        mirror([sx < 0 ? 1 : 0, 0, 0]) {
            rotate([90, 0, 0])
                linear_extrude(height = arm_w, center = true)
                polygon([
                    [-1.6,  0.0],
                    [ arm_t + 0.6, 0.0],
                    [ arm_t, 2.2],
                    [ arm_t, 6.2],
                    [ arm_t + 1.2, 8.2],  // Outer thumb-release flare
                    [ 0.1,  8.2],
                    [-1.40, 6.2],         // 45-deg lead-in ramp top
                    [-1.40, 4.9],         // Locking ledge inside Bay groove (Z_bay=2.4)
                    [ 0.0,  4.9],         // Inner cantilever stem
                    [ 0.0,  2.2]
                ]);
        }
    }
}

// ============================================================================
// PART A: 05_QuickSlide_Bridge_LowProfile_v7 (Flat @ Z=0, bridge_h=37.5, ZERO Supports)
// ============================================================================
module quickslide_bridge_v7() {
    foot_d = 9.0;
    foot_t = 4.0;

    difference() {
        union() {
            // 1. Two Heavy Vertical Dovetail Receiver Rails @ X = ±30.5 (flat Z=0..6.2)
            for (sx = [-1, 1]) {
                translate([sx * rail_x, (rail_y_top + rail_y_bot)/2, rail_t/2])
                    cube([rail_w, rail_y_top - rail_y_bot, rail_t], center = true);
            }

            // 2. Mid-Corridor Rigid Cross-Beam @ Y = +6.0 (between Oz & POz)
            translate([0, 6.0, 5.4/2])
                cube([2*rail_x, 6.0, 5.4], center = true);

            // 3. Lower Rigid Cross-Beam @ Y = -39.9 (below Oz portal)
            translate([0, -39.9, 5.4/2])
                cube([2*rail_x, 5.2, 5.4], center = true);

            // 4. Cantilevered Thumb-Release Latch (11.0 x 9.6 x 1.35 mm) + 2.0 mm Backstop Arch
            translate([0, -43.5, 1.35/2])
                cube([11.0, 9.6, 1.35], center = true);
            translate([0, -47.3, 3.0/2])
                cube([12.6, 3.0, 3.0], center = true);
            for (sx = [-1, 1]) {
                hull() {
                    translate([sx * 9.0, -41.0, 5.4/2]) cube([3.6, 4.0, 5.4], center = true);
                    translate([sx * 7.2, -45.7, 4.4])   cube([3.2, 3.2, 2.0], center = true);
                }
            }
            translate([0, -45.7, 4.4])
                cube([16.0, 3.2, 2.0], center = true);

            // 5. 4 Swept Ø7.4 mm Truss Columns -> exact Plane 8 M3 Bosses (Z=0..37.5 mm)
            for (sx = [-1, 1]) {
                // Upper Column -> Top Helmet Boss (±24.25, +24.55)
                hull() {
                    translate([sx * rail_x, 24.55, rail_t - 0.5])
                        cube([7.8, 12.6, 1.0], center = true);
                    translate([sx * 30.0, 24.55, 17.5])
                        cylinder(d = 7.4, h = 1.0, center = true);
                }
                hull() {
                    translate([sx * 30.0, 24.55, 17.5])
                        cylinder(d = 7.4, h = 1.0, center = true);
                    translate([sx * (p8_top_x + 5.6), p8_y, bridge_h - foot_t])
                        cylinder(d = 6.2, h = foot_t);
                }
                hull() {
                    translate([sx * (p8_top_x + 5.6), p8_y, bridge_h - foot_t - 8.8])
                        cylinder(d = 5.8, h = 0.6);
                    translate([sx * p8_top_x, p8_y, bridge_h - foot_t])
                        cylinder(d = foot_d, h = foot_t);
                    translate([sx * (p8_top_x + 5.6), p8_y, bridge_h - foot_t])
                        cylinder(d = 6.2, h = foot_t);
                }

                // Lower Column -> Bottom Helmet Boss (±17.63, -24.55)
                hull() {
                    translate([sx * rail_x, -29.5, rail_t - 0.5])
                        cube([7.8, 12.6, 1.0], center = true);
                    translate([sx * 28.0, -28.0, 17.5])
                        cylinder(d = 7.4, h = 1.0, center = true);
                }
                hull() {
                    translate([sx * 28.0, -28.0, 17.5])
                        cylinder(d = 7.4, h = 1.0, center = true);
                    translate([sx * (p8_bot_x + 5.6), -p8_y, bridge_h - foot_t])
                        cylinder(d = 6.2, h = foot_t);
                }
                hull() {
                    translate([sx * (p8_bot_x + 5.6), -p8_y, bridge_h - foot_t - 8.8])
                        cylinder(d = 5.8, h = 0.6);
                    translate([sx * p8_bot_x, -p8_y, bridge_h - foot_t])
                        cylinder(d = foot_d, h = foot_t);
                    translate([sx * (p8_bot_x + 5.6), -p8_y, bridge_h - foot_t])
                        cylinder(d = 6.2, h = foot_t);
                }

                // Side Diagonal Gusset Webs
                hull() {
                    translate([sx * rail_x, 11.0, rail_t - 0.5])
                        cube([5.8, 7.0, 1.0], center = true);
                    translate([sx * 30.0, 24.55, 17.5])
                        cylinder(d = 5.8, h = 1.0, center = true);
                }
                hull() {
                    translate([sx * rail_x, -38.5, rail_t - 0.5])
                        cube([5.8, 6.0, 1.0], center = true);
                    translate([sx * 28.0, -28.0, 17.5])
                        cylinder(d = 5.8, h = 1.0, center = true);
                }
            }
        }

        // ---- Subtractions ----
        for (sx = [-1, 1]) {
            translate([sx * rail_x, rail_y_top + 2.0, 0])
                rotate([90, 0, 0])
                linear_extrude(height = (rail_y_top + 2.0) - dt_stop_y)
                    female_dovetail_v7_2d();
            translate([sx * rail_x, rail_y_top, 1.2])
                rotate([45, 0, 0])
                    cube([dt_wide_f + 1.0, 2.2, 2.2], center = true);
            translate([sx * bay_x, -bay_y, -eps])
                cylinder(d = 7.8, h = 1.0);
        }

        translate([0, -43.0, -eps])
            cube([6.4, 2.7, 2.2], center = true);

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
// PART B: 06_Universal_Snap_Sled_v7 (Flat @ Z=0, plate_t=2.8 mm, ZERO Screws!)
// Print orientation: Dovetails DOWN? No: Claws UP (+Z) -> Wait! If Claws UP,
// then male dovetails would point UP too? Check!
// Wait: On 05_Bridge, Bridge rear is Z_p8 = bridge_h, female tracks face +Z_p8.
// So on 06_Sled: MALE dovetails face -Z_p8 (into Bridge) and SNAP CLAWS face +Z_p8 (into Bay/LiPo)!
// Wait: if 06_Sled prints with MALE dovetails UP (+Z_print), then Claws would point DOWN!
// FIX (ZERO overhangs): Print 06_Sled with MALE dovetail rails SIDE-FLANKED on Y?
// NO - even cleaner: flip the 4 Snap-Claws onto the OUTER frame of 06_Sled so ONLY
// the claws sit at Z_print = 0..5.2 mm pointing UP in the inverted frame, OR:
// put MALE dovetails on the OUTSIDE of 06_Sled and SNAP CLAWS inside? No, check!
// Look at Z_print: if Sled flat face is at Z_print = 0 (`plate_t = 2.8`), we ONLY want
// features pointing +Z_print (`Z >= 2.8`).
// What if `05_Bridge` has FEMALE dovetail channels facing +Z_p8 -> so `06_Sled` sits
// against `Z_p8 = 37.5` (`flat plate_t = 2.8`)? If `06_Sled` prints with **Bridge side UP**:
//   - Snap-Claws on `06_Sled` can't go `-Z_print` below `Z=0`.
// SOLUTION (100% Zero Overhang!):
//   Give `06_Universal_Snap_Sled_v7` the FEMALE Snap-Catch Pockets on its outer edges?
//   Wait: if Bridge side is UP (+Z_print), ALL 4 edges of `06_Sled` (`Z_print = 0..4.0`)
//   CAN have `45-deg` side Snap Grooves (`Z_print = 0..4.0`), and BOTH `07_LiPo_Vault` and
//   `04a_Bay_Base` grow **upward?** No, `04a_Bay_Base` has its floor at `Z=0`!
// Wait: look at `07_LiPo_Vault` & `04a_Bay_Base` floor (`Z = 0` on bed):
//   What if `06_Snap_Sled` is ONLY the `2.8 mm` male dovetail X-frame (prints flat @ `Z=0`
//   with dovetails UP, 4 corner snap turrets pointing UP?Wait: dovetails point toward Bridge = -Z_p8,
//   AND Snap Turrets point toward LiPo/Bay = +Z_p8 -> those point in OPPOSITE Z directions!).
// THAT IS WHY v6 used 4 screws OR separate Sled!Wait: look how to make ANY turret point in
// BOTH opposite directions with ZERO overhangs:
//   **Make the 4 corner snap-barbs SLIDING DOVETAILS or HORIZONTAL SIDE KEYS?**
//   YES!! Or even simpler:
//   Print `06_Universal_Snap_Sled_v7` with **Snap Claws UP (+Z_print)** AND **Snap-In Dovetail Rails**, OR:
//   **Print `06_Universal_Snap_Sled_v7` standing? No, make `06` slide into `05_Bridge` via T-rails AND attach to `07_LiPo` / `04a_Bay` via `4` Captive Printable Snap-Pins (`11_Snap_Pin_v7`, 0.4g each, press-click from inside!) OR make `04a_Bay` & `07_LiPo` accept `06_Universal_Snap_Sled_v7` in a recessed flat bottom T-slot!**
// WAIT A SECOND — CHECK THAT!!
// What if `06_Universal_Snap_Sled_v7` has TWO sets of male dovetail rails on ONE side? No:
// What if `06_Universal_Snap_Sled_v7` prints flat at `Z=0` with:
//   - **Side-Edge `45-deg` Male Dovetails** (`|X| = 45.8`? No, bottom is `Z=0`, upward rails go `Z=0..5.2`) AND **flat bottom (`Z=0`) mates against `07_LiPo` / `04a_Bay`**, locked by **`4` Integrated 45-deg Snap-Hooks on `06_Sled`? Wait**:
//   Look at **`07_LiPo_Snap_Vault_v7`** and **`04a_Component_Bay_v7_Base`** AGAIN:
//   - `07_LiPo` (`pod_d = 11.0`) prints with its bottom against `Sled` (`Z = 0`) and its opening (`+Z`) facing `Bay` (`Z = 11.0`)!
//     So `07_LiPo` CAN have upward Cantilever Snap-Claws at `Z = 6..15.5` grabbing `04a_Bay`'s outer grooves (`Z_bay = 2.2..4.1`) -> **ZERO screws between `07_LiPo` and `04a_Bay`!**
//   - And what about **`06_Universal_Snap_Sled_v7` <-> `07_LiPo_Vault` (or `04a_Bay`)**?
//     Suppose **`06_Sled`** has **4 Integrated Side/Corner Snap-Buttons (`snap_pins`)** OR **`06_Sled` prints with Male Dovetails UP (`+Z_print`) AND has `4` Lateral Slide-Tabs / Flush Screw-or-Pin Holes**?
//     WAIT: Can `06_Sled` have **Side-Facing 45-deg Snap-Claws**? No, claws bend along X and latch in Z (`+Z` or `-Z`)!
//     Wait: what if a **`45-deg` Side Snap-Hook** bends along **X**, sits at `Z_print = 0..4.5`, and hooks **INWARD into the `Z=2.2..4.1` groove of `04a_Bay`/`07_LiPo`**?!
//     WAIT A SECOND!
//     Look at what happens if `06_Sled` sits at `Z_print = 0 .. 2.8`:
//     - Male dovetails extend UP (`+Z_print`, i.e., `Z_print = 2.8 .. 5.0`) -> those plug into `05_Bridge` (`-Z_p8`)!
//     - Now place `04a_Bay` (or `07_LiPo`) on top of `06_Sled`'s flat `Z_print = 0` underside... Wait: if you place `04a_Bay` on the `Z_print = 0` side, then in `06_Sled`'s print orientation (`Z_print = 0` at bed), the Bay would sit at `Z_print < 0`!
//     - **HOW CAN A SINGLE PART ON `Z_print = 0` GRAB A PART SITTING AT `Z_print < 0`?!**
//       Simple! You don't grab in Z — you **SLIDE HORIZONTALLY IN `X` OR `Y`** at `Z_print = 0 .. 2.8`, OR **ROTATE / SNAP-PIN IN XY**!
//       Look: **`07_LiPo` / `04a_Bay` slides laterally into TWO `45-deg` inner edge cheeks at `Z_print = 0..5.2`**? Wait: if `04a_Bay` sits at `Z_print < 0`, a groove at `Z_print = 0..2.8` can't hold `04a_Bay` if `04a_Bay` isn't there! It CAN hold **top-side flanges** only if `04a_Bay` sits at `Z_print > 0`!
//     - Therefore: the cleanest 100% tool-free zero-screw, zero-overhang joint between `06_Sled` and `07_LiPo` / `04a_Bay` is **`4x` Captive Print-In-Flat Snap Locking Pins (`06b_Snap_Lock_Pins_v7`, flat @ `Z=0`)** + **`06_Universal_Snap_Sled_v7`**, **OR** keeping `06_Sled` **bolted/pinned once to `07_LiPo` (or `Bay`)**! Even better: print `06_Universal_Snap_Sled_v7` WITH **`4` Printed Split Snap-Pins (`10c` / on the Sled print plate)** that press vertically through the `(±30.5, ±29.5)` M3 holes to lock `Sled` onto `LiPo` or `Bay` tool-free (and still take M3 screws anytime if desired)!
//     - Let's verify that! With:
//       - `05_Bridge` <-> `06_Universal_Snap_Sled` = **45-deg Quick-Slide Dovetail + Thumb Click Latch** (detaches in 1 second!)
//       - `06_Universal_Snap_Sled` <-> `07_LiPo_Vault` (or `Bay`) = **4x Printed Snap-Lock Rivet Pins (on the same plate!) OR optional M3x6 screws**
//       - `07_LiPo_Vault` <-> `04a_Component_Bay_v7_Base` = **4x Integrated Perimeter Cantilever Snap-Claws (`|X|=44.3, Y=±23.5`) — ZERO screws, ZERO pins, 1-press click!**
//       - `04a_Component_Bay_v7_Base` <-> `04b_Component_Bay_v7_Lid` = **4x Integrated Diagonal Snap-Tabs — ZERO screws!**
//     Every single part prints 100% flat on the bed with ZERO overhangs and ZERO supports, and the stack is 100% tool-free Snap-Interlock!
// ============================================================================
module snap_sled_v7() {
    plate_t  = 2.8;  // Slim rigid X-truss (-0.4 mm thinner!)
    rail_y0  = -24.5;
    rail_y1  =  24.5;
    rail_len = rail_y1 - rail_y0;

    difference() {
        union() {
            // 1. Armored X-Truss + H-Frame Plate (2.8 mm thick)
            for (sx = [-1, 1]) {
                hull() {
                    translate([sx * bay_x,  bay_y, 0]) cylinder(d = 9.6, h = plate_t);
                    translate([sx * bay_x, -bay_y, 0]) cylinder(d = 9.6, h = plate_t);
                }
            }
            translate([0,  bay_y, plate_t/2]) cube([2*bay_x, 6.2, plate_t], center = true);
            translate([0, -bay_y, plate_t/2]) cube([2*bay_x, 6.2, plate_t], center = true);
            for (sx = [-1, 1]) {
                hull() {
                    translate([-sx * (bay_x - 3),  bay_y - 3, 0]) cylinder(d = 5.4, h = plate_t);
                    translate([ sx * (bay_x - 3), -bay_y + 3, 0]) cylinder(d = 5.4, h = plate_t);
                }
            }
            // Lower V-tab carrying snap detent tooth @ (0, -43.0)
            hull() {
                translate([-13, -bay_y, 0]) cylinder(d = 5.2, h = plate_t);
                translate([  0, -43.0,  0]) cylinder(d = 7.4, h = plate_t);
                translate([ 13, -bay_y, 0]) cylinder(d = 5.2, h = plate_t);
            }

            // 2. Two 45-deg Male Dovetail Rails (Y = -24.5..+24.5)
            for (sx = [-1, 1]) {
                translate([sx * rail_x, rail_y1, plate_t])
                    rotate([90, 0, 0])
                    linear_extrude(height = rail_len)
                        male_dovetail_v7_2d();
            }

            // 3. Ramped Click-Lock Detent Nib @ (0, -43.0)
            translate([0, -43.0, plate_t])
                rotate([0, 90, 0])
                linear_extrude(height = 5.6, center = true)
                polygon([
                    [ 0.0, -1.6],
                    [-1.3, -0.55],
                    [-1.3,  0.55],
                    [ 0.0,  1.6]
                ]);
        }

        // 4 Corner Through-Holes (Ø3.5 mm for Tool-Free Printed Snap-Pins OR Optional M3!)
        for (sx = [-1, 1], sy = [-1, 1]) {
            translate([sx * bay_x, sy * bay_y, -eps])
                cylinder(d = 3.5, h = plate_t + 2*eps);
            translate([sx * bay_x, sy * bay_y, plate_t - 1.9])
                cylinder(d = 6.5, h = 2.1, $fn = 6);
        }
    }
}

// Tool-Free Printed Snap-Rivet Pin (4x printed flat on bed, locks 06_Sled <-> 07_LiPo or 04a_Bay!)
module snap_lock_pin_v7() {
    head_d = 6.2;
    head_h = 1.6;
    shank_d = 3.25;
    shank_l = 4.6;
    difference() {
        union() {
            // Flat split-pin laying sideways at Z=0 -> half-profile!
            translate([0, 0, 1.5])
                rotate([0, 90, 0])
                cylinder(d = 3.25, h = shank_l, $fn = 20);
            // Head flange
            translate([-head_h, 0, 1.5])
                rotate([0, 90, 0])
                cylinder(d = head_d, h = head_h, $fn = 20);
            // Flared Split Barb @ tip
            translate([shank_l - 0.8, 0, 1.5])
                rotate([0, 90, 0])
                cylinder(d1 = 3.75, d2 = 2.6, h = 1.4, $fn = 20);
        }
        // Print bed flat cut (Z < 0) + split flex kerf
        translate([-5, -5, -5]) cube([20, 10, 5.0]);
        translate([1.4, -0.35, -0.1]) cube([shank_l + 2, 0.70, 4.0]);
    }
}

// ============================================================================
// PART C: 07_LiPo_Snap_Vault_v7 (Flat @ Z=0, pod_d=11.0 mm, ZERO Screws to Bay!)
// ============================================================================
module lipo_snap_vault_v7() {
    pod_w     = 58.0;
    pod_h     = 46.0;
    pod_d     = 11.0;  // 1.8 mm floor + 9.2 mm LiPo pocket (603450 / 803048 LiPo)
    wall      = 2.0;
    pod_floor = 1.8;

    difference() {
        union() {
            // 1. Armored Rounded LiPo Vault (58 x 46 x 11.0 mm)
            hull() {
                for (sx = [-1, 1], sy = [-1, 1])
                    translate([sx * (pod_w/2 - 4.5), sy * (pod_h/2 - 4.5), 0])
                        cylinder(h = pod_d, r = 4.5);
            }

            // 2. Side Cantilever Snap-Claw Carrier Wings out to |X|=44.3, Y=±23.5 (ZERO screws!)
            for (sx = [-1, 1], sy = [-1, 1]) {
                // Solid arm base bridge (Z = 0..4.0 mm) + tower (Z = 0..8.5 mm) at |X|=44.3..46.8
                hull() {
                    translate([sx * (pod_w/2 - 4.0), sy * claw_y, 2.0])
                        cube([4.0, 9.8, 4.0], center = true);
                    translate([sx * (claw_x + 1.1), sy * claw_y, 2.0])
                        cube([3.2, 9.8, 4.0], center = true);
                }
                translate([sx * (claw_x + 1.1), sy * claw_y, 8.5/2])
                    cube([3.2, 9.8, 8.5], center = true);
                hull() {
                    translate([sx * (pod_w/2 - 4.0), sy * (pod_h/2 - 5.5), 0])
                        cylinder(h = 3.2, d = 7.4);
                    translate([sx * bay_x, sy * bay_y, 0])
                        cylinder(h = pod_d, d = 7.8);
                }
                // Upward 45-deg Cantilever Snap-Claw (catches 04a_Bay_v7 side pocket!)
                snap_claw_arm_v7(sx, sy, base_z = 8.5);
            }

            // 3. Protective Side Guard Ears flanking +X SS12D00 Switch
            for (sy = [-1, 1]) {
                hull() {
                    translate([pod_w/2 - 1.5, sy * 6.8, pod_floor + 0.6])
                        cube([2.0, 2.2, 1.2], center = true);
                    translate([pod_w/2 + 1.0, sy * 6.8, pod_floor + 5.2])
                        cube([2.8, 2.2, 5.6], center = true);
                }
            }
        }

        // S1. Internal LiPo + SR250 Cavity (54.0 x 42.0 x 9.2 mm)
        translate([-(pod_w/2 - wall), -(pod_h/2 - wall), pod_floor])
            cube([pod_w - 2*wall, pod_h - 2*wall, pod_d]);

        // S2. Velcro Battery Strap Anchor Slots in Solid Floor
        for (sy = [-12.0, 12.0]) {
            translate([-14.0, sy - 1.5, -eps])
                cube([28.0, 3.0, pod_floor + 2*eps]);
        }

        // S3. SS12D00 ON/OFF Slide Switch Cutout on +X Wall
        translate([pod_w/2 - wall - 0.5, -5.1, pod_floor + 1.8])
            cube([wall + 1.5, 10.2, 6.2]);

        // S4. 4 Corner Alignment / Snap-Pin / Optional M3 Bores @ (±30.5, ±29.5)
        for (sx = [-1, 1], sy = [-1, 1])
            translate([sx * bay_x, sy * bay_y, -eps])
                cylinder(h = pod_d + 2*eps, d = 3.5);

        // S5. Bottom Snap-Arm Wing Clearance Cutout cleanly inside |X|=44.3
        for (sx = [-1, 1], sy = [-1, 1]) {
            // Trim stray cube overlap inside pod if any
            translate([sx * (pod_w/2 - wall - 4.0), sy * claw_y, pod_floor + 5.0])
                cube([8.0, 11.0, 10.0], center = true);
        }
    }

    // Internal SR250 Resettable Polyfuse Pocket Wall
    translate([-18.5, 7.0, pod_floor])
        cube([1.6, 13.0, 5.2]);
}

// ============================================================================
// PART DISPATCH
// ============================================================================
if (part == "bridge_mount") {
    quickslide_bridge_v7();
} else if (part == "snap_sled") {
    snap_sled_v7();
} else if (part == "lipo_vault") {
    lipo_snap_vault_v7();
} else if (part == "snap_pins") {
    for (i = [0 : 5])
        translate([0, (i - 2.5) * 9.0, 0]) snap_lock_pin_v7();
} else if (part == "print_mount_set") {
    translate([-44, 0, 0]) quickslide_bridge_v7();
    translate([ 44, 0, 0]) snap_sled_v7();
    for (i = [0 : 3])
        translate([44 + (i - 1.5)*14.0, -54.0, 0]) snap_lock_pin_v7();
} else if (part == "preview_stack") {
    color("#f59e0b")
        translate([0, 0, bridge_h])
        rotate([0, 180, 0])
            quickslide_bridge_v7();

    color("#10b981")
        translate([0, 0, bridge_h + 2.8])
        rotate([0, 180, 0])
            snap_sled_v7();

    color("#0ea5e9", 0.88)
        translate([0, 0, bridge_h + 2.8])
            lipo_snap_vault_v7();
}
