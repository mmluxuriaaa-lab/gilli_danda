use macroquad::prelude::*;

pub fn setup_3d_camera(gilli_z: f32, gilli_y: f32, is_flying: bool) {
    let cam_pos = if is_flying {
        vec3(0.0, (gilli_y * 0.45 + 3.2).max(2.6), gilli_z - 7.5)
    } else {
        vec3(0.8, 3.0, -6.5)
    };
    let target = if is_flying {
        vec3(0.0, gilli_y * 0.5 + 0.8, gilli_z + 12.0)
    } else {
        vec3(0.0, 1.4, 14.0)
    };

    set_camera(&Camera3D {
        position: cam_pos,
        up: vec3(0.0, 1.0, 0.0),
        target,
        fovy: 52.0_f32.to_radians(),
        ..Default::default()
    });
}

pub fn draw_3d_environment(theme: i32, target_z: f32) {
    let (ground_col, pitch_col, tree_col, mountain_col) = match theme {
        0 => (
            Color::from_rgba(56, 142, 60, 255),
            Color::from_rgba(195, 155, 105, 255),
            Color::from_rgba(27, 94, 32, 255),
            Color::from_rgba(85, 139, 95, 255),
        ),
        1 => (
            Color::from_rgba(95, 70, 55, 255),
            Color::from_rgba(210, 145, 95, 255),
            Color::from_rgba(120, 55, 35, 255),
            Color::from_rgba(130, 65, 85, 255),
        ),
        2 => (
            Color::from_rgba(225, 175, 95, 255),
            Color::from_rgba(195, 140, 65, 255),
            Color::from_rgba(85, 130, 55, 255),
            Color::from_rgba(205, 150, 75, 255),
        ),
        3 => (
            Color::from_rgba(235, 245, 255, 255),
            Color::from_rgba(185, 210, 230, 255),
            Color::from_rgba(155, 195, 220, 255),
            Color::from_rgba(190, 215, 240, 255),
        ),
        _ => (
            Color::from_rgba(25, 75, 48, 255),
            Color::from_rgba(110, 90, 70, 255),
            Color::from_rgba(18, 50, 35, 255),
            Color::from_rgba(30, 42, 80, 255),
        ),
    };

    // Wide 3D Ground & Central Village Pitch
    draw_cube(vec3(0.0, -0.25, 120.0), vec3(180.0, 0.5, 320.0), None, ground_col);
    draw_cube(vec3(0.0, -0.22, 120.0), vec3(5.2, 0.52, 320.0), None, pitch_col);

    // 3D Distance Lines along Pitch
    for m in 1..25 {
        let z = (m * 10) as f32;
        draw_cube(vec3(0.0, 0.05, z), vec3(5.4, 0.04, 0.18), None, WHITE);
    }

    // 3D Trees & Village Pillars on Left & Right Sides
    for i in 0..22 {
        let z = 12.0 + (i as f32 * 12.0);
        for side in [-1.0_f32, 1.0_f32] {
            let x = side * (9.5 + ((i % 3) as f32 * 3.5));
            draw_cylinder(vec3(x, 0.0, z), 0.35, 0.45, 2.6, None, BROWN);
            draw_sphere(vec3(x, 3.2, z), 1.8, None, tree_col);
        }
    }

    // Distant 3D Mountains
    for i in -3..=3 {
        let mx = i as f32 * 26.0;
        draw_cube(vec3(mx, 7.0, 240.0), vec3(24.0, 16.0, 12.0), None, mountain_col);
    }

    // 3D Target Red Flag Gate
    draw_cylinder(vec3(-2.6, 0.0, target_z), 0.12, 0.12, 4.2, None, WHITE);
    draw_cylinder(vec3(2.6, 0.0, target_z), 0.12, 0.12, 4.2, None, WHITE);
    draw_cube(vec3(0.0, 3.9, target_z), vec3(5.4, 0.55, 0.15), None, RED);
}

pub fn draw_3d_player_and_danda(swing_stage: i32) {
    let px = -0.85;
    // Legs (Dhoti)
    draw_cylinder(vec3(px - 0.18, 0.0, 0.0), 0.12, 0.14, 0.95, None, WHITE);
    draw_cylinder(vec3(px + 0.18, 0.0, 0.0), 0.12, 0.14, 0.95, None, WHITE);
    // Kurta Body
    draw_cylinder(vec3(px, 0.95, 0.0), 0.28, 0.24, 0.95, None, Color::from_rgba(255, 135, 20, 255));
    // Head & Royal Pagdi
    draw_sphere(vec3(px, 2.15, 0.0), 0.26, None, Color::from_rgba(235, 180, 130, 255));
    draw_cylinder(vec3(px, 2.32, 0.0), 0.30, 0.28, 0.22, None, RED);
    draw_sphere(vec3(px + 0.12, 2.45, 0.05), 0.12, None, GOLD);

    // 3D Danda (Stick)
    let danda_pos = match swing_stage {
        0 => vec3(-0.35, 0.65, 0.15),
        1 => vec3(-0.20, 1.35, 0.35),
        _ => vec3(0.10, 1.15, 0.85),
    };
    let danda_size = match swing_stage {
        0 => vec3(0.14, 1.35, 0.14),
        1 => vec3(0.14, 0.14, 1.45),
        _ => vec3(1.45, 0.14, 0.14),
    };
    draw_cube(danda_pos, danda_size, None, Color::from_rgba(110, 62, 30, 255));
}

pub fn draw_3d_fielder(fx: f32, fz: f32, jump_y: f32) {
    draw_cylinder(vec3(fx - 0.15, jump_y, fz), 0.11, 0.12, 0.85, None, DARKBLUE);
    draw_cylinder(vec3(fx + 0.15, jump_y, fz), 0.11, 0.12, 0.85, None, DARKBLUE);
    draw_cylinder(vec3(fx, jump_y + 0.85, fz), 0.25, 0.22, 0.85, None, Color::from_rgba(25, 145, 85, 255));
    draw_sphere(vec3(fx, jump_y + 1.92, fz), 0.23, None, Color::from_rgba(225, 170, 120, 255));
    draw_cylinder(vec3(fx, jump_y + 2.08, fz), 0.26, 0.24, 0.12, None, YELLOW);
}

pub fn draw_3d_gilli_and_ring(gx: f32, gy: f32, gz: f32, spin: f32, rx: f32, ry: f32, rz: f32, ring_active: bool) {
    // Ground Shadow directly below Gilli
    let shadow_r = (0.45 - (gy * 0.04)).clamp(0.15, 0.45);
    draw_cylinder(vec3(gx, 0.02, gz), shadow_r, shadow_r, 0.02, None, Color::new(0.0, 0.0, 0.0, 0.35));

    // 3D Gilli (Golden wood with brown tapered tips)
    let tilt_x = spin.cos() * 0.55;
    let tilt_z = spin.sin() * 0.55;
    draw_cube(vec3(gx, gy, gz), vec3(0.18 + tilt_x.abs() * 0.3, 0.18, 0.55 + tilt_z.abs() * 0.3), None, GOLD);
    draw_cube(vec3(gx, gy, gz + 0.32), vec3(0.11, 0.11, 0.16), None, BROWN);
    draw_cube(vec3(gx, gy, gz - 0.32), vec3(0.11, 0.11, 0.16), None, BROWN);

    // 3D Golden Bonus Ring
    if ring_active {
        draw_cube_wires(vec3(rx, ry, rz), vec3(1.6, 1.6, 0.25), GOLD);
        draw_sphere(vec3(rx, ry, rz), 0.35, None, ORANGE);
    }
}
