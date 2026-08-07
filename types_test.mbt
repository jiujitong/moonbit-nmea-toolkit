///|
test "diagnostic evidence preserves severity code message and source" {
  let source = SourceRef::field(2, 4, byte_offset=Some(17))
  let diagnostic = Diagnostic::new(
    FramingMissingStart,
    Error,
    "sentence must start with $ or !",
    source,
  )
  assert_eq(diagnostic.code(), "framing.missing_start")
  assert_eq(diagnostic.severity(), Error)
  assert_eq(diagnostic.message(), "sentence must start with $ or !")
  assert_eq(diagnostic.source(), source)
  assert_eq(diagnostic.source().record_index(), 2)
  assert_eq(diagnostic.source().field_index(), Some(4))
  assert_eq(diagnostic.source().byte_offset(), Some(17))
}

///|
test "public evidence types compare structurally" {
  assert_eq(Severity::Warning, Warning)
  assert_eq(ParsePolicy::Strict, Strict)
  assert_eq(ChecksumStatus::MissingChecksum, MissingChecksum)
  assert_eq(SourceRef::sentence(0), SourceRef::sentence(0))
  assert_eq(
    Diagnostic::new(
      FieldInvalidInteger,
      Warning,
      "bad integer",
      SourceRef::field(1, 3),
    ),
    Diagnostic::new(
      FieldInvalidInteger,
      Warning,
      "bad integer",
      SourceRef::field(1, 3),
    ),
  )
}

///|
test "nmea errors and result records retain diagnostics without default records" {
  let diagnostic = Diagnostic::new(
    ChecksumMismatch,
    Error,
    "checksum does not match payload",
    SourceRef::byte(5, 12),
  )
  let error = NmeaError::from_diagnostic(diagnostic)
  assert_eq(error.code(), "checksum.mismatch")
  assert_eq(error.severity(), Error)
  assert_eq(error.diagnostic(), diagnostic)

  let success : SentenceResult[String] = SentenceResult::ok(
    7,
    "GGA",
    PresentValid,
  )
  assert_eq(success.record_index(), 7)
  assert_eq(success.formatter(), Some("GGA"))
  assert_eq(success.checksum_status(), PresentValid)
  assert_eq(success.error(), None)

  let failure : SentenceResult[String] = SentenceResult::err(
    8,
    MissingChecksum,
    error,
  )
  assert_eq(failure.record_index(), 8)
  assert_eq(failure.formatter(), None)
  assert_eq(failure.checksum_status(), MissingChecksum)
  assert_eq(failure.error(), Some(error))
}
