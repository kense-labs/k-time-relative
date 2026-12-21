namespace time_relative;
import std;
inline fn relative_diagnostic(rc: i64) -> const u8[:] { if rc == 0 { return "ok"; } if rc == 1 { return "outside years 1-9999"; } if rc == 3 { return "invalid certificate window or clock"; } return "unsupported locale"; }
// Elapsed UTC seconds. Use the largest complete unit up to weeks.
inline fn humanize(now: i64, target: i64, locale: const u8[:], out: u8[>..]&) -> i64 {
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

// Signed b-a, in nanoseconds. Months and years here are fixed durations.
inline fn rel_time(delta: i64, earlier: const u8[:], later: const u8[:], out: u8[>..]&) {
    if delta > -1000000000 && delta < 1000000000 { out.append("now"); return; }
    // Test the long-duration cut before negating a possible minimum i64.
    if delta >= 1150848000000000000 || delta <= -1150848000000000000 {
        out.append("a long while");
    } else {
        let seconds = (if delta < 0 { -delta } else { delta }) / 1000000000;
        let steps = [1, 60, 3600, 86400, 604800, 2592000, 31104000];
        let names = ["second", "minute", "hour", "day", "week", "month", "year"];
        var i = 6;
        while i > 0 && seconds < steps[i] { i -= 1; }
        // The default English table rounds 18 through 23 months to two years.
        let count = if seconds >= 46656000 && seconds < 62208000 { 2 } else { seconds / steps[i] };
        out.append(str(count)); out.append(" "); out.append(names[i]);
        if count != 1 { out.append("s"); }
    }
    let label = if delta < 0 { later } else { earlier };
    if label.len > 0 { out.append(" "); out.append(label); }
}

struct Window { status: const u8[:] = "", expiry: i64 = 0, residual: i64 = 0 }

// Split the last representable second to keep every intermediate in range.
inline fn residual_ns(seconds: i64, nanos: i64) -> i64 {
    let high = 9223372036854775807;
    if seconds > 9223372037 { return high; }
    if seconds == 9223372037 {
        if nanos <= 145224193 { return high; }
        return high - (nanos - 145224193);
    }
    if seconds < -9223372036 || (seconds == -9223372036 && nanos >= 854775808) { return -high - 1; }
    return seconds * 1000000000 - nanos;
}

inline fn certificate_window(start: i64, end: i64, now: i64, nanos: i64, result: Window&) -> i64 {
    if start < -62135596800 || end > 253402300799 || now < -62135596800 || now > 253402300799 || start > end || nanos < 0 || nanos >= 1000000000 { return 3; }
    let remaining = residual_ns(end - now, nanos);
    result.residual = remaining;
    result.expiry = if now < start { start } else { end };
    if now < start { result.status = "NOT YET VALID"; }
    else if remaining < 0 { result.status = "EXPIRED"; }
    else if remaining < 10368000000000000 { result.status = "WARNING"; }
    else { result.status = "OK"; }
    return 0;
}
