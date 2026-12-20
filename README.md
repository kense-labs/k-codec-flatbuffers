# k-codec-flatbuffers

K0265 · 零拷贝表结构 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

按 https://flatbuffers.dev/internals/ 读取普通根表、带符号虚表距离和可选槽。返回标量位值或指向原始字符串、字节向量的范围。检查虚表布局、对齐、对象边界和目标长度。未递归验证未知槽、嵌套表、联合及带大小前缀的消息。

## 架构与安装

根门面 [`codec_flatbuffers.k`](codec_flatbuffers.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import codec_flatbuffers;`：

```sh
k add kense-labs/k-codec-flatbuffers --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](codec_flatbuffers.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：十种槽偏移、四种标量宽度与五个截断位置。检查缺省、对齐、越界、精确范围和失败保留。另用 Python flatbuffers 26.12.11 的空表和混合字段根表逐前缀截断，检查 64 位值、未知槽和字符串终止符。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
