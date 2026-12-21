namespace format_ascii85;
import std;

inline fn ascii85_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid character"; }
    if rc == 2 { return "invalid framing"; }
    if rc == 3 { return "invalid group"; }
    return "base85 overflow";
}

inline fn encoded_max_len(src_len: i64, adobe: bool) -> i64 {
    let base = if src_len <= 0 { 0 } else { ((src_len + 3) / 4) * 5 };
    return base + (if adobe { 4 } else { 0 });
}

fn encode_ascii85(src: const u8[:], adobe: bool, fold_spaces: bool, out: u8[>..]&) {
    if adobe { out.append("<~"); }
    var p: i64 = 0; let slen = src.len;
    while p >= 0 && p + 4 <= slen {
        let b = src[p..p + 4];
        var v: i64 = ((b[0] as i64) << 24) | ((b[1] as i64) << 16) | ((b[2] as i64) << 8) | (b[3] as i64);
        p += 4;
        if v == 0 { out.push(122); continue; }
        if v == 0x20202020 && fold_spaces { out.push(121); continue; }
        var d: u8[5] = [0; 5];
        d[4] = ((v % 85) + 33) as! u8; v /= 85;
        d[3] = ((v % 85) + 33) as! u8; v /= 85;
        d[2] = ((v % 85) + 33) as! u8; v /= 85;
        d[1] = ((v % 85) + 33) as! u8; v /= 85;
        d[0] = (v + 33) as! u8;
        out.append(d[..]);
    }
    if p >= 0 && p < slen {
        let n = slen - p; var v: i64 = 0;
        let rem = src[p..slen];
        for i in 4 { v <<= 8; if i < n { v |= rem[i] as i64; } }
        var d: u8[5] = [0; 5];
        d[4] = ((v % 85) + 33) as! u8; v /= 85;
        d[3] = ((v % 85) + 33) as! u8; v /= 85;
        d[2] = ((v % 85) + 33) as! u8; v /= 85;
        d[1] = ((v % 85) + 33) as! u8; v /= 85;
        d[0] = (v + 33) as! u8;
        out.append(d[0..n + 1]);
    }
    if adobe { out.append("~>"); }
}

fn decode_ascii85(s: const u8[:], adobe: bool, fold_spaces: bool, out: u8[>..]&, line: i64&, col: i64&) -> i64 {
    line = 1; col = 1; var p: i64 = 0; let slen = s.len;
    if adobe { if !starts_with(s, "<~") { return 2; } p = 2; col = 3; }
    let saved = out.len;
    var count: i64 = 0; var v: i64 = 0; var ended = false;
    while p >= 0 && p < slen {
        let c = s[p];
        if c == 10 || c == 13 { p += 1; if c == 13 && p < slen && s[p] == 10 { p += 1; } line += 1; col = 1; continue; }
        if c == 32 || c == 9 || c == 11 || c == 12 { p += 1; col += 1; continue; }
        if ended { while out.len > saved { out.pop(); } return 2; }
        if adobe && c == 126 {
            if p + 1 >= slen || s[p + 1] != 62 { while out.len > saved { out.pop(); } return 2; }
            if count == 1 { while out.len > saved { out.pop(); } return 3; }
            p += 2; col += 2; ended = true; continue;
        }
        if c == 122 || (fold_spaces && c == 121) {
            if count != 0 { while out.len > saved { out.pop(); } return 3; }
            let byte: u8 = if c == 122 { 0 } else { 32 };
            let b4: u8[4] = [byte, byte, byte, byte]; out.append(b4[..]);
        } else {
            if c < 33 || c > 117 { while out.len > saved { out.pop(); } return 1; }
            v = v * 85 + (c as i64) - 33; count += 1;
            if count == 5 {
                if v > 4294967295 { while out.len > saved { out.pop(); } return 4; }
                let b4: u8[4] = [((v >> 24) & 255) as! u8, ((v >> 16) & 255) as! u8, ((v >> 8) & 255) as! u8, (v & 255) as! u8];
                out.append(b4[..]); count = 0; v = 0;
            }
        }
        p += 1; col += 1;
    }
    if adobe && !ended { while out.len > saved { out.pop(); } return 2; }
    if count == 1 { while out.len > saved { out.pop(); } return 3; }
    if count > 1 {
        for i in count..5 { v = v * 85 + 84; }
        if v > 4294967295 { while out.len > saved { out.pop(); } return 4; }
        let b4: u8[4] = [((v >> 24) & 255) as! u8, ((v >> 16) & 255) as! u8, ((v >> 8) & 255) as! u8, (v & 255) as! u8];
        out.append(b4[0..count - 1]);
    }
    return 0;
}

inline fn encode_adobe(src: const u8[:], out: u8[>..]&) {
    encode_ascii85(src, true, false, out);
}

inline fn decode_adobe(s: const u8[:], out: u8[>..]&) -> bool {
    var line: i64 = 0;
    var col: i64 = 0;
    return decode_ascii85(s, true, false, out, line, col) == 0;
}

fn is_valid_ascii85(s: const u8[:], adobe: bool, fold_spaces: bool) -> bool {
    var tmp: u8[>..] = [];
    var line: i64 = 0;
    var col: i64 = 0;
    return decode_ascii85(s, adobe, fold_spaces, tmp, line, col) == 0;
}
