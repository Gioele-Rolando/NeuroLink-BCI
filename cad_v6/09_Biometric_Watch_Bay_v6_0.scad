// Copyright (c) 2026 Gioele Rolando (@Gioele-Rolando)
// NeuroLink BCI v6.0 | Licensed under CC BY-NC-SA 4.0
// https://github.com/Gioele-Rolando/NeuroLink-BCI

// ============================================================================
// 09_Biometric_Watch_Bay_v6_0.scad
// NeuroLink BCI v6.0 - Ergonomic Smartwatch / Forearm Biometric Bay
//
// Houses ALL THREE user biometric sensors inside a slim curved watch pod
// (68.0 x 41.0 x 14.6 mm assembled) with 22 mm semi-strap slots & flush 6P BIO port:
//
//   1. MAX30102 PPG/SpO2 Breakout (21.6 x 15.8 mm universal pocket):
//        - Mounted LED-down into the smooth R=40 mm curved anatomical wrist dome
//          (+0.8 mm gentle optical protrusion, 7.6 x 5.6 mm optical aperture,
//          opaque rim blocks ambient stray light for clean PPG / SpO2).
//   2. 10k NTC Thermistor Bead (Ø3.0 mm) + 10k Divider Resistor Channel:
//        - Thermally isolated Ø4.2 mm skin-contact micro-well on wrist dome,
//          spaced 16.5 mm forward from MAX30102 LEDs so optics never warm NTC!
//   3. Elegoo Water Level Sensor Module as GSR (62.0 x 20.0 x 1.6 mm red PCB):
//        - Seated flush under Top Bezel with 39.0 x 16.4 mm exposed Gold-Trace
//          touch window on top (touch 2 fingers!), while electronics/solder joints
//          stay sealed inside the forward protective hood.
//   4. Flush Rear 6P Female Dupont 'BIO' Port (+Y end toward helmet, depth 13.5 mm):
//        - Exact v6 pinout: 1:+3.3V | 2:GND | 3:SDA | 4:SCL | 5:GSR(GPIO1) | 6:NTC(GPIO2)
//        - Self-supporting 45-deg drop-in gusseted shelf + rear anti-push stop rib.
//   5. 22 mm Wrist Semi-Strap Lugs (Left & Right ±X curved loops, 22.6 x 3.4 mm):
//        - Integrated smooth curved strap tunnels on the R=40 mm wrist contour.
//
// BOTH parts print 100% FLAT with ZERO supports on Bambu Lab A1:
//   - 09a_Biometric_Watch_Saddle_Base: flat split-plane at Z=0, curved wrist saddle UP (+Z)
//   - 09b_Biometric_Watch_Top_Bezel:   flat watch face down at Z=0, snap tabs UP (+Z)
// ============================================================================

part = "print_both"; // "saddle_base" | "top_bezel" | "print_both" | "preview_assembled" | "preview_exploded"

$fn = 32;
eps = 0.05;

// -------- Watch Case Envelope --------
pod_w   = 41.0;   // Across wrist (X in [-20.5, +20.5])
pod_l   = 68.0;   // Along forearm (Y in [-34.0, +34.0], +Y = rear up arm toward helmet)
pod_r   = 6.5;    // Corner fillet radius
wall_t  = 2.0;    // Rugged wearable walls

base_h  = 6.6;    // Saddle base height (split-plane Z=0 -> wrist dome crest Z=6.6)
bezel_h = 8.4;    // Top bezel shell height (total assembled ~15.0 mm at crest)
top_t   = 1.6;    // Solid watch crystal / bezel plate

// Anatomical Wrist Saddle Curvature across X (gentle ergonomic forearm hug)
curve_r = 72.0;

// -------- Internal Sensors --------
// 1. MAX30102 optical cradle (centered at X=0, Y=-6.0)
max_w = 15.8; max_l = 21.6; max_y = -6.0;
// 2. NTC 10k thermistor micro-well (16.5 mm forward of MAX30102 -> Y=-22.5)
ntc_y = -22.5;
// 3. Elegoo GSR PCB (20.0 x 62.0 x 1.6 mm -> shifted Y=0.0, electronics at -Y, gold traces at +Y)
gsr_w = 21.2; gsr_l = 63.2; gsr_y = -0.2;
// Exposed gold GSR trace window (39.0 x 16.4 mm over Y=+1.0..+29.0? Centered at Y=+10.0)
gsr_win_w = 16.4; gsr_win_l = 39.0; gsr_win_y = 9.8;

// 4. Flush 6P Female Dupont BIO Port (+Y rear wall, inward 13.5 mm)
dup_6p_w  = 6 * 2.54 + 0.66; // 15.90 mm
dup_depth = 13.5;

// ============================================================================
// 2D / 3D HELPERS
// ============================================================================
module watch_2d(w, l, r) {
    offset(r = r) square([w - 2*r, l - 2*r], center = true);
}

// ============================================================================
// PART A: 09a_Biometric_Watch_Saddle_Base (Split-plane @ Z=0, wrist saddle UP!)
// Note: Flat split-plane sits on print bed (Z=0), wrist skin surface faces +Z
// so curved surface + optical dome print smoothly upward with ZERO overhangs!
// ============================================================================
module watch_saddle_base_v6() {
    difference() {
        union() {
            // 1. Main Watch Body w/ Gentle Curved Wrist Crown across X (+Z outer skin face)
            //    Built by intersecting a rounded watch prism w/ a large horizontal cylinder!
            intersection() {
                linear_extrude(height = base_h + 2.0)
                    watch_2d(pod_w, pod_l, pod_r);

                // Cylindrical wrist crown across X (crest at X=0 is Z=base_h=6.2, edges drop ~2.2 mm)
                // Actually for comfort against wrist: center of watch stays slightly PROUD (+0.6mm)
                // while outer wrist edges curve AWAY cleanly (-Z toward wrist bone)!
                translate([0, 0, base_h - curve_r])
                    rotate([90, 0, 0])
                    cylinder(r = curve_r, h = pod_l + 4.0, center = true, $fn = 64);
            }

            // 2. Integrated Left & Right 22 mm Semi-Strap Lugs (±X flanks, tapered 45-deg self-supporting!)
            for (sx = [-1, 1]) {
                hull() {
                    translate([sx * (pod_w/2 - 1.2), 0, 1.4])
                        cube([2.4, 28.0, 2.8], center = true);
                    translate([sx * (pod_w/2 + 4.8), 0, 1.1])
                        cube([3.0, 26.0, 2.2], center = true);
                }
            }

            // 3. Smooth MAX30102 Convex Optical Dome (+0.8 mm gentle skin seal @ Y=-6.0)
            translate([0, max_y, base_h - 0.8])
                hull() {
                    translate([0, 0, 0])    scale([1.1, 1.35, 1.0]) cylinder(d = 10.6, h = 0.6);
                    translate([0, 0, 1.1])  scale([1.0, 1.25, 1.0]) cylinder(d = 8.4,  h = 0.5);
                }
        }

        // ---- Subtractions ----
        // S1. Curved Hollow Interior Chamber (tracks wrist cylinder minus 1.6 mm wall -> zero puncture!)
        intersection() {
            translate([0, 0, -eps])
                linear_extrude(height = base_h)
                    offset(delta = -wall_t) watch_2d(pod_w, pod_l, pod_r);
            translate([0, 0, base_h - curve_r])
                rotate([90, 0, 0])
                cylinder(r = curve_r - 1.6, h = pod_l + 4.0, center = true, $fn = 64);
        }

        // S2. MAX30102 PCB Recessed Pocket (21.6 x 15.8 mm @ Z=0..4.8 mm, leaves 1.4 mm window wall)
        translate([0, max_y, 2.4 - eps])
            cube([max_w, max_l, 4.8], center = true);

        // S3. MAX30102 PPG/SpO2 Optical Skin Aperture (5.8 x 7.8 mm punching completely through Z=7.4 dome!)
        translate([0, max_y, 4.0])
            cube([5.8, 7.8, base_h + 6.0], center = true);

        // S4. Thermally Isolated NTC 10k Thermistor Micro-Well (Ø4.2 mm through wrist crest)
        translate([0, ntc_y, -eps])
            cylinder(d = 4.2, h = base_h + 2.0, $fn = 24);
        // Thermal isolation air-moat groove on interior side around NTC
        translate([0, ntc_y, -eps])
            difference() {
                cylinder(d = 9.0, h = 2.6, $fn = 24);
                cylinder(d = 6.2, h = 3.0, $fn = 24);
            }

        // S5. Left & Right 22 mm Semi-Strap Threaded Slots (22.6 x 3.4 mm rounded slots!)
        //     Oriented cleanly along Z (vertical thru lug) so ZERO supports & strap slides smoothly!
        for (sx = [-1, 1]) {
            translate([sx * (pod_w/2 + 2.5), 0, -eps])
                linear_extrude(height = base_h)
                    offset(r = 1.2) square([3.4 - 2.4, 22.6 - 2.4], center = true);
        }

        // S6. Rear Flush 6P BIO Dupont Clearance Cutout (+Y wall @ Y=+34, lower half in Base)
        translate([0, pod_l/2 - wall_t/2, 1.0])
            cube([dup_6p_w, wall_t + 3.0, 2.4], center = true);

        // S7. 4 Internal Snap-Latch Catch Grooves for Top Bezel (at ±X walls @ Y=±18, Z=1.55)
        for (sx = [-1, 1], sy = [-1, 1]) {
            translate([sx * (pod_w/2 - wall_t), sy * 18.0, 1.55])
                cube([1.6, 7.6, 1.5], center = true);
        }
    }

    // Internal Guide Frame around MAX30102 PCB on Z=0 plane (aligns module cleanly)
    translate([0, max_y, 1.0])
        difference() {
            cube([max_w + 2.2, max_l + 2.2, 2.0], center = true);
            cube([max_w, max_l, 2.4], center = true);
            // Leave wire exits open at +Y end toward Dupont
            translate([0, max_l/2, 0]) cube([10.0, 3.0, 2.6], center = true);
        }
}

// ============================================================================
// PART B: 09b_Biometric_Watch_Top_Bezel (Top face flat @ Z=0, ZERO supports!)
// Closed transform over Base: translate([0, 0, 0]) rotate([0, 180, 0])?
// Wait: in Saddle Base, split plane is at Z=0 and Saddle grows +Z (to Z=+6.2).
// So Top Bezel sits on Z <= 0 side! Closed transform: translate([0,0,-bezel_h]) bezel (flat Z=0 face UP at Z=0? Wait:
// Let's make Split-Plane meet at Z=0 of Base -> so Top Bezel outer top face is at Z=0 in print,
// rim grows +Z to Z=bezel_h=8.4! Closed transform onto Base: rotate([180, 0, 0]) -> X stays +X, Y -> -Y, Z_top_print=0 maps to Z_base=0? No, wait: rotate([180,0,0]) at Z=-bezel_h? Even better:
// translate([0, 0, -bezel_h]) or rotate([180,0,0]) at Z = -(bezel_h - overlap):
// Let's have Base split plane at Z=0 growing UP (+Z = skin), AND Top Bezel open rim at Z=0..8.4
// -> When assembled: translate([0,0,-(bezel_h - overlap)])? No, if Saddle Base faces DOWN onto wrist
// (skin at Z_world = 0), flip BOTH nicely in assembly! Let's define:
//   Print orientation of Bezel: Z=0 = outer top face, rim grows UP to Z=bezel_h=8.4.
//   Closed on Base: translate([0, 0, 0]) rotate([180, 0, 0])? If Base skin is +Z, then Bezel goes at -Z!
//   Wait: translate([0, 0, 0]) with rotate([180, 0, 0]) puts Bezel outer top face at Z=0 and rim at Z=-8.4 (inside Base!).
//   Instead: translate([0, 0, -bezel_h]) puts Bezel outer face at Z=-8.4 (away from skin!) and Bezel split rim at Z=0 (meeting Base split plane Z=0!!). Check: with Base split plane at Z=0 (growing +Z to wrist skin at +6.2) and Bezel split rim rotated rotate([180,0,0]) translated [0,0,-0.4] -> outer top watch face at Z = -8.4, split rim at Z = 0, ZERO Z overlap ambiguity!
// Let's keep Bezel mirror-symmetric or explicitly map Y -> -Y under rotate([180,0,0])!
// Wait: rotating [0,180,0] keeps Y -> +Y and maps X -> -X! Since watch X is 100% left-right symmetric
// (X_bezel = -X_bezel!), using rotate([0, 180, 0]) keeps +Y_print = +Y_assembled (rear BIO Dupont @ +Y)!
// Check! If translate([0, 0, 0]) -> base at Z=0..+6.2 (up to skin); bezel open rim @ Z=8.4:
// translate([0, 0, 0])? Wait: rotate([0,180,0]) puts Z_print=0 at Z_world=0 and Z_print=+8.4 at Z_world=-8.4!
// Wait: we want Z_print=0 (top face!) at Z_world=-8.4, and Z_print=8.4 (rim!) at Z_world=0!
// Solution: translate([0, 0, -bezel_h])? Wait: rotate([0, 180, 0]) maps Z_print -> -Z_world. So translate([0, 0, -bezel_h]) (after rotate, wait: T*R*v = [0,0,-8.4] + (-z) -> z=0 maps to -8.4, z=8.4 maps to -16.8! Wrong sign!).
// Right sign: translate([0, 0, -bezel_h]) * rotate([180,0,0])? Wait: rotate([0,180,0]) keeps +Y AND flips Z -> -Z.
// To map Z_print=0 -> -8.4 and Z_print=8.4 -> 0.0: Z_world = +Z_print - 8.4 (NO rotation!), which flips the watch face UP toward -Z? No, we want Z_print=0 (engraved watch face!) pointing AWAY from skin (-Z_world)! So outward normal of Z_print=0 must point toward -Z_world -> we DO need rotate([0,180,0]), and we need Z_world = Z_base_split - (bezel_h - Z_print)? Look:
// If Base Z=0..+6.2 (wrist skin at +Z), Bezel outer top face is at Z_world = -8.4 (outward normal -Z), Bezel split rim at Z_world = 0 (meeting Base!).
// With Z_print=0 (outer top face!) -> rotate([0,180,0]) makes outward normal point +Z or -Z?
// Wait: in print orientation, solid is at Z_print in [0, 8.4], so Z_print=0 face has outward normal -Z!
// Translating Bezel WITHOUT rotation? Then Z_print=0 has normal -Z! Wait: if Z_print=0 stays unrotated at Z_world = -bezel_h (-8.4), then its rim Z_print=8.4 sits at Z_world = 0.0 (meeting Base @ Z=0), AND its engraved text at Z_print=0 faces -Z (outward away from wrist!!)!
// Wait: check if snap tabs stick past rim (Z_print > bezel_h = 8.4..11.2):
// If unrotated at Z_world = Z_print - 8.4, then snap tabs at Z_print = 8.4..11.2 go to Z_world = 0.0..+2.8 (INSIDE Base cavity Z=0..3.8!!).
// NO ROTATION AT ALL NEEDED between print orientation and assembled orientation (`translate([0, 0, -bezel_h])`)! How clean is that?! Wait: engraved text on Z_print=0 face points toward -Z, so mirror([1,0,0]) puts right-reading text when viewed from -Z (top of wrist)! Let's verify X-symmetry: in mirror([1,0,0]) looking from -Z (+Y up wrist), +X is screen-LEFT, so text inside `mirror([1,0,0])` reads 100% right-side up when viewed looking down at your wrist!! Let's verify visually with a render too!
// ============================================================================
module watch_top_bezel_v6() {
    tab_h = 2.4; // Extends above bezel_h=8.4 up to Z=10.8 (clears curved roof @ Z=2.8!)

    difference() {
        union() {
            // 1. Armored Bezel Outer Shell (Z = 0 .. bezel_h = 8.4 mm)
            linear_extrude(height = bezel_h)
                difference() {
                    watch_2d(pod_w, pod_l, pod_r);
                    offset(delta = -wall_t) watch_2d(pod_w, pod_l, pod_r);
                }

            // 2. Top Face Plate w/ Flush Recessed GSR Window Framing (Z = 0 .. top_t = 1.6 mm)
            linear_extrude(height = top_t)
                watch_2d(pod_w, pod_l, pod_r);

            // 3. Internal Elegoo GSR PCB Cradle Walls (holds 62.0 x 20.0 mm PCB @ Z=1.6..3.6 mm)
            translate([0, gsr_y, top_t + 1.0])
                difference() {
                    cube([gsr_w + 2.4, gsr_l + 2.4, 2.2], center = true);
                    cube([gsr_w, gsr_l, 2.6], center = true);
                }

            // 4. Flush 6-Pin Female Dupont 'BIO' Pocket @ +Y Rear Wall (depth 13.5 mm, Z=5.2..8.4)
            //    Side cheeks sit @ |X|=8.85 (outside 16.4 mm GSR window) down to Z=1.5!
            for (sx = [-1, 1]) {
                translate([sx * (dup_6p_w/2 + 0.9), pod_l/2 - wall_t - (dup_depth - wall_t)/2, (8.4 + 1.5)/2])
                    cube([1.8, dup_depth - wall_t + 0.2, 8.4 - 1.5], center = true);
            }
            // Bearing shelf (Z = 4.0..5.2 mm) + Rear anti-push stop rib (Z = 5.2..8.4 mm)
            translate([0, pod_l/2 - wall_t - (dup_depth - wall_t)/2, 4.6])
                cube([dup_6p_w + 3.2, dup_depth - wall_t + 0.2, 1.2], center = true);
            translate([0, pod_l/2 - dup_depth - 0.7, 6.2])
                cube([dup_6p_w + 3.2, 1.4, 4.4], center = true);

            // 5. 4 Flexible Cantilever Snap Tabs extending into Saddle Base (±X walls @ Y=±18)
            for (sx = [-1, 1], sy = [-1, 1]) {
                translate([sx * (pod_w/2 - wall_t - 0.9), sy * 18.0, bezel_h - 1.2]) {
                    translate([0, 0, (tab_h + 1.2)/2])
                        cube([1.0, 6.8, tab_h + 1.2], center = true);
                    // Mirror handles left/right cleanly without inverting polygon winding!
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

        // ---- Subtractions ----
        // S1. Exposed Gold-Trace GSR Touch Window (39.0 x 16.4 mm on top watch face Z=0..top_t)
        translate([0, gsr_win_y, -eps])
            linear_extrude(height = top_t + 0.6)
                offset(r = 1.2) square([gsr_win_w - 2.4, gsr_win_l - 2.4], center = true);

        // S2. Flush 6-Pin Female Dupont 'BIO' Cutout on +Y Rear Wall (15.90 x 3.0 mm)
        translate([0, pod_l/2 - wall_t/2, 6.7])
            cube([dup_6p_w, wall_t + 3.0, 3.2], center = true);

        // S3. GSR Indicator LED Pinhole over forward electronics hood (Y = -20.0)
        translate([0, -20.0, -eps])
            cylinder(d = 2.4, h = top_t + 2*eps, $fn = 18);

        // S4. Rear Pry Notch on split rim (-Y forward nose)
        translate([0, -pod_l/2, bezel_h])
            cube([7.5, 2.4, 1.4], center = true);

        // S5. Crisp 0.50 mm Engraved Markings on Watch Bezel Front Hood (viewed looking down from -Z)
        mirror([1, 0, 0]) {
            translate([0, -23.5, -eps])
                linear_extrude(0.50)
                    text("NEUROLINK BIO", size = 2.8, halign = "center", valign = "center",
                         font = "Liberation Sans:style=Bold", $fn = 12);
            translate([0, -28.0, -eps])
                linear_extrude(0.50)
                    text("PPG · GSR · NTC", size = 2.0, halign = "center", valign = "center",
                         font = "Liberation Sans:style=Bold", $fn = 12);
            translate([0, 31.4, -eps])
                linear_extrude(0.50)
                    text("6P BIO", size = 1.9, halign = "center", valign = "center",
                         font = "Liberation Sans:style=Bold", $fn = 12);
        }
    }
}

// ============================================================================
// INTERNAL SENSORS & STRAP VISUAL MOCKUP (Preview Only)
// ============================================================================
module preview_watch_sensors() {
    // 1. MAX30102 Breakout @ Y=-6.0
    translate([0, max_y, 1.8]) {
        color("#dc2626") cube([15.0, 20.5, 1.4], center = true);
        color("#0f172a") translate([0, 0, 1.1]) cube([3.4, 5.6, 1.0], center = true);
    }
    // 2. NTC 10k Bead @ Y=-22.5
    color("#111827") translate([0, ntc_y, 3.8]) sphere(d = 3.2, $fn = 18);
    // 3. Elegoo GSR / Water-Level Module @ Z=-bezel_h + 2.4 (near top bezel)
    translate([0, gsr_y, -(bezel_h - 2.4)]) {
        color("#b91c1c") cube([20.0, 62.0, 1.6], center = true);
        color("#eab308")
        for (ix = [-6.0 : 2.0 : 6.0])
            translate([ix, 10.0, -0.9]) cube([0.9, 38.0, 0.3], center = true);
    }
    // 4. Flush 6P Female BIO Dupont @ +Y
    color("#18181b") translate([0, pod_l/2 - dup_depth/2, -1.7]) cube([15.4, dup_depth, 2.54], center = true);
}

// ============================================================================
// PART DISPATCH
// ============================================================================
if (part == "saddle_base") {
    watch_saddle_base_v6();
} else if (part == "top_bezel") {
    watch_top_bezel_v6();
} else if (part == "print_both") {
    translate([-25.0, 0, 0]) watch_saddle_base_v6();
    translate([ 25.0, 0, 0]) watch_top_bezel_v6();
} else if (part == "preview_assembled") {
    color("#1e293b") watch_saddle_base_v6();
    preview_watch_sensors();
    color("#0284c7", 0.72) translate([0, 0, -bezel_h]) watch_top_bezel_v6();
} else if (part == "preview_exploded") {
    color("#1e293b") translate([0, 0, 12.0]) watch_saddle_base_v6();
    preview_watch_sensors();
    color("#0284c7", 0.78) translate([0, 0, -(bezel_h + 14.0)]) watch_top_bezel_v6();
}
