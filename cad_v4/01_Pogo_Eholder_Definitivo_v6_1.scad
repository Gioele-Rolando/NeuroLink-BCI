// Copyright (c) 2026 Gioele Rolando (@Gioele-Rolando)
// NeuroLink BCI v4.2 | Licensed under CC BY-NC-SA 4.0
// https://github.com/Gioele-Rolando/NeuroLink-BCI

// ============================================================================
// 01_Pogo_Eholder_Definitivo_v6_1.scad
// NeuroLink Ultracortex Mark IV - Pogo-Pin Active Electrode Holder v6.1
// - Base 6-pin Pogo pocket: 6.60 x 4.60 x 3.50 mm (0.60 mm tol, 0.90 mm chamfer)
// - Barrel Ø11.15 mm (fits inside M4_Hardware_09_Octabolt bore), wing_span 16.00 mm
// - Snap bulge Ø13.10 mm to lock positively inside Octabolt groove
// - Spring guide post Z=17.00..21.50 mm (Ø5.20 -> Ø3.20 mm) for NARROW end of
//   inverted conical spring (wide Ø7 mm base pushes against Cap v4.1 roof)
// - Center wire bore Ø2.00 mm for bare copper U-bridge lead to WCMCU-333 IN+
// ============================================================================

part = "eholder"; // "eholder" | "preview_assembly" | "conical_spring" | "pogo_mockup"

$fn = 48;

// Core v6.1 Parameters
pogo_w        = 6.0;
pogo_l        = 4.0;
pogo_tol      = 0.60;
pogo_pocket_d = 3.50;
chamfer_extra = 0.30; // +0.30 mm per side (total +0.90 mm chamfer entrance at Z=0)

barrel_d      = 11.15;
wing_span     = 16.00;
snap_od       = 13.10;
stem_lower_d  = 5.40;
cup_outer_d   = 7.60;
tube_top_z    = 21.50;
spring_seat_z = 17.00;
spring_top_d  = 5.20;
spring_sub_d  = 3.20;
wire_d        = 2.00;

module rounded_box(w, l, h, r=0.5) {
    hull() {
        for (sx=[-1,1], sy=[-1,1])
            translate([sx*(w/2 - r), sy*(l/2 - r), 0])
                cylinder(h=h, r=r);
    }
}

module pogo_eholder_v61() {
    pw = pogo_w + pogo_tol; // 6.60 mm
    pl = pogo_l + pogo_tol; // 4.60 mm

    difference() {
        union() {
            // 1. Lower scalp-facing barrel (Z = 0 .. 4.9 mm) holding the 6-pin pogo base
            cylinder(h=4.90, d=barrel_d);

            // 2. Neck transition from barrel to stem (Z = 4.9 .. 9.77 mm)
            translate([0, 0, 4.90])
                cylinder(h=4.87, d1=barrel_d - 0.30, d2=10.80);

            // 3. Snap bulge + anti-rotation wings (Z = 9.77 .. 16.30 mm)
            translate([0, 0, 9.77]) {
                // Conical lead-in + retention bead (Ø13.10 mm max)
                cylinder(h=2.10, d1=10.80, d2=snap_od);
                translate([0, 0, 2.10])
                    cylinder(h=1.40, d1=snap_od, d2=11.24);
                translate([0, 0, 3.50])
                    cylinder(h=3.03, d1=11.24, d2=cup_outer_d);

                // Anti-rotation cruciform wings (16.00 mm span) engaging Octabolt slots
                for (ang = [0, 90])
                    rotate([0, 0, ang])
                    translate([-wing_span/2, -1.35, 0.40])
                        cube([wing_span, 2.70, 5.80]);
            }

            // 4. Lower spring base collar (Z = 16.30 .. 17.00 mm)
            translate([0, 0, 16.30])
                cylinder(h=0.70, d1=cup_outer_d, d2=spring_top_d);

            // 5. Inverted conical spring guide post (Z = 17.00 .. 21.50 mm)
            //    Narrow end (Ø3.20..5.20) slides smoothly onto this post;
            //    Outer ring (Ø7.60 at top cup or flared retainer) keeps coil centered
            translate([0, 0, spring_seat_z]) {
                cylinder(h=tube_top_z - spring_seat_z, d1=spring_top_d, d2=spring_sub_d);
                // Top retention lip Ø7.60 around top 0.8 mm for positive axial stop
                translate([0, 0, tube_top_z - spring_seat_z - 0.80])
                    cylinder(h=0.80, d=cup_outer_d);
            }
        }

        // Subtract 1: Stepped/chamfered 6-pin Pogo header pocket (Z = -0.05 .. 3.50 mm)
        translate([0, 0, -0.05])
            rounded_box(pw + 2*chamfer_extra, pl + 2*chamfer_extra, 0.40, r=0.55);
        translate([0, 0, 0.30])
            rounded_box(pw, pl, pogo_pocket_d - 0.25, r=0.40);

        // Subtract 2: Center wire conduit (Ø2.00 mm full through-bore + chamfered lead-in)
        translate([0, 0, -0.10])
            cylinder(h=tube_top_z + 0.30, d=wire_d);
        translate([0, 0, pogo_pocket_d - 0.10])
            cylinder(h=1.60, d1=3.20, d2=wire_d);

        // Subtract 3: Top spring center relief pocket
        translate([0, 0, tube_top_z - 1.20])
            cylinder(h=1.30, d1=wire_d, d2=cup_outer_d - 1.50);

        // Subtract 4: Slight flat side keyways on snap bulge so wings flex easily on insertion
        for (a = [45, 135, 225, 315])
            rotate([0, 0, a])
            translate([snap_od/2 - 0.55, -0.75, 9.6])
                cube([2.0, 1.5, 6.8]);
    }
}

// Mockup 6-pin brass pogo header (3x2 pins, U-bridge solder back)
module pogo_6p_mockup() {
    color("#1a1e24")
        translate([-pogo_w/2, -pogo_l/2, 0])
            cube([pogo_w, pogo_l, 2.8]);
    color("#eab308")
        for (ix=[-1, 0, 1], iy=[-0.5, 0.5])
            translate([ix*2.0, iy*2.0, -3.8])
                cylinder(h=4.0, d=1.05, $fn=16);
}

// Mockup INVERTED conical spring: narrow bottom Ø5.0 mm (Z=0), wide top Ø7.0 mm (Z=8.5 mm)
module conical_spring_mockup(h=8.5, d_bot=5.0, d_top=7.0, turns=5.5, wire=0.55) {
    color("#cbd5e1")
    for (i = [0 : 1 : turns*16 - 1]) {
        t0 = i / (turns*16);
        t1 = (i + 1) / (turns*16);
        r0 = (d_bot + (d_top - d_bot)*t0) / 2;
        r1 = (d_bot + (d_top - d_bot)*t1) / 2;
        a0 = t0 * turns * 360;
        a1 = t1 * turns * 360;
        hull() {
            translate([r0*cos(a0), r0*sin(a0), t0*h]) sphere(d=wire, $fn=10);
            translate([r1*cos(a1), r1*sin(a1), t1*h]) sphere(d=wire, $fn=10);
        }
    }
}

if (part == "eholder") {
    pogo_eholder_v61();
} else if (part == "conical_spring") {
    conical_spring_mockup();
} else if (part == "pogo_mockup") {
    pogo_6p_mockup();
} else if (part == "preview_assembly") {
    color("#10b981") pogo_eholder_v61();
    translate([0, 0, 0.3]) pogo_6p_mockup();
    translate([0, 0, 17.2]) conical_spring_mockup();
}
