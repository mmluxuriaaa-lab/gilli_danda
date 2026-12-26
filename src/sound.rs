use macroquad::audio::{load_sound_from_bytes, play_sound, PlaySoundParams, Sound};

pub struct DesiSounds {
    pub v_maar: Sound,
    pub v_wah: Sound,
    pub v_win: Sound,
    pub v_out: Sound,
    pub wood_hit: Sound,
    pub coin_ping: Sound,
}

impl DesiSounds {
    pub async fn new() -> Self {
        let maar_bytes = include_bytes!("../assets/v_maar.wav");
        let wah_bytes = include_bytes!("../assets/v_wah.wav");
        let win_bytes = include_bytes!("../assets/v_win.wav");
        let out_bytes = include_bytes!("../assets/v_out.wav");

        let hit_wav = make_wood_hit_wav(22050);
        let coin_wav = make_soft_chime_wav(22050);

        Self {
            v_maar: load_sound_from_bytes(maar_bytes).await.unwrap(),
            v_wah: load_sound_from_bytes(wah_bytes).await.unwrap(),
            v_win: load_sound_from_bytes(win_bytes).await.unwrap(),
            v_out: load_sound_from_bytes(out_bytes).await.unwrap(),
            wood_hit: load_sound_from_bytes(&hit_wav).await.unwrap(),
            coin_ping: load_sound_from_bytes(&coin_wav).await.unwrap(),
        }
    }

    pub fn play_maar(&self) {
        play_sound(&self.v_maar, PlaySoundParams { looped: false, volume: 1.0 });
    }
    pub fn play_wah(&self) {
        play_sound(&self.wood_hit, PlaySoundParams { looped: false, volume: 0.9 });
        play_sound(&self.v_wah, PlaySoundParams { looped: false, volume: 1.0 });
    }
    pub fn play_win(&self) {
        play_sound(&self.v_win, PlaySoundParams { looped: false, volume: 1.0 });
    }
    pub fn play_out(&self) {
        play_sound(&self.v_out, PlaySoundParams { looped: false, volume: 1.0 });
    }
    pub fn play_coin(&self) {
        play_sound(&self.coin_ping, PlaySoundParams { looped: false, volume: 0.75 });
    }
}

fn make_wood_hit_wav(sample_rate: u32) -> Vec<u8> {
    let count = (sample_rate as f32 * 0.14) as usize;
    let mut samples: Vec<i16> = Vec::with_capacity(count);
    for i in 0..count {
        let t = i as f32 / sample_rate as f32;
        let p = i as f32 / count as f32;
        let env = (t / 0.004).min(1.0) * (-p * 16.0).exp();
        let wave = ((2.0 * std::f32::consts::PI * 140.0 * t).sin()
            + 0.45 * (2.0 * std::f32::consts::PI * 380.0 * t).sin())
            * env
            * 0.8;
        samples.push((wave.clamp(-1.0, 1.0) * 32000.0) as i16);
    }
    wrap_wav(&samples, sample_rate)
}

fn make_soft_chime_wav(sample_rate: u32) -> Vec<u8> {
    let count = (sample_rate as f32 * 0.22) as usize;
    let mut samples: Vec<i16> = Vec::with_capacity(count);
    for i in 0..count {
        let t = i as f32 / sample_rate as f32;
        let p = i as f32 / count as f32;
        let env = (t / 0.01).min(1.0) * (-p * 7.0).exp();
        let wave = (2.0 * std::f32::consts::PI * 880.0 * t).sin() * env * 0.6;
        samples.push((wave.clamp(-1.0, 1.0) * 32000.0) as i16);
    }
    wrap_wav(&samples, sample_rate)
}

fn wrap_wav(samples: &[i16], sample_rate: u32) -> Vec<u8> {
    let data_size = (samples.len() * 2) as u32;
    let file_size = 36 + data_size;
    let mut wav = Vec::with_capacity(file_size as usize + 8);
    wav.extend_from_slice(b"RIFF");
    wav.extend_from_slice(&file_size.to_le_bytes());
    wav.extend_from_slice(b"WAVEfmt ");
    wav.extend_from_slice(&16u32.to_le_bytes());
    wav.extend_from_slice(&1u16.to_le_bytes());
    wav.extend_from_slice(&1u16.to_le_bytes());
    wav.extend_from_slice(&sample_rate.to_le_bytes());
    wav.extend_from_slice(&(sample_rate * 2).to_le_bytes());
    wav.extend_from_slice(&2u16.to_le_bytes());
    wav.extend_from_slice(&16u16.to_le_bytes());
    wav.extend_from_slice(b"data");
    wav.extend_from_slice(&data_size.to_le_bytes());
    for &s in samples {
        wav.extend_from_slice(&s.to_le_bytes());
    }
    wav
}
