namespace fs_globwalk_core;
import std;

inline fn safe_rel_path(path: const u8[:]) -> bool {
    let n = path.len;
    if n == 0 || path[0] == 47 { return false; }
    var seg_start: i64 = 0;
    for i in n {
        let c = path[i];
        if c == 0 || c == 92 { return false; }
        if c == 47 {
            let slen = i - seg_start;
            if slen == 0 { return false; }
            if slen == 1 && path[seg_start] == 46 { return false; }
            if slen == 2 && path[seg_start] == 46 && path[seg_start + 1] == 46 { return false; }
            seg_start = i + 1;
        }
    }
    let last_len = n - seg_start;
    if last_len == 0 { return false; }
    if last_len == 1 && path[seg_start] == 46 { return false; }
    if last_len == 2 && path[seg_start] == 46 && path[seg_start + 1] == 46 { return false; }
    return true;
}

recursive fn match_path_rec(p: const u8[:], pi: i64, s: const u8[:], si: i64) -> bool {
    var p_idx = pi;
    var s_idx = si;
    while p_idx < p.len {
        let pc = p[p_idx];
        if pc == 42 {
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
        } else if pc == 63 {
            if s_idx >= s.len || s[s_idx] == 47 { return false; }
            p_idx += 1;
            s_idx += 1;
        } else {
            if s_idx >= s.len || s[s_idx] != pc { return false; }
            p_idx += 1;
            s_idx += 1;
        }
    }
    return s_idx == s.len;
}
