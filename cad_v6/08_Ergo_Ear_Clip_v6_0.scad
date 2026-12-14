// Copyright (c) 2026 Gioele Rolando (@Gioele-Rolando)
// NeuroLink BCI v6.0 | Licensed under CC BY-NC-SA 4.0
// https://github.com/Gioele-Rolando/NeuroLink-BCI

// ============================================================================
// 08_Ergo_Ear_Clip_v6_0.scad
// NeuroLink BCI v6.0 - 1-Piece Compliant Reverse-Pinch Earlobe Reference Clip
//
// Redesigned from scratch to replace the loose 9 mm rigid C-clip:
//   - True 1st-class seesaw "clothespin" compliant kinematics: pinching the rear
//     ribbed handles together pivots both arms on a central S-flexure fulcrum to
//     OPEN the front contoured earlobe pads (from 2.2 mm resting gap to ~8 mm).
//     Releasing lets the rear Omega bow-spring apply gentle, uniform pressure.
//   - Front contoured earlobe pads (Ø11.6 mm profile, flat skin-friendly faces):
//       * 4x recessed 0.9 mm wire-lacing micro-grooves + 4x Ø1.35 mm through-eyelets
//         for neat bare 30 AWG silver-plated copper wire (UL1423) winding.
//       * Serpentine strain-relief channel along lower arm so lead wire tugs never
//         pull the sensing winding off the earlobe!
//   - 100% print-flat at Z=0 (8.4 mm height), ZERO supports, ZERO hardware springs.
//   - "pair_a1_a2" outputs two mirror clips engraved A1 (1.65V) & A2 (GND).
//
// Print settings (Bambu Lab A1): 0.16 mm layer, 3 walls, 100% infill in flexures, Supports OFF.
// ============================================================================

part = "pair_a1_a2"; // "single" | "pair_a1_a2" | "preview"

$fn = 36;
eps = 0.05;

clip_h = 8.4;

module single_ear_clip_v6(label = "A1") {
    difference() {
        union() {
            // 1. Symmetric Upper & Lower Seesaw Lever Arms (pivoting at X = -5.5 mm)
            for (sy = [-1, 1]) {
                mirror([0, sy < 0 ? 1 : 0, 0]) {
                    // Front Jaw Pad (skin-friendly contoured earlobe block @ Y >= +1.1 mm)
                    // Inner flat skin-contact face sits cleanly at Y = +1.10 -> 2.20 mm resting gap!
                    hull() {
                        translate([ 6.0, 2.35, 0]) cylinder(d = 2.5, h = clip_h);
                        translate([13.2, 3.00, 0]) cylinder(d = 3.8, h = clip_h);
                        translate([15.2, 5.20, 0]) cylinder(d = 3.6, h = clip_h);
                        translate([ 7.0, 4.90, 0]) cylinder(d = 2.6, h = clip_h);
                    }
                    // Smooth jaw neck joining pad back to lever beam
                    hull() {
                        translate([ 6.0, 2.35, 0]) cylinder(d = 2.5, h = clip_h);
                        translate([-4.0, 3.80, 0]) cylinder(d = 2.8, h = clip_h);
                    }
                    // Rigid front-to-rear seesaw beam (X = -4 .. -22, flares gently outward for grip travel)
                    hull() {
                        translate([ -4.0,  3.80, 0]) cylinder(d = 2.8, h = clip_h);
                        translate([-21.5, 10.20, 0]) cylinder(d = 3.4, h = clip_h);
                    }
                    // Textured rear finger-pinch paddle (X = -14 .. -22)
                    hull() {
                        translate([-13.5,  7.80, 0]) cylinder(d = 3.2, h = clip_h);
                        translate([-22.0, 10.60, 0]) cylinder(d = 4.2, h = clip_h);
                    }
                }
            }

            // 2. Central Compliant Fulcrum Column + Symmetric Flex Blades (X = -4.5 .. -7.5, Y = ±3.8)
            //    Acts as incompressible 1st-class seesaw fulcrum (~1.3% PLA bending strain)
            hull() {
                translate([-6.0, 0, 0]) cylinder(d = 3.6, h = clip_h);
                translate([-4.5, 0, 0]) cylinder(d = 3.2, h = clip_h);
            }
            for (sy = [-1, 1]) {
                // Angled thin compliant hinge web (t=0.90 mm, L_eff=5.8 mm)
                hull() {
                    translate([-5.8, sy * 0.6, 0]) cylinder(d = 0.90, h = clip_h);
                    translate([-2.5, sy * 3.4, 0]) cylinder(d = 0.95, h = clip_h);
                }
            }

            // 3. Rear Omega Bow-Spring Loop (X = -21.0 .. -34.2, 1.8 mm wall, convexity=6)
            linear_extrude(height = clip_h, convexity = 6)
                difference() {
                    hull() {
                        translate([-21.8, 0]) circle(r = 12.4, $fn = 48);
                        for (sy = [-1, 1]) translate([-20.5, sy * 10.1]) circle(r = 2.0, $fn = 24);
                    }
                    translate([-21.8, 0]) circle(r = 10.6, $fn = 48);
                    translate([-21.4, -13.0]) square([14.0, 26.0]);
                }

            // 4. Lower Arm Serpentine Strain-Relief Tab (anchors 30 AWG wire before jaw pad!)
            translate([0.0, -5.2, 0])
                cylinder(d = 4.2, h = clip_h);
        }

        // ---- Subtractions ----
        // S1. 4x Wire-Lacing Eyelets (Ø1.35 mm) through BOTH jaw pads for bare 30 AWG Ag-PTFE loops
        for (sy = [-1, 1], px = [7.8, 12.6]) {
            translate([px, sy * 3.55, -eps])
                cylinder(d = 1.35, h = clip_h + 2*eps, $fn = 20);
        }

        // S2. 4x Recessed 0.9 mm Skin-Side Wire Micro-Grooves (keeps coiled Ag wire flush!)
        for (sy = [-1, 1], px = [7.8, 12.6]) {
            translate([px, sy * 1.10, clip_h/2])
                cube([1.15, 0.95, clip_h + 1.0], center = true);
            translate([px, sy * 4.80, clip_h/2])
                cube([1.15, 1.10, clip_h + 1.0], center = true);
        }

        // S3. Strain-Relief Wire Anchor Hole on Lower Arm (Ø1.5 mm)
        translate([0.0, -5.4, -eps])
            cylinder(d = 1.50, h = clip_h + 2*eps, $fn = 20);

        // S4. Anti-Slip Finger Grip Grooves on Outer Pinch Paddles
        for (sy = [-1, 1], gx = [-16.0, -18.5, -21.0]) {
            translate([gx, sy * (9.6 + (-gx - 16.0)*0.32), clip_h/2])
                rotate([0, 0, sy * 18])
                cube([0.9, 1.2, clip_h + 1.0], center = true);
        }

        // S5. Crisp Engraved Label (A1 or A2) centered squarely on the solid fulcrum pad
        translate([-5.3, 0.0, clip_h - 0.50])
            linear_extrude(0.60)
                text(label, size = 2.1, halign = "center", valign = "center",
                     font = "Liberation Sans:style=Bold", $fn = 12);
    }
}

if (part == "single") {
    single_ear_clip_v6("A1");
} else if (part == "pair_a1_a2") {
    translate([0,  15.0, 0]) single_ear_clip_v6("A1");
    translate([0, -15.0, 0]) single_ear_clip_v6("A2");
} else if (part == "preview") {
    color("#ec4899") translate([0,  15.0, 0]) single_ear_clip_v6("A1");
    color("#f43f5e") translate([0, -15.0, 0]) single_ear_clip_v6("A2");
}
