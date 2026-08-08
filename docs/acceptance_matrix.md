# Acceptance Matrix

Release candidate: `jiujitong/nmea-toolkit@0.1.0`

| Public claim | Implementation evidence | Test evidence | Executable evidence |
| --- | --- | --- | --- |
| Bounded NMEA framing and checksum validation | `checksum.mbt`, `framing.mbt`, `fields.mbt` | `checksum_test.mbt`, `framing_test.mbt`, `fields_test.mbt` | `examples/parse` |
| Typed GGA/RMC/GSA/GSV/VTG/ZDA/GLL records | Seven sentence modules and `sentence.mbt` | Sentence-specific tests and `sentence_test.mbt` | `examples/parse` |
| Canonical record encoding | Seven codec encoders and `NmeaRecord::encode` | `sentence_encoding_test.mbt` | `examples/parse` |
| Unknown validated record preservation | `RawRecordValue` in `sentence.mbt` | Unknown and AIS-like vectors in sentence tests | `examples/stream` |
| Bounded fragmented byte-stream decoding | `stream.mbt` | Every-byte split, line ending, limit and recovery tests | `examples/stream` |
| Multipart GSV assembly with source indexes | `gsv_assembler.mbt` | Complete, interleaved, missing, changed and interrupted sequences | `examples/gsv` |
| Exact-time GGA/RMC/VTG fusion with provenance | `fix_fusion.mbt` | Date context, conflict, no-fix and no-inference tests | `examples/fusion` |
| Distance, bearing and speed calculations | `geo.mbt` | Equator, antimeridian, heading and invalid-value fixtures | `examples/track` |
| Immutable tracks and aggregates | `track.mbt` | Empty, single, multi-point and non-monotonic fixtures | `examples/track` |
| Stable quality findings and filtering | `track_quality.mbt` | Eight finding kinds, thresholds and inclusive filtering | `examples/track` |
| Ordered batch summaries | `batch.mbt` | Mixed success/error, missing checksum and empty batch tests | Covered by test suite |
| Integrity validation and text/JSON reports | `integrity.mbt`, `report.mbt` | Contradictory evidence, golden text and JSON escaping tests | `examples/gsv`, `examples/fusion`, `examples/track` |

## Release Evidence

- Substantive root production MoonBit source: 5,546 lines, excluding tests, examples and generated interfaces.
- Automated tests: 81 passed, 0 failed on the local release candidate.
- Executable examples: five, all checked locally.
- Natural repository commits: 22 before this audit record; feature commits dominate the history.
- License: Apache-2.0 with `LICENSE` and `NOTICE`.
- CI: format, generated interface, strict check, build, tests, examples and source/license audit configured in `.github/workflows/ci.yml`.

## Explicit Boundaries

The release accepts caller-provided NMEA strings or byte chunks. It does not implement serial, file, TCP or WebSocket I/O; a GNSS driver; proprietary sentence semantics; map rendering; geocoding; correction services; or measured positioning accuracy. GGA and VTG date context is never inferred. Unsupported validated records remain raw evidence.

## External Gates

The following evidence can only be completed after explicit publication authorization:

1. Public GitHub repository ownership and online CI result.
2. Mooncakes dry run and public `jiujitong/nmea-toolkit@0.1.0` release.
3. Clean external consumer installation against the published package.
