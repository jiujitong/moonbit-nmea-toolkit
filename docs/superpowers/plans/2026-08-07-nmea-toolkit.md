# MoonBit NMEA 0183 GNSS Toolkit Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build and release a pure-MoonBit NMEA 0183 codec, assembly, fix-fusion and track-quality library whose repository, application, tests, examples and Mooncakes package make the same verifiable claims.

**Architecture:** A portable protocol core validates bounded caller-provided input and produces typed records. Separate deterministic state machines assemble multipart GSV evidence and fuse same-time navigation records; track modules then derive geographic metrics and diagnostics without hidden I/O. Batch, integrity and report modules expose reproducible evidence for examples and acceptance.

**Tech Stack:** MoonBit `0.1.20260713`, Moon standard library, MoonBit black-box and white-box tests, GitHub Actions, Apache-2.0, Mooncakes.

---

## File Map

- `types.mbt`: stable public enums, source references, diagnostics and result containers.
- `decimal.mbt`: exact protocol decimal representation and conversion.
- `checksum.mbt`: NMEA XOR checksum parsing, rendering and verification.
- `framing.mbt`: bounded sentence envelope parser and canonical frame encoder.
- `fields.mbt`: indexed integer, enum and optional-field parsing.
- `coordinate.mbt`: latitude/longitude parsing and canonical wire rendering.
- `datetime.mbt`: UTC time/date parsing, ordering and duration helpers.
- `gga.mbt`, `rmc.mbt`, `gsa.mbt`, `gsv.mbt`, `vtg.mbt`, `zda.mbt`, `gll.mbt`: typed sentence codecs.
- `sentence.mbt`: record enum, validated dispatch and canonical encoding.
- `stream.mbt`: bounded incremental record decoder.
- `gsv_assembler.mbt`: multipart GSV sequence state machine.
- `fix_fusion.mbt`: exact-time GGA/RMC/VTG fusion with provenance.
- `geo.mbt`: Haversine distance, initial bearing and speed calculations.
- `track.mbt`: immutable points, segments, bounds and aggregates.
- `track_quality.mbt`: threshold-based diagnostics and stable filtering.
- `batch.mbt`: per-input results and deterministic summary counts.
- `integrity.mbt`: source, assembly, fusion and aggregate consistency checks.
- `report.mbt`: stable text and JSON evidence renderers.
- `examples/*/main.mbt`: five executable usage examples.
- `*_test.mbt`: focused black-box tests next to each implementation unit.

## Commit And Evidence Rules

- Every feature task starts with a failing behavior test and ends with `moon fmt`, `moon info`, `moon check --deny-warn`, `moon build`, and `moon test` passing.
- Commit only the files belonging to that engineering unit. Documentation updates accompany the feature they describe; README/CI-only churn is forbidden.
- Generated `pkg.generated.mbti`, tests, examples, docs and fixtures do not count toward the 4,500-6,000 substantive production-line target.
- No commit is backdated. Git author name and email must be configured from participant-provided identity before the first commit.
- GitHub publication and Mooncakes publication are separate explicit user-authorized actions.

### Task 1: Repository Foundation And Public Error Model

**Files:**
- Create: `work/moonbit-nmea-toolkit/moon.mod`
- Create: `work/moonbit-nmea-toolkit/moon.pkg`
- Create: `work/moonbit-nmea-toolkit/types.mbt`
- Create: `work/moonbit-nmea-toolkit/types_test.mbt`
- Copy: `designs/2026-08-07-jiujitong-nmea-toolkit-design.md` to `work/moonbit-nmea-toolkit/docs/superpowers/specs/2026-08-07-nmea-toolkit-design.md`
- Copy: this plan to `work/moonbit-nmea-toolkit/docs/superpowers/plans/2026-08-07-nmea-toolkit.md`

- [ ] Configure `git config user.name "赵梓童"` and the participant-provided email; verify with `git config --get-regexp '^user\.'`.
- [ ] Initialize `jiujitong/nmea-toolkit` version `0.1.0` with Apache-2.0 metadata and no dependencies.
- [ ] Write failing tests proving diagnostic codes and source references compare structurally and preserve severity.
- [ ] Define `Severity`, `SourceRef`, `Diagnostic`, `NmeaErrorCode`, `ChecksumStatus`, `ParsePolicy` and generic batch result records with derived equality and display where appropriate.
- [ ] Run the full verification command set and commit `feat: establish typed NMEA diagnostics`.

Expected public shape:

```moonbit
pub(all) enum Severity { Info; Warning; Error }
pub(all) struct SourceRef { record_index : Int; field_index : Int?; byte_offset : Int? }
pub(all) struct Diagnostic { code : String; severity : Severity; message : String; source : SourceRef }
pub(all) enum ParsePolicy { Strict; Lenient }
```

### Task 2: Exact Decimal Evidence

**Files:** Create `decimal.mbt`, `decimal_test.mbt`; modify `types.mbt` only if an error variant is required.

- [ ] Add failing tests for `0`, signed values, leading/trailing fractional zeroes, invalid characters, excessive scale, exact comparison and canonical rendering.
- [ ] Implement normalized `ExactDecimal { coefficient : Int64; scale : Int; negative_zero : Bool }`, bounded parsing, exact comparison and `to_double()`.
- [ ] Ensure rendering preserves requested protocol precision while normalized comparison treats `1.0` and `1.00` as equal.
- [ ] Run full verification and commit `feat: add exact protocol decimal values`.

```moonbit
pub fn ExactDecimal::parse(text : String, max_scale~ : Int = 9) -> Result[ExactDecimal, NmeaError]
pub fn ExactDecimal::to_string(self : ExactDecimal) -> String
pub fn ExactDecimal::to_double(self : ExactDecimal) -> Double
```

### Task 3: Checksum And Sentence Envelope

**Files:** Create `checksum.mbt`, `checksum_test.mbt`, `framing.mbt`, `framing_test.mbt`.

- [ ] Add failing standard-vector tests for XOR checksum, lowercase input hex, malformed hex, missing checksum, wrong checksum, `$` and `!` prefixes, CR/LF endings and maximum lengths.
- [ ] Implement ASCII XOR over bytes between prefix and `*`, two-digit uppercase rendering and typed checksum evidence.
- [ ] Implement `parse_frame` with explicit `FrameLimits` and strict/lenient missing-checksum behavior; never silently accept a mismatched checksum.
- [ ] Implement canonical frame encoding that recomputes checksum and emits `\r\n` only when requested.
- [ ] Run full verification and commit `feat: validate bounded NMEA sentence frames`.

```moonbit
pub(all) struct FrameLimits { max_sentence_bytes : Int; max_fields : Int; max_field_bytes : Int }
pub(all) struct NmeaFrame { prefix : Char; talker : String; formatter : String; fields : Array[String]; checksum : ChecksumEvidence }
pub fn parse_frame(input : String, policy~ : ParsePolicy = Strict, limits~ : FrameLimits = FrameLimits::standard()) -> Result[NmeaFrame, NmeaError]
```

### Task 4: Indexed Field Parsing

**Files:** Create `fields.mbt`, `fields_test.mbt`.

- [ ] Add failing tests for required/optional strings, bounded integers, enumerated one-character fields, empty values and source field indexes.
- [ ] Implement a `FieldCursor` over immutable frame fields with non-consuming indexed lookup and typed errors.
- [ ] Add helpers for exact decimals, ranges, optional values and extra-field rejection.
- [ ] Run full verification and commit `feat: add indexed NMEA field validation`.

### Task 5: Coordinate Normalization

**Files:** Create `coordinate.mbt`, `coordinate_test.mbt`.

- [ ] Add failing tests for equator, poles, antimeridian, north/south/east/west, invalid minutes, invalid hemisphere, degree-width mismatch and negative-zero rendering.
- [ ] Implement exact degree-minute evidence plus normalized signed decimal degrees.
- [ ] Add latitude/longitude-specific range checks and canonical wire rendering (`ddmm.mmmm` / `dddmm.mmmm`).
- [ ] Run full verification and commit `feat: normalize NMEA coordinates`.

```moonbit
pub(all) struct Coordinate { axis : CoordinateAxis; degrees : Double; wire : ExactDecimal; hemisphere : Char }
pub fn parse_latitude(value : String, hemisphere : String, source : SourceRef) -> Result[Coordinate, NmeaError]
pub fn parse_longitude(value : String, hemisphere : String, source : SourceRef) -> Result[Coordinate, NmeaError]
```

### Task 6: UTC Date And Time Values

**Files:** Create `datetime.mbt`, `datetime_test.mbt`.

- [ ] Add failing tests for midnight, fractional seconds, leap days, invalid month/day/hour/minute/second, RMC two-digit year pivot and ZDA four-digit year.
- [ ] Implement `UtcTime`, `UtcDate` and `UtcDateTime` with calendar validation, deterministic ordering and millisecond duration difference.
- [ ] Document and test the RMC year mapping `00..79 -> 2000..2079`, `80..99 -> 1980..1999`.
- [ ] Run full verification and commit `feat: add validated NMEA date and time values`.

### Task 7: GGA Codec

**Files:** Create `gga.mbt`, `gga_test.mbt`.

- [ ] Add failing tests using valid GPS and multi-constellation talkers, no-fix records, optional geoid/DGPS fields, bad quality, bad satellite count and wrong field count.
- [ ] Implement typed GGA parsing from a validated frame, semantic checks and canonical field encoding.
- [ ] Preserve absence separately from zero for optional altitude, geoid and DGPS values.
- [ ] Add round-trip tests and commit `feat: add typed GGA codec` after full verification.

### Task 8: RMC Codec

**Files:** Create `rmc.mbt`, `rmc_test.mbt`.

- [ ] Add failing tests for active/void status, optional mode, date, speed/course, magnetic variation directions and malformed coordinates.
- [ ] Implement typed RMC parsing and encoding without treating `V` status as a valid navigation fix.
- [ ] Add round-trip and known-vector tests.
- [ ] Run full verification and commit `feat: add typed RMC codec`.

### Task 9: GSA And GSV Codecs

**Files:** Create `gsa.mbt`, `gsa_test.mbt`, `gsv.mbt`, `gsv_test.mbt`.

- [ ] Add failing GSA tests for manual/automatic selection, 1D/2D/3D mode, sparse PRN slots and DOP values.
- [ ] Add failing GSV tests for one/multipart records, partial final satellite groups, optional signal ID and inconsistent satellite counts.
- [ ] Implement typed codecs with explicit satellite observations and no assumption that satellite identifiers fit a single constellation.
- [ ] Add canonical round trips, run full verification and commit `feat: add typed GSA and GSV codecs`.

### Task 10: VTG, ZDA And GLL Codecs

**Files:** Create `vtg.mbt`, `vtg_test.mbt`, `zda.mbt`, `zda_test.mbt`, `gll.mbt`, `gll_test.mbt`.

- [ ] Add failing tests for optional VTG courses/speeds, ZDA zone bounds and GLL active/void status with optional mode.
- [ ] Implement all three typed codecs with unit markers and field counts validated explicitly.
- [ ] Add canonical round-trip tests for every accepted optional form.
- [ ] Run full verification and commit `feat: add VTG ZDA and GLL codecs`.

### Task 11: Typed Dispatch And Canonical Encoding

**Files:** Create `sentence.mbt`, `sentence_test.mbt`; modify sentence codec files only to expose internal conversion helpers.

- [ ] Add failing dispatch tests for all seven supported formatters, unknown standard records, proprietary records and malformed formatter identifiers.
- [ ] Define `NmeaRecord` variants for typed records and `RawRecord` with validated original fields and checksum evidence.
- [ ] Implement `parse_sentence`, `encode_record` and supported-formatter introspection.
- [ ] Verify parse-encode-parse structural equivalence, run full verification and commit `feat: dispatch and encode NMEA records`.

### Task 12: Bounded Streaming Decoder

**Files:** Create `stream.mbt`, `stream_test.mbt`.

- [ ] For representative fixtures, generate tests that split input at every byte boundary and assert identical results to unsplit parsing.
- [ ] Add failing tests for multiple records per chunk, CRLF/LF/CR endings, blank lines, overlong records, bounded buffer recovery and final unterminated records.
- [ ] Implement a mutable decoder whose `push` returns completed per-record results and whose `finish` deterministically handles remaining bytes.
- [ ] Verify retained buffer never exceeds configured limits, run full verification and commit `feat: add bounded streaming NMEA decoder`.

```moonbit
pub struct StreamDecoder
pub fn StreamDecoder::new(policy~ : ParsePolicy = Strict, limits~ : StreamLimits = StreamLimits::standard()) -> StreamDecoder
pub fn StreamDecoder::push(self : StreamDecoder, chunk : Bytes) -> Array[SentenceResult]
pub fn StreamDecoder::finish(self : StreamDecoder) -> Array[SentenceResult]
```

### Task 13: Multipart GSV Assembly

**Files:** Create `gsv_assembler.mbt`, `gsv_assembler_test.mbt`.

- [ ] Add failing tests for complete sequences, missing/reordered/duplicate fragments, changed total count, interleaved talkers/signals and interrupted series.
- [ ] Implement state keyed by talker plus optional signal ID; emit immutable completed assemblies and typed diagnostics.
- [ ] Preserve all source record indexes and verify announced satellite counts against assembled observations.
- [ ] Run full verification and commit `feat: assemble multipart GSV evidence`.

### Task 14: Exact-Time Fix Fusion

**Files:** Create `fix_fusion.mbt`, `fix_fusion_test.mbt`.

- [ ] Add failing tests for GGA-only, RMC-only, combined GGA/RMC/VTG, conflicts, no-fix status, missing dates and same time on different dates.
- [ ] Implement exact UTC-time grouping and field-level provenance; use date evidence only when present and never nearest-time inference.
- [ ] Emit conflict diagnostics instead of averaging position, speed or course.
- [ ] Run full verification and commit `feat: fuse navigation records with provenance`.

### Task 15: Geographic Calculations

**Files:** Create `geo.mbt`, `geo_test.mbt`.

- [ ] Add fixed-fixture tests for zero distance, equator movement, antimeridian crossing, initial bearing normalization and elapsed-time speed.
- [ ] Implement Haversine distance using a documented mean Earth radius, initial bearing in `[0, 360)`, and speed only for positive duration.
- [ ] Define finite-value and coordinate guards; compare approximate results with explicit tolerances.
- [ ] Run full verification and commit `feat: add deterministic geographic metrics`.

### Task 16: Track Model And Aggregates

**Files:** Create `track.mbt`, `track_test.mbt`.

- [ ] Add failing tests for empty/single/multiple-point tracks, segment creation, total distance/duration, bounds and source provenance.
- [ ] Implement immutable `TrackPoint`, `TrackSegment`, `BoundingBox` and `TrackSummary` values built from fused fixes or explicit points.
- [ ] Reject non-finite explicit points and preserve non-monotonic time as evidence for quality diagnostics rather than reordering input.
- [ ] Run full verification and commit `feat: build auditable GNSS tracks`.

### Task 17: Track Quality And Filtering

**Files:** Create `track_quality.mbt`, `track_quality_test.mbt`.

- [ ] Add failing tests for non-monotonic time, long gap, coordinate jump, excessive derived speed, reported/derived mismatch, no-fix, low satellites and low quality.
- [ ] Implement validated `QualityThresholds`, stable diagnostic ordering and source-linked segment/point findings.
- [ ] Implement stable filters by inclusive time, bounding box, minimum fix quality and maximum diagnostic severity without mutating source tracks.
- [ ] Run full verification and commit `feat: diagnose and filter track quality`.

### Task 18: Batch Parsing And Summaries

**Files:** Create `batch.mbt`, `batch_test.mbt`.

- [ ] Add failing mixed-input tests proving successful records and failures retain original order and indexes.
- [ ] Implement counts by formatter, talker, checksum status and stable error code; totals must reconcile exactly.
- [ ] Add helpers for arrays of strings and already framed records only; do not add file/network I/O.
- [ ] Run full verification and commit `feat: add reproducible NMEA batch analysis`.

### Task 19: Integrity Validation And Reports

**Files:** Create `integrity.mbt`, `integrity_test.mbt`, `report.mbt`, `report_test.mbt`.

- [ ] Add failing integrity tests for mismatched totals, missing provenance, incomplete GSV coverage and inconsistent track aggregates.
- [ ] Implement validators that inspect supplied evidence without reparsing input or opening external resources.
- [ ] Add text and JSON golden tests for parse batches, GSV assemblies, fused fixes and track-quality reports; assert deterministic key and item order plus JSON escaping.
- [ ] Run full verification and commit `feat: render and validate NMEA evidence reports`.

### Task 20: Executable Examples And Consumer Surface

**Files:** Create `examples/parse/main.mbt`, `examples/stream/main.mbt`, `examples/gsv/main.mbt`, `examples/fusion/main.mbt`, `examples/track/main.mbt` and each package manifest.

- [ ] Create five examples using embedded public protocol fixtures and only the published package API.
- [ ] Add deterministic expected-output assertions or checked snapshots so examples are acceptance tests rather than decorative snippets.
- [ ] Run each with `moon run examples/<name>` and then the full verification set.
- [ ] Commit `feat: add runnable NMEA workflow examples`.

### Task 21: Documentation, License And CI

**Files:** Create `README.md`, `README.mbt.md`, `LICENSE`, `NOTICE`, `CHANGELOG.md`, `CONTRIBUTING.md`, `docs/development_report.md`, `.github/workflows/ci.yml`, `.gitignore`; update `moon.mod` metadata.

- [ ] Write a capability matrix listing exactly GGA/RMC/GSA/GSV/VTG/ZDA/GLL, streaming, assembly, fusion, track diagnostics and reports.
- [ ] Include installation, five reproducible examples, API boundaries and honest limitations; do not use “all NMEA messages”, “complete GNSS stack”, hardware accuracy or I/O claims.
- [ ] Cite NMEA public references and disclose that behavior was independently implemented rather than copied from another source project.
- [ ] Configure CI for format, info generation, deny-warn check, build, tests, examples, source-count evidence and license checks on Windows-safe commands.
- [ ] Run the CI commands locally and commit `docs: complete acceptance documentation and CI`.

### Task 22: Acceptance Audit And Application

**Files:** Create `docs/acceptance_matrix.md`; update code/tests/docs only for findings; create the one-page application outside the repository unless the user requests otherwise.

- [ ] Map every public README/application claim to exported symbols, tests and an executable example; remove or implement every unmatched claim.
- [ ] Count substantive non-test MoonBit source, excluding generated interfaces and examples, and require 4,500-6,000 lines with no padding.
- [ ] Scan for `TODO`, `TBD`, `stub`, `fake`, `MVP`, dead public APIs, ignored test failures, unverifiable superlatives and missing license attribution.
- [ ] Run `moon clean`, restore dependencies, then format/info/check/build/test/examples from a clean tree; require `git status --short` empty.
- [ ] Commit any real audit fixes by engineering subject, not as cosmetic commit inflation.
- [ ] Draft the one-page Markdown application with current foundation, planned/new content, technical route, functions, tests and docs matching the exact audited release.

### Task 23: GitHub, CI, Mooncakes And External Consumer Verification

**Files:** No source changes unless external verification exposes a real defect.

- [ ] With explicit user authorization, authenticate as `jiujitong`, create public `moonbit-nmea-toolkit`, verify remote ownership and push `main`.
- [ ] Confirm GitHub Actions is green on the exact commit; inspect logs rather than relying on a badge.
- [ ] Run `moon publish --dry-run` and inspect package contents for source, README, license and generated interface.
- [ ] With separate explicit user authorization, publish `jiujitong/nmea-toolkit@0.1.0`.
- [ ] Create a clean external consumer outside the repository, add the released Mooncakes dependency, import public APIs, run a parse/fusion/track example and verify output.
- [ ] Record final GitHub URL, commit hash, CI run, Mooncakes URL/version, test count, source count and consumer command in the progress record.

## Final Release Gate

The project is not called complete until all of these are simultaneously true:

1. Public repository ownership and author identity are correct.
2. At least five and preferably 18-25 natural implementation commits are visible; documentation/CI churn is not used as development evidence.
3. The clean release commit passes format, info, deny-warn check, build, all tests and all five examples.
4. Substantive hand-written production MoonBit is within the contest's 4k-10k reference range.
5. README, application, generated interface, examples and tests agree on every claimed capability and limitation.
6. Apache-2.0 license and protocol/source references are present.
7. GitHub Actions is green on the release commit.
8. `jiujitong/nmea-toolkit@0.1.0` is publicly installable and a clean consumer succeeds.

