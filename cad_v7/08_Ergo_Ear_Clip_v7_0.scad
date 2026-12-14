// Copyright (c) 2026 Gioele Rolando (@Gioele-Rolando)
// NeuroLink BCI v7.0 | Licensed under CC BY-NC-SA 4.0
// https://github.com/Gioele-Rolando/NeuroLink-BCI

// ============================================================================
// 08_Ergo_Ear_Clip_v7_0.scad
// NeuroLink BCI v7.0 - 1-Piece Compliant Reverse-Pinch Earlobe Reference Clip
// Print settings (Bambu Lab A1): 0.16 mm layer, Arachne, 4 walls, Supports OFF.
// ============================================================================

part = "pair_a1_a2"; // "single" | "pair_a1_a2" | "preview"

$fn = 36;
eps = 0.05;

clip_h = 8.4;

module single_ear_clip_v7(label = "A1") {
    difference() {
        union() {
            for (sy = [-1, 1]) {
                mirror([0, sy < 0 ? 1 : 0, 0]) {
                    hull() {
                        translate([ 6.0, 2.35, 0]) cylinder(d = 2.5, h = clip_h);
                        translate([13.2, 3.00, 0]) cylinder(d = 3.8, h = clip_h);
                        translate([15.2, 5.20, 0]) cylinder(d = 3.6, h = clip_h);
                        translate([ 7.0, 4.90, 0]) cylinder(d = 2.6, h = clip_h);
                    }
                    hull() {
                        translate([ 6.0, 2.35, 0]) cylinder(d = 2.5, h = clip_h);
                        translate([-4.0, 3.80, 0]) cylinder(d = 2.8, h = clip_h);
                    }
                    hull() {
                        translate([ -4.0,  3.80, 0]) cylinder(d = 2.8, h = clip_h);
                        translate([-21.5, 10.20, 0]) cylinder(d = 3.4, h = clip_h);
                    }
                    hull() {
                        translate([-13.5,  7.80, 0]) cylinder(d = 3.2, h = clip_h);
                        translate([-22.0, 10.60, 0]) cylinder(d = 4.2, h = clip_h);
                    }
                }
            }

            hull() {
                translate([-6.0, 0, 0]) cylinder(d = 3.6, h = clip_h);
                translate([-4.5, 0, 0]) cylinder(d = 3.2, h = clip_h);
            }
            for (sy = [-1, 1]) {
                hull() {
                    translate([-5.8, sy * 0.6, 0]) cylinder(d = 0.90, h = clip_h);
                    translate([-2.5, sy * 3.4, 0]) cylinder(d = 0.95, h = clip_h);
                }
            }

            linear_extrude(height = clip_h, convexity = 6)
                difference() {
                    hull() {
                        translate([-21.8, 0]) circle(r = 12.4, $fn = 48);
                        for (sy = [-1, 1]) translate([-20.5, sy * 10.1]) circle(r = 2.0, $fn = 24);
                    }
                    translate([-21.8, 0]) circle(r = 10.6, $fn = 48);
                    translate([-21.4, -13.0]) square([14.0, 26.0]);
                }

            translate([0.0, -5.2, 0])
                cylinder(d = 4.2, h = clip_h);
        }

        for (sy = [-1, 1], px = [7.8, 12.6]) {
            translate([px, sy * 3.55, -eps])
                cylinder(d = 1.35, h = clip_h + 2*eps, $fn = 20);
        }

        for (sy = [-1, 1], px = [7.8, 12.6]) {
            translate([px, sy * 1.10, clip_h/2])
                cube([1.15, 0.95, clip_h + 1.0], center = true);
            translate([px, sy * 4.80, clip_h/2])
                cube([1.15, 1.10, clip_h + 1.0], center = true);
        }

        translate([0.0, -5.4, -eps])
            cylinder(d = 1.50, h = clip_h + 2*eps, $fn = 20);

        for (sy = [-1, 1], gx = [-16.0, -18.5, -21.0]) {
            translate([gx, sy * (9.6 + (-gx - 16.0)*0.32), clip_h/2])
                rotate([0, 0, sy * 18])
                cube([0.9, 1.2, clip_h + 1.0], center = true);
        }

        translate([-5.3, 0.0, clip_h - 0.50])
            linear_extrude(0.60)
                text(label, size = 2.1, halign = "center", valign = "center",
                     font = "Liberation Sans:style=Bold", $fn = 12);
    }
}

if (part == "single") {
    single_ear_clip_v7("A1");
} else if (part == "pair_a1_a2") {
    translate([0,  15.0, 0]) single_ear_clip_v7("A1");
    translate([0, -15.0, 0]) single_ear_clip_v7("A2");
} else if (part == "preview") {
    color("#ec4899") translate([0,  15.0, 0]) single_ear_clip_v7("A1");
    color("#f43f5e") translate([0, -15.0, 0]) single_ear_clip_v7("A2");
}
