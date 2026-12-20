import std;
import fs_globwalk from "..";

fn main() {
    var m = false;
    // 01: * stays in single segment; ** spans subdirectories
    assert(fs_globwalk::match_paths("src/*.k", "src/app.k", m) == 0 && m);
    assert(fs_globwalk::match_paths("src/*.k", "src/sub/app.k", m) == 0 && !m);
    assert(fs_globwalk::match_paths("src/**/*.k", "src/sub/app.k", m) == 0 && m);

    // 02: traversal path rejected
    let rc_bad = fs_globwalk::match_paths("**/*.k", "src/../etc/passwd", m);
    assert(rc_bad == 2 && !m && fs_globwalk::globwalk_diagnostic(rc_bad) == "unsafe relative path rejected");

    // 03: ? does not match '/'
    assert(fs_globwalk::match_paths("a?b", "a/b", m) == 0 && !m);
    assert(fs_globwalk::match_paths("a?b", "axb", m) == 0 && m);

    // 04: absolute path rejected & non-matching ** glob
    assert(fs_globwalk::match_paths("**/*.k", "/etc/hosts", m) == 2 && !m);
    assert(fs_globwalk::match_paths("src/**/*.rs", "src/sub/app.k", m) == 0 && !m);
    assert(fs_globwalk::globwalk_diagnostic(0) == "ok");
    print("E2E OK");
}
