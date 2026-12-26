use macroquad::prelude::*;

pub fn draw_desi_player(x: f32, y: f32, swing_stage: i32, danda_angle: f32) {
    // 3D Ground Shadow
    draw_ellipse(x + 8.0, y + 4.0, 28.0, 7.0, 0.0, Color::new(0.0, 0.0, 0.0, 0.32));

    let lean = match swing_stage {
        0 => -4.0,
        1 => 4.0,
        _ => 12.0,
    };

    // Dhoti / Pajama Legs
    draw_line(x - 6.0, y - 28.0, x - 12.0, y, 9.0, WHITE);
    draw_line(x + 6.0, y - 28.0, x + 14.0 + lean * 0.4, y, 9.0, WHITE);
    // Mojari (Desi Shoes)
    draw_ellipse(x - 14.0, y - 2.0, 7.0, 4.0, 0.0, BROWN);
    draw_ellipse(x + 16.0 + lean * 0.4, y - 2.0, 7.0, 4.0, 0.0, BROWN);

    // Kurta Body
    let hip = vec2(x, y - 30.0);
    let shoulder = vec2(x + lean, y - 64.0);
    draw_line(hip.x, hip.y, shoulder.x, shoulder.y, 22.0, Color::from_rgba(255, 140, 25, 255));
    // Gamcha (Red Scarf)
    draw_line(shoulder.x - 6.0, shoulder.y + 2.0, hip.x - 10.0, hip.y + 4.0, 6.0, RED);

    // Head & Face
    let head = vec2(shoulder.x + 2.0, shoulder.y - 16.0);
    draw_circle(head.x, head.y, 12.0, Color::from_rgba(235, 180, 130, 255));
    draw_circle(head.x + 5.0, head.y - 2.0, 2.0, BLACK); // Eye
    // Mustache
    draw_line(head.x + 2.0, head.y + 4.0, head.x + 9.0, head.y + 5.0, 2.5, BLACK);

    // Pagdi (Royal Turban)
    draw_ellipse(head.x - 1.0, head.y - 9.0, 15.0, 8.0, -0.15, Color::from_rgba(220, 35, 45, 255));
    draw_ellipse(head.x + 2.0, head.y - 12.0, 11.0, 6.0, 0.2, GOLD);

    // Danda (Sheesham Wood Stick)
    let hand = vec2(shoulder.x + 10.0, shoulder.y + 10.0);
    let tip = vec2(
        hand.x + danda_angle.cos() * 96.0,
        hand.y + danda_angle.sin() * 96.0,
    );
    draw_line(hand.x, hand.y, tip.x, tip.y, 13.0, Color::from_rgba(105, 62, 32, 255));
    draw_line(hand.x, hand.y, tip.x, tip.y, 4.0, Color::from_rgba(175, 115, 65, 255));

    // Arms holding Danda
    draw_line(shoulder.x, shoulder.y + 4.0, hand.x, hand.y, 7.0, Color::from_rgba(235, 180, 130, 255));
}

pub fn draw_fielder(x: f32, y: f32, jump_offset: f32, is_catching: bool) {
    let fy = y - jump_offset;
    draw_ellipse(x, y + 4.0, 22.0, 5.0, 0.0, Color::new(0.0, 0.0, 0.0, 0.28));

    // Legs
    draw_line(x - 5.0, fy - 24.0, x - 9.0, fy, 7.0, DARKBLUE);
    draw_line(x + 5.0, fy - 24.0, x + 9.0, fy, 7.0, DARKBLUE);

    // Jersey (Green/Blue Opponent Team)
    draw_line(x, fy - 26.0, x, fy - 56.0, 18.0, Color::from_rgba(25, 135, 84, 255));

    // Head & Cap
    draw_circle(x, fy - 68.0, 10.5, Color::from_rgba(225, 170, 120, 255));
    draw_ellipse(x - 2.0, fy - 76.0, 12.0, 5.0, 0.0, YELLOW);

    // Raised Hands ready to Catch
    let arm_y = if is_catching { fy - 82.0 } else { fy - 62.0 };
    draw_line(x - 8.0, fy - 52.0, x - 14.0, arm_y, 5.5, Color::from_rgba(225, 170, 120, 255));
    draw_line(x + 8.0, fy - 52.0, x + 14.0, arm_y, 5.5, Color::from_rgba(225, 170, 120, 255));
}

pub fn draw_3d_gilli(gx: f32, gy: f32, ground_y: f32, angle: f32) {
    // Ground Shadow shrinks with height
    let h_ratio = (1.0 - ((ground_y - gy) / 450.0)).clamp(0.22, 1.0);
    draw_ellipse(gx, ground_y + 5.0, 26.0 * h_ratio, 6.0 * h_ratio, 0.0, Color::new(0.0, 0.0, 0.0, 0.35));

    let cos_a = angle.cos();
    let sin_a = angle.sin();
    let p_left = vec2(gx - cos_a * 28.0, gy - sin_a * 28.0);
    let p_right = vec2(gx + cos_a * 28.0, gy + sin_a * 28.0);
    let m_left = vec2(gx - cos_a * 16.0, gy - sin_a * 16.0);
    let m_right = vec2(gx + cos_a * 16.0, gy + sin_a * 16.0);

    // Tapered Cone Ends + Golden Wood Body
    draw_line(p_left.x, p_left.y, p_right.x, p_right.y, 7.0, Color::from_rgba(160, 95, 25, 255));
    draw_line(m_left.x, m_left.y, m_right.x, m_right.y, 13.0, Color::from_rgba(255, 195, 35, 255));
    draw_line(m_left.x, m_left.y - 2.0, m_right.x, m_right.y - 2.0, 4.0, Color::from_rgba(255, 240, 150, 255));
}

pub fn draw_star(cx: f32, cy: f32, r: f32, filled: bool) {
    let col = if filled { GOLD } else { Color::from_rgba(180, 185, 195, 255) };
    let mut pts = [Vec2::ZERO; 10];
    for i in 0..10 {
        let ang = (i as f32 * std::f32::consts::PI / 5.0) - std::f32::consts::FRAC_PI_2;
        let rad = if i % 2 == 0 { r } else { r * 0.45 };
        pts[i] = vec2(cx + ang.cos() * rad, cy + ang.sin() * rad);
    }
    for i in 0..10 {
        let next = (i + 1) % 10;
        draw_triangle(vec2(cx, cy), pts[i], pts[next], col);
    }
}
