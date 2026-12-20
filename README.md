# k-time-relative

K0051 · 相对时间表述 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

以两个 UTC Unix 秒值生成中英文相对时间，按已满的最大单位取整，支持秒、分、小时、天和周。范围是公历 1–9999 年，失败不追加。不推断自然月、夏令时或其他语言的复数规则。另提供默认英文时长表和 K3s 证书检查的状态、显示时间及饱和纳秒差。不含自定义词表、信任验证和自动续期。

## 架构与安装

公开接口与实现位于 [`time_relative.k`](time_relative.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import time_relative;`：

```sh
k add kense-labs/k-time-relative --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](time_relative.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：3 个时钟锚点、14 个预列单位边界、过去和未来方向、3 个语言值。比对独立词组表、前后缀与失败保留。端到端另测跨年、闰日、极限时间差和越界。新增 128 个方向、标签及单位边界组合，90 个证书时钟组合，8 个饱和值样本。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
