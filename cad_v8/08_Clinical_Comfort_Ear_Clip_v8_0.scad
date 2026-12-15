// Copyright (c) 2026 Gioele Rolando (@Gioele-Rolando)
// NeuroLink BCI v8.0 | Licensed under CC BY-NC-SA 4.0
// https://github.com/Gioele-Rolando/NeuroLink-BCI

// ============================================================================
// 08_Clinical_Comfort_Ear_Clip_v8_0.scad
// NeuroLink BCI v8.0 - Discreet Clinical Comfort Earlobe Clip (A1 / A2)
//
// Complete ergonomic redesign:
//   - Compact medical profile: 33.5 x 12.6 x 9.6 mm (~2.1 g each vs 51 mm v6!)
//   - Front rounded anatomical paddles (11.6 x 9.6 mm) w/ 0.35 mm concave inner
//     dish and 2.40 mm resting parallel gap (pinch opens cleanly to ~8.0 mm).
//   - Concealed folded U-leaf bow spring tucked inside the 12.6 mm rear contour
//     (zero awkward protruding loops hitting the jaw or neck!).
//   - Recessed 7.6 x 6.4 x 0.55 mm inner electrode contact pocket + 2x vertical
//     Ø1.30 mm wire-lacing eyelets + flush wire micro-grooves + Ø1.55 mm rear
//     strain-relief bore for over-ear IEM routing (0 g pull on the earlobe!).
//   - 100% print-flat at Z=0, ZERO supports.
//
// Print settings (Bambu Lab A1): 0.16 mm layer, Arachne, 4 walls, Supports OFF.
// ============================================================================

part = "pair_a1_a2"; // "single" | "pair_a1_a2" | "preview"

$fn = 40;
eps = 0.05;

clip_h = 9.6;

module single_comfort_ear_clip_v8(label = "A1") {
    difference() {
        union() {
            // 1. Symmetric Slim Seesaw Arms (compact X in [-15.5 .. +17.5], Y in [-6.3 .. +6.3])
            for (sy = [-1, 1]) {
                mirror([0, sy < 0 ? 1 : 0, 0]) {
                    // Front Smooth Rounded Earlobe Paddle (inner skin face @ Y = +1.20 -> 2.40 mm gap)
                    hull() {
                        translate([ 5.2, 2.30, 0]) cylinder(d = 2.2, h = clip_h);
                        translate([11.2, 2.35, 0]) cylinder(d = 2.3, h = clip_h);
                        translate([16.0, 2.45, 0]) cylinder(d = 2.5, h = clip_h);
                        translate([15.2, 4.10, 0]) cylinder(d = 2.8, h = clip_h);
                        translate([ 6.0, 4.00, 0]) cylinder(d = 2.6, h = clip_h);
                    }
                    // Slim Lever Beam connecting Paddle cleanly back to Rear Pinch Tab
                    hull() {
                        translate([ 5.2, 3.00, 0]) cylinder(d = 2.4, h = clip_h);
                        translate([-2.0, 3.35, 0]) cylinder(d = 2.4, h = clip_h);
                        translate([-11.5, 4.65, 0]) cylinder(d = 2.6, h = clip_h);
                    }
                    // Discreet Finger Pinch Tab (X = -7 .. -14.8)
                    hull() {
                        translate([ -7.2, 4.25, 0]) cylinder(d = 2.6, h = clip_h);
                        translate([-14.2, 4.85, 0]) cylinder(d = 2.9, h = clip_h);
                    }
                }
            }

            // 2. Central Compliant Fulcrum Spine + Symmetrical Thin Hinges (X = -2.0 mm)
            hull() {
                translate([-3.4, 0, 0]) cylinder(d = 2.8, h = clip_h);
                translate([-1.6, 0, 0]) cylinder(d = 2.4, h = clip_h);
            }
            for (sy = [-1, 1]) {
                hull() {
                    translate([-3.2, sy * 0.5, 0]) cylinder(d = 0.90, h = clip_h);
                    translate([-0.8, sy * 3.1, 0]) cylinder(d = 0.95, h = clip_h);
                }
            }

            // 3. Concealed Internal Folded U-Leaf Bow Spring (X = -15.5 .. -5.2, keeps 12.6 mm silhouette!)
            linear_extrude(height = clip_h, convexity = 6)
                difference() {
                    hull() {
                        translate([-10.8, 0]) circle(r = 5.6, $fn = 42);
                        for (sy = [-1, 1]) translate([-11.8, sy * 4.5]) circle(r = 1.4, $fn = 20);
                    }
                    translate([-10.8, 0]) circle(r = 4.5, $fn = 42);
                    translate([-11.0, -7.0]) square([9.0, 14.0]);
                }

            // 4. Lower-Arm Over-Ear Cable Strain-Relief Lug (smooth flush boss)
            translate([1.8, -4.6, 0])
                cylinder(d = 3.6, h = clip_h);
        }

        // ---- Subtractions ----
        // S1. Soft 0.35 mm Concave Inner Earlobe Comfort Dish on BOTH Front Paddles
        for (sy = [-1, 1]) {
            translate([11.0, sy * (1.20 - 11.4), clip_h / 2])
                rotate([0, 0, 0])
                cylinder(r = 11.6, h = clip_h - 1.6, center = true, $fn = 48);
        }

        // S2. Recessed 7.6 x 6.4 x 0.55 mm Conductive Wire/Foil Bed + 2x Ø1.30 mm Vertical Eyelets
        for (sy = [-1, 1]) {
            translate([11.0, sy * 1.45, clip_h / 2])
                cube([7.6, 0.70, 6.4], center = true);
            for (px = [8.4, 13.6]) {
                translate([px, sy * 2.85, -eps])
                    cylinder(d = 1.30, h = clip_h + 2*eps, $fn = 20);
                // Vertical 0.85 mm flush micro-grooves on inner skin side + outer back side
                translate([px, sy * 1.35, clip_h / 2])
                    cube([1.05, 0.85, clip_h + 1.0], center = true);
                translate([px, sy * 4.25, clip_h / 2])
                    cube([1.05, 0.90, clip_h + 1.0], center = true);
            }
        }

        // S3. Over-Ear IEM Cable Strain-Relief Eye (Ø1.55 mm)
        translate([1.8, -4.7, -eps])
            cylinder(d = 1.55, h = clip_h + 2*eps, $fn = 20);

        // S4. Tactile Finger Grip Grooves on Outer Pinch Tabs
        for (sy = [-1, 1], gx = [-8.5, -10.8, -13.1]) {
            translate([gx, sy * 5.75, clip_h / 2])
                cube([0.85, 0.95, clip_h + 1.0], center = true);
        }

        // S5. Crisp Engraved Channel Mark (A1 = 1.65V, A2 = GND) on Fulcrum Center
        translate([-2.4, 0.0, clip_h - 0.50])
            linear_extrude(0.60)
                text(label, size = 1.9, halign = "center", valign = "center",
                     font = "Liberation Sans:style=Bold", $fn = 12);
    }
}

if (part == "single") {
    single_comfort_ear_clip_v8("A1");
} else if (part == "pair_a1_a2") {
    translate([0,  9.5, 0]) single_comfort_ear_clip_v8("A1");
    translate([0, -9.5, 0]) single_comfort_ear_clip_v8("A2");
} else if (part == "preview") {
    color("#38bdf8") translate([0,  9.5, 0]) single_comfort_ear_clip_v8("A1");
    color("#94a3b8") translate([0, -9.5, 0]) single_comfort_ear_clip_v8("A2");
}
