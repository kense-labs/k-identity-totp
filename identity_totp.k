namespace identity_totp;
import std;
import .internal.identity_totp_core;

struct TotpState {
    step_sec:       i64 = 30,
    window:         i64 = 1,
    last_used_step: i64 = -1,
}

struct TotpResult {
    ok:           bool = false,
    rc:           i64  = 0,
    matched_step: i64  = -1,
    drift:        i64  = 0,
}

inline fn new_totp(step_sec: i64, window: i64) -> TotpState {
    var ss = if step_sec < 1 { 30 } else { step_sec };
    var w = if window < 0 { 0 } else if window > 3 { 3 } else { window };
    return TotpState { step_sec: ss, window: w, last_used_step: -1 };
}

inline fn totp_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_secret_or_timestamp"; }
    if rc == 2 { return "invalid_totp_code_range"; }
    if rc == 3 { return "totp_code_mismatch"; }
    if rc == 4 { return "totp_code_replay_rejected"; }
    return "unknown_totp_error";
}

inline fn compute_code(secret: const u8[:], now_sec: i64, step_sec: i64) -> i64 {
    return identity_totp_core::generate_otp(secret, now_sec / step_sec);
}

inline fn check_code(st: TotpState&, secret: const u8[:], code: i64, now_sec: i64) -> TotpResult {
    if secret.len < 8 || now_sec < 0 {
        return TotpResult { ok: false, rc: 1, .. };
    }
    if code < 0 || code > 999999 {
        return TotpResult { ok: false, rc: 2, .. };
    }
    let base_step = now_sec / st.step_sec;
    var delta = -st.window;
    while delta <= st.window {
        let cand_step = base_step + delta;
        if cand_step >= 0 && identity_totp_core::generate_otp(secret, cand_step) == code {
            if cand_step <= st.last_used_step {
                return TotpResult { ok: false, rc: 4, matched_step: cand_step, drift: delta };
            }
            st.last_used_step = cand_step;
            return TotpResult { ok: true, rc: 0, matched_step: cand_step, drift: delta };
        }
        delta += 1;
    }
    return TotpResult { ok: false, rc: 3, .. };
}
