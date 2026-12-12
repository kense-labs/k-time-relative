# 相对时间表述接口

导入 `time_relative`。以下函数使用调用者提供的输出缓冲区和显式时钟。

- `humanize(now, target, locale, out)` 接受 UTC Unix 秒和 en 或 zh，追加截至周的最大完整单位。成功返回 0，超出公历 1–9999 年返回 1，语言不支持返回 2，失败保留输出。
- `rel_time(delta, earlier, later, out)` 接受第二时刻减第一时刻的有符号 i64 纳秒差。正值使用 earlier，负值使用 later。空标签不留尾空格。小于一秒显示 now。按 30 天一月、360 天一年计算，满 18 个月显示 2 years，满 37 年显示 a long while。对应 [go-humanize 默认表](https://github.com/dustin/go-humanize/blob/v1.1.0/times.go)。
- `certificate_window(start, end, now, nanos, result)` 接受三个 UTC Unix 秒值和当前秒内纳秒。成功返回 0。Window.status 依次检查尚未生效、已过期、距到期不足 120 天、正常。Window.expiry 是展示用 Unix 秒，尚未生效时取 start，其余取 end。Window.residual 始终按 end 减当前时刻算，饱和到 i64 纳秒边界。秒值超出上述年份、起止逆序或纳秒不在 0 至 999999999 时返回 3，保留 result。
- `relative_diagnostic(rc)` 返回上述状态码的文本说明。

时间计算不承担证书信任验证和续期操作。
