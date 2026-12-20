namespace fs_globwalk_core;
import std;

fn safe_rel_path(path: const u8[:]) -> bool {
    if path.len == 0 || path[0] == 47 || contains(path, 0) || contains(path, 92) {
        return false;
    }
    for part in split(path, 47) {
        if part.len == 0 || part == "." || part == ".." { return false; }
    }
    return true;
}

recursive fn match_path_rec(p: const u8[:], pi: i64, s: const u8[:], si: i64) -> bool {
    var p_idx = pi;
    var s_idx = si;
    while p_idx < p.len {
        if p[p_idx] == 42 {
            if p_idx + 1 < p.len && p[p_idx + 1] == 42 {
                // ** matches across '/'
                p_idx += 2;
                if p_idx < p.len && p[p_idx] == 47 { p_idx += 1; }
                var k = s_idx;
                while k <= s.len {
                    if match_path_rec(p, p_idx, s, k) { return true; }
                    k += 1;
                }
                return false;
            }
            // single * does NOT cross '/'
            p_idx += 1;
            var k = s_idx;
            while k <= s.len {
                if match_path_rec(p, p_idx, s, k) { return true; }
                if k < s.len && s[k] == 47 { break; }
                k += 1;
            }
            return false;
        } else if p[p_idx] == 63 {
            if s_idx >= s.len || s[s_idx] == 47 { return false; }
            p_idx += 1;
            s_idx += 1;
        } else {
            if s_idx >= s.len || s[s_idx] != p[p_idx] { return false; }
            p_idx += 1;
            s_idx += 1;
        }
    }
    return s_idx == s.len;
}
