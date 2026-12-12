# k-format-ascii85

K0347 · 紧凑文本编码 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

ASCII85 编解码支持可选 Adobe 边界、z 零组、可选 y 空格组和混合空白。检查 32 位溢出、短组和边界，错误位置按一基行列报告。未实现 Z85 或 RFC 1924 字母表。

## 使用与验证

在消费项目运行 `k add kense-labs/k-format-ascii85` 和 `k lock`，然后在源码中使用 `import format_ascii85;`。

[实现](format_ascii85.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

两种边界和两种空格缩写配置、0–17 字节混合数据，交叉正常、换行后非法字符及尾随空白。使用 Python base64.a85encode 固定向量，另测 Hello, world!、溢出、组内缩写、换行及往返。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
