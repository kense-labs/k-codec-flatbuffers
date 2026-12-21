# 零拷贝表结构接口草案

建议导入名为 `codec_flatbuffers`。以下为讨论用伪签名，未承诺 K ABI。

```text
verify_table(s: const u8[:], offset: i64&) -> i64
table_field(s: const u8[:], slot: i64, width: i64, out: View&, offset: i64&) -> i64
table_u32(s: const u8[:], slot: i64, default_val: u64, out: u64&, offset: i64&) -> i64
table_i32(s: const u8[:], slot: i64, default_val: i64, out: i64&, offset: i64&) -> i64
table_u64(s: const u8[:], slot: i64, default_val: u64, out: u64&, offset: i64&) -> i64
table_string(s: const u8[:], slot: i64, out: View&, offset: i64&) -> i64
table_bytes(s: const u8[:], slot: i64, out: View&, offset: i64&) -> i64
flatbuffers_diagnostic(rc: i64) -> const u8[:]
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 模式与二进制片段，首个夹具使用「为零拷贝表结构构造最小有效模式与二进制片段，调用 table_field。对照组覆盖空记录、未知字段和多字节整数」 |
| 成功 | 返回类型值与偏移，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。截断输入不得越界读取 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
