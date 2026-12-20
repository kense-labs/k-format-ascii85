# k-format-ascii85

K0347 · 紧凑文本编码 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

ASCII85 编解码支持可选 Adobe 边界、z 零组、可选 y 空格组和混合空白。检查 32 位溢出、短组和边界，错误位置按一基行列报告。未实现 Z85 或 RFC 1924 字母表。

## 架构与安装

公开接口与实现位于 [`format_ascii85.k`](format_ascii85.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import format_ascii85;`：

```sh
k add kense-labs/k-format-ascii85 --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](format_ascii85.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：两种边界和两种空格缩写配置、0–17 字节混合数据，交叉正常、换行后非法字符及尾随空白。使用 Python base64.a85encode 固定向量，另测 Hello, world!、溢出、组内缩写、换行及往返。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
