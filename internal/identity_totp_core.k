namespace identity_totp_core;
import std;

// Keyed 64-bit SipHash-style mixing PRF over secret + counter -> 6-digit OTP (0..999999)
inline fn generate_otp(secret: const u8[:], step: i64) -> i64 {
    var h: u64 = 0x736f6d6570736575;
    for i in secret.len {
        h = (h ^ (secret[i] as u64)) * 1099511628211;
        h = (h << 13) | (h >> 51);
    }
    var s = step as u64;
    for r in 8 {
        h = (h ^ (s & 0xff)) * 1099511628211;
        h = (h << 17) | (h >> 47);
        s = s >> 8;
    }
    let trunc = (h & 0x7fffffff) as i64;
    return trunc % 1000000;
}
