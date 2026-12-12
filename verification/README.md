# 有限域契约验证

- 实现提交 `55b99d1c396ef7cf8d6bde73a0bf61e342059632`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为ASCII85 编解码支持可选 Adobe 边界、z 零组、可选 y 空格组和混合空白。检查 32 位溢出、短组和边界，错误位置按一基行列报告。未实现 Z85 或 RFC 1924 字母表。
- [独立判据及枚举](model.k) 生成 216 个观察值，期望为真的有 144 个，为假的有 72 个。
- 输入边界为两种边界和两种空格缩写配置、0–17 字节混合数据，交叉正常、换行后非法字符及尾随空白。使用 Python base64.a85encode 固定向量，另测 Hello, world!、溢出、组内缩写、换行及往返。
- 契约文件 SHA-256 为 `b877494c15cb411416c13c3fad1b5cd1ba3a4f4a1b017c8088a0693f8c659ac9`。

## 结果

```text
states: 431 generated, 216 distinct, 0 left on queue, depth 2
actions (times enabled): Done=215 Evaluate=215
VERDICT: PASS
states: 433 generated, 217 distinct, 0 left on queue, depth 2
actions (times enabled): Done=216 Evaluate=216
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `v = v * 85 + 84` 改为 `v = v * 85 + 0` 后，第 15 号观察值出现反例。预期 1，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
