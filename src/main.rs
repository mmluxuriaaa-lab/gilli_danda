use macroquad::prelude::*;

#[derive(PartialEq, Clone, Copy)]
enum ScreenState {
    LevelMap,
    Playing,
}

#[derive(PartialEq, Clone, Copy)]
enum PlayState {
    Ready,
    Tipped,
    Flying,
    LevelComplete,
    GameOver,
}

struct Cloud {
    x: f32,
    y: f32,
    speed: f32,
    scale: f32,
}

#[macroquad::main("Gilli Danda 3D")]
async fn main() {
    let mut screen = ScreenState::LevelMap;
    let mut state = PlayState::Ready;
    let mut unlocked_level: i32 = 1;
    let mut current_level: i32 = 1;

    let mut gilli_pos = vec2(0.0, 0.0);
    let mut gilli_vel = vec2(0.0, 0.0);
    let mut gilli_angle: f32 = 0.0;
    let mut trail: Vec<Vec2> = Vec::new();

    let mut lives: i32 = 3;
    let mut score: i32 = 0;
    let mut best_score: i32 = 0;
    let mut last_distance: i32 = 0;
    let mut target_meters: i32 = 75;

    let mut ring_pos = vec2(0.0, 0.0);
    let mut ring_collected = false;
    let mut shake_timer: f32 = 0.0;
    let mut power_accuracy: f32 = 0.0;

    let mut clouds = vec![
        Cloud { x: 80.0, y: 130.0, speed: 18.0, scale: 1.0 },
        Cloud { x: 380.0, y: 200.0, speed: 13.0, scale: 0.85 },
        Cloud { x: 700.0, y: 105.0, speed: 22.0, scale: 1.15 },
    ];
    loop {
        let w = screen_width();
        let h = screen_height();
        let ground_y = h * 0.78;
        let start_x = w * 0.16;
        let dt = get_frame_time().min(0.05);

        if shake_timer > 0.0 {
            shake_timer -= dt;
        }

        for c in &mut clouds {
            c.x += c.speed * dt;
            if c.x > w + 130.0 {
                c.x = -130.0;
            }
        }

        // --- SCREEN 1: LEVEL SELECTION MAP ---
        if screen == ScreenState::LevelMap {
            clear_background(Color::from_rgba(30, 60, 114, 255));
            draw_rectangle(0.0, 0.0, w, h * 0.22, Color::from_rgba(20, 40, 80, 255));
            draw_text("GILLI DANDA", w * 0.14, h * 0.10, 48.0, GOLD);
            draw_text("SELECT LEVEL TO PLAY", w * 0.18, h * 0.16, 26.0, WHITE);
            draw_text(&format!("BEST SCORE: {}", best_score), w * 0.24, h * 0.20, 24.0, SKYBLUE);

            let cols = 3;
            let btn_w = (w - 80.0) / 3.0;
            let btn_h = 88.0;
            let start_grid_y = h * 0.26;

            for lvl in 1..=15 {
                let idx = lvl - 1;
                let col = idx % cols;
                let row = idx / cols;
                let bx = 25.0 + (col as f32 * (btn_w + 15.0));
                let by = start_grid_y + (row as f32 * (btn_h + 18.0));

                let is_unlocked = lvl <= unlocked_level;
                let box_color = if is_unlocked {
                    Color::from_rgba(46, 204, 113, 255)
                } else {
                    Color::from_rgba(90, 100, 115, 255)
                };

                // 3D Shadow of Button
                draw_rectangle(bx + 4.0, by + 6.0, btn_w, btn_h, Color::from_rgba(15, 25, 45, 180));
                draw_rectangle(bx, by, btn_w, btn_h, box_color);
                draw_rectangle_lines(bx, by, btn_w, btn_h, 3.0, WHITE);

                let theme_tag = match (lvl - 1) / 2 % 5 {
                    0 => "GAON",
                    1 => "SUNSET",
                    2 => "DESERT",
                    3 => "SNOW",
                    _ => "NIGHT",
                };

                draw_text(&format!("LVL {}", lvl), bx + 16.0, by + 38.0, 28.0, WHITE);
                draw_text(
                    if is_unlocked { theme_tag } else { "LOCKED" },
                    bx + 16.0,
                    by + 68.0,
                    20.0,
                    if is_unlocked { YELLOW } else { LIGHTGRAY },
                );

                if is_unlocked && is_mouse_button_pressed(MouseButton::Left) {
                    let (mx, my) = mouse_position();
                    if mx >= bx && mx <= bx + btn_w && my >= by && my <= by + btn_h {
                        current_level = lvl;
                        lives = 3;
                        state = PlayState::Ready;
                        screen = ScreenState::Playing;
                    }
                }
            }

            next_frame().await;
            continue;
        }

        // --- SCREEN 2: PLAYING GAME ---
        if state == PlayState::Ready {
            gilli_pos = vec2(start_x, ground_y - 12.0);
            gilli_vel = vec2(0.0, 0.0);
            gilli_angle = 0.25;
            trail.clear();
            target_meters = 60 + (current_level * 15);
            ring_pos = vec2(
                start_x + (target_meters as f32 * 4.5),
                ground_y - 185.0 - ((current_level % 3) as f32 * 40.0),
            );
            ring_collected = false;
        }

        if state == PlayState::Tipped {
            let height_above_ground = (ground_y - gilli_pos.y).max(0.0);
            let sweet_spot = 180.0;
            power_accuracy = (1.0 - ((height_above_ground - sweet_spot).abs() / 220.0)).clamp(0.25, 1.0);
        }

        if is_mouse_button_pressed(MouseButton::Left) {
            let (mx, my) = mouse_position();
            // Top-right MAP button click
            if mx >= w - 125.0 && mx <= w - 18.0 && my >= 24.0 && my <= 68.0 {
                screen = ScreenState::LevelMap;
                next_frame().await;
                continue;
            }

            match state {
                PlayState::Ready => {
                    gilli_vel = vec2(40.0, -620.0);
                    state = PlayState::Tipped;
                }
                PlayState::Tipped => {
                    let power_boost = 1.0 + (current_level as f32 * 0.03).min(0.55);
                    gilli_vel = vec2(
                        (700.0 * power_accuracy + 240.0) * power_boost,
                        (-700.0 * power_accuracy - 150.0) * power_boost,
                    );
                    shake_timer = 0.16;
                    state = PlayState::Flying;
                }
                PlayState::LevelComplete => {
                    current_level += 1;
                    if current_level > unlocked_level {
                        unlocked_level = current_level;
                    }
                    state = PlayState::Ready;
                }
                PlayState::GameOver => {
                    lives = 3;
                    score = 0;
                    state = PlayState::Ready;
                }
                _ => {}
            }
        }

        if state == PlayState::Tipped || state == PlayState::Flying {
            gilli_vel.y += 980.0 * dt;
            gilli_pos += gilli_vel * dt;
            gilli_angle += 15.0 * dt;

            if state == PlayState::Flying {
                trail.push(gilli_pos);
                if trail.len() > 22 {
                    trail.remove(0);
                }
                if !ring_collected && gilli_pos.distance(ring_pos) < 44.0 {
                    ring_collected = true;
                    score += 100;
                    shake_timer = 0.22;
                }
            }

            if gilli_pos.y >= ground_y - 12.0 {
                gilli_pos.y = ground_y - 12.0;
                if state == PlayState::Flying {
                    last_distance = ((gilli_pos.x - start_x) / 8.0).max(1.0) as i32;
                    if last_distance >= target_meters {
                        score += last_distance + (current_level * 25);
                        if score > best_score {
                            best_score = score;
                        }
                        if current_level + 1 > unlocked_level {
                            unlocked_level = current_level + 1;
                        }
                        state = PlayState::LevelComplete;
                    } else {
                        lives -= 1;
                        state = if lives <= 0 { PlayState::GameOver } else { PlayState::Ready };
                    }
                } else {
                    lives -= 1;
                    state = if lives <= 0 { PlayState::GameOver } else { PlayState::Ready };
                }
            }
        }
        let shake_x = if shake_timer > 0.0 { rand::gen_range(-6.0, 6.0) } else { 0.0 };
        let shake_y = if shake_timer > 0.0 { rand::gen_range(-6.0, 6.0) } else { 0.0 };
        let cam_offset_x = if gilli_pos.x > w * 0.42 { gilli_pos.x - w * 0.42 } else { 0.0 };

        // --- 5 BEAUTIFUL THEMES BASED ON LEVEL ---
        let theme = (current_level - 1) / 2 % 5;
        let (sky_top, sky_bot, hill_far, hill_near, ground_top, ground_bot, sun_col) = match theme {
            0 => (
                // 0: GAON MORNING
                Color::from_rgba(100, 185, 250, 255),
                Color::from_rgba(185, 230, 255, 255),
                Color::from_rgba(85, 160, 115, 255),
                Color::from_rgba(65, 145, 95, 255),
                Color::from_rgba(46, 125, 50, 255),
                Color::from_rgba(67, 160, 71, 255),
                Color::from_rgba(255, 225, 30, 255),
            ),
            1 => (
                // 1: SUNSET VALLEY
                Color::from_rgba(255, 110, 90, 255),
                Color::from_rgba(255, 195, 115, 255),
                Color::from_rgba(155, 75, 105, 255),
                Color::from_rgba(115, 50, 85, 255),
                Color::from_rgba(75, 45, 65, 255),
                Color::from_rgba(95, 60, 80, 255),
                Color::from_rgba(255, 90, 40, 255),
            ),
            2 => (
                // 2: GOLDEN DESERT
                Color::from_rgba(70, 170, 240, 255),
                Color::from_rgba(255, 235, 185, 255),
                Color::from_rgba(235, 185, 105, 255),
                Color::from_rgba(220, 160, 75, 255),
                Color::from_rgba(210, 140, 50, 255),
                Color::from_rgba(230, 170, 80, 255),
                Color::from_rgba(255, 245, 180, 255),
            ),
            3 => (
                // 3: SNOW HIMALAYAS
                Color::from_rgba(130, 190, 235, 255),
                Color::from_rgba(220, 240, 255, 255),
                Color::from_rgba(165, 195, 225, 255),
                Color::from_rgba(200, 225, 245, 255),
                Color::from_rgba(210, 235, 250, 255),
                Color::from_rgba(240, 248, 255, 255),
                WHITE,
            ),
            _ => (
                // 4: STARRY NIGHT MELA
                Color::from_rgba(15, 22, 55, 255),
                Color::from_rgba(40, 55, 110, 255),
                Color::from_rgba(25, 35, 75, 255),
                Color::from_rgba(18, 26, 60, 255),
                Color::from_rgba(25, 85, 55, 255),
                Color::from_rgba(35, 110, 70, 255),
                Color::from_rgba(245, 245, 220, 255),
            ),
        };

        // Gradient Sky (3D Depth)
        draw_rectangle(0.0, 0.0, w, ground_y * 0.55, sky_top);
        draw_rectangle(0.0, ground_y * 0.55, w, ground_y * 0.45, sky_bot);

        // Stars in Night Theme
        if theme == 4 {
            for s in 0..35 {
                let sx = ((s * 97) as f32) % w;
                let sy = ((s * 53) as f32) % (ground_y * 0.5);
                draw_circle(sx, sy, 2.2, WHITE);
            }
        }

        // Sun / Moon with Halo
        draw_circle(w * 0.82 + shake_x, h * 0.16 + shake_y, 58.0, Color::new(sun_col.r, sun_col.g, sun_col.b, 0.25));
        draw_circle(w * 0.82 + shake_x, h * 0.16 + shake_y, 40.0, sun_col);

        // Clouds
        for c in &clouds {
            let cx = c.x + shake_x;
            let cy = c.y + shake_y;
            let r = 24.0 * c.scale;
            let cloud_col = if theme == 4 { Color::from_rgba(90, 105, 145, 180) } else { WHITE };
            draw_circle(cx, cy, r, cloud_col);
            draw_circle(cx + r * 0.8, cy - r * 0.2, r * 1.1, cloud_col);
            draw_circle(cx + r * 1.6, cy, r * 0.9, cloud_col);
        }

        // Far 3D Parallax Hills
        for hill in 0..18 {
            let hx = (hill as f32 * 360.0) - (cam_offset_x * 0.2) + shake_x;
            if hx > -260.0 && hx < w + 260.0 {
                draw_triangle(
                    vec2(hx - 210.0, ground_y),
                    vec2(hx + 210.0, ground_y),
                    vec2(hx, ground_y - 175.0),
                    hill_far,
                );
            }
        }

        // Near 3D Parallax Hills + Village Hut/Trees
        for hill in 0..22 {
            let hx = (hill as f32 * 300.0) - (cam_offset_x * 0.45) + shake_x;
            if hx > -200.0 && hx < w + 200.0 {
                draw_triangle(
                    vec2(hx - 150.0, ground_y),
                    vec2(hx + 150.0, ground_y),
                    vec2(hx, ground_y - 110.0),
                    hill_near,
                );
                // Tree Trunk & Canopy for 3D Scenery
                let tx = hx + 75.0;
                draw_rectangle(tx - 5.0, ground_y - 45.0, 10.0, 45.0, Color::from_rgba(90, 55, 30, 255));
                draw_circle(tx, ground_y - 55.0, 24.0, if theme == 3 { WHITE } else { DARKGREEN });
            }
        }

        // 3D Ground Layers
        draw_rectangle(0.0, ground_y + shake_y, w, h - ground_y + 20.0, ground_bot);
        draw_rectangle(0.0, ground_y + shake_y, w, 16.0, ground_top);

        // Distance Markers
        for m in 1..70 {
            let meters = m * 25;
            let marker_x = start_x + (meters as f32 * 8.0) - cam_offset_x + shake_x;
            if marker_x > -50.0 && marker_x < w + 50.0 {
                draw_line(marker_x, ground_y, marker_x, ground_y + 22.0, 3.0, WHITE);
                draw_text(&format!("{}m", meters), marker_x - 18.0, ground_y + 46.0, 22.0, BLACK);
            }
        }

        // Target Red Flag
        let flag_x = start_x + (target_meters as f32 * 8.0) - cam_offset_x + shake_x;
        if flag_x > -60.0 && flag_x < w + 60.0 {
            draw_line(flag_x, ground_y, flag_x, ground_y - 90.0, 6.0, WHITE);
            draw_triangle(
                vec2(flag_x, ground_y - 90.0),
                vec2(flag_x, ground_y - 52.0),
                vec2(flag_x + 46.0, ground_y - 71.0),
                RED,
            );
            draw_text(&format!("TARGET: {}m", target_meters), flag_x - 48.0, ground_y - 100.0, 24.0, RED);
        }

        // Golden Ring
        if !ring_collected {
            let rx = ring_pos.x - cam_offset_x + shake_x;
            let ry = ring_pos.y + shake_y;
            if rx > -50.0 && rx < w + 50.0 {
                draw_circle_lines(rx, ry, 28.0, 6.0, GOLD);
                draw_text("+100", rx - 22.0, ry + 6.0, 20.0, ORANGE);
            }
        }

        // 3D Ground Shadow under Gilli (Shrinks as Gilli goes higher!)
        let gx = gilli_pos.x - cam_offset_x + shake_x;
        let gy = gilli_pos.y + shake_y;
        let height_ratio = (1.0 - ((ground_y - gilli_pos.y) / 450.0)).clamp(0.25, 1.0);
        draw_ellipse(gx, ground_y + 6.0, 26.0 * height_ratio, 6.0 * height_ratio, 0.0, Color::new(0.0, 0.0, 0.0, 0.35));

        // Glowing 3D Trail behind Flying Gilli
        for (i, tpos) in trail.iter().enumerate() {
            let alpha = (i as f32 / trail.len() as f32) * 0.65;
            draw_circle(tpos.x - cam_offset_x, tpos.y, 7.0 * alpha + 2.0, Color::new(1.0, 0.9, 0.2, alpha));
        }

        // Cartoon Player & 3D Danda
        let px = start_x - cam_offset_x - 42.0 + shake_x;
        let py = ground_y + shake_y;
        if px > -100.0 {
            draw_rectangle(px - 10.0, py - 58.0, 20.0, 36.0, BLUE); // Shirt
            draw_rectangle(px - 9.0, py - 22.0, 8.0, 22.0, DARKBLUE); // Leg 1
            draw_rectangle(px + 1.0, py - 22.0, 8.0, 22.0, DARKBLUE); // Leg 2
            draw_circle(px, py - 70.0, 12.0, Color::from_rgba(245, 195, 150, 255)); // Head
        }

        let danda_angle: f32 = match state {
            PlayState::Ready => -0.6,
            PlayState::Tipped => 0.4,
            _ => 1.1,
        };
        let dx = start_x - cam_offset_x - 25.0 + shake_x;
        let dy = ground_y - 45.0 + shake_y;
        if dx > -100.0 {
            draw_line(dx, dy, dx + danda_angle.cos() * 100.0, dy + danda_angle.sin() * 100.0, 15.0, Color::from_rgba(110, 70, 40, 255));
            draw_line(dx, dy, dx + danda_angle.cos() * 100.0, dy + danda_angle.sin() * 100.0, 5.0, Color::from_rgba(165, 115, 70, 255));
        }

        // 3D Tapered Gilli (Two-tone wood)
        let g_len = 28.0;
        let cos_a = gilli_angle.cos();
        let sin_a = gilli_angle.sin();
        draw_line(gx - cos_a * g_len, gy - sin_a * g_len, gx + cos_a * g_len, gy + sin_a * g_len, 12.0, Color::from_rgba(215, 135, 15, 255));
        draw_line(gx - cos_a * 16.0, gy - sin_a * 16.0, gx + cos_a * 16.0, gy + sin_a * 16.0, 12.0, Color::from_rgba(255, 200, 40, 255));

        // Power Gauge Bar when Gilli is in Air
        if state == PlayState::Tipped {
            let bar_w = 240.0;
            let bar_h = 22.0;
            let bx = (w - bar_w) * 0.5;
            let by = h * 0.36;
            draw_rectangle(bx - 4.0, by - 4.0, bar_w + 8.0, bar_h + 8.0, BLACK);
            draw_rectangle(bx, by, bar_w, bar_h, RED);
            draw_rectangle(bx + bar_w * 0.3, by, bar_w * 0.4, bar_h, YELLOW);
            draw_rectangle(bx + bar_w * 0.42, by, bar_w * 0.16, bar_h, GREEN);
            let fill_w = bar_w * power_accuracy;
            draw_rectangle(bx + fill_w - 4.0, by - 6.0, 8.0, bar_h + 12.0, WHITE);
            draw_text("POWER METER", bx + 55.0, by - 12.0, 22.0, BLACK);
        }

        // --- TOP HUD PANEL ---
        draw_rectangle(14.0, 18.0, w - 28.0, 115.0, Color::from_rgba(255, 255, 255, 220));
        draw_text(&format!("LEVEL: {}", current_level), 28.0, 52.0, 32.0, DARKBLUE);
        draw_text(&format!("TARGET: {}m", target_meters), 28.0, 88.0, 28.0, RED);

        let mut hearts_str = String::new();
        for _ in 0..lives {
            hearts_str.push_str("<3 ");
        }
        draw_text(&format!("LIVES: {}", hearts_str), 28.0, 120.0, 26.0, MAROON);
        draw_text(&format!("SCORE: {}", score), w * 0.50, 88.0, 28.0, BLACK);
        draw_text(&format!("BEST: {}", best_score), w * 0.50, 120.0, 24.0, DARKGRAY);

        draw_rectangle(w - 125.0, 24.0, 107.0, 44.0, DARKBLUE);
        draw_text("LEVELS", w - 112.0, 53.0, 24.0, WHITE);

        let msg = match state {
            PlayState::Ready => "TAP: GILLI UCHHALO!",
            PlayState::Tipped => "GREEN PAR TAP KARO!",
            PlayState::Flying => if ring_collected { "SUPER +100 BONUS!" } else { "TARGET FLAG PAAR KARO!" },
            PlayState::LevelComplete => "LEVEL CLEAR! TAP FOR NEXT",
            PlayState::GameOver => "GAME OVER! TAP TO RESTART",
        };
        let msg_color = match state {
            PlayState::LevelComplete => DARKGREEN,
            PlayState::GameOver => RED,
            _ => DARKBLUE,
        };
        draw_text(msg, 24.0, h * 0.28, 34.0, msg_color);

        if state == PlayState::LevelComplete || state == PlayState::GameOver {
            draw_text(
                &format!("SHOT: {}m (TARGET: {}m)", last_distance, target_meters),
                24.0,
                h * 0.33,
                28.0,
                BLACK,
            );
        }

        next_frame().await
    }
}
