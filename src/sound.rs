use macroquad::audio::{load_sound_from_bytes, play_sound, PlaySoundParams, Sound};

pub struct DesiSounds {
    pub tip: Sound,
    pub hit: Sound,
    pub coin: Sound,
    pub win: Sound,
    pub miss: Sound,
}

impl DesiSounds {
    pub async fn new() -> Self {
        // 1. Jaltarang jaisi meethi wooden "Tun" (Tip)
        let tip_wav = make_melody_wav(&[(587.33, 0.09, 0.45, true)], 22050);
        // 2. Sheesham ki naram lakdi ki gehri "Thak-Kadaak" (Hit)
        let hit_wav = make_wood_hit_wav(22050);
        // 3. Santoor jaisi sureeli khanak "Sa-Ga-Pa" (Coin/Bonus)
        let coin_wav = make_melody_wav(
            &[
                (523.25, 0.08, 0.40, true),
                (659.25, 0.08, 0.40, true),
                (783.99, 0.18, 0.45, true),
            ],
            22050,
        );
        // 4. Raag Bhopali par aadharit sukoon wali bansuri taan (Win)
        let win_wav = make_melody_wav(
            &[
                (523.25, 0.14, 0.42, false), // Sa
                (587.33, 0.14, 0.42, false), // Re
                (659.25, 0.14, 0.45, false), // Ga
                (783.99, 0.16, 0.48, false), // Pa
                (880.00, 0.16, 0.48, false), // Dha
                (1046.50, 0.36, 0.50, false), // Sa (Taar)
            ],
            22050,
        );
        // 5. Naram komal sur jab shot miss ho (Miss)
        let miss_wav = make_melody_wav(
            &[(392.00, 0.16, 0.35, false), (329.63, 0.25, 0.35, false)],
            22050,
        );

        Self {
            tip: load_sound_from_bytes(&tip_wav).await.unwrap(),
            hit: load_sound_from_bytes(&hit_wav).await.unwrap(),
            coin: load_sound_from_bytes(&coin_wav).await.unwrap(),
            win: load_sound_from_bytes(&win_wav).await.unwrap(),
            miss: load_sound_from_bytes(&miss_wav).await.unwrap(),
        }
    }

    pub fn play_tip(&self) {
        play_sound(&self.tip, PlaySoundParams { looped: false, volume: 0.75 });
    }
    pub fn play_hit(&self) {
        play_sound(&self.hit, PlaySoundParams { looped: false, volume: 0.90 });
    }
    pub fn play_coin(&self) {
        play_sound(&self.coin, PlaySoundParams { looped: false, volume: 0.80 });
    }
    pub fn play_win(&self) {
        play_sound(&self.win, PlaySoundParams { looped: false, volume: 0.85 });
    }
    pub fn play_miss(&self) {
        play_sound(&self.miss, PlaySoundParams { looped: false, volume: 0.70 });
    }
}

fn make_melody_wav(notes: &[(f32, f32, f32, bool)], sample_rate: u32) -> Vec<u8> {
    let mut samples: Vec<i16> = Vec::new();
    for &(freq, dur, vol, pluck) in notes {
        let count = (sample_rate as f32 * dur) as usize;
        for i in 0..count {
            let t = i as f32 / sample_rate as f32;
            let progress = i as f32 / count as f32;
            // Makhmal envelope (smooth fade-in aur fade-out)
            let attack = (t / 0.015).min(1.0);
            let decay = if pluck {
                (-progress * 4.5).exp()
            } else {
                (1.0 - progress).powf(1.3)
            };
            let env = attack * decay;

            // Bansuri/Santoor harmonics (mithas ke liye)
            let fundamental = (2.0 * std::f32::consts::PI * freq * t).sin();
            let harmonic2 = 0.28 * (2.0 * std::f32::consts::PI * freq * 2.0 * t).sin();
            let harmonic3 = 0.08 * (2.0 * std::f32::consts::PI * freq * 3.0 * t).sin();
            let wave = (fundamental + harmonic2 + harmonic3) * env * vol;
            samples.push((wave.clamp(-1.0, 1.0) * 32000.0) as i16);
        }
    }
    wrap_pcm_as_wav(&samples, sample_rate)
}

fn make_wood_hit_wav(sample_rate: u32) -> Vec<u8> {
    let dur = 0.16;
    let count = (sample_rate as f32 * dur) as usize;
    let mut samples: Vec<i16> = Vec::with_capacity(count);
    for i in 0..count {
        let t = i as f32 / sample_rate as f32;
        let progress = i as f32 / count as f32;
        let env = (t / 0.004).min(1.0) * (-progress * 14.0).exp();
        // Gehri lakdi ki goonj + meetha knock
        let low_thump = (2.0 * std::f32::consts::PI * 145.0 * t * (1.0 - progress * 0.4)).sin();
        let wood_knock = 0.55 * (2.0 * std::f32::consts::PI * 420.0 * t).sin();
        let wave = (low_thump + wood_knock) * env * 0.85;
        samples.push((wave.clamp(-1.0, 1.0) * 32000.0) as i16);
    }
    wrap_pcm_as_wav(&samples, sample_rate)
}

fn wrap_pcm_as_wav(samples: &[i16], sample_rate: u32) -> Vec<u8> {
    let data_size = (samples.len() * 2) as u32;
    let file_size = 36 + data_size;
    let mut wav = Vec::with_capacity(file_size as usize + 8);
    wav.extend_from_slice(b"RIFF");
    wav.extend_from_slice(&file_size.to_le_bytes());
    wav.extend_from_slice(b"WAVEfmt ");
    wav.extend_from_slice(&16u32.to_le_bytes());
    wav.extend_from_slice(&1u16.to_le_bytes()); // PCM
    wav.extend_from_slice(&1u16.to_le_bytes()); // Mono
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
