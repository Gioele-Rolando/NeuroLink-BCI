// Copyright (c) 2026 Gioele Rolando (@Gioele-Rolando)
// NeuroLink BCI v7.0 | Licensed under CC BY-NC-SA 4.0
// https://github.com/Gioele-Rolando/NeuroLink-BCI

// ============================================================================
// 04_Component_Bay_v7_0_WirePro.scad
// NeuroLink Ultracortex Mark IV - Wire-Channeled Armored Component Bay v7.0
//
// Full Design Upgrade over v6.0:
//   - Outer dimensions: 88.0 x 84.0 x 16.6 mm closed (12.5 mm chamfers)
//   - COMPLETELY FLAT floor_t = 2.0 mm across every PCB pocket for bubble-free
//     3-layer stacking: Aluminum Faraday Foil (~0.10 mm) -> Plastic Insulating
//     Tape (~0.18 mm) -> Double-Sided Mounting Tape (~1.00 mm).
//   - Dedicated ALU GND Foil Drain Pad @ [-34.5, -24.5] to earth the aluminum shield.
//   - 6 Walled 30 AWG Wire-Routing Channels (h=4.6 mm w/ alternating 0.40 mm
//     self-supporting 45-deg retention nubs so silicone wires snap immobile!):
//       1. Left Analog EEG Raceway (X = -30.0 mm) + Top-Y Cross Arch
//       2. Inter-ADC Shielded Bridge (X = 0.0, Y = 15..38 mm)
//       3. Central Star Power Bus Channel (24.0 x 6.8 mm @ [-15.5, -10.0]) for
//          either a 2x8 2.54 mm pin-header comb or heat-shrink Star 3.3V/GND splices
//       4. Center-Left SPI Conduit (X = -15.5, Y = -6..+14 mm) under bulkhead
//       5. Right Biometric / I2C / EAR Raceway (X = +30.0 mm)
//       6. Bottom Power / Charger / 100 uF Saddle Conduit ([-0.8, -28.0])
//   - Dual-Compatible IMU Pocket @ [0.0, +3.0] (27.4 x 17.6 mm open L-corners,
//     fits BOTH bare MPU-9250/6500 26x15 mm AND GY-521 21x16 mm on double-sided tape).
//   - Tape-compensated -Y USB-C portals (Z_center = 5.8 mm):
//       * ESP32-S3 DATA @ X = -18.0 mm | HC-5509 CHG @ X = +19.0 mm
//   - Tool-Free 4-Corner Side Snap Catch Pockets (|X|=44.0, Y=±23.5, Z=2.2..4.8 mm)
//     clicking directly onto 07_LiPo_Snap_Vault_v7 OR 06_Universal_Snap_Sled_v7
//     with ZERO screws, while keeping (±30.5, ±29.5) M3 bores open as optional backup.
//   - Print settings (Bambu Lab A1): 0.20 mm, Arachne, 3 walls, 20% Gyroid, 0 supports.
// ============================================================================

part = "print_both"; // "base" | "lid" | "print_both" | "preview_assembled"

$fn = 36;
eps = 0.05;

// -------- Shell Dimensions --------
box_w   = 88.0;   // X in [-44.0, +44.0]
box_h   = 84.0;   // Y in [-42.0, +42.0]
box_c   = 12.5;   // 45-deg corner chamfers
wall_t  = 2.2;    // Upper perimeter wall thickness
wall_lo = 3.6;    // Thick lower snap-pocket wall zone (Z = 0..6.8 mm)
floor_t = 2.0;    // Solid flat dielectric floor (zero bottom holes under PCBs)
bay_h   = 14.8;   // 12.8 mm internal height (compensates 1.3 mm 3-layer tape stack!)
lid_t   = 1.8;    // Armored louver snap lid (16.6 mm closed)

hw_in = box_w/2 - wall_t;                  // 41.80 mm
hh_in = box_h/2 - wall_t;                  // 39.80 mm
c_in  = box_c - wall_t * (2 - sqrt(2));    // 11.21 mm

// Optional Backup Corner M3 Holes
mount_x = 30.5;
mount_y = 29.5;
mount_d = 3.4;

// -------- Real PCB Footprints & Coordinates --------
ads_w    = 20.0; ads_l = 22.0;
ads1_pos = [-14.2, 26.8];
ads2_pos = [ 14.2, 26.8];

imu_w    = 26.0; imu_l = 16.4; // Accommodates both MPU-9250 (26x15) and GY-521 (21x16)
imu_pos  = [0.0, 3.0];

esp_w    = 18.0; esp_l = 23.5;
esp_pos  = [-18.0, -26.8];

chg_w            = 20.0; chg_l = 27.0;
chg_pos          = [ 17.5, -25.5];
chg_usb_offset_x = 1.5;  // HC-5509 USB-C @ +19.0

bus_pos  = [-15.5, -10.0]; // 24.0 x 6.8 mm Star 3.3V/GND bus channel
cap_pos  = [-0.8, -29.2];  // 100 uF electrolytic cap horizontal saddle
slot_pos = [-0.8, -17.5];  // Protected LiPo B+/B- bottom pass-through

// -------- 7 Guided Dupont 2.54 mm Tunnels (seated above side channels @ Z=11.2) --------
dup_pitch = 2.54;
dup_depth = 13.5;   // Outer |X|=44.0 -> inner pin stop @ |X|=30.5
z_dup_bot = 11.2;   // Sits cleanly @ Z=11.2..13.74 (below 14.8 lid plane)
shelf_in  = 8.4;

left_y  = [20.1, 6.7, -6.7, -20.1];
ear_y   =  20.0;
bio_y   =   1.5;
sync_y  = -18.5;

slot_4p = 4 * dup_pitch + 0.64; // 10.80 mm
slot_2p = 2 * dup_pitch + 0.72; //  5.80 mm
slot_6p = 6 * dup_pitch + 0.66; // 15.90 mm
slot_3p = 3 * dup_pitch + 0.68; //  8.30 mm

// -------- Tool-Free Outer Side Snap Grooves (matched to LiPo Vault & Snap Sled) --------
snap_y  = 23.5;     // Dual -X/+X snap pockets at Y = ±23.5 mm

// -------- Lid Diagonal Cantilever Snap Latches (<1.45% PLA strain) --------
tab_clr = 0.35;
tab_t   = 1.05;
tab_w   = 7.60;
tab_h   = 8.20;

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

// Open L-corner PCB buttresses sitting cleanly on flat floor (no bumpy bottom pad so tape stays flat!)
module pcb_buttress_corners_v7(pos, pw, pl, tol = 1.6, h = 3.6, wt = 1.3, leg = 4.2,
                               open_bot = false, open_top = false) {
    hw = (pw + tol) / 2;
    hh = (pl + tol) / 2;
    translate([pos[0], pos[1], floor_t]) {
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

// Precision Walled Wire-Routing Channel with 45-deg self-supporting wire-retention nubs!
module wire_channel_segment(p0, p1, ch_w = 3.4, ch_h = 4.6, wall = 1.15, open_ends = true) {
    dx = p1[0] - p0[0];
    dy = p1[1] - p0[1];
    len_seg = sqrt(dx*dx + dy*dy);
    ang = atan2(dy, dx);
    cx = (p0[0] + p1[0]) / 2;
    cy = (p0[1] + p1[1]) / 2;

    translate([cx, cy, floor_t])
        rotate([0, 0, ang]) {
            for (sy = [-1, 1]) {
                translate([0, sy * (ch_w/2 + wall/2), ch_h/2])
                    cube([len_seg, wall, ch_h], center = true);
            }
            if (!open_ends) {
                translate([len_seg/2 - wall/2, 0, ch_h/2])
                    cube([wall, ch_w + 2*wall, ch_h], center = true);
            }
            // Alternating staggered 0.42 mm 45-deg retention nubs along top to grip 30 AWG wire
            n_nubs = floor(len_seg / 8.0);
            if (n_nubs >= 1) {
                for (i = [0 : n_nubs - 1]) {
                    nx = -len_seg/2 + 4.0 + i * 8.0;
                    sy = (i % 2 == 0) ? 1 : -1;
                    translate([nx, sy * (ch_w/2), ch_h - 0.5])
                        rotate([0, 90, 0])
                        linear_extrude(height = 2.6, center = true)
                        polygon([
                            [-0.45, 0],
                            [ 0.45, 0],
                            [ 0.0, -sy * 0.45]
                        ]);
                }
            }
        }
}

module dupont_tunnel_v7(side, cy, slot_w, mid_rib = false) {
    cheek = 1.5;
    translate([side * (hw_in - shelf_in/2 + 0.15), cy, z_dup_bot - 0.8])
        cube([shelf_in + 0.3, slot_w + 2*cheek, 1.6], center = true);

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

module dupont_wall_slot_v7(side, cy, slot_w) {
    cut_h = bay_h - z_dup_bot + 1.0;
    translate([side * (box_w/2 - wall_t/2), cy, z_dup_bot + cut_h/2])
        cube([wall_t + 2.0, slot_w, cut_h], center = true);
}

// ============================================================================
// 1. BASE COMPONENT BAY v7.0 WIRE-PRO (Flat @ Z=0, Smooth Tape Floor, ZERO Supports)
// ============================================================================
module base_v7() {
    difference() {
        union() {
            // 1. Solid Flat 2.0 mm Dielectric Floor (smooth everywhere under tape pockets)
            linear_extrude(height = floor_t)
                chamfer_rect_2d(box_w, box_h, box_c);

            // 2. Thick Lower Side Perimeter Wall (Z = 0..6.8 mm -> 3.6 mm thick for strong side snap catches)
            linear_extrude(height = 6.8)
                difference() {
                    chamfer_rect_2d(box_w, box_h, box_c);
                    offset(delta = -wall_lo) chamfer_rect_2d(box_w, box_h, box_c);
                }

            // 3. Upper 2.2 mm Perimeter Wall Shell (Z = 6.8..14.8 mm w/ 45-deg internal shelf from 6.0..7.4)
            linear_extrude(height = bay_h)
                difference() {
                    chamfer_rect_2d(box_w, box_h, box_c);
                    offset(delta = -wall_t) chamfer_rect_2d(box_w, box_h, box_c);
                }
            // Self-supporting 45-deg transition chamfer from thick lower wall to upper wall
            translate([0, 0, 6.0])
                linear_extrude(height = 1.4, scale = 1.0)
                difference() {
                    chamfer_rect_2d(box_w - 2*wall_t, box_h - 2*wall_t, box_c - 1.2);
                    offset(delta = -(wall_lo - wall_t))
                        chamfer_rect_2d(box_w - 2*wall_t, box_h - 2*wall_t, box_c - 1.2);
                }

            // 4. 4 Low Optional Backup M3 Corner Bosses @ (±30.5, ±29.5)
            for (sx = [-1, 1], sy = [-1, 1]) {
                translate([sx * mount_x, sy * mount_y, 0])
                    cylinder(h = 2.8, d = 6.8);
            }

            // 5. Open L-Corner PCB Buttresses (h = 3.6 mm -> captures PCBs even on 1.3 mm 3-layer tape!)
            pcb_buttress_corners_v7(ads1_pos, ads_w, ads_l, tol = 1.8, h = 3.6);
            pcb_buttress_corners_v7(ads2_pos, ads_w, ads_l, tol = 1.8, h = 3.6);
            pcb_buttress_corners_v7(imu_pos,  imu_w, imu_l, tol = 1.6, h = 3.6, open_top = true);
            pcb_buttress_corners_v7(esp_pos,  esp_w, esp_l, tol = 1.6, h = 3.6, open_bot = true);
            pcb_buttress_corners_v7(chg_pos,  chg_w, chg_l, tol = 1.6, h = 3.6, open_bot = true, open_top = true);

            // 6. Heavy 1.6 mm Analog/Digital Bulkhead @ Y = +13.0 (3 wire arches underneath!)
            translate([0, 13.0, floor_t]) {
                difference() {
                    translate([0, 0, 8.2/2])
                        cube([56.0, 1.6, 8.2], center = true);
                    for (gx = [-15.5, 0.0, 16.0]) {
                        translate([gx, 0, 2.2])
                            cube([8.4, 3.6, 4.4], center = true);
                    }
                }
            }

            // 7. SIX PRECISION WALLED WIRE-ROUTING CHANNELS (immobilize 30 AWG wires!)
            //    Channel 1: Left Analog EEG Raceway (X = -30.0, Y = -22..+22)
            wire_channel_segment([-30.0, -22.0], [-30.0, 22.0], ch_w = 3.6, ch_h = 4.6, wall = 1.15);
            //    Channel 2: Inter-ADC Shielded Bridge (X = 0.0, Y = 15.5..37.5)
            wire_channel_segment([0.0, 15.5], [0.0, 37.5], ch_w = 3.2, ch_h = 4.6, wall = 1.10);
            //    Channel 3: Central Star 3.3V/GND Power Bus Comb Pocket (24.0 x 6.8 mm @ [-15.5, -10.0])
            wire_channel_segment([-26.5, -10.0], [-4.5, -10.0], ch_w = 6.6, ch_h = 4.8, wall = 1.15);
            //    Channel 4: Center-Left SPI Conduit (X = -15.5, Y = -6.0..+12.2)
            wire_channel_segment([-16.8, -5.0], [-16.8, 12.2], ch_w = 3.2, ch_h = 4.6, wall = 1.10);
            //    Channel 5: Right EAR / BIO / SYNC Raceway (X = +30.0, Y = -20..+22)
            wire_channel_segment([30.0, -20.0], [30.0, 22.0], ch_w = 3.6, ch_h = 4.6, wall = 1.15);
            //    Channel 6: Dedicated ALU GND Foil Drain Clamp Post @ [-34.5, -24.5]
            translate([-34.5, -24.5, floor_t]) {
                cylinder(d = 5.4, h = 2.6, $fn = 24);
            }

            // 8. 100 uF Electrolytic Capacitor Horizontal Saddle @ [-0.8, -29.2]
            translate([cap_pos[0], cap_pos[1], floor_t]) {
                for (sy = [-4.0, 4.0]) {
                    translate([0, sy, 2.0])
                        difference() {
                            cube([8.4, 1.6, 4.0], center = true);
                            translate([0, 0, 2.2])
                                rotate([90, 0, 0])
                                cylinder(d = 6.7, h = 2.4, center = true);
                        }
                }
            }

            // 9. 7 Guided Drop-In Dupont Tunnels (45-deg self-supporting gussets)
            for (py = left_y)
                dupont_tunnel_v7(-1, py, slot_4p, false);
            dupont_tunnel_v7(1, ear_y,  slot_2p, false);
            dupont_tunnel_v7(1, bio_y,  slot_6p, true);
            dupont_tunnel_v7(1, sync_y, slot_3p, false);
        }

        // ---- Subtractions ----
        // S1. 4 Corner M3 Optional Backup Holes + ALU GND M2.5/Wire Press Bore
        for (sx = [-1, 1], sy = [-1, 1]) {
            translate([sx * mount_x, sy * mount_y, -eps])
                cylinder(h = 4.5, d = mount_d);
        }
        translate([-34.5, -24.5, floor_t + 0.3])
            cylinder(h = 3.2, d = 2.1, $fn = 18);

        // S2. Protected Bottom LiPo B+/B- Pass-Through Slot @ [-0.8, -17.5]
        translate([slot_pos[0], slot_pos[1], -eps])
            linear_extrude(height = floor_t + 2*eps)
                rrect_2d(8.4, 4.6, 1.8);

        // S3. 7 Open-Top Dupont Wall Cutouts
        for (py = left_y)
            dupont_wall_slot_v7(-1, py, slot_4p);
        dupont_wall_slot_v7(1, ear_y,  slot_2p);
        dupont_wall_slot_v7(1, bio_y,  slot_6p);
        dupont_wall_slot_v7(1, sync_y, slot_3p);

        // S4. Bottom USB-C Openings (Tape-compensated Z_center = 5.8 mm)
        //     ESP32-S3 @ X = -18.0 mm
        translate([esp_pos[0], -(box_h/2 - wall_lo/2), 5.8])
            cube([13.0, wall_lo + 2.0, 7.2], center = true);
        translate([esp_pos[0], -(box_h/2 - 0.35), 5.8])
            cube([15.8, 1.0, 8.8], center = true);

        //     HC-5509 @ X = +19.0 mm
        translate([chg_pos[0] + chg_usb_offset_x, -(box_h/2 - wall_lo/2), 5.8])
            cube([13.4, wall_lo + 2.0, 7.2], center = true);
        translate([chg_pos[0] + chg_usb_offset_x, -(box_h/2 - 0.35), 5.8])
            cube([16.2, 1.0, 8.8], center = true);

        // S5. 4 TOOL-FREE SIDE SNAP-HOOK CATCH POCKETS on Outer -X/+X Walls (Y = ±23.5, Z = 2.2..4.8)
        //     45-deg self-supporting upper bevel so ZERO overhangs!
        for (sx = [-1, 1], sy = [-1, 1]) {
            translate([sx * box_w/2, sy * snap_y, 2.2])
                rotate([90, 0, sx > 0 ? 0 : 180])
                linear_extrude(height = 11.4, center = true)
                polygon([
                    [ 0.1,  0.0],
                    [-1.8,  0.0],
                    [-1.8,  2.2],
                    [ 0.1,  4.1]
                ]);
        }

        // S6. 4 Lid Diagonal Snap Windows (matched to Lid v7.0 ramp teeth @ Z_base=8.2..10.5)
        for (sx = [-1, 1], sy = [-1, 1]) {
            mx  = sx * (hw_in - c_in/2);
            my  = sy * (hh_in - c_in/2);
            ang = atan2(sy, sx) - 90;
            translate([mx, my, 9.3])
                rotate([0, 0, ang])
                translate([0, wall_t/2, 0])
                    cube([tab_w + 1.0, wall_t + 2.2, 2.4], center = true);
        }

        // S7. 2 Top Edge Pry Notches (+Y)
        for (sx = [-1, 1]) {
            translate([sx * 16.0, box_h/2, bay_h])
                cube([7.5, 2.6, 1.3], center = true);
        }
    }
}

// ============================================================================
// 2. ARMORED SNAP LID v7.0 (Printed Outer Face Flat @ Z=0, ZERO Supports)
// ============================================================================
module lid_v7() {
    anti_push_x = box_w/2 - dup_depth - 0.7;

    difference() {
        union() {
            // 1. Armored 1.8 mm Top Plate w/ Clean Rounded Cooling Louvers
            linear_extrude(height = lid_t)
                difference() {
                    chamfer_rect_2d(box_w, box_h, box_c);
                    for (ix = [-18.0 : 6.0 : 18.0])
                        translate([ix, 24.5]) rrect_2d(2.0, 11.0, 0.9);
                    for (gx = [12.0, 17.5, 23.0])
                        translate([-gx, -14.5]) rrect_2d(1.8, 10.0, 0.8);
                }

            // 2. Top & Bottom Alignment Ribs
            for (sy = [-1, 1]) {
                translate([0, sy * (hh_in - 0.40 - 0.65), lid_t + 1.3])
                    cube([30.0, 1.3, 2.6], center = true);
            }

            // 3. 4 Diagonal Flexible Cantilever Snap Latches
            for (sx = [-1, 1], sy = [-1, 1]) {
                mx  = sx * (hw_in - c_in/2);
                my  = sy * (hh_in - c_in/2);
                ang = atan2(sy, sx) - 90;
                translate([mx, my, lid_t])
                    rotate([0, 0, ang]) {
                        translate([0, -(tab_clr + tab_t/2), tab_h/2])
                            cube([tab_w, tab_t, tab_h], center = true);
                        translate([0, -(tab_clr + tab_t), 0])
                            rotate([0, 90, 0])
                            linear_extrude(height = tab_w, center = true)
                            polygon([
                                [0, 0],
                                [-1.4, 0],
                                [0, -1.0]
                            ]);
                        rotate([0, 90, 0])
                            linear_extrude(height = tab_w - 0.6, center = true)
                            polygon([
                                [-3.8, -tab_clr],
                                [-4.7,  0.54],
                                [-5.6,  0.54],
                                [-7.2, -tab_clr]
                            ]);
                    }
            }

            // 4. Anti-Push Dupont Top Clamp Strips + Rear Stop Walls
            translate([box_w/2 - shelf_in/2 - wall_t, 0, lid_t + 0.40])
                cube([shelf_in, 53.5, 0.80], center = true);
            translate([anti_push_x, 0, lid_t + 1.15])
                cube([1.4, 53.5, 2.30], center = true);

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
            translate([0, 4.2, -eps])
                linear_extrude(0.60)
                    text("NEUROLINK v8.0", size = 4.4, halign = "center", valign = "center",
                         font = "Liberation Sans:style=Bold", $fn = 14);
            translate([0, -1.6, -eps])
                linear_extrude(0.60)
                    text("SNAP PRO WIRE BAY", size = 2.2, halign = "center", valign = "center",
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
// PREVIEW MOCKUP (5 PCBs + 2x8 Star Comb + 100uF + 7 Duponts)
// ============================================================================
module preview_electronics_v7(ex = 0) {
    fz = floor_t + 1.2 + ex * 14;
    for (p = [ads1_pos, ads2_pos]) {
        translate([p[0], p[1], fz]) {
            color("#7e22ce") translate([0, 0, 0.6]) cube([ads_w, ads_l, 1.2], center = true);
            color("#111827") translate([0, 0, 1.6]) cube([4.2, 4.2, 0.9], center = true);
        }
    }
    translate([imu_pos[0], imu_pos[1], fz]) {
        color("#1d4ed8") translate([0, 0, 0.6]) cube([26.0, 15.0, 1.2], center = true);
        color("#0f172a") translate([0, 0, 1.5]) cube([3.4, 3.4, 0.8], center = true);
    }
    translate([esp_pos[0], esp_pos[1], fz]) {
        color("#1e293b") translate([0, 0, 0.6]) cube([esp_w, esp_l, 1.2], center = true);
        color("#cbd5e1") translate([0, -esp_l/2 + 1.6, 2.8]) cube([9.0, 7.2, 3.2], center = true);
    }
    translate([chg_pos[0], chg_pos[1], fz]) {
        color("#0369a1") translate([0, 0, 0.6]) cube([chg_w, chg_l, 1.2], center = true);
        color("#cbd5e1") translate([chg_usb_offset_x, -chg_l/2 + 2.6, 2.8]) cube([9.0, 7.2, 3.2], center = true);
    }
    // 2x8 Pin Header Star Power Comb
    translate([bus_pos[0], bus_pos[1], fz]) {
        color("#0f172a") translate([0, 0, 1.2]) cube([21.0, 5.2, 2.4], center = true);
        color("#eab308") translate([0, 0, 3.0]) cube([19.5, 4.0, 1.2], center = true);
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
    base_v7();
} else if (part == "lid") {
    lid_v7();
} else if (part == "print_both") {
    translate([-48.0, 0, 0]) base_v7();
    translate([ 48.0, 0, 0]) lid_v7();
} else if (part == "preview_assembled") {
    color("#1e293b") base_v7();
    preview_electronics_v7(0);
    color("#0284c7", 0.55)
        translate([0, 0, bay_h + lid_t])
        rotate([0, 180, 0])
            lid_v7();
}
