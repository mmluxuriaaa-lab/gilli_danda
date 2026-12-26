mod art;
mod sound;

use art::{draw_3d_gilli, draw_desi_player, draw_fielder, draw_star};
use macroquad::prelude::*;
use sound::DesiSounds;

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
    CaughtOut,
    LevelComplete,
    GameOver,
}

struct Fielder {
    x: f32,
    jump_y: f32,
}

#[macroquad::main("Gilli Danda 3D")]
async fn main() {
    let sounds = DesiSounds::new().await;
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
    let mut earned_stars: i32 = 3;

    let mut ring_pos = vec2(0.0, 0.0);
    let mut ring_collected = false;
    let mut shake_timer: f32 = 0.0;
    let mut power_accuracy: f32 = 0.0;
    let mut fielders: Vec<Fielder> = Vec::new();

    loop {
        let w = screen_width();
        let h = screen_height();
        let ground_y = h * 0.78;
        let start_x = w * 0.18;
        let dt = get_frame_time().min(0.05);

        if shake_timer > 0.0 {
            shake_timer -= dt;
        }

        // --- SCREEN 1: MODERN ZIG-ZAG ADVENTURE LEVEL MAP ---
        if screen == ScreenState::LevelMap {
            clear_background(Color::from_rgba(24, 52, 92, 255));
            draw_rectangle(0.0, 0.0, w, h * 0.18, Color::from_rgba(15, 35, 68, 255));
            draw_text("GILLI DANDA", w * 0.16, h * 0.08, 44.0, GOLD);
            draw_text(&format!("BEST SCORE: {}", best_score), w * 0.25, h * 0.14, 24.0, SKYBLUE);

            let mut node_positions: Vec<Vec2> = Vec::new();
            for lvl in 1..=12 {
                let row = (lvl - 1) as f32;
                let wave = (row * 0.85).sin() * (w * 0.26);
                let nx = (w * 0.5) + wave;
                let ny = h * 0.88 - (row * (h * 0.058));
                node_positions.push(vec2(nx, ny));
            }

            // Winding Golden Path between levels
            for i in 0..node_positions.len() - 1 {
                draw_line(
                    node_positions[i].x,
                    node_positions[i].y,
                    node_positions[i + 1].x,
                    node_positions[i + 1].y,
                    10.0,
                    Color::from_rgba(255, 215, 100, 140),
                );
            }

            for (idx, pos) in node_positions.iter().enumerate() {
                let lvl = (idx + 1) as i32;
                let is_unlocked = lvl <= unlocked_level;
                let rad = 30.0;

                draw_circle(pos.x + 3.0, pos.y + 5.0, rad, Color::new(0.0, 0.0, 0.0, 0.4));
                draw_circle(
                    pos.x,
                    pos.y,
                    rad,
                    if is_unlocked {
                        Color::from_rgba(46, 204, 113, 255)
                    } else {
                        Color::from_rgba(100, 110, 125, 255)
                    },
                );
                draw_circle_lines(pos.x, pos.y, rad, 3.0, WHITE);
                draw_text(&format!("{}", lvl), pos.x - 10.0, pos.y + 8.0, 26.0, WHITE);

                if is_unlocked && is_mouse_button_pressed(MouseButton::Left) {
                    let (mx, my) = mouse_position();
                    if vec2(mx, my).distance(*pos) <= rad + 8.0 {
                        sounds.play_tip();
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
            gilli_pos = vec2(start_x + 18.0, ground_y - 12.0);
            gilli_vel = vec2(0.0, 0.0);
            gilli_angle = 0.25;
            trail.clear();
            target_meters = 65 + (current_level * 15);
            ring_pos = vec2(
                start_x + (target_meters as f32 * 4.5),
                ground_y - 185.0 - ((current_level % 3) as f32 * 38.0),
            );
            ring_collected = false;

            fielders.clear();
            let count = (1 + current_level / 3).min(4);
            for i in 0..count {
                let fx = start_x + 320.0 + (i as f32 * 260.0);
                fielders.push(Fielder { x: fx, jump_y: 0.0 });
            }
        }

        if state == PlayState::Tipped {
            let height_above_ground = (ground_y - gilli_pos.y).max(0.0);
            let sweet_spot = 180.0;
            power_accuracy = (1.0 - ((height_above_ground - sweet_spot).abs() / 220.0)).clamp(0.25, 1.0);
        }

        if is_mouse_button_pressed(MouseButton::Left) {
            let (mx, my) = mouse_position();
            if mx >= w - 125.0 && mx <= w - 18.0 && my >= 24.0 && my <= 68.0 {
                sounds.play_tip();
                screen = ScreenState::LevelMap;
                next_frame().await;
                continue;
            }

            match state {
                PlayState::Ready => {
                    sounds.play_tip();
                    gilli_vel = vec2(38.0, -620.0);
                    state = PlayState::Tipped;
                }
                PlayState::Tipped => {
                    sounds.play_hit();
                    let power_boost = 1.0 + (current_level as f32 * 0.03).min(0.55);
                    gilli_vel = vec2(
                        (710.0 * power_accuracy + 240.0) * power_boost,
                        (-710.0 * power_accuracy - 150.0) * power_boost,
                    );
                    shake_timer = 0.16;
                    state = PlayState::Flying;
                }
                PlayState::CaughtOut => {
                    state = if lives <= 0 { PlayState::GameOver } else { PlayState::Ready };
                }
                PlayState::LevelComplete => {
                    let card_w = w * 0.82;
                    let card_x = (w - card_w) * 0.5;
                    let card_y = h * 0.26;
                    let btn_y = card_y + 265.0;
                    if my >= btn_y && my <= btn_y + 62.0 && mx >= card_x + 30.0 && mx <= card_x + card_w - 30.0 {
                        sounds.play_tip();
                        current_level += 1;
                        if current_level > unlocked_level {
                            unlocked_level = current_level;
                        }
                        state = PlayState::Ready;
                    }
                }
                PlayState::GameOver => {
                    sounds.play_tip();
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
                if trail.len() > 20 {
                    trail.remove(0);
                }
                if !ring_collected && gilli_pos.distance(ring_pos) < 45.0 {
                    ring_collected = true;
                    score += 100;
                    shake_timer = 0.20;
                    sounds.play_coin();
                }

                for f in &mut fielders {
                    let dist_x = (gilli_pos.x - f.x).abs();
                    if dist_x < 130.0 && gilli_pos.y > ground_y - 140.0 {
                        f.jump_y = ((130.0 - dist_x) * 0.45).min(45.0);
                    } else {
                        f.jump_y = 0.0;
                    }
                    let catch_pos = vec2(f.x, ground_y - 68.0 - f.jump_y);
                    if gilli_pos.distance(catch_pos) < 34.0 {
                        lives -= 1;
                        sounds.play_miss();
                        state = PlayState::CaughtOut;
                        break;
                    }
                }
            }

            if state != PlayState::CaughtOut && gilli_pos.y >= ground_y - 12.0 {
                gilli_pos.y = ground_y - 12.0;
                if state == PlayState::Flying {
                    last_distance = ((gilli_pos.x - start_x) / 8.0).max(1.0) as i32;
                    if last_distance >= target_meters {
                        let bonus = if ring_collected { 100 } else { 0 };
                        score += last_distance + (current_level * 25) + bonus;
                        if score > best_score {
                            best_score = score;
                        }
                        earned_stars = if last_distance >= target_meters + 35 || ring_collected {
                            3
                        } else if last_distance >= target_meters + 15 {
                            2
                        } else {
                            1
                        };
                        if current_level + 1 > unlocked_level {
                            unlocked_level = current_level + 1;
                        }
                        sounds.play_win();
                        state = PlayState::LevelComplete;
                    } else {
                        lives -= 1;
                        sounds.play_miss();
                        state = if lives <= 0 { PlayState::GameOver } else { PlayState::Ready };
                    }
                } else {
                    lives -= 1;
                    sounds.play_miss();
                    state = if lives <= 0 { PlayState::GameOver } else { PlayState::Ready };
                }
            }
        }
        let shake_x = if shake_timer > 0.0 { rand::gen_range(-6.0, 6.0) } else { 0.0 };
        let shake_y = if shake_timer > 0.0 { rand::gen_range(-6.0, 6.0) } else { 0.0 };
        let cam_offset_x = if gilli_pos.x > w * 0.42 { gilli_pos.x - w * 0.42 } else { 0.0 };

        // --- 5 BEAUTIFUL THEMES ---
        let theme = (current_level - 1) / 2 % 5;
        let (sky_top, sky_bot, hill_col, ground_top, ground_bot, sun_col) = match theme {
            0 => (
                Color::from_rgba(95, 180, 250, 255),
                Color::from_rgba(185, 230, 255, 255),
                Color::from_rgba(75, 155, 105, 255),
                Color::from_rgba(46, 125, 50, 255),
                Color::from_rgba(67, 160, 71, 255),
                Color::from_rgba(255, 225, 30, 255),
            ),
            1 => (
                Color::from_rgba(255, 110, 85, 255),
                Color::from_rgba(255, 195, 115, 255),
                Color::from_rgba(145, 70, 100, 255),
                Color::from_rgba(75, 45, 65, 255),
                Color::from_rgba(95, 60, 80, 255),
                Color::from_rgba(255, 90, 40, 255),
            ),
            2 => (
                Color::from_rgba(70, 170, 240, 255),
                Color::from_rgba(255, 235, 185, 255),
                Color::from_rgba(225, 175, 95, 255),
                Color::from_rgba(210, 140, 50, 255),
                Color::from_rgba(230, 170, 80, 255),
                Color::from_rgba(255, 245, 180, 255),
            ),
            3 => (
                Color::from_rgba(130, 190, 235, 255),
                Color::from_rgba(220, 240, 255, 255),
                Color::from_rgba(175, 205, 235, 255),
                Color::from_rgba(210, 235, 250, 255),
                Color::from_rgba(240, 248, 255, 255),
                WHITE,
            ),
            _ => (
                Color::from_rgba(15, 22, 55, 255),
                Color::from_rgba(40, 55, 110, 255),
                Color::from_rgba(25, 35, 75, 255),
                Color::from_rgba(25, 85, 55, 255),
                Color::from_rgba(35, 110, 70, 255),
                Color::from_rgba(245, 245, 220, 255),
            ),
        };

        draw_rectangle(0.0, 0.0, w, ground_y * 0.55, sky_top);
        draw_rectangle(0.0, ground_y * 0.55, w, ground_y * 0.45, sky_bot);

        if theme == 4 {
            for s in 0..30 {
                let sx = ((s * 97) as f32) % w;
                let sy = ((s * 53) as f32) % (ground_y * 0.5);
                draw_circle(sx, sy, 2.2, WHITE);
            }
        }

        draw_circle(w * 0.82 + shake_x, h * 0.16 + shake_y, 56.0, Color::new(sun_col.r, sun_col.g, sun_col.b, 0.25));
        draw_circle(w * 0.82 + shake_x, h * 0.16 + shake_y, 38.0, sun_col);

        for hill in 0..18 {
            let hx = (hill as f32 * 350.0) - (cam_offset_x * 0.25) + shake_x;
            if hx > -250.0 && hx < w + 250.0 {
                draw_triangle(
                    vec2(hx - 200.0, ground_y),
                    vec2(hx + 200.0, ground_y),
                    vec2(hx, ground_y - 165.0),
                    hill_col,
                );
            }
        }

        draw_rectangle(0.0, ground_y + shake_y, w, h - ground_y + 20.0, ground_bot);
        draw_rectangle(0.0, ground_y + shake_y, w, 16.0, ground_top);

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

        // Golden Bonus Ring
        if !ring_collected {
            let rx = ring_pos.x - cam_offset_x + shake_x;
            let ry = ring_pos.y + shake_y;
            if rx > -50.0 && rx < w + 50.0 {
                draw_circle_lines(rx, ry, 28.0, 6.0, GOLD);
                draw_text("+100", rx - 22.0, ry + 6.0, 20.0, ORANGE);
            }
        }

        // Opponent Fielders
        for f in &fielders {
            let fx = f.x - cam_offset_x + shake_x;
            if fx > -60.0 && fx < w + 60.0 {
                draw_fielder(fx, ground_y + shake_y, f.jump_y, f.jump_y > 5.0);
            }
        }

        // Glowing Trail
        for (i, tpos) in trail.iter().enumerate() {
            let alpha = (i as f32 / trail.len() as f32) * 0.65;
            draw_circle(tpos.x - cam_offset_x, tpos.y, 7.0 * alpha + 2.0, Color::new(1.0, 0.9, 0.2, alpha));
        }

        // Desi Player & 3D Danda
        let swing_stage = match state {
            PlayState::Ready => 0,
            PlayState::Tipped => 1,
            _ => 2,
        };
        let danda_angle: f32 = match state {
            PlayState::Ready => -0.65,
            PlayState::Tipped => 0.35,
            _ => 1.15,
        };
        let px = start_x - cam_offset_x - 28.0 + shake_x;
        if px > -120.0 {
            draw_desi_player(px, ground_y + shake_y, swing_stage, danda_angle);
        }

        // 3D Gilli
        let gx = gilli_pos.x - cam_offset_x + shake_x;
        let gy = gilli_pos.y + shake_y;
        draw_3d_gilli(gx, gy, ground_y + shake_y, gilli_angle);

        // Power Gauge Bar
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

        // Top HUD
        draw_rectangle(14.0, 18.0, w - 28.0, 115.0, Color::from_rgba(255, 255, 255, 225));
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
            PlayState::Flying => if ring_collected { "SUPER +100 BONUS!" } else { "FIELDER SE BACHAKAR MAARO!" },
            PlayState::CaughtOut => "CATCH OUT! TAP TO CONTINUE",
            PlayState::LevelComplete => "",
            PlayState::GameOver => "GAME OVER! TAP TO RESTART",
        };
        if !msg.is_empty() {
            draw_text(msg, 24.0, h * 0.28, 30.0, if state == PlayState::CaughtOut || state == PlayState::GameOver { RED } else { DARKBLUE });
        }

        // --- MODERN 3-STAR SCOREBOARD CARD ---
        if state == PlayState::LevelComplete {
            let card_w = w * 0.82;
            let card_h = 350.0;
            let card_x = (w - card_w) * 0.5;
            let card_y = h * 0.26;

            draw_rectangle(0.0, 0.0, w, h, Color::new(0.0, 0.0, 0.0, 0.55));
            draw_rectangle(card_x + 6.0, card_y + 8.0, card_w, card_h, Color::new(0.0, 0.0, 0.0, 0.5));
            draw_rectangle(card_x, card_y, card_w, card_h, Color::from_rgba(250, 252, 255, 255));
            draw_rectangle_lines(card_x, card_y, card_w, card_h, 5.0, GOLD);

            draw_text(&format!("LEVEL {} COMPLETE!", current_level), card_x + 28.0, card_y + 48.0, 32.0, DARKBLUE);

            for s in 0..3 {
                let sx = card_x + (card_w * 0.25) + (s as f32 * (card_w * 0.25));
                draw_star(sx, card_y + 108.0, 26.0, (s + 1) <= earned_stars);
            }

            draw_text(&format!("DISTANCE: {}m", last_distance), card_x + 35.0, card_y + 175.0, 28.0, BLACK);
            draw_text(&format!("TOTAL SCORE: {}", score), card_x + 35.0, card_y + 215.0, 28.0, DARKGREEN);

            let btn_y = card_y + 265.0;
            draw_rectangle(card_x + 30.0, btn_y, card_w - 60.0, 62.0, Color::from_rgba(46, 204, 113, 255));
            draw_text("NEXT LEVEL  >>", card_x + 65.0, btn_y + 40.0, 30.0, WHITE);
        }

        next_frame().await
    }
}
