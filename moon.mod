// Learn more about moon.mod configuration:
// https://docs.moonbitlang.com/en/latest/toolchain/moon/module.html
//
// To add a dependency, run this command in your terminal:
//   moon add moonbitlang/x
//
// Or manually declare it in `import`, for example:
// import {
//   "moonbitlang/x@0.4.6",
// }

name = "jiujitong/nmea-toolkit"

version = "0.1.0"

readme = "README.mbt.md"

repository = "https://github.com/jiujitong/moonbit-nmea-toolkit"

license = "Apache-2.0"

keywords = [ "nmea", "gnss", "gps", "parser", "diagnostics" ]

preferred_target = "wasm-gc"

description = "Typed NMEA 0183 parsing, diagnostics, and evidence toolkit"
