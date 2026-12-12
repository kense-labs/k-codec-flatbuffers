# k-codec-flatbuffers

K0265 · 零拷贝表结构 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

按 https://flatbuffers.dev/internals/ 读取普通根表、带符号虚表距离和可选槽。返回标量位值或指向原始字符串、字节向量的范围。检查虚表布局、对齐、对象边界和目标长度。未递归验证未知槽、嵌套表、联合及带大小前缀的消息。

## 使用与验证

在消费项目运行 `k add kense-labs/k-codec-flatbuffers` 和 `k lock`，然后在源码中使用 `import codec_flatbuffers;`。

[实现](codec_flatbuffers.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

十种槽偏移、四种标量宽度与五个截断位置。检查缺省、对齐、越界、精确范围和失败保留。另用 Python flatbuffers 26.12.11 的空表和混合字段根表逐前缀截断，检查 64 位值、未知槽和字符串终止符。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
