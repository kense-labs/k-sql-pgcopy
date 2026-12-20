import std;
import sql_pgcopy from "..";

fn main() {
    let data = "1\talice\n2\t\\N\n\\.\n";
    let r = sql_pgcopy::copy_rows(data, 2);
    assert(r.ok && r.rc == 0 && r.rows == 2 && r.null_cells == 1);

    let bad = sql_pgcopy::copy_rows("1\talice\nonly_one\n", 2);
    assert(!bad.ok && bad.rc == 2 && bad.rows == 0);
    assert(sql_pgcopy::pgcopy_diagnostic(bad.rc) == "column count mismatch in COPY row");

    let r2 = sql_pgcopy::copy_rows("a\tb\tc\n", 3);
    assert(r2.ok && r2.rows == 1 && r2.null_cells == 0);
    print("E2E OK");
}
