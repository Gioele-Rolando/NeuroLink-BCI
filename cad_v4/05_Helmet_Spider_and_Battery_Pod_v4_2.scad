// Copyright (c) 2026 Gioele Rolando (@Gioele-Rolando)
// NeuroLink BCI v4.2 | Licensed under CC BY-NC-SA 4.0
// https://github.com/Gioele-Rolando/NeuroLink-BCI

// ============================================================================
// 05_Helmet_Spider_and_Battery_Pod_v4_2.scad
// NeuroLink Ultracortex Mark IV - Lightweight Helmet Spider Mount + Future LiPo Pod
//
// Part A: 05_Helmet_Spider_Mount.stl (~4-6 g PLA)
//   - Adapts OpenBCI Ultracortex Mark IV Plane 8 rear bosses:
//       (±24.25, +24.5) & (±17.625, -24.5)  [48.50 / 35.25 / 49.00 mm]
//     directly to the 4 free corner M3 holes of Component Bay v4.2:
//       (±30.50, ±29.50) [61.00 x 59.00 mm]
//   - Includes 3.5 mm integral standoffs on outer M3 corners so M3 nuts/screws
//     never collide with the helmet Plane 8 strut underneath.
//
// Part B: 06_Future_LiPo_Pod_Base.stl (optional add-on sled, ~8-10 g PLA)
//   - Shares the exact (±30.50, ±29.50) M3 sandwich pattern to mount UNDER
//     Component Bay v4.2 when going completely wireless:
//       * Cavity for 3.7V LiPo 803048 / 603450 (52 x 36 x 9.5 mm)
//       * Slot for SR250 resettable polyfuse + SS12D00 right-side slide switch
//       * Top exit aligned directly under Component Bay v4.2 slot @ [-5.5, -10.5]
// ============================================================================

part = "spider_mount"; // "spider_mount" | "lipo_pod" | "preview_stack"

$fn = 32;

// OpenBCI Ultracortex M4 Medium Plane 8 Bosses (local Plane 8 XY)
p8_top_x = 24.25;
p8_bot_x = 17.625;
p8_y     = 24.50;

// Component Bay v4.2 Free Corner M3 Coords (offset -14 mm in Y so top of Bay clears POz Cap!)
bay_x  = 30.50;
bay_y  = 29.50;
bay_cy = -14.00;

module spider_mount() {
    arm_w = 5.4;
    plate_t = 2.6;
    standoff_h = 3.5;

    difference() {
        union() {
            // Diagonal X-ribs joining inner Plane 8 frame to outer Bay M3 ears
            for (sx = [-1, 1], sy = [-1, 1]) {
                px = sx * (sy > 0 ? p8_top_x : p8_bot_x);
                py = sy * p8_y;
                bx = sx * bay_x;
                by = bay_cy + sy * bay_y;

                // Plane 8 -> Bay corner arm
                hull() {
                    translate([px, py, 0]) cylinder(h=plate_t, d=7.6);
                    translate([bx, by, 0]) cylinder(h=plate_t, d=7.8);
                }
                // Central diagonal brace toward hub [0, 0]
                hull() {
                    translate([0, bay_cy/2, 0]) cylinder(h=plate_t, d=10.5);
                    translate([px, py, 0]) cylinder(h=plate_t, d=arm_w);
                }
                // Raised M3 standoff on outer Bay corner (3.5 mm above plate_t)
                translate([bx, by, 0])
                    cylinder(h=plate_t + standoff_h, d=7.2);
            }

            // Slim perimeter truss linking Plane 8 trapezoid + outer top/bottom bars
            hull() {
                translate([-p8_top_x, p8_y, 0]) cylinder(h=plate_t, d=arm_w);
                translate([ p8_top_x, p8_y, 0]) cylinder(h=plate_t, d=arm_w);
            }
            hull() {
                translate([-p8_bot_x, -p8_y, 0]) cylinder(h=plate_t, d=arm_w);
                translate([ p8_bot_x, -p8_y, 0]) cylinder(h=plate_t, d=arm_w);
            }
        }

        // Plane 8 M3 countersunk/clearance holes (Ø3.4 mm + Ø6.2 mm screw head seat)
        for (sx = [-1, 1], sy = [-1, 1]) {
            px = sx * (sy > 0 ? p8_top_x : p8_bot_x);
            py = sy * p8_y;
            translate([px, py, -0.2]) cylinder(h=plate_t + 0.5, d=3.4);
            translate([px, py, 1.4]) cylinder(h=plate_t, d=6.2);
        }

        // Component Bay Corner M3 holes (Ø3.4 mm + M3 hex nut trap under base)
        for (sx = [-1, 1], sy = [-1, 1]) {
            bx = sx * bay_x;
            by = bay_cy + sy * bay_y;
            translate([bx, by, -0.2]) cylinder(h=plate_t + standoff_h + 0.5, d=3.4);
            translate([bx, by, -0.1]) cylinder(h=2.2, d=6.4, $fn=6);
        }

        // Center weight relief hole
        translate([0, bay_cy/2, -0.2]) cylinder(h=plate_t + 0.5, d=6.5, $fn=6);
    }
}

module lipo_pod_base() {
    pod_w = 56.0;
    pod_h = 44.0;
    pod_d = 11.2; // accommodates 8.5-9.5 mm LiPo cell + foam tape + 1.2 mm floor
    wall      = 1.4;
    pod_floor = 1.2;

    difference() {
        union() {
            // Central LiPo shell (56 x 44 x 11.2 mm)
            hull() {
                for (sx = [-1, 1], sy = [-1, 1])
                    translate([sx*(pod_w/2 - 4), sy*(pod_h/2 - 4), 0])
                        cylinder(h=pod_d, r=4.0);
            }

            // 4 Wing arms reaching out to Component Bay M3 sandwich bolts (±30.5, ±29.5)
            for (sx = [-1, 1], sy = [-1, 1]) {
                hull() {
                    translate([sx*(pod_w/2 - 5), sy*(pod_h/2 - 5), 0]) cylinder(h=3.2, d=7.4);
                    translate([sx*bay_x, sy*bay_y, 0]) cylinder(h=pod_d, d=7.4);
                }
                // Full height M3 spacer sleeve matching Component Bay corner
                translate([sx*bay_x, sy*bay_y, 0])
                    cylinder(h=pod_d, d=7.4);
            }
        }

        // LiPo + SR250 PPTC internal cavity
        translate([-(pod_w/2 - wall), -(pod_h/2 - wall), pod_floor])
            cube([pod_w - 2*wall, pod_h - 2*wall, pod_d]);

        // Bottom hex weight relief vents
        for (ix = [-1, 0, 1], iy = [-1, 0, 1])
            translate([ix*13.0, iy*11.0, -0.2])
                cylinder(h=pod_floor + 0.4, d=8.2, $fn=6);

        // Side slide switch SS12D00 cutout on +X wall (body ~9 x 4.5 mm + toggle travel)
        translate([pod_w/2 - wall - 0.5, -5.0, pod_floor + 2.0])
            cube([wall + 1.0, 10.0, 6.2]);

        // M3 mounting holes for SS12D00 bezel screws (optional) + 4 Corner M3 sandwich holes
        for (sx = [-1, 1], sy = [-1, 1])
            translate([sx*bay_x, sy*bay_y, -0.2])
                cylinder(h=pod_d + 0.5, d=3.4);
    }

    // Internal SR250 Polyfuse pocket divider at upper-left inside cavity
    translate([-18.0, 8.0, pod_floor])
        cube([1.2, 12.0, 4.5]);
}

if (part == "spider_mount") {
    spider_mount();
} else if (part == "lipo_pod") {
    lipo_pod_base();
} else if (part == "preview_stack") {
    color("#f59e0b") spider_mount();
    color("#38bdf8", 0.85) translate([0, bay_cy, 6.1]) lipo_pod_base();
}
