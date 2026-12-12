# 有限域契约验证

- 实现提交 `9b38f89a1cc3c59e84468f3a1666b1e7f410d954`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为以两个 UTC Unix 秒值生成中英文相对时间，按已满的最大单位取整，支持秒、分、小时、天和周。范围是公历 1–9999 年，失败不追加。不推断自然月、夏令时或其他语言的复数规则。另提供默认英文时长表和 K3s 证书检查的状态、显示时间及饱和纳秒差。不含自定义词表、信任验证和自动续期。
- [独立判据及枚举](model.k) 生成 478 个观察值，期望为真的有 358 个，为假的有 120 个。
- 输入边界为3 个时钟锚点、14 个预列单位边界、过去和未来方向、3 个语言值。比对独立词组表、前后缀与失败保留。端到端另测跨年、闰日、极限时间差和越界。新增 128 个方向、标签及单位边界组合，90 个证书时钟组合，8 个饱和值样本。
- 契约文件 SHA-256 为 `f60030f7aff1ba54b1620318450b5e1545382bb3e23497af08e750955358751c`。

## 结果

```text
states: 955 generated, 478 distinct, 0 left on queue, depth 2
actions (times enabled): Done=477 Evaluate=477
VERDICT: PASS
states: 957 generated, 479 distinct, 0 left on queue, depth 2
actions (times enabled): Done=478 Evaluate=478
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `remaining < 10368000000000000` 改为 `remaining <= 10368000000000000` 后，第 395 号观察值出现反例。预期 1，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
