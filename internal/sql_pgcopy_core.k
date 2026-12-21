namespace sql_pgcopy_core;

import std;

inline fn count_tabs(line: const u8[:]) -> i64 {
    var c: i64 = 0;
    for i in 0..line.len {
        if line[i] == 9 { c += 1; }
    }
    return c;
}

inline fn count_null_markers(line: const u8[:]) -> i64 {
    var nulls: i64 = 0;
    var start: i64 = 0;
    for i in 0..(line.len + 1) {
        if i == line.len || line[i] == 9 {
            if i - start == 2 && line[start] == 92 && line[start + 1] == 78 {
                nulls += 1;
            }
            start = i + 1;
        }
    }
    return nulls;
}
