// Copyright (c) 2026 Gioele Rolando (@Gioele-Rolando)
// NeuroLink BCI v7.0 | Licensed under CC BY-NC-SA 4.0
// https://github.com/Gioele-Rolando/NeuroLink-BCI

// ============================================================================
// 09_Biometric_Watch_Bay_v7_0.scad
// NeuroLink BCI v7.0 - Ergonomic Smartwatch / Forearm Biometric Bay
//
// Houses ALL THREE user biometric sensors inside a slim curved watch pod
// (68.0 x 41.0 x 15.0 mm assembled) with 22 mm semi-strap slots & flush 6P BIO port:
//   1. MAX30102 PPG/SpO2 Breakout (21.6 x 15.8 mm) LED-down into optical aperture
//   2. 10k NTC Thermistor Bead (Ø4.2 mm isolated well, 16.5 mm forward)
//   3. Elegoo Water Level Sensor (62.0 x 20.0 x 1.6 mm GSR) w/ 39.0 x 16.4 mm window
//   4. Flush Rear 6P Female Dupont 'BIO' Port (+Y end toward helmet, depth 13.5 mm)
//   5. 22 mm Wrist Semi-Strap Lugs (22.6 x 3.4 mm)
// Print settings (Bambu Lab A1): 0.20 mm, Arachne, 3 walls, 20% Gyroid, 0 supports.
// ============================================================================

part = "print_both"; // "saddle_base" | "top_bezel" | "print_both" | "preview_assembled" | "preview_exploded"

$fn = 32;
eps = 0.05;

pod_w   = 41.0;
pod_l   = 68.0;
pod_r   = 6.5;
wall_t  = 2.0;

base_h  = 6.6;
bezel_h = 8.4;
top_t   = 1.6;
curve_r = 72.0;

max_w = 15.8; max_l = 21.6; max_y = -6.0;
ntc_y = -22.5;
gsr_w = 21.2; gsr_l = 63.2; gsr_y = -0.2;
gsr_win_w = 16.4; gsr_win_l = 39.0; gsr_win_y = 9.8;

dup_6p_w  = 6 * 2.54 + 0.66; // 15.90 mm
dup_depth = 13.5;

module watch_2d(w, l, r) {
    offset(r = r) square([w - 2*r, l - 2*r], center = true);
}

module watch_saddle_base_v7() {
    difference() {
        union() {
            intersection() {
                linear_extrude(height = base_h + 2.0)
                    watch_2d(pod_w, pod_l, pod_r);
                translate([0, 0, base_h - curve_r])
                    rotate([90, 0, 0])
                    cylinder(r = curve_r, h = pod_l + 4.0, center = true, $fn = 64);
            }

            for (sx = [-1, 1]) {
                hull() {
                    translate([sx * (pod_w/2 - 1.2), 0, 1.4])
                        cube([2.4, 28.0, 2.8], center = true);
                    translate([sx * (pod_w/2 + 4.8), 0, 1.1])
                        cube([3.0, 26.0, 2.2], center = true);
                }
            }

            translate([0, max_y, base_h - 0.8])
                hull() {
                    translate([0, 0, 0])   scale([1.1, 1.35, 1.0]) cylinder(d = 10.6, h = 0.6);
                    translate([0, 0, 1.1]) scale([1.0, 1.25, 1.0]) cylinder(d = 8.4,  h = 0.5);
                }
        }

        intersection() {
            translate([0, 0, -eps])
                linear_extrude(height = base_h)
                    offset(delta = -wall_t) watch_2d(pod_w, pod_l, pod_r);
            translate([0, 0, base_h - curve_r])
                rotate([90, 0, 0])
                cylinder(r = curve_r - 1.6, h = pod_l + 4.0, center = true, $fn = 64);
        }

        translate([0, max_y, 2.4 - eps])
            cube([max_w, max_l, 4.8], center = true);
        translate([0, max_y, 4.0])
            cube([5.8, 7.8, base_h + 6.0], center = true);

        translate([0, ntc_y, -eps])
            cylinder(d = 4.2, h = base_h + 2.0, $fn = 24);
        translate([0, ntc_y, -eps])
            difference() {
                cylinder(d = 9.0, h = 2.6, $fn = 24);
                cylinder(d = 6.2, h = 3.0, $fn = 24);
            }

        for (sx = [-1, 1]) {
            translate([sx * (pod_w/2 + 2.5), 0, -eps])
                linear_extrude(height = base_h)
                    offset(r = 1.2) square([3.4 - 2.4, 22.6 - 2.4], center = true);
        }

        translate([0, pod_l/2 - wall_t/2, 1.0])
            cube([dup_6p_w, wall_t + 3.0, 2.4], center = true);

        for (sx = [-1, 1], sy = [-1, 1]) {
            translate([sx * (pod_w/2 - wall_t), sy * 18.0, 1.55])
                cube([1.6, 7.6, 1.5], center = true);
        }
    }

    translate([0, max_y, 1.0])
        difference() {
            cube([max_w + 2.2, max_l + 2.2, 2.0], center = true);
            cube([max_w, max_l, 2.4], center = true);
            translate([0, max_l/2, 0]) cube([10.0, 3.0, 2.6], center = true);
        }
}

module watch_top_bezel_v7() {
    tab_h = 2.4;

    difference() {
        union() {
            linear_extrude(height = bezel_h)
                difference() {
                    watch_2d(pod_w, pod_l, pod_r);
                    offset(delta = -wall_t) watch_2d(pod_w, pod_l, pod_r);
                }

            linear_extrude(height = top_t)
                watch_2d(pod_w, pod_l, pod_r);

            translate([0, gsr_y, top_t + 1.0])
                difference() {
                    cube([gsr_w + 2.4, gsr_l + 2.4, 2.2], center = true);
                    cube([gsr_w, gsr_l, 2.6], center = true);
                }

            for (sx = [-1, 1]) {
                translate([sx * (dup_6p_w/2 + 0.9), pod_l/2 - wall_t - (dup_depth - wall_t)/2, (8.4 + 1.5)/2])
                    cube([1.8, dup_depth - wall_t + 0.2, 8.4 - 1.5], center = true);
            }
            translate([0, pod_l/2 - wall_t - (dup_depth - wall_t)/2, 4.6])
                cube([dup_6p_w + 3.2, dup_depth - wall_t + 0.2, 1.2], center = true);
            translate([0, pod_l/2 - dup_depth - 0.7, 6.2])
                cube([dup_6p_w + 3.2, 1.4, 4.4], center = true);

            for (sx = [-1, 1], sy = [-1, 1]) {
                translate([sx * (pod_w/2 - wall_t - 0.9), sy * 18.0, bezel_h - 1.2]) {
                    translate([0, 0, (tab_h + 1.2)/2])
                        cube([1.0, 6.8, tab_h + 1.2], center = true);
                    mirror([sx < 0 ? 1 : 0, 0, 0])
                    translate([0, 0, tab_h - 0.4])
                        rotate([90, 0, 0])
                        linear_extrude(height = 6.2, center = true)
                        polygon([
                            [0.45, -1.1],
                            [1.15, -0.3],
                            [1.15,  0.3],
                            [0.45,  1.1]
                        ]);
                }
            }
        }

        translate([0, gsr_win_y, -eps])
            linear_extrude(height = top_t + 0.6)
                offset(r = 1.2) square([gsr_win_w - 2.4, gsr_win_l - 2.4], center = true);

        translate([0, pod_l/2 - wall_t/2, 6.7])
            cube([dup_6p_w, wall_t + 3.0, 3.2], center = true);

        translate([0, -20.0, -eps])
            cylinder(d = 2.4, h = top_t + 2*eps, $fn = 18);

        translate([0, -pod_l/2, bezel_h])
            cube([7.5, 2.4, 1.4], center = true);

        mirror([1, 0, 0]) {
            translate([0, -23.5, -eps])
                linear_extrude(0.50)
                    text("NEUROLINK BIO", size = 2.8, halign = "center", valign = "center",
                         font = "Liberation Sans:style=Bold", $fn = 12);
            translate([0, -28.0, -eps])
                linear_extrude(0.50)
                    text("PPG - GSR - NTC", size = 2.0, halign = "center", valign = "center",
                         font = "Liberation Sans:style=Bold", $fn = 12);
            translate([0, 31.4, -eps])
                linear_extrude(0.50)
                    text("6P BIO", size = 1.9, halign = "center", valign = "center",
                         font = "Liberation Sans:style=Bold", $fn = 12);
        }
    }
}

module preview_watch_sensors() {
    translate([0, max_y, 1.8]) {
        color("#dc2626") cube([15.0, 20.5, 1.4], center = true);
        color("#0f172a") translate([0, 0, 1.1]) cube([3.4, 5.6, 1.0], center = true);
    }
    color("#111827") translate([0, ntc_y, 3.8]) sphere(d = 3.2, $fn = 18);
    translate([0, gsr_y, -(bezel_h - 2.4)]) {
        color("#b91c1c") cube([20.0, 62.0, 1.6], center = true);
        color("#eab308")
        for (ix = [-6.0 : 2.0 : 6.0])
            translate([ix, 10.0, -0.9]) cube([0.9, 38.0, 0.3], center = true);
    }
    color("#18181b") translate([0, pod_l/2 - dup_depth/2, -1.7]) cube([15.4, dup_depth, 2.54], center = true);
}

if (part == "saddle_base") {
    watch_saddle_base_v7();
} else if (part == "top_bezel") {
    watch_top_bezel_v7();
} else if (part == "print_both") {
    translate([-25.0, 0, 0]) watch_saddle_base_v7();
    translate([ 25.0, 0, 0]) watch_top_bezel_v7();
} else if (part == "preview_assembled") {
    color("#1e293b") watch_saddle_base_v7();
    preview_watch_sensors();
    color("#0284c7", 0.72) translate([0, 0, -bezel_h]) watch_top_bezel_v7();
} else if (part == "preview_exploded") {
    color("#1e293b") translate([0, 0, 12.0]) watch_saddle_base_v7();
    preview_watch_sensors();
    color("#0284c7", 0.78) translate([0, 0, -(bezel_h + 14.0)]) watch_top_bezel_v7();
}
