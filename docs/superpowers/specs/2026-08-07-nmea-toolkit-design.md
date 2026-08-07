# MoonBit NMEA 0183 GNSS Toolkit Design

## Identity And Release Coordinates

- Participant: 赵梓童
- GitHub account: `jiujitong`
- Repository: `https://github.com/jiujitong/moonbit-nmea-toolkit`
- Mooncakes module: `jiujitong/nmea-toolkit`
- Initial version: `0.1.0`
- Project license: Apache-2.0

The repository and Mooncakes package do not exist yet. These coordinates are
reserved by design and must be verified under the participant account before
publication. Git author email is not known and must not be invented.

## Goal

Build a pure-MoonBit, deterministic library for parsing caller-provided NMEA
0183 text or byte chunks, validating standard navigation sentences, assembling
related records, deriving auditable fixes and track-quality evidence, and
emitting stable reports. The library targets offline processing, protocol tests,
GNSS log inspection, edge-data normalization, and teaching.

## Version 0.1.0 Scope

### Sentence framing and validation

- Bounded streaming decoder for fragmented and multiple CR/LF-delimited inputs.
- Configurable maximum sentence and buffer lengths.
- ASCII envelope, `$`/`!` prefix, talker/formatter, comma fields, `*HH`
  checksum, and trailing line-ending validation.
- Strict and lenient policies for absent checksums, unknown sentence types, and
  empty fields. Lenient mode preserves diagnostics rather than silently fixing
  data.
- Canonical sentence encoding with a recomputed checksum.

### Typed sentence records

- GGA: fix time, position, quality, satellites, HDOP, altitude and geoid data.
- RMC: status, position, speed, course, UTC date and magnetic variation.
- GSA: selection/fix mode, satellite identifiers and PDOP/HDOP/VDOP.
- GSV: multipart satellite-in-view records with optional signal identifier.
- VTG: true/magnetic course and speed in knots/kilometres per hour.
- ZDA: UTC date/time and local-zone fields.
- GLL: position, UTC time, status and mode.
- Unknown standard/proprietary sentences are represented as raw validated
  records; version 0.1.0 does not claim typed proprietary sentence support.

### Normalized values

- Validated latitude/longitude conversion from degrees/minutes plus hemisphere.
- Bounded UTC time, calendar date, decimal, integer, enum and optional-field
  parsing with source field indexes in errors.
- Exact decimal values use a sign, integer coefficient and scale instead of
  binary floating point for protocol evidence. Derived geographic calculations
  use `Double` and are documented as estimates.

### Assembly and fix fusion

- Multipart GSV assembly keyed by talker and signal identifier, with duplicate,
  missing, inconsistent-count and interrupted-series diagnostics.
- Deterministic grouping of GGA/RMC/VTG records by exact UTC time.
- Fused fix evidence records which source sentence supplied position, altitude,
  speed, course, quality and date. Conflicting values remain diagnostics; no
  hidden averaging or nearest-time inference is performed.

### Track analysis

- Immutable track construction from valid fused fixes or explicit track points.
- Haversine distance, initial bearing, segment duration, derived speed, bounding
  box and aggregate distance/duration.
- Configurable diagnostics for non-monotonic time, excessive gaps, impossible
  coordinate jumps, excessive derived speed, reported/derived speed mismatch,
  invalid/no-fix status and low satellite/fix quality.
- Stable filtering by time, bounding box, fix quality and diagnostic severity.

### Reports and batch workflows

- Per-sentence parse result preserving successes and failures.
- Batch summary counts by sentence type, talker, checksum status and error code.
- Stable text and JSON reports for raw parsing, GSV assemblies, fused fixes and
  track analysis. JSON field order is deterministic.
- Integrity validators check source coverage, checksum evidence, GSV sequence
  coverage, fused provenance and track aggregate consistency without rerunning
  hidden I/O.

## Architecture

The implementation is split into focused package modules:

1. `types.mbt` owns public enums, source spans, decimal values and typed errors.
2. `checksum.mbt`, `framing.mbt` and `stream.mbt` own bounded wire processing.
3. `fields.mbt`, `coordinate.mbt` and `datetime.mbt` own reusable validated
   field parsers.
4. `gga.mbt`, `rmc.mbt`, `gsa.mbt`, `gsv.mbt`, `vtg.mbt`, `zda.mbt` and
   `gll.mbt` own sentence-specific records and parsing.
5. `sentence.mbt` dispatches validated frames to the typed `NmeaRecord` enum.
6. `gsv_assembler.mbt` and `fix_fusion.mbt` own cross-record state machines.
7. `geo.mbt`, `track.mbt` and `track_quality.mbt` own derived calculations and
   diagnostics.
8. `batch.mbt`, `integrity.mbt` and `report.mbt` own reproducible workflows and
   evidence.

No module opens a serial port, file, socket or browser API. This keeps the core
portable across MoonBit targets and makes all acceptance tests deterministic.

## Error And Evidence Model

Errors are typed by layer: framing, checksum, field, coordinate/date/time,
sentence semantics, stream limits, GSV assembly, fusion and track validation.
Every parse error records the sentence offset or field index where possible.
Batch APIs never replace a failed item with a default record. Diagnostics have
stable codes, severity, message and source reference so reports and tests can
assert behavior without matching unstable prose.

## Verification Design

- Unit tests cover every supported sentence type, valid optional forms,
  checksum vectors, boundaries and malformed fields.
- Streaming tests split every fixture at every byte boundary, combine multiple
  records, exercise CR/LF variants, and verify length limits and recovery.
- GSV tests cover complete, duplicate, missing, reordered, interrupted and
  conflicting multipart sequences.
- Fusion tests prove exact timestamp grouping, provenance and conflict behavior.
- Track tests use fixed geographic/time fixtures for distance, bearing, speed,
  gaps, jumps, filtering and aggregate integrity.
- Round-trip tests require canonical encode -> parse equivalence for supported
  records.
- At least five executable examples cover parsing, streaming, GSV assembly,
  fix fusion, and track-quality reports.
- CI runs `moon fmt --check`, `moon info`, `moon check --deny-warn`, `moon build`,
  `moon test`, all examples, and a cross-platform source/license audit.

## Accuracy Boundaries

Version 0.1.0 does not provide serial/network/file I/O, a GNSS device driver,
map rendering, geocoding, map projections, differential correction, receiver
measurement correction, proprietary sentence decoding, or measured real-world
positioning guarantees. It parses and analyses caller-provided NMEA evidence.

The application must not call the project a complete GNSS stack. Generated
interfaces, tests, examples and documentation are excluded from substantive
production source counts. Target substantive hand-written production scope is
4,500-6,000 MoonBit lines, reached through the implemented modules above rather
than padding.

## Acceptance Deliverables

- Public GitHub repository with natural implementation commits.
- README with installation, capability matrix, limitations and exact examples.
- Apache-2.0 license, notices, development report and protocol references.
- At least five runnable examples and comprehensive automated tests.
- Green CI on the exact release commit.
- Formal `jiujitong/nmea-toolkit@0.1.0` Mooncakes release and clean external
  consumer verification.
- One-page Markdown application whose claims match the release public API.
