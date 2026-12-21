namespace codec_flatbuffers;

import std;
import .internal.text_utf8;

struct View { present: bool = false, start: i64 = 0, stop: i64 = 0, bits: u64 = 0 }

inline fn flatbuffers_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "short read"; }
    if rc == 2 { return "invalid offset or alignment"; }
    if rc == 3 { return "invalid layout"; }
    if rc == 4 { return "invalid string"; }
    return "invalid option";
}

inline fn read_u16(s: const u8[:], p: i64) -> i64 {
    return (s[p] as i64) | ((s[p + 1] as i64) << 8);
}

inline fn word(s: const u8[:], p: i64) -> i64 {
    return ((s[p] as u64) | ((s[p + 1] as u64) << 8) | ((s[p + 2] as u64) << 16) | ((s[p + 3] as u64) << 24)) as i64;
}

inline fn little(s: const u8[:], p: i64, width: i64) -> u64 {
    if width == 1 { return s[p]; }
    if width == 2 { return (s[p] as u64) | ((s[p + 1] as u64) << 8); }
    if width == 4 {
        return (s[p] as u64) | ((s[p + 1] as u64) << 8) | ((s[p + 2] as u64) << 16) | ((s[p + 3] as u64) << 24);
    }
    return (s[p] as u64)
        | ((s[p + 1] as u64) << 8)
        | ((s[p + 2] as u64) << 16)
        | ((s[p + 3] as u64) << 24)
        | ((s[p + 4] as u64) << 32)
        | ((s[p + 5] as u64) << 40)
        | ((s[p + 6] as u64) << 48)
        | ((s[p + 7] as u64) << 56);
}

fn verify_table(s: const u8[:], offset: i64&) -> i64 {
    offset = 0;
    let slen = s.len;
    if slen < 4 { return 1; }
    let table = word(s, 0);
    if table < 4 || (table & 3) != 0 { return 2; }
    if table > slen - 4 { offset = slen; return 1; }
    offset = table;
    var distance = word(s, table);
    if distance >= 2147483648 { distance -= 4294967296; }
    let vt = table - distance;
    if vt < 4 || (vt & 1) != 0 || vt == table { return 2; }
    if vt > slen - 4 { return 1; }
    offset = vt;
    let length = read_u16(s, vt);
    let size = read_u16(s, vt + 2);
    if length < 4 || (length & 1) != 0 || size < 4 { return 3; }
    if length > slen - vt || size > slen - table { return 1; }
    if vt < table + size && table < vt + length { return 3; }
    let slots = (length - 4) >> 1;
    for j in slots {
        offset = vt + 4 + 2 * j;
        let v = read_u16(s, offset);
        if v != 0 && (v < 4 || v >= size) { return 3; }
    }
    offset = table;
    return 0;
}

fn table_field(s: const u8[:], slot: i64, width: i64, out: View&, offset: i64&) -> i64 {
    offset = 0;
    if slot < 0 || (width != 1 && width != 2 && width != 4 && width != 8 && width != 0 && width != -1) { return 5; }
    let slen = s.len;
    if slen < 4 { return 1; }
    let table = word(s, 0);
    if table < 4 || (table & 3) != 0 { return 2; }
    if table > slen - 4 { offset = slen; return 1; }
    offset = table;
    var distance = word(s, table);
    if distance >= 2147483648 { distance -= 4294967296; }
    let vt = table - distance;
    if vt < 4 || (vt & 1) != 0 || vt == table { return 2; }
    if vt > slen - 4 { return 1; }
    offset = vt;
    let length = read_u16(s, vt);
    let size = read_u16(s, vt + 2);
    if length < 4 || (length & 1) != 0 || size < 4 { return 3; }
    if length > slen - vt || size > slen - table { return 1; }
    if vt < table + size && table < vt + length { return 3; }
    var relative = 0;
    let slots = (length - 4) >> 1;
    for j in slots {
        offset = vt + 4 + 2 * j;
        let v = read_u16(s, offset);
        if v != 0 && (v < 4 || v >= size) { return 3; }
        if j == slot { relative = v; }
    }
    if relative == 0 { out = View { .. }; offset = table; return 0; }
    let p = table + relative;
    offset = p;
    let n = if width > 0 { width } else { 4 };
    if n > size - relative || (p & (n - 1)) != 0 { return 2; }
    if width > 0 {
        out = View { present: true, start: p, stop: p + n, bits: little(s, p, n) };
        return 0;
    }
    let target = p + word(s, p);
    if target < table + size || (target & 3) != 0 { return 2; }
    if target > slen - 4 { return 1; }
    offset = target;
    let count = word(s, target);
    let first = target + 4;
    if count < 0 || count > slen - first { return 1; }
    let end = first + count;
    if width == 0 {
        if end == slen { return 1; }
        if s[end] != 0 || !text_utf8::valid(s[first..end]) { return 4; }
    }
    out = View { present: true, start: first, stop: end, .. };
    return 0;
}

inline fn table_u32(s: const u8[:], slot: i64, default_val: u64, out: u64&, offset: i64&) -> i64 {
    var v = View { .. };
    let rc = table_field(s, slot, 4, v, offset);
    if rc != 0 { return rc; }
    out = if v.present { v.bits } else { default_val };
    return 0;
}

inline fn table_i32(s: const u8[:], slot: i64, default_val: i64, out: i64&, offset: i64&) -> i64 {
    var v = View { .. };
    let rc = table_field(s, slot, 4, v, offset);
    if rc != 0 { return rc; }
    if !v.present { out = default_val; return 0; }
    var x = v.bits as i64;
    if x >= 2147483648 { x -= 4294967296; }
    out = x;
    return 0;
}

inline fn table_u64(s: const u8[:], slot: i64, default_val: u64, out: u64&, offset: i64&) -> i64 {
    var v = View { .. };
    let rc = table_field(s, slot, 8, v, offset);
    if rc != 0 { return rc; }
    out = if v.present { v.bits } else { default_val };
    return 0;
}

inline fn table_string(s: const u8[:], slot: i64, out: View&, offset: i64&) -> i64 {
    return table_field(s, slot, 0, out, offset);
}

inline fn table_bytes(s: const u8[:], slot: i64, out: View&, offset: i64&) -> i64 {
    return table_field(s, slot, -1, out, offset);
}
