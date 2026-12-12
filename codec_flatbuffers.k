namespace codec_flatbuffers;
import std;
import .internal.text_utf8;
struct View { present: bool = false, start: i64 = 0, stop: i64 = 0, bits: u64 = 0 }
fn flatbuffers_diagnostic(rc: i64) -> const u8[:] { if rc == 0 { return "ok"; } if rc == 1 { return "short read"; } if rc == 2 { return "invalid offset or alignment"; } if rc == 3 { return "invalid layout"; } if rc == 4 { return "invalid string"; } return "invalid option"; }
fn little(s: const u8[:], p: i64, width: i64) -> u64 {
    var v: u64 = 0; for j in width { v |= (s[p + j] as u64) << (8 * j); } return v;
}
fn word(s: const u8[:], p: i64) -> i64 { return little(s, p, 4) as i64; }
// width 1,2,4,8 for scalar bits. 0 selects a UTF-8 string and -1 a byte vector.
fn table_field(s: const u8[:], slot: i64, width: i64, out: View&, offset: i64&) -> i64 {
    offset = 0; if slot < 0 || (width != 1 && width != 2 && width != 4 && width != 8 && width != 0 && width != -1) { return 5; }
    if s.len < 4 { return 1; } let table = word(s, 0); if table < 4 || table % 4 != 0 { return 2; }
    if table > s.len - 4 { offset = s.len; return 1; } offset = table;
    var distance = word(s, table); if distance >= 2147483648 { distance -= 4294967296; }
    let vt = table - distance; if vt < 4 || vt % 2 != 0 || vt == table { return 2; }
    if vt > s.len - 4 { return 1; } offset = vt;
    let length = little(s, vt, 2) as i64; let size = little(s, vt + 2, 2) as i64;
    if length < 4 || length % 2 != 0 || size < 4 { return 3; }
    if length > s.len - vt || size > s.len - table { return 1; }
    if vt < table + size && table < vt + length { return 3; }
    var relative = 0;
    for j in (length - 4) / 2 {
        offset = vt + 4 + 2 * j; let v = little(s, offset, 2) as i64;
        if v != 0 && (v < 4 || v >= size) { return 3; }
        if j == slot { relative = v; }
    }
    if relative == 0 { out = View { .. }; offset = table; return 0; }
    let p = table + relative; offset = p; let n = if width > 0 { width } else { 4 };
    if n > size - relative || p % n != 0 { return 2; }
    if width > 0 { out = View { present: true, start: p, stop: p + n, bits: little(s, p, n) }; return 0; }
    let target = p + word(s, p); if target < table + size || target % 4 != 0 { return 2; }
    if target > s.len - 4 { return 1; } offset = target;
    let count = word(s, target); let first = target + 4; if count > s.len - first { return 1; } let end = first + count;
    if width == 0 {
        if end == s.len { return 1; } if s[end] != 0 || !text_utf8::valid(s[first..end]) { return 4; }
    }
    out = View { present: true, start: first, stop: end, .. }; return 0;
}
