namespace storage_tuple_core;

import std;

inline fn encoded_size(ncols: i64, null_mask: i64) -> i64 {
    var non_null: i64 = 0;
    for i in 0..ncols {
        if (null_mask & (1 << i)) == 0 { non_null += 1; }
    }
    return 2 + non_null * 2;
}
