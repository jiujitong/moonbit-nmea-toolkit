# MoonBit NMEA Toolkit

`jiujitong/nmea-toolkit` is a pure MoonBit library for validating caller-provided NMEA 0183 sentences and deriving auditable GNSS evidence. It keeps protocol parsing, multipart assembly, exact-time fusion, track calculations and quality reporting deterministic and independent of device or network I/O.

## Install

For the `0.1.0` Mooncakes release:

```powershell
moon add jiujitong/nmea-toolkit@0.1.0
```

Import the package in `moon.pkg`:

```moonbit
import {
  "jiujitong/nmea-toolkit" @nmea,
}
```

For a source checkout, run:

```powershell
moon check --deny-warn
moon build
moon test
```

## Capability Matrix

| Area | Implemented in 0.1.0 |
| --- | --- |
| Framing | `$` and `!` prefixes, XOR checksum, strict or lenient missing-checksum policy, explicit limits |
| Typed sentences | GGA, RMC, GSA, GSV, VTG, ZDA and GLL |
| Unknown sentences | Validated identifier and fields preserved as `RawRecord` |
| Encoding | Canonical encoding with recomputed uppercase checksum |
| Streaming | Fragmented input, multiple records, CRLF/LF/CR, bounded recovery and final unterminated record |
| GSV | Multipart assembly keyed by talker and signal identifier with source indexes |
| Fusion | GGA/RMC/VTG exact-time grouping with explicit date context and field provenance |
| Geography | Haversine distance, initial bearing and positive-duration speed |
| Tracks | Points, segments, bounds, distance and duration aggregates |
| Quality | No-fix, low satellites/quality, time, gap, jump and speed findings plus stable filters |
| Evidence | Ordered batch summaries, integrity checks, text reports and JSON reports |

## Parse A Sentence

```moonbit
let record = @nmea.parse_sentence(
  "$GPGGA,123519,4807.038,N,01131.000,E,1,08,0.9,545.4,M,46.9,M,,*47\r\n",
).unwrap()
guard record is @nmea.GgaRecordValue(gga) else { abort("expected GGA") }
println(gga.satellites())
```

Run the checked example:

```powershell
moon run examples/parse
```

## Stream And Analyse

`StreamDecoder::push` accepts `Bytes` and returns one indexed result for each completed nonblank record. `finish` handles a final unterminated record once. A record that exceeds `StreamLimits` produces `stream.limit_exceeded`; bytes are discarded to the next line ending and decoding then resumes.

```powershell
moon run examples/stream
moon run examples/gsv
moon run examples/fusion
moon run examples/track
```

The examples assert their expected result before printing. They cover byte fragmentation, interleaved evidence, GSV fragment counts, fusion provenance and track-quality JSON.

## Fusion Rules

RMC contains a date, while GGA and VTG do not. `FixFusion` combines records only when their UTC time and optional date keys are exactly equal. A caller that wants GGA or VTG joined to a dated RMC must provide that date explicitly. Undated evidence remains separate; the library does not infer a nearest date or time. Conflicting position, speed or course values are reported as `fusion.conflict` and are not averaged.

## Quality And Reports

`QualityThresholds` validates gap, distance, speed, mismatch, satellite and quality limits. `analyze_track_quality` returns stable typed findings linked to point or segment indexes. `filter_track` preserves order and rebuilds segments from retained points.

JSON is constructed with MoonBit's standard JSON API. Use `validate_batch_integrity`, `validate_gsv_integrity`, `validate_fused_fix_integrity` and `validate_track_integrity` to check supplied evidence before rendering it.

## Scope

Version `0.1.0` analyses caller-provided NMEA evidence. It does not open serial ports, files, TCP or WebSocket connections; it does not implement a GNSS device driver, map renderer, geocoder, map projection, differential correction, proprietary sentence decoder or a positioning-accuracy guarantee. Unsupported validated sentences remain `RawRecord` rather than being assigned invented semantics.

## Protocol References

- [NMEA OneNet overview](https://www.nmea.org/nmea-onenet.html)
- [gpsd NMEA sentence reference](https://gpsd.gitlab.io/gpsd/NMEA.html)
- [Trimble NMEA output messages](https://receiverhelp.trimble.com/alloy-gnss/en-us/NMEA-0183messages_MessageOverview.html)

The implementation was written for MoonBit from public protocol descriptions and interoperability vectors. It is not a source-code port of another NMEA library.

## License

Apache-2.0. See `LICENSE` and `NOTICE`.
