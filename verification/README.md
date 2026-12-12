# 有限域契约验证

- 实现提交 `cc17e64b2fd24d71c0d5458dc2a23a3bb55973d7`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为以两个 UTC Unix 秒值生成中英文相对时间，按已满的最大单位取整，支持秒、分、小时、天和周。范围是公历 1–9999 年，失败不追加。不推断自然月、夏令时或其他语言的复数规则。
- [独立判据及枚举](model.k) 生成 252 个观察值，期望为真的有 168 个，为假的有 84 个。
- 输入边界为3 个时钟锚点、14 个预列单位边界、过去和未来方向、3 个语言值。比对独立词组表、前后缀与失败保留。端到端另测跨年、闰日、极限时间差和越界。
- 契约文件 SHA-256 为 `7e2ca6c65d773f440f50ac20780387ad5f8049eebeb82e5ba43f5e974b007683`。

## 结果

```text
states: 503 generated, 252 distinct, 0 left on queue, depth 2
actions (times enabled): Done=251 Evaluate=251
VERDICT: PASS
states: 505 generated, 253 distinct, 0 left on queue, depth 2
actions (times enabled): Done=252 Evaluate=252
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `delta < scales[i]` 改为 `delta <= scales[i]` 后，第 24 号观察值出现反例。预期 1，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
