import std;
import time_relative from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    let offsets = [0, 1, 2, 59, 60, 119, 120, 3599, 3600, 86399, 86400, 604799, 604800, 1209600];
    let en = ["now", "1 second", "2 seconds", "59 seconds", "1 minute", "1 minute", "2 minutes", "59 minutes", "1 hour", "23 hours", "1 day", "6 days", "1 week", "2 weeks"];
    let zh = ["现在", "1秒", "2秒", "59秒", "1分钟", "1分钟", "2分钟", "59分钟", "1小时", "23小时", "1天", "6天", "1周", "2周"];
    let langs = ["en", "zh", "fr"]; let anchors = [-1, 0, 951782400]; var k = 0;
    for now in anchors { for i in offsets.len { for sign in 2 { for lang in 3 {
        let past = sign == 0; let t = if past { now - offsets[i] } else { now + offsets[i] }; var out = str("!");
        let rc = time_relative::humanize(now, t, langs[lang], out); let want = lang < 2;
        var expected = str("!");
        if lang == 0 { if !past && i != 0 { expected.append("in "); } expected.append(en[i]); if past && i != 0 { expected.append(" ago"); } }
        if lang == 1 { expected.append(zh[i]); if i != 0 { expected.append(if past { "前" } else { "后" }); } }
        law(k, want, rc == 0, out[..] == expected[..] && (want || rc == 2)); k += 1;
    } } } }
    // Each column gives the text immediately before and at a change in the upstream table.
    let cuts = [1, 2, 60, 120, 3600, 7200, 86400, 172800, 604800, 1209600, 2592000, 5184000, 31104000, 46656000, 62208000, 1150848000];
    let below = ["now", "1 second", "59 seconds", "1 minute", "59 minutes", "1 hour", "23 hours", "1 day", "6 days", "1 week", "4 weeks", "1 month", "11 months", "1 year", "2 years", "36 years"];
    let exact = ["1 second", "2 seconds", "1 minute", "2 minutes", "1 hour", "2 hours", "1 day", "2 days", "1 week", "2 weeks", "1 month", "2 months", "1 year", "2 years", "2 years", "a long while"];
    for i in cuts.len { for before in 2 { for direction in 2 { for labels in 2 {
        let n = cuts[i] * 1000000000 - before;
        var buf = str("!");
        time_relative::rel_time(if direction == 0 { n } else { -n }, if labels == 0 { "" } else { "earlier" }, if labels == 0 { "" } else { "later" }, buf);
        var expected = str("!");
        expected.append(if before == 0 { exact[i] } else { below[i] });
        if labels == 1 && n >= 1000000000 { expected.append(if direction == 0 { " earlier" } else { " later" }); }
        law(k, true, buf[..] == expected[..], buf[0] == 33); k += 1;
    } } } }
    let clocks = [-1, 0, 10367999, 10368000, 20736000, 20736001];
    let whole = ["NOT YET VALID", "OK", "OK", "OK", "WARNING", "EXPIRED"];
    let fractional = ["NOT YET VALID", "OK", "OK", "WARNING", "EXPIRED", "EXPIRED"];
    let fractions = [0, 1, 999999999, -1, 1000000000];
    for anchor in anchors { for i in clocks.len { for ns in fractions {
        var w = time_relative::Window { "sentinel", 42, 43 };
        let rc = time_relative::certificate_window(anchor, anchor + 20736000, anchor + clocks[i], ns, w);
        let want = ns >= 0 && ns < 1000000000;
        var post = rc == 3 && w.status == "sentinel" && w.expiry == 42 && w.residual == 43;
        if want {
            let status = if ns == 0 { whole[i] } else { fractional[i] };
            let expiry = if i == 0 { anchor } else { anchor + 20736000 };
            post = w.status == status && w.expiry == expiry && w.residual == 20736000000000000 - (clocks[i] * 1000000000 + ns);
        }
        law(k, want, rc == 0, post); k += 1;
    } } }
    let max = 9223372036854775807;
    let sec = [9223372037, 9223372037, 9223372037, -9223372036, -9223372036, -9223372036, 253402300799, -62135596800];
    let sub = [145224192, 145224193, 145224194, 854775807, 854775808, 854775809, 0, 999999999];
    let bounds = [max, max, max - 1, -max, -max - 1, -max - 1, max, -max - 1];
    for i in sec.len {
        var w = time_relative::Window { .. };
        let rc = time_relative::certificate_window(-62135596800, sec[i], 0, sub[i], w);
        law(k, true, rc == 0, w.residual == bounds[i]); k += 1;
    }
}
