use macroquad::prelude::*;

#[derive(PartialEq)]
enum GameState {
    Ready,
    Tipped,
    Flying,
    Scored,
}

#[macroquad::main("Gilli Danda")]
async fn main() {
    let mut state = GameState::Ready;
    let mut gilli_pos = vec2(0.0, 0.0);
    let mut gilli_vel = vec2(0.0, 0.0);
    let mut gilli_angle: f32 = 0.0;
    let mut score: i32 = 0;
    let mut best_score: i32 = 0;
    let mut last_distance: i32 = 0;
    let mut danda_swing: f32 = 0.0;

    loop {
        let w = screen_width();
        let h = screen_height();
        let ground_y = h * 0.78;
        let start_x = w * 0.18;

        if state == GameState::Ready {
            gilli_pos = vec2(start_x, ground_y - 12.0);
            gilli_vel = vec2(0.0, 0.0);
            gilli_angle = 0.25;
            danda_swing = 0.0;
        }

        if is_mouse_button_pressed(MouseButton::Left) {
            match state {
                GameState::Ready => {
                    gilli_vel = vec2(45.0, -580.0);
                    danda_swing = 1.0;
                    state = GameState::Tipped;
                }
                GameState::Tipped => {
                    let height_above_ground = (ground_y - gilli_pos.y).max(0.0);
                    let sweet_spot = 160.0;
                    let accuracy = (1.0 - ((height_above_ground - sweet_spot).abs() / 220.0)).clamp(0.35, 1.0);
                    
                    gilli_vel = vec2(650.0 * accuracy + 250.0, -650.0 * accuracy - 150.0);
                    danda_swing = 2.0;
                    state = GameState::Flying;
                }
                GameState::Scored => {
                    state = GameState::Ready;
                }
                _ => {}
            }
        }

        let dt = get_frame_time().min(0.05);

        if state == GameState::Tipped || state == GameState::Flying {
            gilli_vel.y += 980.0 * dt;
            gilli_pos += gilli_vel * dt;
            gilli_angle += 12.0 * dt;

            if gilli_pos.y >= ground_y - 12.0 {
                gilli_pos.y = ground_y - 12.0;
                if state == GameState::Flying {
                    last_distance = ((gilli_pos.x - start_x) / 8.0).max(1.0) as i32;
                    score += last_distance;
                    if score > best_score {
                        best_score = score;
                    }
                    state = GameState::Scored;
                } else {
                    state = GameState::Ready;
                }
            }
        }

        let cam_offset_x = if gilli_pos.x > w * 0.45 {
            gilli_pos.x - w * 0.45
        } else {
            0.0
        };

        clear_background(Color::from_rgba(135, 206, 235, 255));
        draw_circle(w * 0.85, h * 0.15, 45.0, YELLOW);

        draw_rectangle(0.0, ground_y, w, h - ground_y, Color::from_rgba(76, 175, 80, 255));
        draw_rectangle(0.0, ground_y, w, 12.0, Color::from_rgba(56, 142, 60, 255));

        for m in 1..40 {
            let marker_x = start_x + (m as f32 * 400.0) - cam_offset_x;
            if marker_x > -50.0 && marker_x < w + 50.0 {
                draw_line(marker_x, ground_y, marker_x, ground_y + 25.0, 3.0, WHITE);
                draw_text(&format!("{}m", m * 50), marker_x - 18.0, ground_y + 48.0, 24.0, WHITE);
            }
        }

        let danda_angle: f32 = match state {
            GameState::Ready => -0.6,
            GameState::Tipped => 0.4,
            _ => 1.1,
        };
        let dx = start_x - cam_offset_x - 25.0;
        let dy = ground_y - 45.0;
        if dx > -100.0 {
            draw_line(
                dx,
                dy,
                dx + danda_angle.cos() * 95.0,
                dy + danda_angle.sin() * 95.0,
                14.0,
                Color::from_rgba(121, 85, 72, 255),
            );
        }

        let gx = gilli_pos.x - cam_offset_x;
        let gy = gilli_pos.y;
        let g_len = 26.0;
        draw_line(
            gx - gilli_angle.cos() * g_len,
            gy - gilli_angle.sin() * g_len,
            gx + gilli_angle.cos() * g_len,
            gy + gilli_angle.sin() * g_len,
            11.0,
            Color::from_rgba(255, 193, 7, 255),
        );

        draw_text(&format!("SCORE: {}", score), 24.0, 55.0, 38.0, BLACK);
        draw_text(&format!("BEST: {}", best_score), 24.0, 95.0, 30.0, DARKGRAY);

        let msg = match state {
            GameState::Ready => "TAP SCREEN: GILLI UCHHALO!",
            GameState::Tipped => "TAP AGAIN: ZOR SE MAARO!",
            GameState::Flying => "WAH! DEKHO KITNI DOOR JAYEGI...",
            GameState::Scored => "SHABASH! TAP FOR NEXT SHOT",
        };
        draw_text(msg, 24.0, h * 0.30, 32.0, DARKBLUE);

        if state == GameState::Scored {
            draw_text(
                &format!("SHOT DISTANCE: {} METERS!", last_distance),
                24.0,
                h * 0.37,
                36.0,
                RED,
            );
        }

        next_frame().await
    }
}
