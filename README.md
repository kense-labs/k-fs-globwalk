# k-fs-globwalk

K0117 · 目录模式枚举 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

路径感知目录模式匹配器，区分单段 * 与跨目录 ** 通配符，拒绝含 .. 越界遍历或空字节的不安全路径。

## 架构与安装

根门面 [`fs_globwalk.k`](fs_globwalk.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import fs_globwalk;`：

```sh
k add kense-labs/k-fs-globwalk --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](fs_globwalk.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：枚举单段 *、跨段 **、精确路径与含 .. 越界路径样本，验证路径安全拒收与段隔离匹配语义。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
