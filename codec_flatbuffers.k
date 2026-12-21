namespace codec_flatbuffers;
import std;
import .internal.text_utf8;
struct View { present: bool = false, start: i64 = 0, stop: i64 = 0, bits: u64 = 0 }
inline fn flatbuffers_diagnostic(rc: i64) -> const u8[:] { if rc == 0 { return "ok"; } if rc == 1 { return "short read"; } if rc == 2 { return "invalid offset or alignment"; } if rc == 3 { return "invalid layout"; } if rc == 4 { return "invalid string"; } return "invalid option"; }
inline fn little(s: const u8[:], p: i64, width: i64) -> u64 {
    let sl = s[p..p + width]; var v: u64 = 0; for j in width { v |= (sl[j] as u64) << (8 * j); } return v;
}
inline fn word(s: const u8[:], p: i64) -> i64 {
    let sl = s[p..p + 4];
    return ((sl[0] as u64) | ((sl[1] as u64) << 8) | ((sl[2] as u64) << 16) | ((sl[3] as u64) << 24)) as i64;
}
fn table_field(s: const u8[:], slot: i64, width: i64, out: View&, offset: i64&) -> i64 {
    offset = 0; if slot < 0 || (width != 1 && width != 2 && width != 4 && width != 8 && width != 0 && width != -1) { return 5; }
    let slen = s.len;
    if slen < 4 { return 1; } let table = word(s, 0); if table < 4 || (table & 3) != 0 { return 2; }
    if table > slen - 4 { offset = slen; return 1; } offset = table;
    var distance = word(s, table); if distance >= 2147483648 { distance -= 4294967296; }
    let vt = table - distance; if vt < 4 || (vt & 1) != 0 || vt == table { return 2; }
    if vt > slen - 4 { return 1; } offset = vt;
    let length = little(s, vt, 2) as i64; let size = little(s, vt + 2, 2) as i64;
    if length < 4 || (length & 1) != 0 || size < 4 { return 3; }
    if length > slen - vt || size > slen - table { return 1; }
    if vt < table + size && table < vt + length { return 3; }
    var relative = 0;
    for j in (length - 4) >> 1 {
        offset = vt + 4 + 2 * j; let v = little(s, offset, 2) as i64;
        if v != 0 && (v < 4 || v >= size) { return 3; }
        if j == slot { relative = v; }
    }
    if relative == 0 { out = View { .. }; offset = table; return 0; }
    let p = table + relative; offset = p; let n = if width > 0 { width } else { 4 };
    if n > size - relative || (p & (n - 1)) != 0 { return 2; }
    if width > 0 { out = View { present: true, start: p, stop: p + n, bits: little(s, p, n) }; return 0; }
    let target = p + word(s, p); if target < table + size || (target & 3) != 0 { return 2; }
    if target > slen - 4 { return 1; } offset = target;
    let count = word(s, target); let first = target + 4; if count < 0 || count > slen - first { return 1; } let end = first + count;
    if width == 0 {
        if end == slen { return 1; } if s[end] != 0 || !text_utf8::valid(s[first..end]) { return 4; }
    }
    out = View { present: true, start: first, stop: end, .. }; return 0;
}
