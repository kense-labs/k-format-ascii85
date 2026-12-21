import std;
import format_ascii85 from "..";
fn main() {
    var out = str(""); var row = 0; var col = 0;
    assert(format_ascii85::decode_ascii85("<~87cURD_*#TDfTZ)+T~>", true, false, out, row, col) == 0 && out[..] == "Hello, world!");
    assert(format_ascii85::ascii85_diagnostic(format_ascii85::decode_ascii85("uuuuu", false, false, out, row, col)) == "base85 overflow" && col == 5);
    assert(format_ascii85::decode_ascii85("<~z\r\n!z~>", true, false, out, row, col) == 3 && row == 2 && col == 2 && out.len == 13);
    assert(format_ascii85::encoded_max_len(13, true) == 24 && format_ascii85::encoded_max_len(13, false) == 20);
    assert(format_ascii85::is_valid_ascii85("<~87cURD_*#TDfTZ)+T~>", true, false));
    assert(!format_ascii85::is_valid_ascii85("uuuuu", false, false));
    var ae: u8[>..] = []; format_ascii85::encode_adobe("Hello, world!", ae);
    var ad: u8[>..] = []; assert(format_ascii85::decode_adobe(ae[..], ad) && ad[..] == "Hello, world!");
    var back = str(""); let raw = "\x00\x00\x00\x00    \n\r\n,|"; format_ascii85::encode_ascii85(raw, true, true, back);
    assert(starts_with(back, "<~zy") && format_ascii85::decode_ascii85(back, true, true, out, row, col) == 0 && out[13..] == raw);
    print("E2E OK");
}
