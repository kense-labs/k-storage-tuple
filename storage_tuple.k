namespace storage_tuple;

import std;
import .internal.storage_tuple_core;

struct EncodeResult {
    ok:            bool = false,
    rc:            i64  = 0,
    bytes_written: i64  = 0,
    non_null_cols: i64  = 0,
}

inline fn tuple_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid column count"; }
    return "tuple buffer capacity exceeded";
}

inline fn encode_tuple(vals: const i64[:], ncols: i64, null_mask: i64, cap: i64, out: u8[>..]&) -> EncodeResult {
    if ncols <= 0 || ncols > 8 || ncols > vals.len {
        return EncodeResult { ok: false, rc: 1, bytes_written: 0, non_null_cols: 0 };
    }
    let need = storage_tuple_core::encoded_size(ncols, null_mask);
    if need > cap {
        return EncodeResult { ok: false, rc: 2, bytes_written: 0, non_null_cols: 0 };
    }
    out.push(ncols as! u8);
    out.push((null_mask & 0xFF) as! u8);
    var nn: i64 = 0;
    for i in 0..ncols {
        if (null_mask & (1 << i)) == 0 {
            let v = vals[i];
            out.push((v & 0xFF) as! u8);
            out.push(((v >> 8) & 0xFF) as! u8);
            nn += 1;
        }
    }
    return EncodeResult { ok: true, rc: 0, bytes_written: need, non_null_cols: nn };
}
