import std;
import fs_globwalk from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var k: i64 = 0;
    for i in 0..16 {
        var pat:  const u8[:] = "src/*.k";
        var path: const u8[:] = "src/a.k";
        var want_ok = true;
        var exp_m = false;
        if i == 0 { pat = "src/*.k"; path = "src/a.k"; exp_m = true; }
        else if i == 1 { pat = "src/*.k"; path = "src/b/a.k"; exp_m = false; }
        else if i == 2 { pat = "src/**/*.k"; path = "src/b/a.k"; exp_m = true; }
        else if i == 3 { pat = "src/**/*.k"; path = "src/a.k"; exp_m = true; }
        else if i == 4 { pat = "src/**/*.k"; path = "tests/a.k"; exp_m = false; }
        else if i == 5 { pat = "*.k"; path = "main.k"; exp_m = true; }
        else if i == 6 { pat = "*.k"; path = "a/main.k"; exp_m = false; }
        else if i == 7 { pat = "a/?/c"; path = "a/x/c"; exp_m = true; }
        else if i == 8 { pat = "a/?/c"; path = "a/xy/c"; exp_m = false; }
        else if i == 9 { pat = "**/*"; path = "../escape.k"; want_ok = false; }
        else if i == 10 { pat = "**/*"; path = "a/../b"; want_ok = false; }
        else if i == 11 { pat = "**/*"; path = "/abs/path"; want_ok = false; }
        else if i == 12 { pat = "**/*"; path = "a//b"; want_ok = false; }
        else if i == 13 { pat = "**/*"; path = "./a"; want_ok = false; }
        else if i == 14 { pat = ""; path = "a.k"; want_ok = false; }
        else { pat = "**/*"; path = ""; want_ok = false; }

        var m = false;
        let rc = fs_globwalk::match_paths(pat, path, m);
        var ok = true;
        if want_ok {
            if rc != 0 || m != exp_m { ok = false; }
        } else {
            if rc == 0 || m { ok = false; }
        }
        law(k, want_ok, rc == 0, ok);
        k += 1;
    }
    var m1 = false;
    var m2 = false;
    let rc1 = fs_globwalk::match_include_exclude("src/**/*.k", "**/test_*.k", "src/sub/app.k", m1);
    let rc2 = fs_globwalk::match_include_exclude("src/**/*.k", "**/test_*.k", "src/sub/test_a.k", m2);
    let ok_ex = rc1 == 0 && m1 && rc2 == 0 && !m2 && fs_globwalk::path_depth("src/sub/app.k") == 3 && fs_globwalk::has_wildcard("src/*.k") && fs_globwalk::is_safe_path("src/a.k");
    law(k, true, rc1 == 0 && rc2 == 0, ok_ex);
}
