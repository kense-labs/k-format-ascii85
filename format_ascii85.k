namespace format_ascii85;
import std;
fn ascii85_diagnostic(rc: i64) -> const u8[:] { if rc == 0 { return "ok"; } if rc == 1 { return "invalid character"; } if rc == 2 { return "invalid framing"; } if rc == 3 { return "invalid group"; } return "base85 overflow"; }
fn encode_ascii85(src: const u8[:], adobe: bool, fold_spaces: bool, out: u8[>..]&) {
    if adobe { out.append("<~"); } var p = 0;
    while p < src.len {
        let n = min(src.len - p, 4); var v = 0;
        for i in 4 { v <<= 8; if i < n { v |= src[p + i]; } } p += n;
        if n == 4 && v == 0 { out.push(122); continue; }
        if n == 4 && v == 0x20202020 && fold_spaces { out.push(121); continue; }
        var digits: u8[5] = [0; 5]; for i in 5 { digits[4 - i] = (v % 85 + 33) as u8; v /= 85; }
        out.append(digits[0..n + 1]);
    }
    if adobe { out.append("~>"); }
}
fn decode_ascii85(s: const u8[:], adobe: bool, fold_spaces: bool, out: u8[>..]&, line: i64&, col: i64&) -> i64 {
    line = 1; col = 1; var p = 0; if adobe { if !starts_with(s, "<~") { return 2; } p = 2; col = 3; }
    var buf = str(""); var count = 0; var v = 0; var ended = false;
    while p < s.len {
        let c = s[p];
        if c == 10 || c == 13 { p += 1; if c == 13 && p < s.len && s[p] == 10 { p += 1; } line += 1; col = 1; continue; }
        if c == 32 || c == 9 || c == 11 || c == 12 { p += 1; col += 1; continue; }
        if ended { return 2; }
        if adobe && c == 126 {
            if p + 1 >= s.len || s[p + 1] != 62 { return 2; } if count == 1 { return 3; } p += 2; col += 2; ended = true; continue;
        }
        if c == 122 || (fold_spaces && c == 121) {
            if count != 0 { return 3; } let byte: u8 = if c == 122 { 0 } else { 32 }; for j in 4 { buf.push(byte); }
        } else {
            if c < 33 || c > 117 { return 1; } v = v * 85 + c - 33; count += 1;
            if count == 5 {
                if v > 4294967295 { return 4; }
                for j in 4 { buf.push((v >> (24 - 8 * j)) as! u8); } count = 0; v = 0;
            }
        }
        p += 1; col += 1;
    }
    if adobe && !ended { return 2; } if count == 1 { return 3; }
    if count > 1 {
        for i in count..5 { v = v * 85 + 84; } if v > 4294967295 { return 4; }
        for j in 0..(count - 1) { buf.push((v >> (24 - 8 * j)) as! u8); }
    }
    out.append(buf); return 0;
}
