// Copyright (c) 2026 Gioele Rolando (@Gioele-Rolando)
// NeuroLink BCI v8.0 | Licensed under CC BY-NC-SA 4.0
// https://github.com/Gioele-Rolando/NeuroLink-BCI

// ============================================================================
// 09_NeuroBand_Biometric_Bracelet_v8_0.scad
// NeuroLink BCI v8.0 - Sleek Wearable PPG + NTC Wrist Bracelet ("NeuroBand")
//
// Designed specifically for the new modular biometric layout:
//   * Elegoo Water-Level GSR PCB is now worn separately on fingers/palm and
//     connects into the front (-Y) 3P GSR pass-through port!
//   * Wrist unit shrinks to an ultra-clean 39.0 x 36.0 x 11.4 mm smartwatch/
//     Whoop-style capsule + sculpted breathable Articulated Comfort Cuff wings!
//
//   - Part A (09a_NeuroBand_Skin_Saddle_v8.stl, flat split @ Z=0, wrist curve UP):
//       * Curved R=46 mm anatomical forearm/wrist saddle + 4 breathable micro-flutes.
//       * MAX30102 optical cradle (15.8 x 21.6 mm) + +0.85 mm light-blocking optical
//         dome (5.8 x 7.8 mm aperture) blocking ambient 50/100 Hz flicker.
//       * Thermally isolated Ø4.0 mm 10k NTC skin bead well spaced 14.5 mm away at
//         Y=+11.5 (with interior 1.5 mm air-moat trench + 10k divider resistor slot).
//       * Integrated swept 22 mm strap slots (22.6 x 3.2 mm).
//
//   - Part B (09b_NeuroBand_Crown_Bezel_v8.stl, flat faceted bezel @ Z=0):
//       * Faceted 45-deg crown squircle profile + status LED window.
//       * Rear (+Y, up forearm -> bay) flush 6P BIO Female Dupont port (15.90 mm).
//       * Front (-Y, toward fingers -> GSR pad) flush 3P GSR pass-through port (8.30 mm).
//       * 4 internal snap tabs interlocking tool-free with 09a.
//
//   - Part C (09c_NeuroBand_Articulated_Cuff_v8.stl, prints flat on side @ Z=0):
//       * Curved semi-rigid breathable strap wings hooking into the 22 mm lugs of 09a
//         and terminating in 22 mm semi-strap slots for elastic/Velcro wrap!
//
// Print settings (Bambu Lab A1): 0.20 mm (0.16 mm smooth bevels), Arachne, 3 walls, 0 supports.
// ============================================================================

part = "print_set"; // "saddle_v8" | "bezel_v8" | "cuff_v8" | "print_set" | "preview_assembled" | "preview_exploded"

$fn = 36;
eps = 0.05;

// -------- Compact Squircle Capsule Dimensions (39.0 x 36.0 x 11.4 mm) --------
cap_w   = 39.0;   // Across wrist (X in [-19.5, +19.5])
cap_l   = 36.0;   // Along forearm (Y in [-18.0, +18.0])
cap_r   = 8.5;    // Squircle corner radius
wall_t  = 2.0;

base_h  = 5.2;    // Split Z=0 -> wrist dome crest Z=5.2
bezel_h = 6.2;    // Bezel height (total ~11.4 mm slim wrist profile!)
top_t   = 1.6;
curve_r = 46.0;   // Ergonomic human wrist curvature

// -------- Internal Wrist Sensor Positions --------
max_w = 15.8; max_l = 21.6; max_y = -3.0;
ntc_y = +11.5;    // 14.5 mm away from MAX30102 LEDs so optics never warm skin NTC!

dup_6p_w  = 6 * 2.54 + 0.66; // 15.90 mm (+Y rear toward Component Bay BIO)
dup_3p_w  = 3 * 2.54 + 0.68; //  8.30 mm (-Y front toward external hand GSR pad)
dup_depth = 11.2;

module squircle_2d(w, l, r) {
    offset(r = r) square([w - 2*r, l - 2*r], center = true);
}

// ============================================================================
// PART A: 09a_NeuroBand_Skin_Saddle_v8 (Split @ Z=0, skin face UP +Z)
// ============================================================================
module neuroband_saddle_v8() {
    difference() {
        union() {
            // 1. Sleek Anatomical Wrist Squircle Body (R=46 mm curved skin surface)
            intersection() {
                linear_extrude(height = base_h + 2.0)
                    squircle_2d(cap_w, cap_l, cap_r);
                translate([0, 0, base_h - curve_r])
                    rotate([90, 0, 0])
                    cylinder(r = curve_r, h = cap_l + 4.0, center = true, $fn = 64);
            }

            // 2. Sculpted Integrated 22 mm Strap Lug Wings (±X flanks)
            for (sx = [-1, 1]) {
                hull() {
                    translate([sx * (cap_w/2 - 1.5), 0, 1.4])
                        cube([3.0, 26.8, 2.8], center = true);
                    translate([sx * (cap_w/2 + 4.6), 0, 0.9])
                        cube([2.6, 25.0, 1.8], center = true);
                }
            }

            // 3. MAX30102 Smooth Convex Optical Blackout Dome (+0.85 mm skin seal)
            translate([0, max_y, base_h - 0.8])
                hull() {
                    translate([0, 0, 0])   scale([1.1, 1.35, 1.0]) cylinder(d = 10.8, h = 0.6);
                    translate([0, 0, 1.1]) scale([1.0, 1.25, 1.0]) cylinder(d = 8.4,  h = 0.55);
                }
        }

        // S1. Curved Hollow Interior Chamber
        intersection() {
            translate([0, 0, -eps])
                linear_extrude(height = base_h)
                    offset(delta = -wall_t) squircle_2d(cap_w, cap_l, cap_r);
            translate([0, 0, base_h - curve_r])
                rotate([90, 0, 0])
                cylinder(r = curve_r - 1.6, h = cap_l + 4.0, center = true, $fn = 64);
        }

        // S2. MAX30102 PCB Pocket (15.8 x 21.6 mm) + Optical Window
        translate([0, max_y, 1.4])
            cube([max_w, max_l, 3.0], center = true);
        translate([0, max_y, 3.8])
            cube([5.8, 7.8, base_h + 6.0], center = true);

        // S3. Thermally Isolated 10k NTC Thermistor Bead Well (Ø4.0 mm @ Y=+11.5)
        translate([0, ntc_y, -eps])
            cylinder(d = 4.0, h = base_h + 2.0, $fn = 24);
        // Interior annular air-moat around NTC well + 10k divider resistor pocket
        translate([0, ntc_y, -eps])
            difference() {
                cylinder(d = 8.4, h = 2.2, $fn = 24);
                cylinder(d = 5.6, h = 2.6, $fn = 24);
            }

        // S4. Breathable Skin Micro-Flutes on Lateral Wrist Saddles
        for (sx = [-1, 1], sy = [-1, 1]) {
            translate([sx * 12.2, sy * 4.5, base_h - 1.6])
                rotate([0, 90, 0])
                cylinder(d = 1.4, h = 8.0, center = true, $fn = 16);
        }

        // S5. Left & Right 22 mm Strap / Cuff Attachment Slots (22.6 x 3.2 mm)
        for (sx = [-1, 1]) {
            translate([sx * (cap_w/2 + 2.2), 0, -eps])
                linear_extrude(height = base_h)
                    offset(r = 1.1) square([3.2 - 2.2, 22.6 - 2.2], center = true);
        }

        // S6. Lower Port Clearance Cuts (+Y 6P BIO & -Y 3P GSR)
        translate([0, cap_l/2 - wall_t/2, 0.9])
            cube([dup_6p_w, wall_t + 3.0, 2.0], center = true);
        translate([0, -(cap_l/2 - wall_t/2), 0.9])
            cube([dup_3p_w, wall_t + 3.0, 2.0], center = true);

        // S7. 4 Internal Snap-Latch Grooves for Crown Bezel
        for (sx = [-1, 1], sy = [-1, 1]) {
            translate([sx * (cap_w/2 - wall_t), sy * 8.0, 1.35])
                cube([1.5, 6.4, 1.4], center = true);
        }
    }

    // Internal Guide Frame for MAX30102 + 10k Divider Resistor Pocket
    translate([0, max_y, 0.9])
        difference() {
            cube([max_w + 2.0, max_l + 2.0, 1.8], center = true);
            cube([max_w, max_l, 2.2], center = true);
            translate([0,  max_l/2, 0]) cube([10.0, 3.0, 2.4], center = true);
            translate([0, -max_l/2, 0]) cube([ 8.0, 3.0, 2.4], center = true);
        }
}

// ============================================================================
// PART B: 09b_NeuroBand_Crown_Bezel_v8 (Faceted Top @ Z=0, 6P BIO + 3P GSR Ports!)
// Closed transform over Saddle Base: translate([0, 0, -bezel_h])
// ============================================================================
module neuroband_bezel_v8() {
    tab_h = 2.2;

    difference() {
        union() {
            // 1. Sleek 45-deg Chamfered Smartwatch Crown Shell (Z = 0..1.4 bevel -> Z = 1.4..bezel_h)
            hull() {
                linear_extrude(height = 0.4)
                    offset(delta = -1.2) squircle_2d(cap_w, cap_l, cap_r);
                translate([0, 0, 1.3])
                    linear_extrude(height = 0.4)
                    squircle_2d(cap_w, cap_l, cap_r);
            }
            translate([0, 0, 1.4])
                linear_extrude(height = bezel_h - 1.4)
                difference() {
                    squircle_2d(cap_w, cap_l, cap_r);
                    offset(delta = -wall_t) squircle_2d(cap_w, cap_l, cap_r);
                }

            // 2. Solid Top Crown Plate (Z = 0..top_t)
            linear_extrude(height = top_t)
                offset(delta = -0.2) squircle_2d(cap_w, cap_l, cap_r);

            // 3. Rear (+Y -> Helmet) Flush 6P Female Dupont BIO Port (depth 11.2 mm)
            for (sx = [-1, 1]) {
                translate([sx * (dup_6p_w/2 + 0.8), cap_l/2 - wall_t - (dup_depth - wall_t)/2, (bezel_h + 1.4)/2])
                    cube([1.6, dup_depth - wall_t + 0.2, bezel_h - 1.4], center = true);
            }
            translate([0, cap_l/2 - wall_t - (dup_depth - wall_t)/2, 2.8])
                cube([dup_6p_w + 3.0, dup_depth - wall_t + 0.2, 1.1], center = true);
            translate([0, cap_l/2 - dup_depth - 0.65, 4.4])
                cube([dup_6p_w + 3.0, 1.3, 3.2], center = true);

            // 4. Front (-Y -> Hand GSR Pad) Flush 3P GSR Pass-Through Dupont Port
            for (sx = [-1, 1]) {
                translate([sx * (dup_3p_w/2 + 0.8), -(cap_l/2 - wall_t - (dup_depth - wall_t)/2), (bezel_h + 1.4)/2])
                    cube([1.6, dup_depth - wall_t + 0.2, bezel_h - 1.4], center = true);
            }
            translate([0, -(cap_l/2 - wall_t - (dup_depth - wall_t)/2), 2.8])
                cube([dup_3p_w + 3.0, dup_depth - wall_t + 0.2, 1.1], center = true);
            translate([0, -(cap_l/2 - dup_depth - 0.65), 4.4])
                cube([dup_3p_w + 3.0, 1.3, 3.2], center = true);

            // 5. 4 Flexible Cantilever Snap Tabs interlocking with Saddle Base
            for (sx = [-1, 1], sy = [-1, 1]) {
                translate([sx * (cap_w/2 - wall_t - 0.85), sy * 8.0, bezel_h - 1.0]) {
                    translate([0, 0, (tab_h + 1.0)/2])
                        cube([1.0, 5.8, tab_h + 1.0], center = true);
                    mirror([sx < 0 ? 1 : 0, 0, 0])
                    translate([0, 0, tab_h - 0.4])
                        rotate([90, 0, 0])
                        linear_extrude(height = 5.4, center = true)
                        polygon([
                            [0.45, -1.0],
                            [1.10, -0.3],
                            [1.10,  0.3],
                            [0.45,  1.0]
                        ]);
                }
            }
        }

        // S1. Flush 6P BIO Rear Cutout (+Y)
        translate([0, cap_l/2 - wall_t/2, 4.7])
            cube([dup_6p_w, wall_t + 3.0, 2.9], center = true);

        // S2. Flush 3P GSR Front Pass-Through Cutout (-Y)
        translate([0, -(cap_l/2 - wall_t/2), 4.7])
            cube([dup_3p_w, wall_t + 3.0, 2.9], center = true);

        // S3. Status Pulse LED Pinhole (centered top)
        translate([0, -2.5, -eps])
            cylinder(d = 2.0, h = top_t + 2*eps, $fn = 18);

        // S4. Crisp 0.50 mm Faceted Wrist Branding & Port Markings
        mirror([1, 0, 0]) {
            translate([0, 4.2, -eps])
                linear_extrude(0.50)
                    text("NEUROLINK", size = 3.2, halign = "center", valign = "center",
                         font = "Liberation Sans:style=Bold", $fn = 12);
            translate([0, 0.4, -eps])
                linear_extrude(0.50)
                    text("BAND v8.0  PPG-NTC", size = 1.75, halign = "center", valign = "center",
                         font = "Liberation Sans:style=Bold", $fn = 12);
            translate([0, 14.8, -eps])
                linear_extrude(0.50)
                    text("6P BIO", size = 1.65, halign = "center", valign = "center",
                         font = "Liberation Sans:style=Bold", $fn = 12);
            translate([0, -14.8, -eps])
                linear_extrude(0.50)
                    text("3P GSR", size = 1.65, halign = "center", valign = "center",
                         font = "Liberation Sans:style=Bold", $fn = 12);
        }
    }
}

// ============================================================================
// PART C: 09c_NeuroBand_Articulated_Cuff_v8 (Curved Semi-Rigid Comfort Wings)
// Curved arc along forearm radius R=32 mm, prints flat on side edge @ Z=0!
// ============================================================================
module single_cuff_wing_v8() {
    r_arm = 32.0;
    wing_t = 2.2;
    wing_w = 21.8; // Fits snugly through 22.6 mm NeuroBand lugs!
    arc_deg = 52;

    // Print on edge (wing_w becomes Z=0..21.8 -> 0 supports!)
    difference() {
        union() {
            // Swept breathable cuff arc (angle 0..52 deg around wrist curve)
            linear_extrude(height = wing_w, convexity = 6)
                difference() {
                    intersection() {
                        difference() {
                            circle(r = r_arm + wing_t, $fn = 64);
                            circle(r = r_arm, $fn = 64);
                        }
                        polygon([
                            [0, 0],
                            [55, 0],
                            [55 * cos(arc_deg), 55 * sin(arc_deg)]
                        ]);
                    }
                }
            // Lug hook anchor nose @ angle=0 deg (2.6 mm thick -> threads cleanly through 3.2 mm saddle slot + 3.8 mm T-stop!)
            translate([r_arm + wing_t/2, -1.2, wing_w/2])
                cube([2.6, 4.4, wing_w], center = true);
            translate([r_arm + wing_t/2 + 0.5, -3.2, wing_w/2])
                cube([3.8, 1.6, wing_w], center = true);
            // Bottom semi-strap loop bar @ angle=arc_deg
            rotate([0, 0, arc_deg])
                translate([r_arm + wing_t + 1.2, 0, wing_w/2])
                cube([4.4, 3.6, wing_w], center = true);
        }

        // Stadium ventilation windows across cuff arc
        for (a = [16, 33]) {
            rotate([0, 0, a])
                translate([r_arm + wing_t/2, 0, wing_w/2])
                rotate([0, 90, 0])
                linear_extrude(height = wing_t + 3.0, center = true)
                offset(r = 1.6) square([8.0, 5.2], center = true);
        }

        // Bottom 22 x 3.2 mm strap slot
        rotate([0, 0, arc_deg])
            translate([r_arm + wing_t + 1.4, 0, wing_w/2])
            cube([2.2, 5.0, wing_w - 4.4], center = true);
    }
}

module preview_neuroband_sensors() {
    translate([0, max_y, 1.4]) {
        color("#dc2626") cube([15.0, 20.5, 1.4], center = true);
        color("#0f172a") translate([0, 0, 1.0]) cube([3.4, 5.6, 0.9], center = true);
    }
    color("#111827") translate([0, ntc_y, 3.2]) sphere(d = 3.0, $fn = 18);
    color("#18181b") translate([0,  cap_l/2 - dup_depth/2, -1.5]) cube([15.4, dup_depth, 2.54], center = true);
    color("#18181b") translate([0, -(cap_l/2 - dup_depth/2), -1.5]) cube([7.8, dup_depth, 2.54], center = true);
}

if (part == "saddle_v8") {
    neuroband_saddle_v8();
} else if (part == "bezel_v8") {
    neuroband_bezel_v8();
} else if (part == "cuff_v8") {
    translate([-30, -8, 0]) single_cuff_wing_v8();
    translate([ 30, -8, 0]) mirror([1, 0, 0]) single_cuff_wing_v8();
} else if (part == "print_set") {
    translate([-24,  18, 0]) neuroband_saddle_v8();
    translate([ 24,  18, 0]) neuroband_bezel_v8();
    translate([-44, -36, 0]) single_cuff_wing_v8();
    translate([ 44, -36, 0]) mirror([1, 0, 0]) single_cuff_wing_v8();
} else if (part == "preview_assembled") {
    color("#1e293b") neuroband_saddle_v8();
    preview_neuroband_sensors();
    color("#0284c7", 0.78) translate([0, 0, -bezel_h]) neuroband_bezel_v8();
} else if (part == "preview_exploded") {
    color("#1e293b") translate([0, 0, 10.0]) neuroband_saddle_v8();
    preview_neuroband_sensors();
    color("#0284c7", 0.80) translate([0, 0, -(bezel_h + 12.0)]) neuroband_bezel_v8();
}
