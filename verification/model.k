import std;
import sql_pgcopy from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for exp_c in 0..4 {
        for kind in 0..6 {
            var buf:        const u8[:] = "";
            var row_c:      i64         = 0;
            var want_rows:  i64         = 0;
            var want_nulls: i64         = 0;
            if kind == 0 { buf = ""; row_c = 0; want_rows = 0; want_nulls = 0; }
            else if kind == 1 { buf = "a\n"; row_c = 1; want_rows = 1; want_nulls = 0; }
            else if kind == 2 { buf = "a\tb\n\\N\td\n\\.\n"; row_c = 2; want_rows = 2; want_nulls = 1; }
            else if kind == 3 { buf = "a\tb\tc\n"; row_c = 3; want_rows = 1; want_nulls = 0; }
            else if kind == 4 { buf = "\\N\t\\N\n"; row_c = 2; want_rows = 1; want_nulls = 2; }
            else { buf = "\\.\n"; row_c = 0; want_rows = 0; want_nulls = 0; }

            let exp = exp_c >= 1 && exp_c <= 3 && want_rows > 0 && row_c == exp_c;
            let r = sql_pgcopy::copy_rows(buf, exp_c);
            let post = if exp {
                r.rc == 0 && r.rows == want_rows && r.null_cells == want_nulls
            } else {
                r.rc > 0 && r.rows == 0
            };
            law(idx, exp, r.ok, post);
            idx += 1;
        }
    }
}
