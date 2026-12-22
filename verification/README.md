# 有限域契约验证

- 实现提交 `0006de299a357aaa5b10f407c02ddda9d17b147c`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为路径感知目录模式匹配器，区分单段 * 与跨目录 ** 通配符，拒绝含 .. 越界遍历或空字节的不安全路径。
- [独立判据及枚举](model.k) 生成 17 个观察值，期望为真的有 10 个，为假的有 7 个。
- 输入边界为枚举单段 *、跨段 **、精确路径与含 .. 越界路径样本，验证路径安全拒收与段隔离匹配语义。
- 契约文件 SHA-256 为 `49169930e0d5473d193e91e18d8eb810f1647e4f2e3d22699479c689ea565a9a`。

## 结果

```text
states: 33 generated, 17 distinct, 0 left on queue, depth 2
actions (times enabled): Done=16 Evaluate=16
VERDICT: PASS
states: 35 generated, 18 distinct, 0 left on queue, depth 2
actions (times enabled): Done=17 Evaluate=17
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `    if pattern.len == 0 { return 1; }
    if !fs_globwalk_core::safe_rel_path(candidate_path) {` 改为 `    if pattern.len == 0 { return 1; }
    if candidate_path.len == 0 {` 后，第 9 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
