mod sound;
mod world3d;

use macroquad::prelude::*;
use sound::DesiSounds;
use world3d::{
    draw_3d_environment, draw_3d_fielder, draw_3d_gilli_and_ring, draw_3d_player_and_danda,
    setup_3d_camera,
};

#[derive(PartialEq, Clone, Copy)]
enum ScreenState {
    HomeMenu,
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

struct Fielder3D {
    x: f32,
    z: f32,
    jump_y: f32,
}

#[macroquad::main("Gilli Danda 3D Pro")]
async fn main() {
    let sounds = DesiSounds::new().await;
    let mut music_on = true;
    sounds.start_bg();

    let mut screen = ScreenState::HomeMenu;
    let mut state = PlayState::Ready;
    let mut unlocked_level: i32 = 1;
    let mut current_level: i32 = 1;

    // 3D Coordinates: X = left/right, Y = height, Z = forward distance
    let mut gilli_pos = vec3(0.0, 0.25, 0.8);
    let mut gilli_vel = vec3(0.0, 0.0, 0.0);
    let mut gilli_spin: f32 = 0.0;

    let mut lives: i32 = 3;
    let mut score: i32 = 0;
    let mut best_score: i32 = 0;
    let mut last_distance: i32 = 0;
    let mut target_meters: i32 = 70;
    let mut earned_stars: i32 = 3;

    let mut ring_pos = vec3(0.0, 3.2, 40.0);
    let mut ring_collected = false;
    let mut power_accuracy: f32 = 0.0;
    let mut desi_shout = String::from("GILLI MAAR!");
    let mut fielders: Vec<Fielder3D> = Vec::new();

    loop {
        let w = screen_width();
        let h = screen_height();
        let dt = get_frame_time().min(0.05);
        let theme = (current_level - 1) / 2 % 5;

        let sky_bg = match theme {
            0 => Color::from_rgba(105, 190, 250, 255),
            1 => Color::from_rgba(255, 135, 95, 255),
            2 => Color::from_rgba(120, 195, 245, 255),
            3 => Color::from_rgba(175, 220, 245, 255),
            _ => Color::from_rgba(18, 26, 62, 255),
        };

        // --- SCREEN 1: UNIQUE 3D HOME MENU ---
        if screen == ScreenState::HomeMenu {
            clear_background(sky_bg);
            setup_3d_camera(0.0, 0.5, false);
            draw_3d_environment(theme, 70.0);
            draw_3d_player_and_danda(0);
            draw_3d_gilli_and_ring(0.0, 0.3, 1.0, get_time() as f32 * 2.0, 0.0, 3.0, 35.0, true);
            set_default_camera();

            // Dark Glass Overlay
            draw_rectangle(0.0, 0.0, w, h, Color::new(0.05, 0.10, 0.22, 0.58));

            // Title Card
            let card_w = w * 0.86;
            let card_x = (w - card_w) * 0.5;
            draw_rectangle(card_x, h * 0.09, card_w, 125.0, Color::new(0.08, 0.14, 0.30, 0.90));
            draw_rectangle_lines(card_x, h * 0.09, card_w, 125.0, 4.0, GOLD);
            draw_text("GILLI DANDA 3D", card_x + 26.0, h * 0.09 + 56.0, 40.0, GOLD);
            draw_text("ROYAL DESI EDITION", card_x + 32.0, h * 0.09 + 96.0, 24.0, WHITE);

            let btn_w = w * 0.76;
            let btn_x = (w - btn_w) * 0.5;
            let btn_h = 66.0;

            let buttons = [
                ("PLAY GAME", h * 0.34, Color::from_rgba(46, 204, 113, 255)),
                ("LEVEL MAP", h * 0.45, Color::from_rgba(52, 152, 219, 255)),
                ("START OVER", h * 0.56, Color::from_rgba(243, 156, 18, 255)),
                (
                    if music_on { "MUSIC: ON" } else { "MUSIC: OFF" },
                    h * 0.67,
                    Color::from_rgba(155, 89, 182, 255),
                ),
                ("EXIT GAME", h * 0.78, Color::from_rgba(231, 76, 60, 255)),
            ];

            for (idx, &(label, by, col)) in buttons.iter().enumerate() {
                draw_rectangle(btn_x + 5.0, by + 7.0, btn_w, btn_h, Color::new(0.0, 0.0, 0.0, 0.55));
                draw_rectangle(btn_x, by, btn_w, btn_h, col);
                draw_rectangle_lines(btn_x, by, btn_w, btn_h, 3.0, WHITE);
                draw_text(label, btn_x + 42.0, by + 42.0, 30.0, WHITE);

                if is_mouse_button_pressed(MouseButton::Left) {
                    let (mx, my) = mouse_position();
                    if mx >= btn_x && mx <= btn_x + btn_w && my >= by && my <= by + btn_h {
                        sounds.play_tip();
                        match idx {
                            0 => {
                                state = PlayState::Ready;
                                screen = ScreenState::Playing;
                            }
                            1 => {
                                screen = ScreenState::LevelMap;
                            }
                            2 => {
                                unlocked_level = 1;
                                current_level = 1;
                                score = 0;
                                lives = 3;
                                state = PlayState::Ready;
                                screen = ScreenState::Playing;
                            }
                            3 => {
                                music_on = !music_on;
                                if music_on {
                                    sounds.start_bg();
                                } else {
                                    sounds.stop_bg();
                                }
                            }
                            4 => {
                                std::process::exit(0);
                            }
                            _ => {}
                        }
                    }
                }
            }

            next_frame().await;
            continue;
        }
        // --- SCREEN 2: ZIG-ZAG LEVEL MAP ---
        if screen == ScreenState::LevelMap {
            clear_background(Color::from_rgba(18, 42, 82, 255));
            draw_rectangle(0.0, 0.0, w, h * 0.16, Color::from_rgba(12, 28, 58, 255));
            draw_text("ADVENTURE MAP", w * 0.14, h * 0.08, 38.0, GOLD);
            draw_text(&format!("BEST: {}", best_score), w * 0.32, h * 0.13, 24.0, SKYBLUE);

            // Back to HOME Button
            draw_rectangle(18.0, 24.0, 100.0, 44.0, RED);
            draw_text("HOME", 34.0, 53.0, 24.0, WHITE);
            if is_mouse_button_pressed(MouseButton::Left) {
                let (mx, my) = mouse_position();
                if mx >= 18.0 && mx <= 118.0 && my >= 24.0 && my <= 68.0 {
                    sounds.play_tip();
                    screen = ScreenState::HomeMenu;
                    next_frame().await;
                    continue;
                }
            }

            let mut nodes: Vec<Vec2> = Vec::new();
            for lvl in 1..=12 {
                let r = (lvl - 1) as f32;
                let nx = (w * 0.5) + (r * 0.85).sin() * (w * 0.26);
                let ny = h * 0.88 - (r * (h * 0.058));
                nodes.push(vec2(nx, ny));
            }
            for i in 0..nodes.len() - 1 {
                draw_line(nodes[i].x, nodes[i].y, nodes[i + 1].x, nodes[i + 1].y, 9.0, GOLD);
            }
            for (idx, pos) in nodes.iter().enumerate() {
                let lvl = (idx + 1) as i32;
                let open = lvl <= unlocked_level;
                draw_circle(pos.x, pos.y, 28.0, if open { GREEN } else { DARKGRAY });
                draw_circle_lines(pos.x, pos.y, 28.0, 3.0, WHITE);
                draw_text(&format!("{}", lvl), pos.x - 10.0, pos.y + 8.0, 25.0, WHITE);

                if open && is_mouse_button_pressed(MouseButton::Left) {
                    let (mx, my) = mouse_position();
                    if vec2(mx, my).distance(*pos) <= 36.0 {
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

        // --- SCREEN 3: 3D GAMEPLAY ---
        if state == PlayState::Ready {
            gilli_pos = vec3(0.0, 0.25, 0.8);
            gilli_vel = vec3(0.0, 0.0, 0.0);
            gilli_spin = 0.0;
            target_meters = 60 + (current_level * 12);
            ring_pos = vec3(0.0, 3.6, (target_meters as f32) * 0.55);
            ring_collected = false;
            desi_shout = String::from("GILLI UCHHALO!");

            fielders.clear();
            let count = (1 + current_level / 3).min(4);
            for i in 0..count {
                let lane = if i % 2 == 0 { -1.2 } else { 1.2 };
                let fz = 26.0 + (i as f32 * 22.0);
                fielders.push(Fielder3D { x: lane, z: fz, jump_y: 0.0 });
            }
        }

        if state == PlayState::Tipped {
            let sweet_h = 2.6;
            power_accuracy = (1.0 - ((gilli_pos.y - sweet_h).abs() / 2.6)).clamp(0.25, 1.0);
        }

        if is_mouse_button_pressed(MouseButton::Left) {
            let (mx, my) = mouse_position();
            if mx >= w - 125.0 && mx <= w - 18.0 && my >= 24.0 && my <= 68.0 {
                sounds.play_tip();
                screen = ScreenState::HomeMenu;
                next_frame().await;
                continue;
            }

            match state {
                PlayState::Ready => {
                    sounds.play_tip();
                    gilli_vel = vec3(0.0, 8.2, 0.4);
                    desi_shout = String::from("GILLI MAAR! ABHI MAAR!");
                    state = PlayState::Tipped;
                }
                PlayState::Tipped => {
                    sounds.play_hit();
                    let boost = 1.0 + (current_level as f32 * 0.025).min(0.45);
                    let side_aim = ((mx - (w * 0.5)) / (w * 0.5)).clamp(-0.6, 0.6) * 2.2;
                    gilli_vel = vec3(
                        side_aim,
                        (10.5 * power_accuracy + 4.5) * boost,
                        (26.0 * power_accuracy + 12.0) * boost,
                    );
                    desi_shout = if power_accuracy > 0.8 {
                        String::from("WAH BHAI WAH! KADAAK SHOT!")
                    } else {
                        String::from("CHAL GILLI UDD CHALI!")
                    };
                    state = PlayState::Flying;
                }
                PlayState::CaughtOut => {
                    state = if lives <= 0 { PlayState::GameOver } else { PlayState::Ready };
                }
                PlayState::LevelComplete => {
                    let card_w = w * 0.82;
                    let card_x = (w - card_w) * 0.5;
                    let btn_y = h * 0.26 + 265.0;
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
            gilli_vel.y -= 13.5 * dt;
            gilli_pos += gilli_vel * dt;
            gilli_spin += 14.0 * dt;

            if state == PlayState::Flying {
                if !ring_collected && gilli_pos.distance(ring_pos) < 1.8 {
                    ring_collected = true;
                    score += 100;
                    desi_shout = String::from("SONE KI RING! +100 BONUS!");
                    sounds.play_coin();
                }

                for f in &mut fielders {
                    let dz = (gilli_pos.z - f.z).abs();
                    let dx = (gilli_pos.x - f.x).abs();
                    if dz < 5.0 && dx < 2.2 && gilli_pos.y < 3.4 {
                        f.jump_y = ((5.0 - dz) * 0.25).min(1.1);
                    } else {
                        f.jump_y = 0.0;
                    }
                    let catch_pt = vec3(f.x, 1.8 + f.jump_y, f.z);
                    if gilli_pos.distance(catch_pt) < 1.15 {
                        lives -= 1;
                        desi_shout = String::from("ARE RE! CATCH OUT HO GAYE!");
                        sounds.play_miss();
                        state = PlayState::CaughtOut;
                        break;
                    }
                }
            }

            if state != PlayState::CaughtOut && gilli_pos.y <= 0.22 {
                gilli_pos.y = 0.22;
                if state == PlayState::Flying {
                    last_distance = gilli_pos.z.max(1.0) as i32;
                    if last_distance >= target_meters {
                        let bonus = if ring_collected { 100 } else { 0 };
                        score += last_distance + (current_level * 25) + bonus;
                        if score > best_score {
                            best_score = score;
                        }
                        earned_stars = if last_distance >= target_meters + 25 || ring_collected {
                            3
                        } else if last_distance >= target_meters + 10 {
                            2
                        } else {
                            1
                        };
                        if current_level + 1 > unlocked_level {
                            unlocked_level = current_level + 1;
                        }
                        desi_shout = String::from("SHABASH! LEVEL JEET GAYE!");
                        sounds.play_win();
                        state = PlayState::LevelComplete;
                    } else {
                        lives -= 1;
                        desi_shout = String::from("THODA CHHOTA REH GAYA! PHIR SE!");
                        sounds.play_miss();
                        state = if lives <= 0 { PlayState::GameOver } else { PlayState::Ready };
                    }
                } else {
                    lives -= 1;
                    desi_shout = String::from("GILLI MISS HO GAYI!");
                    sounds.play_miss();
                    state = if lives <= 0 { PlayState::GameOver } else { PlayState::Ready };
                }
            }
        }

        // --- RENDER 3D SCENE ---
        clear_background(sky_bg);
        setup_3d_camera(gilli_pos.z, gilli_pos.y, state == PlayState::Flying);
        draw_3d_environment(theme, target_meters as f32);

        let swing_stage = match state {
            PlayState::Ready => 0,
            PlayState::Tipped => 1,
            _ => 2,
        };
        draw_3d_player_and_danda(swing_stage);

        for f in &fielders {
            draw_3d_fielder(f.x, f.z, f.jump_y);
        }

        draw_3d_gilli_and_ring(
            gilli_pos.x,
            gilli_pos.y,
            gilli_pos.z,
            gilli_spin,
            ring_pos.x,
            ring_pos.y,
            ring_pos.z,
            !ring_collected,
        );

        // --- 2D HUD & MODERN CARDS ---
        set_default_camera();

        draw_rectangle(14.0, 18.0, w - 28.0, 112.0, Color::new(1.0, 1.0, 1.0, 0.88));
        draw_text(&format!("LEVEL: {}", current_level), 28.0, 50.0, 30.0, DARKBLUE);
        draw_text(&format!("TARGET: {}m", target_meters), 28.0, 84.0, 26.0, RED);

        let mut hearts = String::new();
        for _ in 0..lives {
            hearts.push_str("<3 ");
        }
        draw_text(&format!("LIVES: {}", hearts), 28.0, 116.0, 25.0, MAROON);
        draw_text(&format!("SCORE: {}", score), w * 0.48, 84.0, 26.0, BLACK);
        draw_text(&format!("DIST: {}m", gilli_pos.z.max(0.0) as i32), w * 0.48, 116.0, 25.0, DARKGREEN);

        // HOME Button
        draw_rectangle(w - 125.0, 24.0, 107.0, 44.0, DARKBLUE);
        draw_text("HOME", w - 102.0, 53.0, 24.0, WHITE);

        // Desi Commentary Banner
        draw_rectangle(20.0, h * 0.19, w - 40.0, 48.0, Color::new(0.08, 0.14, 0.28, 0.85));
        draw_text(&desi_shout, 34.0, h * 0.19 + 32.0, 26.0, GOLD);

        // 3D Power Meter when Gilli is in Air
        if state == PlayState::Tipped {
            let bar_w = 240.0;
            let bar_h = 22.0;
            let bx = (w - bar_w) * 0.5;
            let by = h * 0.30;
            draw_rectangle(bx - 4.0, by - 4.0, bar_w + 8.0, bar_h + 8.0, BLACK);
            draw_rectangle(bx, by, bar_w, bar_h, RED);
            draw_rectangle(bx + bar_w * 0.3, by, bar_w * 0.4, bar_h, YELLOW);
            draw_rectangle(bx + bar_w * 0.42, by, bar_w * 0.16, bar_h, GREEN);
            let fill_w = bar_w * power_accuracy;
            draw_rectangle(bx + fill_w - 4.0, by - 6.0, 8.0, bar_h + 12.0, WHITE);
        }

        // Modern Level Complete Card
        if state == PlayState::LevelComplete {
            let card_w = w * 0.82;
            let card_h = 350.0;
            let card_x = (w - card_w) * 0.5;
            let card_y = h * 0.26;

            draw_rectangle(0.0, 0.0, w, h, Color::new(0.0, 0.0, 0.0, 0.58));
            draw_rectangle(card_x, card_y, card_w, card_h, WHITE);
            draw_rectangle_lines(card_x, card_y, card_w, card_h, 5.0, GOLD);

            draw_text(&format!("LEVEL {} COMPLETE!", current_level), card_x + 26.0, card_y + 48.0, 30.0, DARKBLUE);
            let star_label = match earned_stars {
                3 => "***  3 STARS  ***",
                2 => "**   2 STARS   **",
                _ => "*    1 STAR     *",
            };
            draw_text(star_label, card_x + 48.0, card_y + 108.0, 32.0, ORANGE);
            draw_text(&format!("DISTANCE: {}m", last_distance), card_x + 35.0, card_y + 172.0, 28.0, BLACK);
            draw_text(&format!("TOTAL SCORE: {}", score), card_x + 35.0, card_y + 212.0, 28.0, DARKGREEN);

            let btn_y = card_y + 265.0;
            draw_rectangle(card_x + 30.0, btn_y, card_w - 60.0, 62.0, Color::from_rgba(46, 204, 113, 255));
            draw_text("NEXT LEVEL  >>", card_x + 65.0, btn_y + 40.0, 30.0, WHITE);
        }

        if state == PlayState::GameOver {
            draw_rectangle(30.0, h * 0.42, w - 60.0, 120.0, Color::new(0.6, 0.05, 0.05, 0.92));
            draw_text("GAME OVER!", 85.0, h * 0.42 + 48.0, 36.0, WHITE);
            draw_text("TAP ANYWHERE TO RESTART", 55.0, h * 0.42 + 92.0, 24.0, YELLOW);
        }

        next_frame().await
    }
}
