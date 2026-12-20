import std;
import storage_tuple from "..";

fn main() {
    let vals: i64[3] = [300, 0, 513];
    var buf: u8[>..] = [];
    let r = storage_tuple::encode_tuple(vals[..], 3, 2, 16, buf);
    assert(r.ok && r.bytes_written == 6 && r.non_null_cols == 2 && buf.len == 6);
    assert(buf[0] == 3 && buf[1] == 2 && buf[2] == 44 && buf[3] == 1);

    var small: u8[>..] = [];
    let bad = storage_tuple::encode_tuple(vals[..], 3, 0, 4, small);
    assert(!bad.ok && bad.rc == 2 && small.len == 0);
    assert(storage_tuple::tuple_diagnostic(bad.rc) == "tuple buffer capacity exceeded");
    // edge coverage
    let inv = storage_tuple::encode_tuple(vals[..], 0, 0, 16, small);
    assert(!inv.ok && inv.rc == 1 && storage_tuple::tuple_diagnostic(inv.rc) == "invalid column count");
    print("E2E OK");
}
