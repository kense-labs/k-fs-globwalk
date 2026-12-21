namespace fs_globwalk;
import std;
import .internal.fs_globwalk_core;

struct WalkFilter {
    matched: bool = false,
}

inline fn globwalk_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "empty pattern"; }
    return "unsafe relative path rejected";
}

inline fn is_safe_path(candidate_path: const u8[:]) -> bool {
    return fs_globwalk_core::safe_rel_path(candidate_path);
}

inline fn has_wildcard(pattern: const u8[:]) -> bool {
    for c in pattern {
        if c == 42 || c == 63 { return true; }
    }
    return false;
}

inline fn path_depth(candidate_path: const u8[:]) -> i64 {
    if !fs_globwalk_core::safe_rel_path(candidate_path) { return 0; }
    var d: i64 = 1;
    for c in candidate_path {
        if c == 47 { d += 1; }
    }
    return d;
}

inline fn match_paths(pattern: const u8[:], candidate_path: const u8[:], matched: bool&) -> i64 {
    matched = false;
    if pattern.len == 0 { return 1; }
    if !fs_globwalk_core::safe_rel_path(candidate_path) {
        return 2;
    }
    matched = fs_globwalk_core::match_path_rec(pattern, 0, candidate_path, 0);
    return 0;
}

inline fn match_include_exclude(include_pat: const u8[:], exclude_pat: const u8[:], candidate_path: const u8[:], matched: bool&) -> i64 {
    matched = false;
    if include_pat.len == 0 { return 1; }
    if !fs_globwalk_core::safe_rel_path(candidate_path) { return 2; }
    if !fs_globwalk_core::match_path_rec(include_pat, 0, candidate_path, 0) {
        return 0;
    }
    if exclude_pat.len > 0 && fs_globwalk_core::match_path_rec(exclude_pat, 0, candidate_path, 0) {
        return 0;
    }
    matched = true;
    return 0;
}
