import std;
import identity_totp from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let sec = "SECRETKEY1234567";
    let steps = [9, 10, 11, 12];
    let last_useds = [-1, 9, 10, 11];
    for si in 4 {
        for li in 4 {
            var st = identity_totp::new_totp(30, 1);
            st.last_used_step = last_useds[li];
            let code = identity_totp::compute_code(sec, steps[si] * 30, 30);
            let r = identity_totp::check_code(st, sec, code, 10 * 30);
            let in_win = steps[si] >= 9 && steps[si] <= 11;
            let exp = in_win && steps[si] > last_useds[li];
            let post = if exp {
                r.rc == 0 && r.matched_step == steps[si] && st.last_used_step == steps[si]
            } else {
                r.rc != 0 && st.last_used_step == last_useds[li]
            };
            law(idx, exp, r.ok, post);
            idx += 1;
        }
    }
}
