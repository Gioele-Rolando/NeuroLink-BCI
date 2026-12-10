// Copyright (c) 2026 Gioele Rolando (@Gioele-Rolando)
// NeuroLink BCI v4.2 | Licensed under CC BY-NC-SA 4.0
// https://github.com/Gioele-Rolando/NeuroLink-BCI

// ============================================================================
// 04_Component_Bay_v4_2_HexLight.scad
// NeuroLink Ultracortex Mark IV - Component Bay v4.2 Hex-Light (Zero-Screw PCBs)
//
// Design Constraints (from real measured modules + strict 20-30 g PLA budget):
//   - Footprint: 82.0 x 80.0 x 13.8 mm closed (12.5 mm corner chamfers)
//   - Zero screws for PCBs (3M/foam double-sided tape inside generous open L-corners):
//       * 2x CJMCU-1220  (20.0 x 22.0 mm, tol=2.0 mm) @ [-12.6, 25.2], [12.6, 25.2]
//       * 1x MPU-9250    (26.0 x 15.0 mm bare, tol=1.6 mm) @ [0.0, 1.5] + 2x Ø2.1 pips
//       * 1x ESP32-S3    (18.0 x 23.5 mm, tol=1.4 mm) @ [-12.5, -26.85], USB-C @ -12.5
//       * 1x HC-5509     (20.0 x 27.0 mm, tol=1.6 mm) @ [13.2, -25.10], USB-C +1.5 -> +14.7
//   - 7 Drop-in glued Dupont pockets (z_dup_bot=9.5, shelf_in=7.6, dup_depth=13.5):
//       * Left (X=-41): CH1=19.8, CH2=6.6, CH3=-6.6, CH4=-19.8
//       * Right (X=+41): EAR=19.0, BIO=1.0, SYNC=-18.0
//   - Anti-push Dupont stop rib on Lid v4.2 (1.1 mm x 1.7 mm at |X|=26.7) + 0.4 mm press strip
//   - 4 Flexible diagonal Snap Tabs w/ fillet gusset roots (ZERO lid screws)
//   - 4 Free Corner M3 holes (Ø3.4 mm) @ (±30.5, ±29.5) for Spider Mount / Future LiPo Pod
//   - 100 uF + 1.65V REF low compact guide @ [0.2, -25.5]
//   - Bottom LiPo wire pass-through slot @ [-5.5, -10.5]
// ============================================================================

part = "print_both"; // "base" | "lid" | "print_both" | "preview_assembled"

$fn = 32;

// Shell Dimensions
box_w   = 82.0;
box_h   = 80.0;
box_c   = 12.5;
wall_t  = 1.4;
floor_t = 1.2;
bay_h   = 12.6;
lid_t   = 1.2;

// 4 Corner M3 Mounts
mount_x = 30.5;
mount_y = 29.5;
mount_d = 3.4;

// Real PCB footprints & bay coords
ads_w    = 20.0; ads_l = 22.0;
ads1_pos = [-12.6, 25.2];
ads2_pos = [ 12.6, 25.2];

imu_w       = 26.0; imu_l = 15.0;
imu_pos     = [0.0, 1.5];
imu_hole_dx = 10.16;
imu_hole_y  = -4.40;

esp_w   = 18.0; esp_l = 23.5;
esp_pos = [-12.5, -26.85];

chg_w            = 20.0; chg_l = 27.0;
chg_pos          = [13.2, -25.10];
chg_usb_offset_x = 1.5;

// Dupont side pockets
z_dup_bot = 9.5;
shelf_in  = 7.6;
dup_depth = 13.5;
left_y    = [19.8, 6.6, -6.6, -19.8];
ear_y     = 19.0;
bio_y     = 1.0;
sync_y    = -18.0;

// Lid snap & anti-push params
tab_clr = 0.38;
tab_t   = 1.10;
tab_w   = 7.40;
tab_h   = 6.80;

// -------- 2D Helpers --------
module chamfer_rect_2d(w, h, c) {
    hw = w/2; hh = h/2;
    polygon([
        [-hw+c, -hh], [hw-c, -hh], [hw, -hh+c],
        [hw, hh-c], [hw-c, hh], [-hw+c, hh],
        [-hw, hh-c], [-hw, -hh+c]
    ]);
}

module hex_grid_2d(nx, ny, pitch_x, pitch_y, hex_d) {
    for (ix = [-nx : nx], iy = [-ny : ny]) {
        off = ((iy + 100) % 2) * (pitch_x / 2);
        translate([ix * pitch_x + off, iy * pitch_y])
            circle(d=hex_d, $fn=6);
    }
}

// Open L-corner locator (4 outer brackets, open sides & open center for zero interference + tape)
module l_corner_guides(cx, cy, pw, pl, tol, rib_h=2.0, rib_t=1.0, leg=3.6, open_bottom=false) {
    hw = (pw + tol) / 2;
    hh = (pl + tol) / 2;
    translate([cx, cy, floor_t]) {
        for (sx = [-1, 1], sy = (open_bottom ? [1] : [-1, 1])) {
            // X-leg along top/bottom edge
            translate([sx*hw - (sx>0 ? leg : 0), sy*(hh + rib_t/2) - rib_t/2, 0])
                cube([leg + (sx>0 ? rib_t : 0), rib_t, rib_h]);
            // Y-leg along left/right edge
            translate([sx*(hw + rib_t/2) - rib_t/2, sy*hh - (sy>0 ? leg : 0), 0])
                cube([rib_t, leg + (sy>0 ? rib_t : 0), rib_h]);
        }
        if (open_bottom) {
            // Keep lower left/right Y guide nibs near -Y edge without blocking bottom USB-C face
            for (sx = [-1, 1])
                translate([sx*(hw + rib_t/2) - rib_t/2, -hh + 1.5, 0])
                    cube([rib_t, 3.5, rib_h]);
        }
    }
}

// Drop-in Dupont Pocket U-cradle attached to X outer wall
// side = -1 (left X=-41) or +1 (right X=+41)
module dupont_pocket_supports(side, cy, slot_w) {
    wall_x = side * (box_w/2);
    ck_t   = 1.15;
    sh_z   = z_dup_bot - 1.1; // shelf underside -> floor of Dupont sits at z_dup_bot=9.5
    inner_x = side < 0 ? (wall_x + dup_depth) : (wall_x - dup_depth);
    shelf_w = shelf_in;

    // 2 Side guide cheeks preventing side twist (X from outer wall inward shelf_in)
    for (sy = [-1, 1]) {
        y0 = cy + sy*(slot_w/2) + (sy>0 ? 0 : -ck_t);
        translate([side < 0 ? wall_x + wall_t - 0.1 : wall_x - wall_t - shelf_w + 0.1, y0, sh_z])
            cube([shelf_w, ck_t, bay_h - sh_z]);
    }
    // Horizontal bottom ledge at Z = z_dup_bot - 1.1 .. z_dup_bot supporting Dupont housing
    translate([side < 0 ? wall_x + wall_t - 0.1 : wall_x - wall_t - shelf_w + 0.1, cy - slot_w/2 - ck_t, sh_z])
        cube([shelf_w, slot_w + 2*ck_t, 1.1]);
}

// Diagonal snap window location (matched to Lid v4.2 tooth Z)
module dupont_snap_placeholder() {}

module base_v42() {
    difference() {
        union() {
            // 1. Hex-lightweight Floor (1.2 mm)
            linear_extrude(height=floor_t)
                difference() {
                    chamfer_rect_2d(box_w, box_h, box_c);
                    // Interior hex grid restricted safely away from edges, M3 bosses & Dupont zones
                    intersection() {
                        chamfer_rect_2d(box_w - 2*wall_t - 6.0, box_h - 2*wall_t - 6.0, box_c);
                        union() {
                            // Upper ADC hex field
                            translate([0, 25.0]) hex_grid_2d(2, 2, 10.5, 9.2, 6.4);
                            // Middle IMU/wiring hex field
                            translate([0, 2.0]) hex_grid_2d(3, 1, 10.5, 9.2, 6.0);
                            // Lower ESP / Charger hex field (skipping [-5.5,-10.5] slot zone & [0.2,-25.5] cap pad)
                            translate([-12.5, -26.5]) hex_grid_2d(1, 2, 9.2, 8.2, 5.4);
                            translate([ 13.2, -25.0]) hex_grid_2d(1, 2, 9.2, 8.2, 5.4);
                        }
                    }
                }

            // 2. Slim Outer Perimeter Shell Wall (1.4 mm thick, bay_h=12.6 mm)
            linear_extrude(height=bay_h)
                difference() {
                    chamfer_rect_2d(box_w, box_h, box_c);
                    chamfer_rect_2d(box_w - 2*wall_t, box_h - 2*wall_t, box_c - wall_t*0.6);
                }

            // 3. 4 Corner M3 Mounting Bosses (completely clear of all PCBs)
            for (sx = [-1, 1], sy = [-1, 1]) {
                translate([sx*mount_x, sy*mount_y, 0])
                    cylinder(h=4.2, d=6.6);
                // Small diagonal stiffener rib connecting M3 boss to chamfer wall
                translate([sx*mount_x, sy*mount_y, 0])
                    rotate([0, 0, atan2(sy, sx)])
                    translate([0, -0.7, 0])
                        cube([4.6, 1.4, 3.6]);
            }

            // 4. Open L-Corner Guides for ZERO-SCREW Foam-Tape PCBs
            // 2x CJMCU-1220 (tol=2.0 -> 22.0 x 24.0 mm)
            l_corner_guides(ads1_pos[0], ads1_pos[1], ads_w, ads_l, 2.0, rib_h=2.0, rib_t=0.95);
            l_corner_guides(ads2_pos[0], ads2_pos[1], ads_w, ads_l, 2.0, rib_h=2.0, rib_t=0.95);

            // MPU-9250 bare (tol=1.6 -> 27.6 x 16.6 mm) + 2x Ø2.1 x 1.3 mm alignment pips
            l_corner_guides(imu_pos[0], imu_pos[1], imu_w, imu_l, 1.6, rib_h=1.8, rib_t=0.95);
            for (sx = [-1, 1])
                translate([imu_pos[0] + sx*imu_hole_dx, imu_pos[1] + imu_hole_y, floor_t])
                    cylinder(h=1.3, d=2.1, $fn=20);

            // ESP32-S3 (tol=1.4 -> bottom open for flush USB-C cutout)
            l_corner_guides(esp_pos[0], esp_pos[1], esp_w, esp_l, 1.4, rib_h=2.0, rib_t=0.95, open_bottom=true);

            // HC-5509 Charger (tol=1.6 -> bottom open for flush offset USB-C cutout)
            l_corner_guides(chg_pos[0], chg_pos[1], chg_w, chg_l, 1.6, rib_h=2.0, rib_t=0.95, open_bottom=true);

            // 5. Slim Central Divider Y=11.4 (open center corridor for SPI/power harness)
            for (sx = [-1, 1])
                translate([sx*16.0 - 9.0, 10.9, floor_t])
                    cube([18.0, 1.0, 5.2]);

            // 6. Low 100 uF + 1.65V VREF Compact Guide @ [0.2, -25.5]
            translate([0.2, -25.5, floor_t]) {
                for (sx = [-1, 1])
                    translate([sx*2.6 - 0.45, -3.5, 0])
                        cube([0.9, 7.0, 2.2]);
            }

            // 7. 7 Drop-in Dupont Side Pockets (Base holds sides & floor shelf @ Z=9.5 mm)
            for (y0 = left_y)
                dupont_pocket_supports(-1, y0, 10.8);
            dupont_pocket_supports(1, ear_y, 6.2);
            dupont_pocket_supports(1, bio_y, 10.8);
            dupont_pocket_supports(1, sync_y, 10.8);
        }

        // ---- Subtractions ----
        // S1. 4 Free Corner M3 Through-Holes Ø3.4 mm
        for (sx = [-1, 1], sy = [-1, 1])
            translate([sx*mount_x, sy*mount_y, -0.2])
                cylinder(h=5.0, d=mount_d);

        // S2. Bottom LiPo Pass-Through Slot @ [-5.5, -10.5]
        translate([-5.5, -10.5, -0.2])
            hull() {
                translate([-2.5, 0, 0]) cylinder(h=floor_t+0.4, d=4.8);
                translate([ 2.5, 0, 0]) cylinder(h=floor_t+0.4, d=4.8);
            }

        // S3. Drop-in Dupont Wall Cutouts (open to top Z=bay_h so Dupont drops in from above!)
        for (y0 = left_y)
            translate([-(box_w/2 + 0.5), y0 - 10.8/2, z_dup_bot])
                cube([wall_t + 1.0, 10.8, bay_h - z_dup_bot + 0.5]);

        translate([box_w/2 - wall_t - 0.5, ear_y - 6.2/2, z_dup_bot])
            cube([wall_t + 1.0, 6.2, bay_h - z_dup_bot + 0.5]);
        translate([box_w/2 - wall_t - 0.5, bio_y - 10.8/2, z_dup_bot])
            cube([wall_t + 1.0, 10.8, bay_h - z_dup_bot + 0.5]);
        translate([box_w/2 - wall_t - 0.5, sync_y - 10.8/2, z_dup_bot])
            cube([wall_t + 1.0, 10.8, bay_h - z_dup_bot + 0.5]);

        // S4. Bottom USB-C Cutouts (-Y wall):
        //     ESP32-S3 centered at X = -12.5, HC-5509 offset +1.5 -> X = +14.7
        translate([esp_pos[0] - 10.8/2, -(box_h/2 + 0.5), floor_t + 0.8])
            cube([10.8, wall_t + 1.0, 7.2]);
        translate([chg_pos[0] + chg_usb_offset_x - 11.2/2, -(box_h/2 + 0.5), floor_t + 0.8])
            cube([11.2, wall_t + 1.0, 7.2]);

        // S5. Thumb-release Snap Window Reliefs in chamfer wall (Z = 7.9 .. 9.8 matches Lid tooth Z = 8.1 .. 9.6)
        for (sx = [-1, 1], sy = [-1, 1]) {
            translate([sx*(box_w/2 - box_c/2), sy*(box_h/2 - box_c/2), 7.9])
                rotate([0, 0, atan2(sy, sx) - 90])
                translate([-tab_w/2, -2.5, 0])
                    cube([tab_w, 5.0, 1.9]);
        }
    }
}

// -------- LID v4.2 (Printed flat top-face down at Z=0!) --------
module lid_v42() {
    anti_push_x = 26.7; // 41.0 - 14.3 mm -> directly behind 13.5..14 mm Dupont housing

    difference() {
        union() {
            // 1. Chamfered Top Plate (1.2 mm) w/ Hex-Light vents
            linear_extrude(height=lid_t)
                difference() {
                    chamfer_rect_2d(box_w, box_h, box_c);
                    // Interior hex vents (keeping peripheral borders, M3 pads, and text areas solid)
                    intersection() {
                        chamfer_rect_2d(46.0, 56.0, 6.0);
                        union() {
                            translate([0,  21.0]) hex_grid_2d(2, 1, 10.0, 8.8, 5.8);
                            translate([0, -21.0]) hex_grid_2d(2, 1, 10.0, 8.8, 5.8);
                        }
                    }
                }

            // 2. Inner alignment rim (just inside Base wall_t=1.4, skipped along corners & Dupont side cutouts)
            for (sy = [-1, 1])
                translate([-22.0, sy*(box_h/2 - wall_t - 1.3), lid_t])
                    cube([44.0, 1.0, 1.6]);

            // 3. 4 Flexible Diagonal Snap Tabs (with root fillet gussets for fatigue durability)
            for (sx = [-1, 1], sy = [-1, 1]) {
                diag_len = sqrt(box_c*box_c + box_c*box_c);
                cx = sx * (box_w/2 - box_c/2);
                cy = sy * (box_h/2 - box_c/2);
                ang = atan2(sy, sx) - 90;
                // NOTE: In print orientation (Z=0 outer face), chamfer normal points outward (+Y local before rotate).
                translate([cx, cy, lid_t])
                rotate([0, 0, ang]) {
                    // Tab beam sitting just inside outer chamfer wall
                    translate([-tab_w/2, -(wall_t + tab_clr + tab_t), 0]) {
                        cube([tab_w, tab_t, tab_h]);
                        // Root reinforcement fillet gusset (prevents brittle snapping)
                        hull() {
                            cube([tab_w, tab_t + 0.9, 0.4]);
                            translate([0, 0, 1.6]) cube([tab_w, tab_t, 0.1]);
                        }
                        // Outward snap tooth at tip of tab (z_lid 4.2..5.7 -> z_base 8.1..9.6)
                        translate([0.4, tab_t - 0.05, 3.0])
                            cube([tab_w - 0.8, 0.95, 1.5]);
                    }
                }
            }

            // 4. Anti-Push Dupont Top Press Strip + Vertical Rear Stop Ribs (|X| = 26.7 mm)
            //    Note: lid_v42() is flipped rotate([0,180,0]) when closed (X_lid -> -X_base):
            //    So Left Base channels (CH1..CH4, X_base < 0) live on +X_lid, and Right Base ports on -X_lid.
            translate([box_w/2 - shelf_in, -26.0, lid_t])
                cube([shelf_in, 52.0, 0.40]);
            translate([anti_push_x, -25.8, lid_t])
                cube([1.1, 51.6, 1.70]);

            // Right Base ports (EAR, BIO, SYNC, X_base > 0) -> placed on -X_lid
            for (ry = [ear_y, bio_y, sync_y]) {
                sw = (ry == ear_y) ? 6.2 : 10.8;
                translate([-(box_w/2), ry - sw/2, lid_t])
                    cube([shelf_in, sw, 0.40]);
                translate([-(anti_push_x + 1.1), ry - sw/2 - 0.6, lid_t])
                    cube([1.1, sw + 1.2, 1.70]);
            }
        }

        // Engrave Crisp Labels ($fn = 14) on flat top face Z = 0..0.35
        // mirror([1,0,0]) + closed rotate([0,180,0]) cancels X sign, so x_txt == x_base!
        mirror([1, 0, 0]) {
            translate([0, 3.0, -0.05])
                linear_extrude(0.40) text("NEUROLINK v4.2", size=4.6, halign="center", valign="center", font="Liberation Sans:style=Bold", $fn=14);
            // Left Base Channel labels (X_base < 0)
            lbl_l = ["CH1", "CH2", "CH3", "CH4"];
            for (i = [0:3])
                translate([-(box_w/2 - 5.2), left_y[i], -0.05])
                    linear_extrude(0.40) text(lbl_l[i], size=3.4, halign="center", valign="center", font="Liberation Sans:style=Bold", $fn=14);
            // Right Base Port labels (X_base > 0)
            translate([box_w/2 - 5.2, ear_y, -0.05])
                linear_extrude(0.40) text("EAR", size=3.4, halign="center", valign="center", font="Liberation Sans:style=Bold", $fn=14);
            translate([box_w/2 - 5.2, bio_y, -0.05])
                linear_extrude(0.40) text("BIO", size=3.4, halign="center", valign="center", font="Liberation Sans:style=Bold", $fn=14);
            translate([box_w/2 - 5.5, sync_y, -0.05])
                linear_extrude(0.40) text("SYNC", size=3.2, halign="center", valign="center", font="Liberation Sans:style=Bold", $fn=14);
            // USB labels along -Y edge (aligned directly to Base PCBs)
            translate([esp_pos[0], -(box_h/2 - 4.2), -0.05])
                linear_extrude(0.40) text("USB ESP", size=3.0, halign="center", valign="center", font="Liberation Sans:style=Bold", $fn=14);
            translate([chg_pos[0] + chg_usb_offset_x, -(box_h/2 - 4.2), -0.05])
                linear_extrude(0.40) text("USB CHG", size=3.0, halign="center", valign="center", font="Liberation Sans:style=Bold", $fn=14);
        }
    }
}

if (part == "base") {
    base_v42();
} else if (part == "lid") {
    lid_v42();
} else if (part == "print_both") {
    translate([-45.0, 0, 0]) base_v42();
    translate([ 45.0, 0, 0]) lid_v42();
} else if (part == "preview_assembled") {
    color("#1e293b") base_v42();
    color("#0284c7", 0.55)
        translate([0, 0, bay_h + lid_t])
        rotate([0, 180, 0])
            lid_v42();
}
