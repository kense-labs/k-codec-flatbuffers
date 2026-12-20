import std;
import codec_flatbuffers from "..";
fn main() {
    // Python flatbuffers 26.12.11 Builder, slots 0 int32, 2 string, 3 uint64.
    let src = "\x14\x00\x00\x00\x00\x00\x00\x00\x0c\x00\x14\x00\x04\x00\x00\x00\x08\x00\x0c\x00\x0c\x00\x00\x00\xd4\xfe\xff\xff\x0c\x00\x00\x00\x08\x07\x06\x05\x04\x03\x02\x01\x03\x00\x00\x00\xe8\x8c\xb6\x00"; let empty = "\x08\x00\x00\x00\x04\x00\x04\x00\x04\x00\x00\x00";
    var view = codec_flatbuffers::View { .. }; var off = 0;
    assert(codec_flatbuffers::table_field(empty, 0, 4, view, off) == 0 && !view.present);
    assert(codec_flatbuffers::table_field(src, 0, 4, view, off) == 0 && view.bits == 4294966996 && view.start == 24);
    assert(codec_flatbuffers::table_field(src, 3, 8, view, off) == 0 && view.bits == 0x0102030405060708);
    assert(codec_flatbuffers::table_field(src, 1, 4, view, off) == 0 && !view.present);
    assert(codec_flatbuffers::table_field(src, 2, 0, view, off) == 0 && src[view.start..view.stop] == "茶");
    for i in src.len { assert(codec_flatbuffers::table_field(src[0..i], 2, 0, view, off) != 0 && off <= i && view.start == 44); }
    var bad = str(src); bad[47] = 1; assert(codec_flatbuffers::flatbuffers_diagnostic(codec_flatbuffers::table_field(bad, 2, 0, view, off)) == "invalid string");
    var other = codec_flatbuffers::View { .. }; assert(codec_flatbuffers::table_field(src, 2, 0, other, off) == 0 && other.start == view.start);
    let src4 = "\x14\x00\x00\x00\x00\x00\x00\x00\x0c\x00\x14\x00\x04\x00\x00\x00\x08\x00\x0c\x00\x0c\x00\x00\x00\xd4\xfe\xff\xff\x0c\x00\x00\x00\x08\x07\x06\x05\x04\x03\x02\x01\x04\x00\x00\x00\xf0\x9f\x98\x80\x00";
    assert(codec_flatbuffers::table_field(src4, 2, 0, other, off) == 0 && src4[other.start..other.stop] == "😀");
    print("E2E OK");
}
