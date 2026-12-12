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
}
