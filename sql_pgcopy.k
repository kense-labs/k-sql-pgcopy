namespace sql_pgcopy;

import std;
import .internal.sql_pgcopy_core;

struct CopyReport {
    ok:         bool = false,
    rc:         i64  = 0,
    rows:       i64  = 0,
    null_cells: i64  = 0,
}

inline fn pgcopy_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid expected column count"; }
    if rc == 2 { return "column count mismatch in COPY row"; }
    return "empty COPY stream";
}

inline fn copy_rows(payload: const u8[:], expected_cols: i64) -> CopyReport {
    if expected_cols <= 0 || expected_cols > 64 {
        return CopyReport { ok: false, rc: 1, rows: 0, null_cells: 0 };
    }
    if payload.len == 0 {
        return CopyReport { ok: false, rc: 3, rows: 0, null_cells: 0 };
    }
    var rows:  i64 = 0;
    var nulls: i64 = 0;
    var start: i64 = 0;
    for i in 0..(payload.len + 1) {
        if i == payload.len || payload[i] == 10 {
            if i > start {
                let line = payload[start..i];
                if line.len == 2 && line[0] == 92 && line[1] == 46 {
                    break;
                }
                let cols = sql_pgcopy_core::count_tabs(line) + 1;
                if cols != expected_cols {
                    return CopyReport { ok: false, rc: 2, rows: 0, null_cells: 0 };
                }
                nulls += sql_pgcopy_core::count_null_markers(line);
                rows += 1;
            }
            start = i + 1;
        }
    }
    if rows == 0 {
        return CopyReport { ok: false, rc: 3, rows: 0, null_cells: 0 };
    }
    return CopyReport { ok: true, rc: 0, rows: rows, null_cells: nulls };
}
