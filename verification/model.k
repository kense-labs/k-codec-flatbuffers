import std;
import codec_flatbuffers from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    var k = 0;
    var src: u8[20] = [12, 0, 0, 0, 6, 0, 8, 0, 0, 0, 0, 0, 8, 0, 0, 0, 1, 2, 3, 4];
    for rel in 10 { for width in [1, 2, 4, 8] { for size in 16..21 {
        src[8] = rel as u8;
        var v = codec_flatbuffers::View { present: true, start: 77, .. }; var off = 0;
        let rc = codec_flatbuffers::table_field(src[0..size], 0, width, v, off);
        let valid = size == 20 && (rel == 0 || (rel >= 4 && rel + width <= 8 && rel % width == 0));
        let ok = if valid { if rel == 0 { !v.present } else { v.present && v.start == 12 + rel && v.stop == 12 + rel + width && v.bits % 256 == ((rel - 3) as u64) } } else { v.start == 77 && off <= size };
        law(k, valid, rc == 0, ok); k += 1;
    } } }
    src[8] = 4;
    var off = 0;
    let vrc = codec_flatbuffers::verify_table(src, off);
    var u32v: u64 = 0;
    let urc = codec_flatbuffers::table_u32(src, 0, 0, u32v, off);
    law(k, true, vrc == 0 && urc == 0, u32v == 0x04030201);
}
