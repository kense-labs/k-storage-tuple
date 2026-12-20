import std;
import storage_tuple from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    let vals: i64[3] = [10, 20, 30];
    var idx: i64 = 0;
    for nc in 0..4 {
        for mask in 0..4 {
            for cap in 2..9 {
                if cap == 3 || cap == 5 || cap == 7 { continue; }
                var nn: i64 = 0;
                for i in 0..nc { if (mask & (1 << i)) == 0 { nn += 1; } }
                let need = 2 + nn * 2;
                let exp = nc > 0 && need <= cap;
                var buf: u8[>..] = [];
                let r = storage_tuple::encode_tuple(vals[..], nc, mask, cap, buf);
                let post = if exp {
                    r.rc == 0 && r.bytes_written == need && r.non_null_cols == nn && buf.len == need
                } else {
                    r.rc > 0 && buf.len == 0
                };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}
