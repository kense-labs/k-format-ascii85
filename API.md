# format_ascii85 API

Import as `format_ascii85`.

```k
fn ascii85_diagnostic(rc: i64) -> const u8[:]
fn encoded_max_len(src_len: i64, adobe: bool) -> i64
fn encode_ascii85(src: const u8[:], adobe: bool, fold_spaces: bool, out: u8[>..]&)
fn decode_ascii85(s: const u8[:], adobe: bool, fold_spaces: bool, out: u8[>..]&, line: i64&, col: i64&) -> i64
fn encode_adobe(src: const u8[:], out: u8[>..]&)
fn decode_adobe(s: const u8[:], out: u8[>..]&) -> bool
fn is_valid_ascii85(s: const u8[:], adobe: bool, fold_spaces: bool) -> bool
```
