// Copyright (c) 2026 Gioele Rolando (@Gioele-Rolando)
// NeuroLink BCI v7.0 | Licensed under CC BY-NC-SA 4.0
// https://github.com/Gioele-Rolando/NeuroLink-BCI

// ============================================================================
// 10_Ultracortex_Cable_Clip_and_Stabilizer_v7_0.scad
// NeuroLink BCI v7.0 - Strut 4-Wire Clips & Octabolt Scalp Comfort Stabilizers
//
// Two field-essential pieces matched to real Ultracortex M4 STL dimensions:
//   - Part A (10a_Ultracortex_Strut_Cable_Clip_v7.stl):
//       * C-jaw matched to Ultracortex M4 strut pocket (6.80 x 6.00 mm inside jaw,
//         4.90 mm chamfered snap mouth, 7.2 mm grip length along frame).
//       * Low-profile top 4-wire lock-comb (4x Ø1.75 mm slots @ 2.60 mm pitch)
//         holding 30 AWG silicone active electrode leads firmly against frame.
//       * Prints flat on side with ZERO supports.
//
//   - Part B (10b_Stabilizer_Comfort_Tip_v7.stl):
//       * Designed for Gioele's 4 extra threaded Octabolts used ONLY as smooth
//         head-immobilizing stabilizers (Front, Rear, Left, Right).
//       * Reuses exact Ø11.15 mm barrel, Ø13.10 mm snap bead, and 16.00 mm
//         cruciform keys (w/ 45-deg self-supporting under-chamfer!) so it locks
//         positively inside M4_Hardware_09_Octabolt.STL without wobbling.
//       * Terminates in a wide Ø16.4 mm, low-pressure anatomical scalp comfort
//         cushion with sweat-relief grooves (prints flat @ Z=0, ZERO supports).
//
//   - "travel_pack": Arranges 12x Strut Cable Clips + 6x Comfort Stabilizer Tips
//                    on one clean Bambu Lab A1 build plate (includes spares!).
// ============================================================================

part = "travel_pack"; // "cable_clip" | "comfort_tip" | "travel_pack" | "preview"

$fn = 36;
eps = 0.05;

// ============================================================================
// PART A: 10a_Ultracortex_Strut_Cable_Clip_v7
// ============================================================================
module strut_cable_clip_v7() {
    clip_len = 7.2;
    jaw_w    = 6.80;  // Matched to OpenBCI M4_Wire_Clip inner pocket (~6.67 mm)
    jaw_h    = 5.95;  // Matched to OpenBCI M4 strut height (~5.90 mm)
    jaw_t    = 2.10;
    comb_w   = 13.4;
    comb_h   = 3.70;

    rotate([90, 0, 0])
    difference() {
        union() {
            // Flexible C-jaw clamping Ultracortex strut
            translate([0, 0, (jaw_h + jaw_t)/2])
                cube([jaw_w + 2*jaw_t, clip_len, jaw_h + jaw_t], center = true);
            // Low-profile 4-wire silicone comb
            translate([0, 0, jaw_h + jaw_t + comb_h/2 - 0.35])
                cube([comb_w, clip_len, comb_h], center = true);
        }
        // Strut inner cavity
        translate([0, 0, jaw_h/2 + 0.05])
            cube([jaw_w, clip_len + 1.0, jaw_h + 0.15], center = true);
        // Chamfered 4.95 mm bottom snap-on throat
        translate([0, 0, -0.2])
            cube([4.95, clip_len + 1.0, 2.2], center = true);
        for (sx = [-1, 1]) {
            translate([sx * 2.8, 0, 0.2])
                rotate([0, sx * 35, 0])
                cube([2.2, clip_len + 1.0, 2.2], center = true);
        }
        // 4 parallel semi-closed 30 AWG wire channels (Ø1.75 mm w/ 1.15 mm push-in slot)
        for (i = [0 : 3]) {
            cx = -3.90 + i * 2.60;
            translate([cx, 0, jaw_h + jaw_t + 1.45])
                rotate([90, 0, 0])
                    cylinder(d = 1.75, h = clip_len + 1.0, center = true, $fn = 20);
            translate([cx, 0, jaw_h + jaw_t + 2.65])
                cube([1.15, clip_len + 1.0, 1.9], center = true);
        }
    }
}

// ============================================================================
// PART B: 10b_Stabilizer_Comfort_Tip_v7 (Zero supports!)
// ============================================================================
module stabilizer_comfort_tip_v7() {
    pad_d    = 16.4;
    pad_h    = 2.6;
    barrel_d = 11.15;
    snap_od  = 13.10;
    wing_w   = 16.00;

    difference() {
        union() {
            // 1. Wide Smooth Scalp Comfort Dome (beveled bottom perimeter @ Z=0..pad_h)
            cylinder(h = 1.1, d1 = pad_d - 2.0, d2 = pad_d);
            translate([0, 0, 1.1])
                cylinder(h = pad_h - 1.1, d = pad_d);
            // Tapered load-distribution cone -> barrel_d (45-deg self-supporting)
            translate([0, 0, pad_h])
                cylinder(h = 2.6, d1 = pad_d - 0.8, d2 = barrel_d);

            // 2. Octabolt Barrel & Neck (Z = 5.2 .. 9.8 mm)
            translate([0, 0, 5.2])
                cylinder(h = 4.6, d1 = barrel_d, d2 = 10.80);

            // 3. Positive Snap Bulge + Self-Supporting Anti-Rotation Cruciform Wings
            translate([0, 0, 9.8]) {
                cylinder(h = 2.1, d1 = 10.80, d2 = snap_od);
                translate([0, 0, 2.1])
                    cylinder(h = 1.4, d1 = snap_od, d2 = 11.24);
                translate([0, 0, 3.5])
                    cylinder(h = 2.8, d1 = 11.24, d2 = 8.40);

                // Cruciform anti-rotation wings w/ 45-deg bottom lead ramp (ZERO overhangs!)
                for (ang = [0, 90]) {
                    rotate([0, 0, ang]) {
                        hull() {
                            translate([-(barrel_d - 0.8)/2, -1.35, -1.6])
                                cube([barrel_d - 0.8, 2.70, 0.6]);
                            translate([-wing_w/2, -1.35, 0.4])
                                cube([wing_w, 2.70, 5.2]);
                        }
                    }
                }
            }
        }

        // Hollow internal weight-relief & slight compliant cushion bore (leaves 1.8 mm smooth scalp pad!)
        translate([0, 0, 1.8])
            cylinder(h = 16.0, d = 6.2, $fn = 24);

        // Micro sweat/air cross-grooves on scalp pad (0.65 mm deep, rounded feel)
        for (ang = [0, 90]) {
            rotate([0, 0, ang])
                translate([0, 0, 0.30])
                cube([pad_d + 1.0, 0.9, 0.65], center = true);
        }

        // Keyway relief notches on snap bead so wings flex gently into Octabolt
        for (a = [45, 135, 225, 315]) {
            rotate([0, 0, a])
                translate([snap_od/2 - 0.55, -0.75, 9.5])
                cube([2.0, 1.5, 6.8]);
        }
    }
}

// ============================================================================
// PART DISPATCH
// ============================================================================
if (part == "cable_clip") {
    translate([0, 0, 7.2/2]) strut_cable_clip_v7();
} else if (part == "comfort_tip") {
    stabilizer_comfort_tip_v7();
} else if (part == "travel_pack") {
    // 12x Ultracortex Strut Cable Clips (2 rows of 6)
    for (row = [0 : 1], col = [0 : 5]) {
        translate([-40.0 + col * 16.0, 20.0 + row * 18.0, 7.2/2])
            strut_cable_clip_v7();
    }
    // 6x Octabolt Comfort Stabilizer Tips (4 needed + 2 travel spares!)
    for (col = [0 : 5]) {
        translate([-47.5 + col * 19.0, -14.0, 0])
            stabilizer_comfort_tip_v7();
    }
} else if (part == "preview") {
    color("#f97316") translate([-18, 0, 7.2/2]) strut_cable_clip_v7();
    color("#10b981") translate([ 18, 0, 0])     stabilizer_comfort_tip_v7();
}
