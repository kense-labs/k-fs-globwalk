namespace fs_globwalk;
import std;
import .internal.core;

struct WalkFilter {
    matched: bool = false,
}

fn globwalk_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "empty pattern"; }
    return "unsafe relative path rejected";
}

fn match_paths(pattern: const u8[:], candidate_path: const u8[:], matched: bool&) -> i64 {
    matched = false;
    if pattern.len == 0 { return 1; }
    if !core::safe_rel_path(candidate_path) {
        return 2;
    }
    matched = core::match_path_rec(pattern, 0, candidate_path, 0);
    return 0;
}
