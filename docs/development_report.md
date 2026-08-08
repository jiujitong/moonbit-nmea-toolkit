# Development Report

## Objective

The project provides a portable MoonBit foundation for validating NMEA 0183 navigation evidence and deriving reproducible GNSS track diagnostics. The implementation is original MoonBit code based on public protocol descriptions and test vectors.

## Architecture

The protocol layer validates bounded frames, checks XOR checksums and parses exact decimal, coordinate, date and time values. Seven sentence codecs convert validated frames into typed records and canonical output. Unknown validated records remain raw evidence.

The analysis layer contains independent deterministic state machines for byte-stream framing, multipart GSV assembly and exact-time GGA/RMC/VTG fusion. Geographic functions feed immutable track points and segments. Quality, batch, integrity and report modules operate only on supplied values and preserve source indexes.

## Engineering Controls

- Behavior-first tests cover valid vectors, malformed fields, limits, recovery, round trips and conflicting evidence.
- Streaming tests split a sentence at every byte boundary.
- Fusion never performs nearest-time or date inference.
- Geographic fixtures use documented tolerances and a mean Earth radius of 6,371,008.8 metres.
- JSON reports use the MoonBit standard JSON serializer.
- Five executable examples check their own result before printing.
- CI runs formatting, interface generation, strict checking, build, all tests, all examples and source/license auditing.

## Verified Scope

The release implements typed GGA, RMC, GSA, GSV, VTG, ZDA and GLL codecs; bounded streaming; GSV assembly; fusion with provenance; geographic calculations; tracks; quality filtering; ordered batch summaries; integrity checks; and deterministic reports.

The library does not claim hardware or transport I/O, proprietary sentence semantics, correction services, mapping, geocoding or measured positioning accuracy.
