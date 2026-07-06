use std::slice;

/// Mood state matching the floating pill & dashboard indicators.
#[repr(u8)]
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Mood {
    Calm = 0,
    Tired = 1,
    Fried = 2,
}

/// Intervention action triggered by swipe thresholds.
#[repr(u8)]
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum RuleAction {
    None = 0,
    CheckIn = 1,
    HardBlock = 2,
}

/// FFI-safe evaluation snapshot returned to Dart.
#[repr(C)]
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct UnscrollEvalResult {
    pub mood: u8,
    pub action: u8,
    pub next_target: u32,
    pub progress_permille: u32,
    pub saved_minutes: u32,
}

const SHA256_K: [u32; 64] = [
    0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5,
    0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
    0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
    0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967,
    0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
    0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
    0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3,
    0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2,
];

/// Compute pure-Rust SHA-256 digest of input bytes.
pub fn sha256(data: &[u8]) -> [u8; 32] {
    let mut h: [u32; 8] = [
        0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a,
        0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19,
    ];

    let bit_len = (data.len() as u64) * 8;
    let mut msg = data.to_vec();
    msg.push(0x80);
    while (msg.len() % 64) != 56 {
        msg.push(0);
    }
    msg.extend_from_slice(&bit_len.to_be_bytes());

    for chunk in msg.chunks_exact(64) {
        let mut w = [0u32; 64];
        for i in 0..16 {
            w[i] = u32::from_be_bytes([
                chunk[i * 4],
                chunk[i * 4 + 1],
                chunk[i * 4 + 2],
                chunk[i * 4 + 3],
            ]);
        }
        for i in 16..64 {
            let s0 = w[i - 15].rotate_right(7) ^ w[i - 15].rotate_right(18) ^ (w[i - 15] >> 3);
            let s1 = w[i - 2].rotate_right(17) ^ w[i - 2].rotate_right(19) ^ (w[i - 2] >> 10);
            w[i] = w[i - 16]
                .wrapping_add(s0)
                .wrapping_add(w[i - 7])
                .wrapping_add(s1);
        }

        let [mut a, mut b, mut c, mut d, mut e, mut f, mut g, mut hh] = h;
        for i in 0..64 {
            let s1 = e.rotate_right(6) ^ e.rotate_right(11) ^ e.rotate_right(25);
            let ch = (e & f) ^ ((!e) & g);
            let temp1 = hh
                .wrapping_add(s1)
                .wrapping_add(ch)
                .wrapping_add(SHA256_K[i])
                .wrapping_add(w[i]);
            let s0 = a.rotate_right(2) ^ a.rotate_right(13) ^ a.rotate_right(22);
            let maj = (a & b) ^ (a & c) ^ (b & c);
            let temp2 = s0.wrapping_add(maj);

            hh = g;
            g = f;
            f = e;
            e = d.wrapping_add(temp1);
            d = c;
            c = b;
            b = a;
            a = temp1.wrapping_add(temp2);
        }

        h[0] = h[0].wrapping_add(a);
        h[1] = h[1].wrapping_add(b);
        h[2] = h[2].wrapping_add(c);
        h[3] = h[3].wrapping_add(d);
        h[4] = h[4].wrapping_add(e);
        h[5] = h[5].wrapping_add(f);
        h[6] = h[6].wrapping_add(g);
        h[7] = h[7].wrapping_add(hh);
    }

    let mut out = [0u8; 32];
    for (i, word) in h.iter().enumerate() {
        out[i * 4..i * 4 + 4].copy_from_slice(&word.to_be_bytes());
    }
    out
}

/// Fast FNV-1a 64-bit hash for low-overhead reel key fingerprinting.
pub fn fnv1a_64(bytes: &[u8]) -> u64 {
    let mut hash: u64 = 0xcbf29ce484222325;
    for &b in bytes {
        hash ^= b as u64;
        hash = hash.wrapping_mul(0x100000001b3);
    }
    hash
}

/// Evaluate user fatigue mood from daily swipe volume and active thresholds.
pub fn evaluate_mood(today_swipes: u32, warn_every: u32, force_block_at: u32) -> Mood {
    let reference = if force_block_at > 0 {
        force_block_at
    } else if warn_every > 0 {
        warn_every.saturating_mul(2)
    } else {
        150
    };
    let ratio_pct = if reference == 0 {
        0
    } else {
        (today_swipes.saturating_mul(100)) / reference
    };

    if ratio_pct >= 80 || today_swipes >= 150 {
        Mood::Fried
    } else if ratio_pct >= 45 || today_swipes >= 60 {
        Mood::Tired
    } else {
        Mood::Calm
    }
}

/// Estimate minutes reclaimed through break interventions (~15 minutes per break taken).
pub fn calculate_saved_minutes(swipes: u32, breaks: u32) -> u32 {
    if breaks == 0 {
        return 0;
    }
    let base = breaks.saturating_mul(15);
    let bonus = if swipes > 0 && breaks > 1 { breaks * 2 } else { 0 };
    base.saturating_add(bonus)
}

/// Evaluate check-in / hard-block progress and intervention state.
pub fn evaluate_state(
    today_swipes: u32,
    session_swipes: u32,
    breaks_today: u32,
    warn_every: u32,
    warn_enabled: bool,
    force_block_at: u32,
    snoozed: bool,
) -> UnscrollEvalResult {
    let active_warn_every = if warn_enabled { warn_every } else { 0 };
    let mood = evaluate_mood(today_swipes, active_warn_every, force_block_at) as u8;
    let saved_minutes = calculate_saved_minutes(today_swipes, breaks_today);

    let next_target = if force_block_at > 0 && (!warn_enabled || warn_every == 0) {
        force_block_at
    } else if warn_enabled && warn_every > 0 {
        let step = (today_swipes / warn_every) + 1;
        let candidate = step.saturating_mul(warn_every);
        if force_block_at > 0 && candidate > force_block_at {
            force_block_at
        } else {
            candidate
        }
    } else {
        0
    };

    let progress_permille = if force_block_at > 0
        && (today_swipes >= force_block_at || !warn_enabled || warn_every == 0)
    {
        ((today_swipes.min(force_block_at) as u64 * 1000) / force_block_at as u64) as u32
    } else if warn_enabled && warn_every > 0 {
        let within_cycle = today_swipes % warn_every;
        if today_swipes > 0 && within_cycle == 0 {
            1000
        } else if force_block_at > 0 && next_target == force_block_at {
            let cycle_start = (today_swipes / warn_every) * warn_every;
            let span = force_block_at.saturating_sub(cycle_start);
            if span == 0 {
                1000
            } else {
                (((today_swipes - cycle_start) as u64 * 1000) / span as u64) as u32
            }
        } else {
            ((within_cycle as u64 * 1000) / warn_every as u64) as u32
        }
    } else {
        0
    };

    let action = if snoozed {
        RuleAction::None
    } else if force_block_at > 0 && today_swipes >= force_block_at {
        RuleAction::HardBlock
    } else if warn_enabled && warn_every > 0 && session_swipes >= warn_every {
        RuleAction::CheckIn
    } else {
        RuleAction::None
    };

    UnscrollEvalResult {
        mood,
        action: action as u8,
        next_target,
        progress_permille,
        saved_minutes,
    }
}

#[no_mangle]
pub extern "C" fn unscroll_evaluate_state(
    today_swipes: u32,
    session_swipes: u32,
    breaks_today: u32,
    warn_every: u32,
    warn_enabled: bool,
    force_block_at: u32,
    snoozed: bool,
) -> UnscrollEvalResult {
    evaluate_state(
        today_swipes,
        session_swipes,
        breaks_today,
        warn_every,
        warn_enabled,
        force_block_at,
        snoozed,
    )
}

#[no_mangle]
pub extern "C" fn unscroll_fingerprint_u64(ptr: *const u8, len: usize) -> u64 {
    if ptr.is_null() || len == 0 {
        return 0;
    }
    let bytes = unsafe { slice::from_raw_parts(ptr, len) };
    fnv1a_64(bytes)
}

#[no_mangle]
pub extern "C" fn unscroll_sha256_short_hex(
    ptr: *const u8,
    len: usize,
    out_ptr: *mut u8,
    out_cap: usize,
) -> usize {
    if ptr.is_null() || out_ptr.is_null() || out_cap < 16 {
        return 0;
    }
    let bytes = unsafe { slice::from_raw_parts(ptr, len) };
    let digest = sha256(bytes);
    const HEX: &[u8; 16] = b"0123456789abcdef";
    let out = unsafe { slice::from_raw_parts_mut(out_ptr, out_cap) };
    for i in 0..8 {
        out[i * 2] = HEX[(digest[i] >> 4) as usize];
        out[i * 2 + 1] = HEX[(digest[i] & 0x0f) as usize];
    }
    16
}

#[no_mangle]
pub extern "C" fn unscroll_calculate_saved_minutes(swipes: u32, breaks: u32) -> u32 {
    calculate_saved_minutes(swipes, breaks)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_sha256_known_vector() {
        let d = sha256(b"abc");
        assert_eq!(
            d[0..4],
            [0xba, 0x78, 0x16, 0xbf]
        );
    }

    #[test]
    fn test_short_hex_ffi() {
        let input = b"@creator|morning routine";
        let mut buf = [0u8; 16];
        let written = unscroll_sha256_short_hex(input.as_ptr(), input.len(), buf.as_mut_ptr(), buf.len());
        assert_eq!(written, 16);
        let s = std::str::from_utf8(&buf).unwrap();
        assert_eq!(s.len(), 16);
    }

    #[test]
    fn test_mood_transitions() {
        assert_eq!(evaluate_mood(10, 100, 300), Mood::Calm);
        assert_eq!(evaluate_mood(140, 100, 300), Mood::Tired);
        assert_eq!(evaluate_mood(250, 100, 300), Mood::Fried);
    }

    #[test]
    fn test_rule_evaluation_and_snooze() {
        let check = evaluate_state(100, 100, 1, 100, true, 300, false);
        assert_eq!(check.action, RuleAction::CheckIn as u8);
        assert_eq!(check.next_target, 200);
        assert_eq!(check.saved_minutes, 15);

        let hard = evaluate_state(300, 50, 3, 100, true, 300, false);
        assert_eq!(hard.action, RuleAction::HardBlock as u8);

        let snoozed = evaluate_state(300, 100, 3, 100, true, 300, true);
        assert_eq!(snoozed.action, RuleAction::None as u8);

        let locked_combo = evaluate_state(43, 43, 2, 20, true, 40, true);
        assert_eq!(locked_combo.next_target, 40);
        assert_eq!(locked_combo.progress_permille, 1000);

        let just_counting = evaluate_state(63, 63, 0, 20, false, 0, false);
        assert_eq!(just_counting.mood, Mood::Tired as u8);
        assert_eq!(just_counting.progress_permille, 0);
    }
}
