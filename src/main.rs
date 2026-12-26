mod sound;

use macroquad::prelude::*;
use sound::DesiSounds;

#[derive(PartialEq, Clone, Copy)]
enum ScreenState {
    HomeMenu,
    LevelMap,
    Shop,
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

#[macroquad::main("Gilli Danda Royal")]
async fn main() {
    let sounds = DesiSounds::new().await;
    let hindi_font = load_ttf_font_from_bytes(include_bytes!("../assets/hindi.ttf")).unwrap();

    let tex_green = Texture2D::from_file_with_format(include_bytes!("../assets/btn_green.png"), Some(ImageFormat::Png));
    let tex_blue = Texture2D::from_file_with_format(include_bytes!("../assets/btn_blue.png"), Some(ImageFormat::Png));
    let tex_orange = Texture2D::from_file_with_format(include_bytes!("../assets/btn_orange.png"), Some(ImageFormat::Png));
    let tex_red = Texture2D::from_file_with_format(include_bytes!("../assets/btn_red.png"), Some(ImageFormat::Png));
    let tex_purple = Texture2D::from_file_with_format(include_bytes!("../assets/btn_purple.png"), Some(ImageFormat::Png));
    let tex_card = Texture2D::from_file_with_format(include_bytes!("../assets/card.png"), Some(ImageFormat::Png));

    let mut screen = ScreenState::HomeMenu;
    let mut state = PlayState::Ready;
    let mut unlocked_level: i32 = 1;
    let mut current_level: i32 = 1;

    // Shop & Coins State: 0 = Sheesham (Free), 1 = Chandan (200), 2 = Agni-Baan (500)
    let mut coins: i32 = 150;
    let mut owned_bats = [true, false, false];
    let mut selected_bat: usize = 0;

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
    let mut hindi_banner = String::from("चलो भाई, गिल्ली मारो!");
    let mut fielders: Vec<Fielder> = Vec::new();

    let draw_hi = |text: &str, x: f32, y: f32, size: u16, col: Color| {
        draw_text_ex(text, x, y, TextParams { font: Some(&hindi_font), font_size: size, color: col, ..Default::default() });
    };

    let draw_glossy = |tex: &Texture2D, label: &str, x: f32, y: f32, w: f32, h: f32| {
        draw_texture_ex(tex, x, y, WHITE, DrawTextureParams { dest_size: Some(vec2(w, h)), ..Default::default() });
        draw_hi(label, x + 42.0, y + h * 0.62, 30, WHITE);
    };

    loop {
        let w = screen_width();
        let h = screen_height();
        let ground_y = h * 0.78;
        let start_x = w * 0.18;
        let dt = get_frame_time().min(0.05);

        if shake_timer > 0.0 {
            shake_timer -= dt;
        }

        // --- 1. PREMIUM HOME PAGE ---
        if screen == ScreenState::HomeMenu {
            // Gradient Royal Sky
            draw_rectangle(0.0, 0.0, w, h * 0.5, Color::from_rgba(24, 58, 122, 255));
            draw_rectangle(0.0, h * 0.5, w, h * 0.5, Color::from_rgba(52, 118, 195, 255));
            draw_circle(w * 0.5, h * 0.22, 140.0, Color::new(1.0, 0.85, 0.2, 0.16));

            // Title Card
            let cw = w * 0.88;
            let cx = (w - cw) * 0.5;
            draw_texture_ex(&tex_card, cx, h * 0.06, WHITE, DrawTextureParams { dest_size: Some(vec2(cw, 175.0)), ..Default::default() });
            draw_hi("गिल्ली-डंडा रॉयल", cx + 52.0, h * 0.06 + 52.0, 34, GOLD);
            draw_hi(&format!("सिक्के: {}   |   बेस्ट: {}", coins, best_score), cx + 45.0, h * 0.06 + 125.0, 26, DARKBLUE);

            let bw = w * 0.80;
            let bx = (w - bw) * 0.5;
            let bh = 74.0;

            draw_glossy(&tex_green, "खेल शुरू करें (PLAY)", bx, h * 0.30, bw, bh);
            draw_glossy(&tex_blue, "लेवल मैप (LEVELS)", bx, h * 0.41, bw, bh);
            draw_glossy(&tex_purple, "डंडा दुकान (SHOP)", bx, h * 0.52, bw, bh);
            draw_glossy(&tex_orange, "फिर से शुरू (START OVER)", bx, h * 0.63, bw, bh);
            draw_glossy(&tex_red, "बाहर निकलें (EXIT)", bx, h * 0.74, bw, bh);

            if is_mouse_button_pressed(MouseButton::Left) {
                let (mx, my) = mouse_position();
                if mx >= bx && mx <= bx + bw {
                    if my >= h * 0.30 && my <= h * 0.30 + bh {
                        sounds.play_maar();
                        state = PlayState::Ready;
                        screen = ScreenState::Playing;
                    } else if my >= h * 0.41 && my <= h * 0.41 + bh {
                        sounds.play_coin();
                        screen = ScreenState::LevelMap;
                    } else if my >= h * 0.52 && my <= h * 0.52 + bh {
                        sounds.play_coin();
                        screen = ScreenState::Shop;
                    } else if my >= h * 0.63 && my <= h * 0.63 + bh {
                        sounds.play_maar();
                        unlocked_level = 1;
                        current_level = 1;
                        score = 0;
                        lives = 3;
                        state = PlayState::Ready;
                        screen = ScreenState::Playing;
                    } else if my >= h * 0.74 && my <= h * 0.74 + bh {
                        std::process::exit(0);
                    }
                }
            }
            next_frame().await;
            continue;
        }
        // --- 2. DESI DANDA & GILLI SHOP ---
        if screen == ScreenState::Shop {
            draw_rectangle(0.0, 0.0, w, h, Color::from_rgba(32, 24, 68, 255));
            draw_hi("शाही डंडा दुकान", w * 0.22, h * 0.08, 36, GOLD);
            draw_hi(&format!("आपके सिक्के: {}", coins), w * 0.26, h * 0.14, 28, YELLOW);

            draw_glossy(&tex_red, "वापस (HOME)", 24.0, h * 0.86, 230.0, 66.0);
            if is_mouse_button_pressed(MouseButton::Left) {
                let (mx, my) = mouse_position();
                if mx >= 24.0 && mx <= 254.0 && my >= h * 0.86 && my <= h * 0.86 + 66.0 {
                    sounds.play_coin();
                    screen = ScreenState::HomeMenu;
                    next_frame().await;
                    continue;
                }
            }

            let items = [
                ("शीशम का क्लासिक डंडा", "सामान्य पावर", 0, Color::from_rgba(120, 72, 35, 255)),
                ("चंदन का शाही डंडा", "+20% ज़्यादा दूर", 200, Color::from_rgba(235, 180, 45, 255)),
                ("अग्नि-बाण डंडा (FIRE)", "+40% सुपर आग ट्रेल", 500, Color::from_rgba(235, 55, 35, 255)),
            ];

            for (i, &(title, desc, price, bat_col)) in items.iter().enumerate() {
                let cy = h * 0.20 + (i as f32 * 175.0);
                let cw = w * 0.88;
                let cx = (w - cw) * 0.5;
                draw_texture_ex(&tex_card, cx, cy, WHITE, DrawTextureParams { dest_size: Some(vec2(cw, 155.0)), ..Default::default() });
                draw_hi(title, cx + 28.0, cy + 44.0, 26, WHITE);
                draw_hi(desc, cx + 28.0, cy + 92.0, 22, DARKBLUE);

                // Preview Bat
                draw_line(cx + cw - 110.0, cy + 125.0, cx + cw - 40.0, cy + 75.0, 14.0, bat_col);

                let btn_label = if selected_bat == i {
                    "चुना हुआ (ACTIVE)"
                } else if owned_bats[i] {
                    "चुनें (SELECT)"
                } else {
                    "खरीदें (BUY)"
                };
                let b_tex = if selected_bat == i { &tex_green } else if owned_bats[i] { &tex_blue } else { &tex_orange };
                draw_glossy(b_tex, btn_label, cx + 20.0, cy + 102.0, 260.0, 46.0);
                if !owned_bats[i] {
                    draw_hi(&format!("{} सिक्के", price), cx + 290.0, cy + 132.0, 22, MAROON);
                }

                if is_mouse_button_pressed(MouseButton::Left) {
                    let (mx, my) = mouse_position();
                    if mx >= cx + 20.0 && mx <= cx + 280.0 && my >= cy + 102.0 && my <= cy + 148.0 {
                        if owned_bats[i] {
                            sounds.play_coin();
                            selected_bat = i;
                        } else if coins >= price {
                            coins -= price;
                            owned_bats[i] = true;
                            selected_bat = i;
                            sounds.play_win();
                        }
                    }
                }
            }
            next_frame().await;
            continue;
        }

        // --- 3. CANDY CRUSH STYLE ADVENTURE LEVEL MAP ---
        if screen == ScreenState::LevelMap {
            draw_rectangle(0.0, 0.0, w, h * 0.5, Color::from_rgba(30, 110, 85, 255));
            draw_rectangle(0.0, h * 0.5, w, h * 0.5, Color::from_rgba(55, 155, 105, 255));
            draw_hi("एडवेंचर लेवल मैप", w * 0.22, h * 0.07, 34, GOLD);

            draw_glossy(&tex_red, "होम (HOME)", 18.0, 18.0, 195.0, 56.0);
            if is_mouse_button_pressed(MouseButton::Left) {
                let (mx, my) = mouse_position();
                if mx >= 18.0 && mx <= 213.0 && my >= 18.0 && my <= 74.0 {
                    sounds.play_coin();
                    screen = ScreenState::HomeMenu;
                    next_frame().await;
                    continue;
                }
            }

            let mut nodes: Vec<Vec2> = Vec::new();
            for lvl in 1..=12 {
                let r = (lvl - 1) as f32;
                let nx = (w * 0.5) + (r * 0.95).sin() * (w * 0.28);
                let ny = h * 0.89 - (r * (h * 0.062));
                nodes.push(vec2(nx, ny));
            }
            for i in 0..nodes.len() - 1 {
                draw_line(nodes[i].x, nodes[i].y, nodes[i + 1].x, nodes[i + 1].y, 14.0, Color::from_rgba(245, 215, 140, 255));
            }
            for (idx, pos) in nodes.iter().enumerate() {
                let lvl = (idx + 1) as i32;
                let open = lvl <= unlocked_level;
                draw_circle(pos.x + 3.0, pos.y + 5.0, 31.0, Color::new(0.0, 0.0, 0.0, 0.4));
                draw_circle(pos.x, pos.y, 31.0, if open { GOLD } else { GRAY });
                draw_circle(pos.x, pos.y, 24.0, if open { Color::from_rgba(40, 180, 95, 255) } else { DARKGRAY });
                draw_text(&format!("{}", lvl), pos.x - 10.0, pos.y + 8.0, 25.0, WHITE);

                if open && is_mouse_button_pressed(MouseButton::Left) {
                    let (mx, my) = mouse_position();
                    if vec2(mx, my).distance(*pos) <= 38.0 {
                        sounds.play_maar();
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
        // --- 4. UNIQUE LEVEL GAMEPLAY LOGIC ---
        let level_mode = (current_level - 1) % 3; // 0: Wind Storm, 1: Moving Ring, 2: Running Fielders
        let wind_force: f32 = if level_mode == 0 {
            if current_level % 2 == 1 { 85.0 } else { -75.0 }
        } else {
            0.0
        };

        if state == PlayState::Ready {
            gilli_pos = vec2(start_x + 22.0, ground_y - 12.0);
            gilli_vel = vec2(0.0, 0.0);
            gilli_angle = 0.25;
            trail.clear();
            target_meters = 65 + (current_level * 14);
            ring_pos = vec2(
                start_x + (target_meters as f32 * 4.5),
                ground_y - 190.0,
            );
            ring_collected = false;
            hindi_banner = match level_mode {
                0 => String::from("चुनौती: तेज़ हवा का तूफ़ान!"),
                1 => String::from("चुनौती: उड़ती सोने की रिंग पकड़ो!"),
                _ => String::from("चुनौती: तेज़ दौड़ते फील्डर!"),
            };

            fielders.clear();
            let count = (1 + current_level / 3).min(4);
            for i in 0..count {
                let fx = start_x + 310.0 + (i as f32 * 250.0);
                fielders.push(Fielder { x: fx, jump_y: 0.0 });
            }
        }

        // Moving Ring in Mode 1
        if level_mode == 1 && !ring_collected {
            ring_pos.y = ground_y - 200.0 + ((get_time() as f32 * 3.2).sin() * 65.0);
        }

        // Running Fielders in Mode 2
        if level_mode == 2 && state == PlayState::Flying {
            for (i, f) in fielders.iter_mut().enumerate() {
                let dir = if i % 2 == 0 { 1.0 } else { -1.0 };
                f.x += dir * 95.0 * dt;
            }
        }

        if state == PlayState::Tipped {
            let h_air = (ground_y - gilli_pos.y).max(0.0);
            power_accuracy = (1.0 - ((h_air - 180.0).abs() / 220.0)).clamp(0.25, 1.0);
        }

        if is_mouse_button_pressed(MouseButton::Left) {
            let (mx, my) = mouse_position();
            if mx >= w - 165.0 && mx <= w - 14.0 && my >= 22.0 && my <= 72.0 {
                sounds.play_coin();
                screen = ScreenState::HomeMenu;
                next_frame().await;
                continue;
            }

            match state {
                PlayState::Ready => {
                    sounds.play_maar();
                    gilli_vel = vec2(40.0, -625.0);
                    hindi_banner = String::from("चलो भाई, गिल्ली मारो!");
                    state = PlayState::Tipped;
                }
                PlayState::Tipped => {
                    sounds.play_wah();
                    let bat_bonus = match selected_bat {
                        1 => 1.20,
                        2 => 1.40,
                        _ => 1.0,
                    };
                    let lvl_boost = 1.0 + (current_level as f32 * 0.025).min(0.45);
                    gilli_vel = vec2(
                        (700.0 * power_accuracy + 250.0) * bat_bonus * lvl_boost,
                        (-700.0 * power_accuracy - 150.0) * bat_bonus * lvl_boost,
                    );
                    shake_timer = 0.18;
                    hindi_banner = String::from("वाह भाई वाह! ज़बरदस्त शॉट!");
                    state = PlayState::Flying;
                }
                PlayState::CaughtOut => {
                    state = if lives <= 0 { PlayState::GameOver } else { PlayState::Ready };
                }
                PlayState::LevelComplete => {
                    let cw = w * 0.86;
                    let cx = (w - cw) * 0.5;
                    let by = h * 0.24 + 275.0;
                    if my >= by && my <= by + 68.0 && mx >= cx + 30.0 && mx <= cx + cw - 30.0 {
                        sounds.play_maar();
                        current_level += 1;
                        if current_level > unlocked_level {
                            unlocked_level = current_level;
                        }
                        state = PlayState::Ready;
                    }
                }
                PlayState::GameOver => {
                    sounds.play_maar();
                    lives = 3;
                    score = 0;
                    state = PlayState::Ready;
                }
                _ => {}
            }
        }
        if state == PlayState::Tipped || state == PlayState::Flying {
            gilli_vel.y += 980.0 * dt;
            if state == PlayState::Flying {
                gilli_vel.x += wind_force * dt;
            }
            gilli_pos += gilli_vel * dt;
            gilli_angle += 15.0 * dt;

            if state == PlayState::Flying {
                trail.push(gilli_pos);
                if trail.len() > 24 {
                    trail.remove(0);
                }
                if !ring_collected && gilli_pos.distance(ring_pos) < 46.0 {
                    ring_collected = true;
                    score += 100;
                    coins += 50;
                    shake_timer = 0.22;
                    hindi_banner = String::from("सोने की रिंग! +50 सिक्के!");
                    sounds.play_coin();
                }

                for f in &mut fielders {
                    let dx = (gilli_pos.x - f.x).abs();
                    if dx < 130.0 && gilli_pos.y > ground_y - 140.0 {
                        f.jump_y = ((130.0 - dx) * 0.45).min(48.0);
                    } else {
                        f.jump_y = 0.0;
                    }
                    let catch_pt = vec2(f.x, ground_y - 68.0 - f.jump_y);
                    if gilli_pos.distance(catch_pt) < 35.0 {
                        lives -= 1;
                        hindi_banner = String::from("अरे रे! कैच आउट हो गए!");
                        sounds.play_out();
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
                        coins += 40 + (current_level * 5);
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
                        hindi_banner = String::from("शाबाश! आपने लेवल जीत लिया!");
                        sounds.play_win();
                        state = PlayState::LevelComplete;
                    } else {
                        lives -= 1;
                        hindi_banner = String::from("थोड़ा छोटा रह गया! फिर से मारो!");
                        sounds.play_out();
                        state = if lives <= 0 { PlayState::GameOver } else { PlayState::Ready };
                    }
                } else {
                    lives -= 1;
                    hindi_banner = String::from("गिल्ली हवा में छूट गई!");
                    sounds.play_out();
                    state = if lives <= 0 { PlayState::GameOver } else { PlayState::Ready };
                }
            }
        }
        let shake_x = if shake_timer > 0.0 { rand::gen_range(-6.0, 6.0) } else { 0.0 };
        let shake_y = if shake_timer > 0.0 { rand::gen_range(-6.0, 6.0) } else { 0.0 };
        let cam_offset_x = if gilli_pos.x > w * 0.42 { gilli_pos.x - w * 0.42 } else { 0.0 };

        // 5 Royal Themes
        let theme = (current_level - 1) % 5;
        let (sky_top, sky_bot, hill_col, ground_top, ground_bot, sun_col) = match theme {
            0 => (Color::from_rgba(95, 180, 250, 255), Color::from_rgba(185, 230, 255, 255), Color::from_rgba(75, 155, 105, 255), Color::from_rgba(46, 125, 50, 255), Color::from_rgba(67, 160, 71, 255), GOLD),
            1 => (Color::from_rgba(255, 110, 85, 255), Color::from_rgba(255, 195, 115, 255), Color::from_rgba(145, 70, 100, 255), Color::from_rgba(75, 45, 65, 255), Color::from_rgba(95, 60, 80, 255), ORANGE),
            2 => (Color::from_rgba(70, 170, 240, 255), Color::from_rgba(255, 235, 185, 255), Color::from_rgba(225, 175, 95, 255), Color::from_rgba(210, 140, 50, 255), Color::from_rgba(230, 170, 80, 255), YELLOW),
            3 => (Color::from_rgba(130, 190, 235, 255), Color::from_rgba(220, 240, 255, 255), Color::from_rgba(175, 205, 235, 255), Color::from_rgba(210, 235, 250, 255), Color::from_rgba(240, 248, 255, 255), WHITE),
            _ => (Color::from_rgba(15, 22, 55, 255), Color::from_rgba(40, 55, 110, 255), Color::from_rgba(25, 35, 75, 255), Color::from_rgba(25, 85, 55, 255), Color::from_rgba(35, 110, 70, 255), Color::from_rgba(245, 245, 220, 255)),
        };

        draw_rectangle(0.0, 0.0, w, ground_y * 0.55, sky_top);
        draw_rectangle(0.0, ground_y * 0.55, w, ground_y * 0.45, sky_bot);
        draw_circle(w * 0.82 + shake_x, h * 0.16 + shake_y, 54.0, Color::new(sun_col.r, sun_col.g, sun_col.b, 0.25));
        draw_circle(w * 0.82 + shake_x, h * 0.16 + shake_y, 36.0, sun_col);

        for hill in 0..18 {
            let hx = (hill as f32 * 350.0) - (cam_offset_x * 0.25) + shake_x;
            if hx > -250.0 && hx < w + 250.0 {
                draw_triangle(vec2(hx - 200.0, ground_y), vec2(hx + 200.0, ground_y), vec2(hx, ground_y - 160.0), hill_col);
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
            draw_triangle(vec2(flag_x, ground_y - 90.0), vec2(flag_x, ground_y - 52.0), vec2(flag_x + 46.0, ground_y - 71.0), RED);
            draw_hi(&format!("लक्ष्य: {}m", target_meters), flag_x - 45.0, ground_y - 102.0, 24, RED);
        }

        // Bonus Golden Ring
        if !ring_collected {
            let rx = ring_pos.x - cam_offset_x + shake_x;
            let ry = ring_pos.y + shake_y;
            if rx > -50.0 && rx < w + 50.0 {
                draw_circle_lines(rx, ry, 28.0, 6.0, GOLD);
                draw_hi("+50 सिक्के", rx - 38.0, ry - 34.0, 20, ORANGE);
            }
        }

        // Opponent Fielders
        for f in &fielders {
            let fx = f.x - cam_offset_x + shake_x;
            let fy = ground_y + shake_y - f.jump_y;
            if fx > -60.0 && fx < w + 60.0 {
                draw_ellipse(fx, ground_y + 4.0, 20.0, 5.0, 0.0, Color::new(0.0, 0.0, 0.0, 0.3));
                draw_line(fx - 5.0, fy - 24.0, fx - 8.0, fy, 7.0, DARKBLUE);
                draw_line(fx + 5.0, fy - 24.0, fx + 8.0, fy, 7.0, DARKBLUE);
                draw_line(fx, fy - 26.0, fx, fy - 56.0, 18.0, Color::from_rgba(25, 135, 84, 255));
                draw_circle(fx, fy - 68.0, 10.5, Color::from_rgba(225, 170, 120, 255));
                draw_ellipse(fx, fy - 76.0, 12.0, 5.0, 0.0, YELLOW);
            }
        }

        // Trail (Fire trail if Agni-Baan bat selected!)
        for (i, tpos) in trail.iter().enumerate() {
            let alpha = (i as f32 / trail.len() as f32) * 0.75;
            let t_col = if selected_bat == 2 {
                Color::new(1.0, 0.35, 0.05, alpha)
            } else {
                Color::new(1.0, 0.9, 0.2, alpha)
            };
            draw_circle(tpos.x - cam_offset_x, tpos.y, 8.0 * alpha + 2.0, t_col);
        }

        // Desi Pagdi Player & Selected Bat
        let px = start_x - cam_offset_x - 28.0 + shake_x;
        let py = ground_y + shake_y;
        if px > -120.0 {
            draw_line(px - 6.0, py - 28.0, px - 12.0, py, 9.0, WHITE);
            draw_line(px + 6.0, py - 28.0, px + 14.0, py, 9.0, WHITE);
            draw_line(px, py - 30.0, px + 4.0, py - 64.0, 22.0, Color::from_rgba(255, 140, 25, 255));
            draw_circle(px + 6.0, py - 80.0, 12.0, Color::from_rgba(235, 180, 130, 255));
            draw_ellipse(px + 5.0, py - 89.0, 15.0, 8.0, -0.15, RED);

            let bat_col = match selected_bat {
                1 => GOLD,
                2 => Color::from_rgba(235, 50, 30, 255),
                _ => Color::from_rgba(110, 62, 32, 255),
            };
            let danda_angle: f32 = match state {
                PlayState::Ready => -0.65,
                PlayState::Tipped => 0.35,
                _ => 1.15,
            };
            let hx = px + 14.0;
            let hy = py - 54.0;
            draw_line(hx, hy, hx + danda_angle.cos() * 98.0, hy + danda_angle.sin() * 98.0, 14.0, bat_col);
        }

        // 3D Tapered Gilli + Shadow
        let gx = gilli_pos.x - cam_offset_x + shake_x;
        let gy = gilli_pos.y + shake_y;
        let h_ratio = (1.0 - ((ground_y - gilli_pos.y) / 450.0)).clamp(0.22, 1.0);
        draw_ellipse(gx, ground_y + 5.0, 26.0 * h_ratio, 6.0 * h_ratio, 0.0, Color::new(0.0, 0.0, 0.0, 0.35));
        draw_line(gx - gilli_angle.cos() * 28.0, gy - gilli_angle.sin() * 28.0, gx + gilli_angle.cos() * 28.0, gy + gilli_angle.sin() * 28.0, 8.0, BROWN);
        draw_line(gx - gilli_angle.cos() * 16.0, gy - gilli_angle.sin() * 16.0, gx + gilli_angle.cos() * 16.0, gy + gilli_angle.sin() * 16.0, 13.0, GOLD);

        // Power Gauge Bar
        if state == PlayState::Tipped {
            let bar_w = 240.0;
            let bx = (w - bar_w) * 0.5;
            let by = h * 0.35;
            draw_rectangle(bx - 4.0, by - 4.0, bar_w + 8.0, 30.0, BLACK);
            draw_rectangle(bx, by, bar_w, 22.0, RED);
            draw_rectangle(bx + bar_w * 0.3, by, bar_w * 0.4, 22.0, YELLOW);
            draw_rectangle(bx + bar_w * 0.42, by, bar_w * 0.16, 22.0, GREEN);
            draw_rectangle(bx + (bar_w * power_accuracy) - 4.0, by - 6.0, 8.0, 34.0, WHITE);
        }

        // Top HUD
        draw_rectangle(14.0, 16.0, w - 28.0, 115.0, Color::new(1.0, 1.0, 1.0, 0.90));
        draw_hi(&format!("लेवल: {}", current_level), 28.0, 50.0, 28, DARKBLUE);
        draw_hi(&format!("लक्ष्य: {}m", target_meters), 28.0, 84.0, 25, RED);
        draw_hi(&format!("लाइफ: {}   |   सिक्के: {}", lives, coins), 28.0, 116.0, 23, MAROON);

        draw_glossy(&tex_blue, "होम", w - 165.0, 22.0, 150.0, 50.0);

        // Hindi Voice Commentary Banner
        draw_rectangle(18.0, h * 0.18, w - 36.0, 52.0, Color::new(0.08, 0.14, 0.30, 0.88));
        draw_hi(&hindi_banner, 34.0, h * 0.18 + 35.0, 25, GOLD);

        // Glossy Level Complete Card
        if state == PlayState::LevelComplete {
            let cw = w * 0.86;
            let ch = 365.0;
            let cx = (w - cw) * 0.5;
            let cy = h * 0.24;
            draw_rectangle(0.0, 0.0, w, h, Color::new(0.0, 0.0, 0.0, 0.58));
            draw_texture_ex(&tex_card, cx, cy, WHITE, DrawTextureParams { dest_size: Some(vec2(cw, ch)), ..Default::default() });
            draw_hi(&format!("लेवल {} जीत लिया!", current_level), cx + 45.0, cy + 50.0, 30, GOLD);
            let stars_txt = match earned_stars { 3 => "★★★ (3 स्टार)", 2 => "★★☆ (2 स्टार)", _ => "★☆☆ (1 स्टार)" };
            draw_hi(stars_txt, cx + 65.0, cy + 115.0, 30, ORANGE);
            draw_hi(&format!("दूरी: {}m   |   सिक्के: {}", last_distance, coins), cx + 40.0, cy + 175.0, 25, DARKBLUE);
            draw_hi(&format!("कुल स्कोर: {}", score), cx + 40.0, cy + 220.0, 26, DARKGREEN);
            draw_glossy(&tex_green, "अगला लेवल  >>", cx + 30.0, cy + 275.0, cw - 60.0, 68.0);
        }

        if state == PlayState::GameOver {
            draw_rectangle(28.0, h * 0.40, w - 56.0, 130.0, Color::new(0.65, 0.05, 0.05, 0.94));
            draw_hi("गेम ओवर!", w * 0.32, h * 0.40 + 48.0, 34, WHITE);
            draw_hi("फिर से खेलने के लिए टैप करें", w * 0.16, h * 0.40 + 96.0, 24, YELLOW);
        }

        next_frame().await
    }
}
