# 有限域契约验证

- 实现提交 `3bd57586d84eb3f9d153af48f2fc86768086d1b1`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为按 https://flatbuffers.dev/internals/ 读取普通根表、带符号虚表距离和可选槽。返回标量位值或指向原始字符串、字节向量的范围。检查虚表布局、对齐、对象边界和目标长度。未递归验证未知槽、嵌套表、联合及带大小前缀的消息。
- [独立判据及枚举](model.k) 生成 200 个观察值，期望为真的有 11 个，为假的有 189 个。
- 输入边界为十种槽偏移、四种标量宽度与五个截断位置。检查缺省、对齐、越界、精确范围和失败保留。另用 Python flatbuffers 26.12.11 的空表和混合字段根表逐前缀截断，检查 64 位值、未知槽和字符串终止符。
- 契约文件 SHA-256 为 `1ae41bffaebd0941241ce67c206dbf343050a68d772193bd9bb489c6e0969706`。

## 结果

```text
states: 399 generated, 200 distinct, 0 left on queue, depth 2
actions (times enabled): Done=199 Evaluate=199
VERDICT: PASS
states: 401 generated, 201 distinct, 0 left on queue, depth 2
actions (times enabled): Done=200 Evaluate=200
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `n > size - relative` 改为 `n >= size - relative` 后，第 94 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
