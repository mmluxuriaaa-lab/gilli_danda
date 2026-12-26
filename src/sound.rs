use macroquad::audio::{load_sound_from_bytes, play_sound, stop_sound, PlaySoundParams, Sound};

pub struct DesiSounds {
    pub tip: Sound,
    pub hit: Sound,
    pub coin: Sound,
    pub win: Sound,
    pub miss: Sound,
    pub bg_music: Sound,
}

impl DesiSounds {
    pub async fn new() -> Self {
        let tip_wav = make_melody_wav(&[(587.33, 0.09, 0.45, true)], 22050);
        let hit_wav = make_wood_hit_wav(22050);
        let coin_wav = make_melody_wav(
            &[
                (523.25, 0.08, 0.42, true),
                (659.25, 0.08, 0.42, true),
                (783.99, 0.18, 0.48, true),
            ],
            22050,
        );
        let win_wav = make_melody_wav(
            &[
                (523.25, 0.13, 0.45, false),
                (587.33, 0.13, 0.45, false),
                (659.25, 0.13, 0.48, false),
                (783.99, 0.15, 0.50, false),
                (880.00, 0.15, 0.50, false),
                (1046.50, 0.35, 0.52, false),
            ],
            22050,
        );
        let miss_wav = make_melody_wav(
            &[(392.00, 0.16, 0.35, false), (329.63, 0.25, 0.35, false)],
            22050,
        );
        // Sukoon wali dheemi Raag Yaman / Bansuri ambient loop
        let bg_wav = make_ambient_raag_wav(22050);

        Self {
            tip: load_sound_from_bytes(&tip_wav).await.unwrap(),
            hit: load_sound_from_bytes(&hit_wav).await.unwrap(),
            coin: load_sound_from_bytes(&coin_wav).await.unwrap(),
            win: load_sound_from_bytes(&win_wav).await.unwrap(),
            miss: load_sound_from_bytes(&miss_wav).await.unwrap(),
            bg_music: load_sound_from_bytes(&bg_wav).await.unwrap(),
        }
    }

    pub fn start_bg(&self) {
        play_sound(&self.bg_music, PlaySoundParams { looped: true, volume: 0.22 });
    }
    pub fn stop_bg(&self) {
        stop_sound(&self.bg_music);
    }
    pub fn play_tip(&self) {
        play_sound(&self.tip, PlaySoundParams { looped: false, volume: 0.80 });
    }
    pub fn play_hit(&self) {
        play_sound(&self.hit, PlaySoundParams { looped: false, volume: 0.92 });
    }
    pub fn play_coin(&self) {
        play_sound(&self.coin, PlaySoundParams { looped: false, volume: 0.85 });
    }
    pub fn play_win(&self) {
        play_sound(&self.win, PlaySoundParams { looped: false, volume: 0.88 });
    }
    pub fn play_miss(&self) {
        play_sound(&self.miss, PlaySoundParams { looped: false, volume: 0.72 });
    }
}

fn make_ambient_raag_wav(sample_rate: u32) -> Vec<u8> {
    // Komal sukoon bhare sur: Sa - Ga - Pa - Ni - Sa - Pa - Ga - Re
    let notes = [
        (261.63, 0.9),
        (329.63, 0.9),
        (392.00, 0.9),
        (493.88, 0.9),
        (523.25, 1.1),
        (392.00, 0.9),
        (329.63, 0.9),
        (293.66, 1.1),
    ];
    let mut samples: Vec<i16> = Vec::new();
    for &(freq, dur) in &notes {
        let count = (sample_rate as f32 * dur) as usize;
        for i in 0..count {
            let t = i as f32 / sample_rate as f32;
            let p = i as f32 / count as f32;
            let env = (p * std::f32::consts::PI).sin().powf(0.8);
            let flute = (2.0 * std::f32::consts::PI * freq * t).sin()
                + 0.22 * (2.0 * std::f32::consts::PI * freq * 2.0 * t).sin();
            let tanpura = 0.25 * (2.0 * std::f32::consts::PI * 130.81 * t).sin();
            let wave = (flute * 0.35 + tanpura) * env;
            samples.push((wave.clamp(-1.0, 1.0) * 32000.0) as i16);
        }
    }
    wrap_pcm_as_wav(&samples, sample_rate)
}

fn make_melody_wav(notes: &[(f32, f32, f32, bool)], sample_rate: u32) -> Vec<u8> {
    let mut samples: Vec<i16> = Vec::new();
    for &(freq, dur, vol, pluck) in notes {
        let count = (sample_rate as f32 * dur) as usize;
        for i in 0..count {
            let t = i as f32 / sample_rate as f32;
            let progress = i as f32 / count as f32;
            let attack = (t / 0.015).min(1.0);
            let decay = if pluck { (-progress * 4.5).exp() } else { (1.0 - progress).powf(1.3) };
            let env = attack * decay;
            let wave = ((2.0 * std::f32::consts::PI * freq * t).sin()
                + 0.28 * (2.0 * std::f32::consts::PI * freq * 2.0 * t).sin())
                * env
                * vol;
            samples.push((wave.clamp(-1.0, 1.0) * 32000.0) as i16);
        }
    }
    wrap_pcm_as_wav(&samples, sample_rate)
}

fn make_wood_hit_wav(sample_rate: u32) -> Vec<u8> {
    let count = (sample_rate as f32 * 0.16) as usize;
    let mut samples: Vec<i16> = Vec::with_capacity(count);
    for i in 0..count {
        let t = i as f32 / sample_rate as f32;
        let progress = i as f32 / count as f32;
        let env = (t / 0.004).min(1.0) * (-progress * 14.0).exp();
        let wave = ((2.0 * std::f32::consts::PI * 145.0 * t * (1.0 - progress * 0.4)).sin()
            + 0.55 * (2.0 * std::f32::consts::PI * 420.0 * t).sin())
            * env
            * 0.85;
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
