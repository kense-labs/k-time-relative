namespace time_relative;
import std;
fn relative_diagnostic(rc: i64) -> const u8[:] { if rc == 0 { return "ok"; } if rc == 1 { return "outside years 1-9999"; } return "unsupported locale"; }
// Elapsed UTC seconds. Use the largest complete unit up to weeks.
fn humanize(now: i64, target: i64, locale: const u8[:], out: u8[>..]&) -> i64 {
    if now < -62135596800 || now > 253402300799 || target < -62135596800 || target > 253402300799 { return 1; }
    let zh = locale == "zh"; if !zh && locale != "en" { return 2; }
    if target == now { out.append(if zh { "现在" } else { "now" }); return 0; }
    let future = target > now; let delta = if future { target - now } else { now - target };
    let scales = [1, 60, 3600, 86400, 604800]; let units = ["second", "minute", "hour", "day", "week"]; let chinese = ["秒", "分钟", "小时", "天", "周"];
    var i = 4; while i > 0 && delta < scales[i] { i -= 1; }
    let count = delta / scales[i];
    if future && !zh { out.append("in "); }
    out.append(str(count));
    if zh { out.append(chinese[i]); out.append(if future { "后" } else { "前" }); }
    else { out.append(" "); out.append(units[i]); if count != 1 { out.append("s"); } if !future { out.append(" ago"); } }
    return 0;
}
