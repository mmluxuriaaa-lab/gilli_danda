use macroquad::prelude::*;

#[derive(PartialEq)]
enum GameState {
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

#[macroquad::main("Gilli Danda")]
async fn main() {
    let mut state = GameState::Ready;
    let mut gilli_pos = vec2(0.0, 0.0);
    let mut gilli_vel = vec2(0.0, 0.0);
    let mut gilli_angle: f32 = 0.0;
    let mut level: i32 = 1;
    let mut lives: i32 = 3;
    let mut score: i32 = 0;
    let mut best_score: i32 = 0;
    let mut last_distance: i32 = 0;
    let mut target_meters: i32 = 75;
    let mut ring_pos = vec2(0.0, 0.0);
    let mut ring_collected = false;
    let mut shake_timer: f32 = 0.0;
    let mut clouds = vec![
        Cloud { x: 100.0, y: 140.0, speed: 18.0, scale: 1.0 },
        Cloud { x: 420.0, y: 210.0, speed: 12.0, scale: 0.8 },
        Cloud { x: 750.0, y: 110.0, speed: 22.0, scale: 1.2 },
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
            if c.x > w + 120.0 {
                c.x = -120.0;
            }
        }

        if state == GameState::Ready {
            gilli_pos = vec2(start_x, ground_y - 12.0);
            gilli_vel = vec2(0.0, 0.0);
            gilli_angle = 0.25;
            target_meters = 65 + (level * 15);
            ring_pos = vec2(
                start_x + (target_meters as f32 * 4.5),
                ground_y - 180.0 - ((level % 3) as f32 * 45.0),
            );
            ring_collected = false;
        }

        if is_mouse_button_pressed(MouseButton::Left) {
            match state {
                GameState::Ready => {
                    gilli_vel = vec2(40.0, -610.0);
                    state = GameState::Tipped;
                }
                GameState::Tipped => {
                    let height_above_ground = (ground_y - gilli_pos.y).max(0.0);
                    let sweet_spot = 175.0;
                    let accuracy = (1.0 - ((height_above_ground - sweet_spot).abs() / 230.0)).clamp(0.35, 1.0);
                    let power_boost = 1.0 + (level as f32 * 0.03).min(0.5);
                    gilli_vel = vec2(
                        (680.0 * accuracy + 240.0) * power_boost,
                        (-680.0 * accuracy - 150.0) * power_boost,
                    );
                    shake_timer = 0.15;
                    state = GameState::Flying;
                }
                GameState::LevelComplete => {
                    level += 1;
                    state = GameState::Ready;
                }
                GameState::GameOver => {
                    level = 1;
                    lives = 3;
                    score = 0;
                    state = GameState::Ready;
                }
                _ => {}
            }
        }

        if state == GameState::Tipped || state == GameState::Flying {
            gilli_vel.y += 980.0 * dt;
            gilli_pos += gilli_vel * dt;
            gilli_angle += 14.0 * dt;

            if state == GameState::Flying && !ring_collected {
                if gilli_pos.distance(ring_pos) < 42.0 {
                    ring_collected = true;
                    score += 100;
                    shake_timer = 0.2;
                }
            }

            if gilli_pos.y >= ground_y - 12.0 {
                gilli_pos.y = ground_y - 12.0;
                if state == GameState::Flying {
                    last_distance = ((gilli_pos.x - start_x) / 8.0).max(1.0) as i32;
                    if last_distance >= target_meters {
                        score += last_distance + (level * 20);
                        if score > best_score {
                            best_score = score;
                        }
                        state = GameState::LevelComplete;
                    } else {
                        lives -= 1;
                        state = if lives <= 0 { GameState::GameOver } else { GameState::Ready };
                    }
                } else {
                    lives -= 1;
                    state = if lives <= 0 { GameState::GameOver } else { GameState::Ready };
                }
            }
        }

        let shake_x = if shake_timer > 0.0 { rand::gen_range(-6.0, 6.0) } else { 0.0 };
        let shake_y = if shake_timer > 0.0 { rand::gen_range(-6.0, 6.0) } else { 0.0 };
        let cam_offset_x = if gilli_pos.x > w * 0.42 { gilli_pos.x - w * 0.42 } else { 0.0 };

        clear_background(Color::from_rgba(125, 206, 250, 255));
        draw_circle(w * 0.84 + shake_x, h * 0.14 + shake_y, 44.0, Color::from_rgba(255, 223, 0, 255));

        for c in &clouds {
            let cx = c.x + shake_x;
            let cy = c.y + shake_y;
            let r = 26.0 * c.scale;
            draw_circle(cx, cy, r, WHITE);
            draw_circle(cx + r * 0.8, cy - r * 0.2, r * 1.1, WHITE);
            draw_circle(cx + r * 1.6, cy, r * 0.9, WHITE);
        }

        for hill in 0..15 {
            let hx = (hill as f32 * 380.0) - (cam_offset_x * 0.3) + shake_x;
            if hx > -250.0 && hx < w + 250.0 {
                draw_triangle(
                    vec2(hx - 180.0, ground_y),
                    vec2(hx + 180.0, ground_y),
                    vec2(hx, ground_y - 140.0),
                    Color::from_rgba(95, 168, 110, 255),
                );
            }
        }

        draw_rectangle(0.0, ground_y + shake_y, w, h - ground_y + 20.0, Color::from_rgba(67, 160, 71, 255));
        draw_rectangle(0.0, ground_y + shake_y, w, 14.0, Color::from_rgba(46, 125, 50, 255));

        for m in 1..60 {
            let meters = m * 25;
            let marker_x = start_x + (meters as f32 * 8.0) - cam_offset_x + shake_x;
            if marker_x > -50.0 && marker_x < w + 50.0 {
                draw_line(marker_x, ground_y, marker_x, ground_y + 22.0, 3.0, WHITE);
                draw_text(&format!("{}m", meters), marker_x - 18.0, ground_y + 46.0, 22.0, WHITE);
            }
        }

        let flag_x = start_x + (target_meters as f32 * 8.0) - cam_offset_x + shake_x;
        if flag_x > -60.0 && flag_x < w + 60.0 {
            draw_line(flag_x, ground_y, flag_x, ground_y - 85.0, 5.0, WHITE);
            draw_triangle(
                vec2(flag_x, ground_y - 85.0),
                vec2(flag_x, ground_y - 50.0),
                vec2(flag_x + 42.0, ground_y - 68.0),
                RED,
            );
            draw_text(&format!("TARGET: {}m", target_meters), flag_x - 45.0, ground_y - 95.0, 24.0, RED);
        }

        if !ring_collected {
            let rx = ring_pos.x - cam_offset_x + shake_x;
            let ry = ring_pos.y + shake_y;
            if rx > -50.0 && rx < w + 50.0 {
                draw_circle_lines(rx, ry, 26.0, 6.0, GOLD);
                draw_text("+100", rx - 22.0, ry + 6.0, 20.0, ORANGE);
            }
        }

        let danda_angle: f32 = match state {
            GameState::Ready => -0.6,
            GameState::Tipped => 0.4,
            _ => 1.1,
        };
        let dx = start_x - cam_offset_x - 25.0 + shake_x;
        let dy = ground_y - 45.0 + shake_y;
        if dx > -100.0 {
            draw_line(
                dx,
                dy,
                dx + danda_angle.cos() * 98.0,
                dy + danda_angle.sin() * 98.0,
                15.0,
                Color::from_rgba(109, 76, 65, 255),
            );
        }

        let gx = gilli_pos.x - cam_offset_x + shake_x;
        let gy = gilli_pos.y + shake_y;
        let g_len = 26.0;
        draw_line(
            gx - gilli_angle.cos() * g_len,
            gy - gilli_angle.sin() * g_len,
            gx + gilli_angle.cos() * g_len,
            gy + gilli_angle.sin() * g_len,
            12.0,
            Color::from_rgba(255, 179, 0, 255),
        );

        draw_rectangle(14.0, 18.0, w - 28.0, 115.0, Color::from_rgba(255, 255, 255, 210));
        draw_text(&format!("LEVEL: {}", level), 28.0, 52.0, 32.0, DARKBLUE);
        draw_text(&format!("TARGET: {}m", target_meters), 28.0, 88.0, 28.0, RED);

        let mut hearts_str = String::new();
        for _ in 0..lives {
            hearts_str.push_str("<3 ");
        }
        draw_text(&format!("LIVES: {}", hearts_str), 28.0, 120.0, 26.0, MAROON);
        draw_text(&format!("SCORE: {}", score), w * 0.54, 52.0, 30.0, BLACK);
        draw_text(&format!("BEST: {}", best_score), w * 0.54, 88.0, 26.0, DARKGRAY);

        let msg = match state {
            GameState::Ready => "TAP: GILLI UCHHALO!",
            GameState::Tipped => "TAP AGAIN: ZOR SE MAARO!",
            GameState::Flying => if ring_collected { "BONUS +100! WAH!" } else { "TARGET FLAG PAAR KARO!" },
            GameState::LevelComplete => "LEVEL CLEAR! TAP FOR NEXT",
            GameState::GameOver => "GAME OVER! TAP TO RESTART",
        };
        let msg_color = match state {
            GameState::LevelComplete => DARKGREEN,
            GameState::GameOver => RED,
            _ => DARKBLUE,
        };
        draw_text(msg, 24.0, h * 0.28, 34.0, msg_color);

        if state == GameState::LevelComplete || state == GameState::GameOver {
            draw_text(
                &format!("YOUR SHOT: {}m (TARGET: {}m)", last_distance, target_meters),
                24.0,
                h * 0.34,
                28.0,
                BLACK,
            );
        }

        next_frame().await
    }
}
