import std;
import time_relative from "..";
fn main() {
    var a = str(""); assert(time_relative::humanize(-1, 0, "en", a) == 0 && a[..] == "in 1 second");
    assert(time_relative::relative_diagnostic(time_relative::humanize(0, 253402300800, "en", a)) == "outside years 1-9999" && a[..] == "in 1 second");
    var b = str(""); assert(time_relative::humanize(951782400, 951696000, "zh", b) == 0 && b[..] == "1天前");
    assert(time_relative::humanize(0, 0, "xx", b) == 2 && b[..] == "1天前");
    var c = str(""); assert(time_relative::humanize(-1, 0, "en", c) == 0 && a[..] == c[..]);
    var d = str(""); assert(time_relative::humanize(-62135596800, 253402300799, "en", d) == 0 && d[..] == "in 521722 weeks");
    print("E2E OK");
}
