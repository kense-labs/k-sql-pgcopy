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
    // diagnostic coverage
    assert(sql_pgcopy::pgcopy_diagnostic(0) == "ok");
    assert(sql_pgcopy::pgcopy_diagnostic(1) == "invalid expected column count");
    assert(sql_pgcopy::pgcopy_diagnostic(2) == "column count mismatch in COPY row");
    assert(sql_pgcopy::pgcopy_diagnostic(99) == "empty COPY stream");
    assert(sql_pgcopy::pgcopy_diagnostic(-1) == "empty COPY stream");
    // edge coverage
    let e_col = sql_pgcopy::copy_rows(data, 0);
    assert(!e_col.ok && e_col.rc == 1);
    let e_emp = sql_pgcopy::copy_rows("", 2);
    assert(!e_emp.ok && e_emp.rc == 3);
    let e_end = sql_pgcopy::copy_rows("\\.\n", 2);
    assert(!e_end.ok && e_end.rc == 3);
    print("E2E OK");
}
