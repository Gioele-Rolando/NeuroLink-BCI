// Copyright (c) 2026 Gioele Rolando (@Gioele-Rolando)
// NeuroLink BCI v6.0 | Licensed under CC BY-NC-SA 4.0
// https://github.com/Gioele-Rolando/NeuroLink-BCI

// ============================================================================
// 04_Component_Bay_v6_0_Pro.scad
// NeuroLink Ultracortex Mark IV - Component Bay v6.0 Structural Pro
//
// Unlimited-filament armored upgrade solving every mechanical & wiring detail:
//   - Outer dimensions: 86.0 x 82.0 x 15.2 mm closed (12.5 mm 45-deg chamfers)
//   - wall_t = 2.2 mm rigid walls, floor_t = 1.8 mm SOLID dielectric/Faraday-ready
//     floor (zero open floor cutouts over LiPo vault), lid_t = 1.8 mm solid top
//   - Universal 4-corner M3 bosses @ (±30.5, ±29.5) (h=2.8 mm, Ø3.4 clearance)
//   - Open L-corner PCB buttresses (0.5 mm tape pads + 2.8 mm tall corners, open
//     along solder pin sides):
//       * 2x CJMCU-1220 @ [-12.6, 25.2] & [12.6, 25.2] (tol=+2.0 -> 22.0x24.0)
//       * 1x Bare MPU-9250 @ [0.0, 0.6] (tol=+1.6, open_top) + 2x tapered M3 pips
//       * 1x ESP32-S3 @ [-15.0, -26.6] (tol=+1.6, centered USB-C @ -15.0)
//       * 1x HC-5509 @ [14.2, -24.8] (tol=+1.6, +1.5 mm offset USB-C @ +15.7)
//       * 100 uF horizontal saddle + 1.65V VREF star channel @ [-0.8, -26.5]
//       * Protected bottom LiPo B+/B- slot @ [-0.8, -12.2]
//   - 1.8 mm Analog/Digital bulkhead @ Y=+11.4 with 3 wire arches underneath
//   - 7 Guided drop-in Dupont 2.54 mm tunnels @ z_dup_bot=10.0, shelf_in=8.4 mm
//     with full 45-deg self-supporting triangular under-gussets:
//       * Left (-X):  4x 4P (CH1..CH4, 10.80 mm) @ [20.1, 6.7, -6.7, -20.1]
//       * Right (+X): EAR 2P (5.80 mm @ 20.0), BIO 6P (15.90 mm @ 1.5), SYNC 3P (8.30 mm @ -18.5)
//   - Armored Snap Lid (printed outer face at Z=0, ZERO supports):
//       * Clean louver vent slots, ESP32 & HC-5509 LED windows
//       * Integrated Dupont top clamp strips + 1.4 mm rear anti-push stop walls
//       * 4 diagonal cantilever snap latches (<1.45% PLA strain, 30/45-deg ramps)
//       * Crisp 0.60 mm engraved labels (NEUROLINK v6.0, CH1..4, EAR, BIO, SYNC, DATA, CHG)
//
// Print settings (Bambu Lab A1): 0.20 mm layer, Arachne walls, 3 walls, 20% Gyroid, Supports OFF.
// ============================================================================

part = "print_both"; // "base" | "lid" | "print_both" | "preview_assembled"

$fn = 36;
eps = 0.05;

// -------- Shell Dimensions --------
box_w   = 86.0;   // X in [-43.0, +43.0]
box_h   = 82.0;   // Y in [-41.0, +41.0]
box_c   = 12.5;   // 45-deg corner chamfers
wall_t  = 2.2;    // Heavy rigid perimeter walls
floor_t = 1.8;    // SOLID dielectric / Faraday-ready floor (no vents over LiPo)
bay_h   = 13.4;   // 11.6 mm internal clear height
lid_t   = 1.8;    // Armored top lid plate (15.2 mm total closed)

hw_in = box_w/2 - wall_t;                  // 40.80 mm
hh_in = box_h/2 - wall_t;                  // 38.80 mm
c_in  = box_c - wall_t * (2 - sqrt(2));    // 11.21 mm

// -------- Universal 4-Corner M3 Pattern --------
mount_x = 30.5;
mount_y = 29.5;
mount_d = 3.4;

// -------- Real PCB Footprints & Coords --------
ads_w    = 20.0; ads_l = 22.0;
ads1_pos = [-12.6, 25.2];
ads2_pos = [ 12.6, 25.2];

imu_w       = 26.0; imu_l = 15.0;
imu_pos     = [0.0, 0.6];
imu_hole_dx = 10.16;
imu_hole_y  = -4.40; // (0.6 - 4.4 = -3.80 world Y in bay)

esp_w   = 18.0; esp_l = 23.5;
esp_pos = [-15.0, -26.6];

chg_w            = 20.0; chg_l = 27.0;
chg_pos          = [ 14.2, -24.8];
chg_usb_offset_x = 1.5;  // HC-5509 USB-C @ +15.7

cap_pos  = [-0.8, -26.5];
slot_pos = [-0.8, -12.2];

// -------- 7 Guided Dupont 2.54 mm Tunnels --------
dup_pitch = 2.54;
dup_depth = 13.5;   // Inward from outer wall |X|=43.0 -> inner stop @ |X|=29.5
z_dup_bot = 10.0;   // Seats 2.54 mm Dupont at Z=10.0..12.54 (below 13.4 lid plane)
shelf_in  = 8.4;    // +2.2 wall = 10.6 mm total pocket bearing depth

left_y  = [20.1, 6.7, -6.7, -20.1];
ear_y   =  20.0;
bio_y   =   1.5;
sync_y  = -18.5;

slot_4p = 4 * dup_pitch + 0.64; // 10.80 mm
slot_2p = 2 * dup_pitch + 0.72; //  5.80 mm
slot_6p = 6 * dup_pitch + 0.66; // 15.90 mm
slot_3p = 3 * dup_pitch + 0.68; //  8.30 mm

// -------- Armored Cantilever Diagonal Snap Tabs (<1.45% PLA strain) --------
tab_clr = 0.35;
tab_t   = 1.05;
tab_w   = 7.60;
tab_h   = 7.80;

// ============================================================================
// 2D / 3D HELPERS
// ============================================================================
module chamfer_rect_2d(w, h, c) {
    hw = w/2; hh = h/2;
    polygon([
        [-hw + c, -hh], [ hw - c, -hh],
        [ hw, -hh + c], [ hw,  hh - c],
        [ hw - c,  hh], [-hw + c,  hh],
        [-hw,  hh - c], [-hw, -hh + c]
    ]);
}

module rrect_2d(w, h, r) {
    offset(r = r) square([w - 2*r, h - 2*r], center = true);
}

// Raised 0.5 mm foam-tape island + 2.8 mm open L-corner PCB buttresses
module pcb_buttress_corners(pos, pw, pl, tol = 1.6, h = 2.8, wt = 1.3, leg = 4.2,
                            open_bot = false, open_top = false) {
    hw = (pw + tol) / 2;
    hh = (pl + tol) / 2;
    translate([pos[0], pos[1], floor_t]) {
        // Raised 0.5 mm pad outlines foam-tape contact area cleanly above foil
        translate([0, 0, 0.25])
            cube([pw - 3.0, pl - 3.0, 0.5], center = true);

        for (sx = [-1, 1], sy = [-1, 1]) {
            if (!((open_bot && sy < 0) || (open_top && sy > 0))) {
                translate([sx * (hw + wt/2), sy * (hh + wt - leg/2), h/2])
                    cube([wt, leg, h], center = true);
                translate([sx * (hw + wt - leg/2), sy * (hh + wt/2), h/2])
                    cube([leg, wt, h], center = true);
            }
        }
        if (open_bot) {
            for (sx = [-1, 1])
                translate([sx * (hw + wt/2), -(hh - leg/2 - 1.0), h/2])
                    cube([wt, leg, h], center = true);
        }
        if (open_top) {
            for (sx = [-1, 1])
                translate([sx * (hw + wt/2), (hh - leg/2 - 1.0), h/2])
                    cube([wt, leg, h], center = true);
        }
    }
}

// Heavy self-supporting 45-deg gusseted Dupont tunnel pocket (ZERO supports!)
module dupont_tunnel_v6(side, cy, slot_w, mid_rib = false) {
    cheek = 1.5;
    // Horizontal bearing shelf (1.6 mm thick, top surface @ z_dup_bot=10.0)
    translate([side * (hw_in - shelf_in/2 + 0.15), cy, z_dup_bot - 0.8])
        cube([shelf_in + 0.3, slot_w + 2*cheek, 1.6], center = true);

    // Side guide cheeks w/ full 45-deg triangular under-gussets
    for (sy = [-1, 1]) {
        translate([side * hw_in, cy + sy * (slot_w/2 + cheek/2), z_dup_bot])
            rotate([90, 0, 0])
            linear_extrude(height = cheek, center = true)
            polygon([
                [0, bay_h - z_dup_bot],
                [-side * shelf_in, bay_h - z_dup_bot],
                [-side * shelf_in, -1.6],
                [0, -(shelf_in + 1.6)]
            ]);
    }

    // Center 45-deg support web under wide BIO 6P tunnel
    if (mid_rib) {
        translate([side * hw_in, cy, z_dup_bot - 1.6])
            rotate([90, 0, 0])
            linear_extrude(height = 1.4, center = true)
            polygon([
                [0, 0],
                [-side * shelf_in, 0],
                [0, -shelf_in]
            ]);
    }
}

module dupont_wall_slot_v6(side, cy, slot_w) {
    cut_h = bay_h - z_dup_bot + 1.0;
    translate([side * (box_w/2 - wall_t/2), cy, z_dup_bot + cut_h/2])
        cube([wall_t + 2.0, slot_w, cut_h], center = true);
}

// ============================================================================
// 1. BASE COMPONENT BAY v6.0 PRO (Flat @ Z=0, SOLID Floor, ZERO Supports)
// ============================================================================
module base_v6() {
    difference() {
        union() {
            // 1. Solid 1.8 mm Dielectric & Faraday-Ready Floor (zero open holes over LiPo!)
            linear_extrude(height = floor_t)
                chamfer_rect_2d(box_w, box_h, box_c);

            // 2. Rigid 2.2 mm Perimeter Wall Shell (Z = 0..13.4 mm)
            linear_extrude(height = bay_h)
                difference() {
                    chamfer_rect_2d(box_w, box_h, box_c);
                    offset(delta = -wall_t) chamfer_rect_2d(box_w, box_h, box_c);
                }

            // 3. 4 Low Reinforced M3 Corner Bosses @ (±30.5, ±29.5) (clear of Snap Tabs!)
            for (sx = [-1, 1], sy = [-1, 1]) {
                translate([sx * mount_x, sy * mount_y, 0])
                    cylinder(h = 2.8, d = 6.8);
            }

            // 4. Open L-Corner PCB Buttresses + Raised Foam-Tape Islands
            pcb_buttress_corners(ads1_pos, ads_w, ads_l, tol = 2.0, h = 2.8);
            pcb_buttress_corners(ads2_pos, ads_w, ads_l, tol = 2.0, h = 2.8);
            pcb_buttress_corners(imu_pos,  imu_w, imu_l, tol = 1.6, h = 2.8, open_top = true);
            pcb_buttress_corners(esp_pos,  esp_w, esp_l, tol = 1.6, h = 2.8, open_bot = true);
            pcb_buttress_corners(chg_pos,  chg_w, chg_l, tol = 1.6, h = 2.8, open_bot = true, open_top = true);

            // 2x Tapered Alignment Pips for Bare MPU-9250 (20.32 mm pitch)
            for (sx = [-1, 1]) {
                translate([imu_pos[0] + sx * imu_hole_dx, imu_pos[1] + imu_hole_y, floor_t + 0.5])
                    cylinder(h = 1.5, d1 = 2.25, d2 = 1.75, $fn = 24);
            }

            // 5. Heavy 1.8 mm Internal Analog/Digital Bulkhead @ Y = +11.4 (3 wire arches under)
            translate([0, 11.4, floor_t]) {
                difference() {
                    translate([0, 0, 7.6/2])
                        cube([53.0, 1.8, 7.6], center = true);
                    for (gx = [-14.0, 0.0, 14.0]) {
                        translate([gx, 0, 2.0])
                            cube([8.0, 3.6, 4.2], center = true);
                    }
                }
            }

            // 6. 100 uF Electrolytic Cap Horizontal Saddle + 1.65V REF Channel @ [-0.8, -26.5]
            translate([cap_pos[0], cap_pos[1], floor_t]) {
                for (sy = [-4.0, 4.0]) {
                    translate([0, sy, 1.8])
                        difference() {
                            cube([8.4, 1.6, 3.6], center = true);
                            translate([0, 0, 2.1])
                                rotate([90, 0, 0])
                                cylinder(d = 6.7, h = 2.4, center = true);
                        }
                }
            }

            // 7. 7 Guided Drop-In Dupont Tunnels (45-deg self-supporting gussets)
            for (py = left_y)
                dupont_tunnel_v6(-1, py, slot_4p, false);
            dupont_tunnel_v6(1, ear_y,  slot_2p, false);
            dupont_tunnel_v6(1, bio_y,  slot_6p, true);
            dupont_tunnel_v6(1, sync_y, slot_3p, false);
        }

        // ---- Subtractions ----
        // S1. 4 Corner M3 Clearance Holes @ (±30.5, ±29.5)
        for (sx = [-1, 1], sy = [-1, 1]) {
            translate([sx * mount_x, sy * mount_y, -eps])
                cylinder(h = 4.0, d = mount_d);
        }

        // S2. Protected Bottom LiPo B+/B- Pass-Through Slot @ [-0.8, -12.2]
        translate([slot_pos[0], slot_pos[1], -eps])
            linear_extrude(height = floor_t + 2*eps)
                rrect_2d(8.4, 4.6, 1.8);

        // S3. 7 Open-Top Dupont Wall Cutouts
        for (py = left_y)
            dupont_wall_slot_v6(-1, py, slot_4p);
        dupont_wall_slot_v6(1, ear_y,  slot_2p);
        dupont_wall_slot_v6(1, bio_y,  slot_6p);
        dupont_wall_slot_v6(1, sync_y, slot_3p);

        // S4. Bottom USB-C Openings + External Cable Boot Relief Pockets (-Y wall)
        //     ESP32-S3 centered @ X = -15.0 (Z center = floor_t + 0.5 + 3.4 = 5.7)
        translate([esp_pos[0], -(box_h/2 - wall_t/2), floor_t + 3.9])
            cube([12.2, wall_t + 2.0, 6.6], center = true);
        translate([esp_pos[0], -(box_h/2 - 0.35), floor_t + 3.9])
            cube([15.0, 1.0, 8.2], center = true);

        //     HC-5509 offset +1.5 mm -> X = +15.7
        translate([chg_pos[0] + chg_usb_offset_x, -(box_h/2 - wall_t/2), floor_t + 3.9])
            cube([12.8, wall_t + 2.0, 6.6], center = true);
        translate([chg_pos[0] + chg_usb_offset_x, -(box_h/2 - 0.35), floor_t + 3.9])
            cube([15.6, 1.0, 8.2], center = true);

        // S5. 4 Diagonal Snap Windows (matched to Lid v6.0 ramp teeth @ Z_base=7.2..9.4)
        for (sx = [-1, 1], sy = [-1, 1]) {
            mx  = sx * (hw_in - c_in/2);
            my  = sy * (hh_in - c_in/2);
            ang = atan2(sy, sx) - 90;
            translate([mx, my, 8.3])
                rotate([0, 0, ang])
                translate([0, wall_t/2, 0])
                    cube([tab_w + 1.0, wall_t + 2.2, 2.3], center = true);
        }

        // S6. 2 Top Edge Pry Notches (+Y)
        for (sx = [-1, 1]) {
            translate([sx * 16.0, box_h/2, bay_h])
                cube([7.5, 2.6, 1.3], center = true);
        }
    }
}

// ============================================================================
// 2. ARMORED SNAP LID v6.0 (Printed Outer Face Flat @ Z=0, ZERO Supports)
// Closed transform: translate([0, 0, bay_h + lid_t]) rotate([0, 180, 0]) lid_v6();
// ============================================================================
module lid_v6() {
    anti_push_x = box_w/2 - dup_depth - 0.7; // 43.0 - 13.5 - 0.7 = 28.8 -> rib face @ |X|=29.5!

    difference() {
        union() {
            // 1. Armored 1.8 mm Top Plate w/ Clean Rounded Cooling Louvers
            linear_extrude(height = lid_t)
                difference() {
                    chamfer_rect_2d(box_w, box_h, box_c);
                    // Upper louver array (over ADCs, clear of NEUROLINK v6.0 text)
                    for (ix = [-18.0 : 6.0 : 18.0])
                        translate([ix, 23.0]) rrect_2d(2.0, 11.0, 0.9);
                    // Lower louver array above HC-5509 inductor/IC
                    for (gx = [9.5, 14.5, 19.5])
                        translate([-gx, -14.5]) rrect_2d(1.8, 10.0, 0.8);
                }

            // 2. Top & Bottom Alignment Ribs (generous 0.40 mm clearance)
            for (sy = [-1, 1]) {
                translate([0, sy * (hh_in - 0.40 - 0.65), lid_t + 1.3])
                    cube([30.0, 1.3, 2.6], center = true);
            }

            // 3. 4 Diagonal Flexible Cantilever Snap Latches (<1.45% PLA strain)
            //    When closed: z_lid=1.8..9.6 maps to z_base=13.4..5.6
            //    Tooth @ z_lid=6.0..7.0 -> z_base=9.2..8.2 (centered in window 7.15..9.45!)
            for (sx = [-1, 1], sy = [-1, 1]) {
                mx  = sx * (hw_in - c_in/2);
                my  = sy * (hh_in - c_in/2);
                ang = atan2(sy, sx) - 90;
                translate([mx, my, lid_t])
                    rotate([0, 0, ang]) {
                        translate([0, -(tab_clr + tab_t/2), tab_h/2])
                            cube([tab_w, tab_t, tab_h], center = true);
                        // 45-deg internal root fillet
                        translate([0, -(tab_clr + tab_t), 0])
                            rotate([0, 90, 0])
                            linear_extrude(height = tab_w, center = true)
                            polygon([
                                [0, 0],
                                [-1.4, 0],
                                [0, -1.0]
                            ]);
                        // 45-deg retention ramp + 30-deg insertion lead-in
                        rotate([0, 90, 0])
                            linear_extrude(height = tab_w - 0.6, center = true)
                            polygon([
                                [-3.5, -tab_clr],
                                [-4.3,  0.52],
                                [-5.2,  0.52],
                                [-6.8, -tab_clr]
                            ]);
                    }
            }

            // 4. Anti-Push Dupont Top Clamp Strips + 1.4 mm Rear Stop Walls
            //    rotate([0,180,0]) maps +X_lid -> -X_base (Left CH1..CH4)
            translate([box_w/2 - shelf_in/2 - wall_t, 0, lid_t + 0.40])
                cube([shelf_in, 53.5, 0.80], center = true);
            translate([anti_push_x, 0, lid_t + 1.15])
                cube([1.4, 53.5, 2.30], center = true);

            // Right Base EAR / BIO / SYNC -> on -X_lid
            right_ports = [[ear_y, slot_2p], [bio_y, slot_6p], [sync_y, slot_3p]];
            for (rp = right_ports) {
                ry = rp[0]; sw = rp[1];
                translate([-(box_w/2 - shelf_in/2 - wall_t), ry, lid_t + 0.40])
                    cube([shelf_in, sw + 0.8, 0.80], center = true);
                translate([-anti_push_x, ry, lid_t + 1.15])
                    cube([1.4, sw + 1.6, 2.30], center = true);
            }
        }

        // ---- LED Windows (mapped X_lid = -X_base) ----
        translate([-esp_pos[0], -24.0, -eps])
            cylinder(d = 3.2, h = lid_t + 2*eps);
        translate([-chg_pos[0], -24.0, -eps])
            linear_extrude(height = lid_t + 2*eps)
                rrect_2d(7.0, 3.0, 1.0);

        // ---- Crisp 0.60 mm Engraved Labels on Outer Face Z=0 ----
        mirror([1, 0, 0]) {
            translate([0, 4.0, -eps])
                linear_extrude(0.60)
                    text("NEUROLINK v6.0", size = 4.4, halign = "center", valign = "center",
                         font = "Liberation Sans:style=Bold", $fn = 14);
            translate([0, -1.6, -eps])
                linear_extrude(0.60)
                    text("ULTRACORTEX PRO", size = 2.4, halign = "center", valign = "center",
                         font = "Liberation Sans:style=Bold", $fn = 14);

            lbl_l = ["CH1", "CH2", "CH3", "CH4"];
            for (i = [0 : 3])
                translate([-(box_w/2 - 5.8), left_y[i], -eps])
                    linear_extrude(0.60)
                        text(lbl_l[i], size = 3.1, halign = "center", valign = "center",
                             font = "Liberation Sans:style=Bold", $fn = 14);

            translate([box_w/2 - 5.8, ear_y, -eps])
                linear_extrude(0.60)
                    text("EAR", size = 3.1, halign = "center", valign = "center",
                         font = "Liberation Sans:style=Bold", $fn = 14);
            translate([box_w/2 - 5.8, bio_y, -eps])
                linear_extrude(0.60)
                    text("BIO", size = 3.1, halign = "center", valign = "center",
                         font = "Liberation Sans:style=Bold", $fn = 14);
            translate([box_w/2 - 6.2, sync_y, -eps])
                linear_extrude(0.60)
                    text("SYNC", size = 2.9, halign = "center", valign = "center",
                         font = "Liberation Sans:style=Bold", $fn = 14);

            translate([esp_pos[0], -(box_h/2 - 4.4), -eps])
                linear_extrude(0.60)
                    text("DATA", size = 2.9, halign = "center", valign = "center",
                         font = "Liberation Sans:style=Bold", $fn = 14);
            translate([chg_pos[0] + chg_usb_offset_x, -(box_h/2 - 4.4), -eps])
                linear_extrude(0.60)
                    text("CHG", size = 2.9, halign = "center", valign = "center",
                         font = "Liberation Sans:style=Bold", $fn = 14);
        }
    }
}

// ============================================================================
// PREVIEW MOCKUP (5 PCBs + 100uF + 7 Dupont Housings)
// ============================================================================
module preview_electronics_v6(ex = 0) {
    fz = floor_t + 0.5 + ex * 14;
    for (p = [ads1_pos, ads2_pos]) {
        translate([p[0], p[1], fz]) {
            color("#7e22ce") translate([0, 0, 0.6]) cube([ads_w, ads_l, 1.2], center = true);
            color("#111827") translate([0, 0, 1.6]) cube([4.2, 4.2, 0.9], center = true);
        }
    }
    translate([imu_pos[0], imu_pos[1], fz]) {
        color("#1d4ed8")
            difference() {
                translate([0, 0, 0.6]) cube([imu_w, imu_l, 1.2], center = true);
                for (sx = [-1, 1])
                    translate([sx * imu_hole_dx, imu_hole_y, -0.5]) cylinder(d = 3.0, h = 2.5);
            }
        color("#0f172a") translate([0, 0, 1.5]) cube([3.4, 3.4, 0.8], center = true);
    }
    translate([esp_pos[0], esp_pos[1], fz]) {
        color("#1e293b") translate([0, 0, 0.6]) cube([esp_w, esp_l, 1.2], center = true);
        color("#cbd5e1") translate([0, -esp_l/2 + 1.6, 2.8]) cube([9.0, 7.2, 3.2], center = true);
        color("#ef4444") translate([0,  esp_l/2 - 2.0, 2.0]) cube([5.0, 2.4, 1.4], center = true);
    }
    translate([chg_pos[0], chg_pos[1], fz]) {
        color("#0369a1") translate([0, 0, 0.6]) cube([chg_w, chg_l, 1.2], center = true);
        color("#cbd5e1") translate([chg_usb_offset_x, -chg_l/2 + 2.6, 2.8]) cube([9.0, 7.2, 3.2], center = true);
    }
    color("#0f172a")
        translate([cap_pos[0], cap_pos[1], fz + 3.2])
        rotate([90, 0, 0])
            cylinder(d = 6.3, h = 11.0, center = true, $fn = 24);

    dz = z_dup_bot + 1.27 + ex * 10;
    color("#18181b") {
        for (py = left_y)
            translate([-(box_w/2 - dup_depth/2), py, dz])
                cube([dup_depth, 4 * dup_pitch, 2.54], center = true);
        translate([box_w/2 - dup_depth/2, ear_y,  dz]) cube([dup_depth, 2 * dup_pitch, 2.54], center = true);
        translate([box_w/2 - dup_depth/2, bio_y,  dz]) cube([dup_depth, 6 * dup_pitch, 2.54], center = true);
        translate([box_w/2 - dup_depth/2, sync_y, dz]) cube([dup_depth, 3 * dup_pitch, 2.54], center = true);
    }
}

// ============================================================================
// PART DISPATCH
// ============================================================================
if (part == "base") {
    base_v6();
} else if (part == "lid") {
    lid_v6();
} else if (part == "print_both") {
    translate([-47.0, 0, 0]) base_v6();
    translate([ 47.0, 0, 0]) lid_v6();
} else if (part == "preview_assembled") {
    color("#1e293b") base_v6();
    preview_electronics_v6(0);
    color("#0284c7", 0.55)
        translate([0, 0, bay_h + lid_t])
        rotate([0, 180, 0])
            lid_v6();
}
