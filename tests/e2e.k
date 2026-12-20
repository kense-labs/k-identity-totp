import std;
import identity_totp from "..";

fn main() {
    // 01: valid TOTP code accepted, same-step replay rejected, next step accepted
    var st = identity_totp::new_totp(30, 1);
    let c10 = identity_totp::compute_code("JBSWY3DPEHPK3PXP", 300, 30);
    let r1 = identity_totp::check_code(st, "JBSWY3DPEHPK3PXP", c10, 305);
    assert(r1.ok && r1.matched_step == 10 && r1.drift == 0);

    // 02: diagnostics for replay, wrong code, invalid range
    let e1 = identity_totp::check_code(st, "JBSWY3DPEHPK3PXP", c10, 310);
    assert(!e1.ok && e1.rc == 4 && identity_totp::totp_diagnostic(e1.rc) == "totp_code_replay_rejected");
    let e2 = identity_totp::check_code(st, "JBSWY3DPEHPK3PXP", (c10 + 1) % 1000000, 330);
    assert(!e2.ok && e2.rc == 3 && identity_totp::totp_diagnostic(e2.rc) == "totp_code_mismatch");
    let e3 = identity_totp::check_code(st, "JBSWY3DPEHPK3PXP", 1000000, 330);
    assert(!e3.ok && e3.rc == 2 && identity_totp::totp_diagnostic(e3.rc) == "invalid_totp_code_range");

    // 03: +1 drift step accepted
    let c11 = identity_totp::compute_code("JBSWY3DPEHPK3PXP", 330, 30);
    let r2 = identity_totp::check_code(st, "JBSWY3DPEHPK3PXP", c11, 315);
    assert(r2.ok && r2.matched_step == 11 && r2.drift == 1);
    // diagnostic coverage
    assert(identity_totp::totp_diagnostic(0) == "ok");
    assert(identity_totp::totp_diagnostic(1) == "invalid_secret_or_timestamp");
    assert(identity_totp::totp_diagnostic(2) == "invalid_totp_code_range");
    assert(identity_totp::totp_diagnostic(3) == "totp_code_mismatch");
    assert(identity_totp::totp_diagnostic(4) == "totp_code_replay_rejected");
    assert(identity_totp::totp_diagnostic(99) == "unknown_totp_error");
    assert(identity_totp::totp_diagnostic(-1) == "unknown_totp_error");
    // edge coverage
    let e0 = identity_totp::check_code(st, "short", c10, 305);
    assert(!e0.ok && e0.rc == 1 && identity_totp::totp_diagnostic(e0.rc) == "invalid_secret_or_timestamp");
    print("E2E OK");
}
