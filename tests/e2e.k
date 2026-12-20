import std;
import time_relative from "..";
fn main() {
    var a = str(""); assert(time_relative::humanize(-1, 0, "en", a) == 0 && a[..] == "in 1 second");
    assert(time_relative::relative_diagnostic(time_relative::humanize(0, 253402300800, "en", a)) == "outside years 1-9999" && a[..] == "in 1 second");
    var b = str(""); assert(time_relative::humanize(951782400, 951696000, "zh", b) == 0 && b[..] == "1天前");
    assert(time_relative::humanize(0, 0, "xx", b) == 2 && b[..] == "1天前");
    var c = str(""); assert(time_relative::humanize(-1, 0, "en", c) == 0 && a[..] == c[..]);
    var d = str(""); assert(time_relative::humanize(-62135596800, 253402300799, "en", d) == 0 && d[..] == "in 521722 weeks");
    var w = time_relative::Window { .. };
    assert(time_relative::certificate_window(1, 2, 0, 999999999, w) == 0);
    assert(w.status == "NOT YET VALID" && w.expiry == 1 && w.residual == 1000000001);
    var text = str("");
    time_relative::rel_time(w.residual, "", "", text);
    assert(text[..] == "1 second");
    assert(time_relative::certificate_window(2, 1, 0, 0, w) == 3);
    assert(time_relative::certificate_window(-62135596801, 0, 0, 0, w) == 3);
    assert(time_relative::certificate_window(1, 253402300800, 1, 0, w) == 3);
    assert(time_relative::certificate_window(1, 2, 253402300800, 0, w) == 3);
    assert(w.status == "NOT YET VALID" && w.expiry == 1 && w.residual == 1000000001);
    assert(time_relative::certificate_window(0, 0, 0, 0, w) == 0 && w.status == "WARNING");
    assert(time_relative::certificate_window(0, 0, 0, 1, w) == 0 && w.status == "EXPIRED");
    var long_text = str("");
    time_relative::rel_time(-9223372036854775807 - 1, "ago", "from now", long_text);
    assert(long_text[..] == "a long while from now");
    assert(time_relative::certificate_window(0, 9223372037, 0, 100, w) == 0 && w.status == "OK");
    assert(time_relative::certificate_window(0, 9223372037, 0, 200000000, w) == 0 && w.status == "OK");
    print("E2E OK");
}
