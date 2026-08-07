///|
test "batch parsing preserves mixed input order and reconciles totals" {
  let valid_gga = "$GPGGA,123519,4807.038,N,01131.000,E,1,08,0.9,545.4,M,46.9,M,,*47\r\n"
  let bad_checksum = "$GPTXT,bad*00\r\n"
  let unknown = NmeaFrame::new(33, "AI", "VDM", ["payload"]).encode()
  let invalid_gga = NmeaFrame::new(36, "GP", "GGA", ["123519"]).encode()
  let batch = parse_batch([valid_gga, bad_checksum, unknown, invalid_gga])
  let items = batch.items()
  assert_eq(items.length(), 4)
  for index = 0; index < items.length(); index = index + 1 {
    assert_eq(items[index].record_index(), index)
  }
  assert_true(items[0].value() is Some(GgaRecordValue(_)))
  assert_eq(items[1].error().unwrap().code(), "checksum.mismatch")
  assert_true(items[2].value() is Some(RawRecordValue(_)))
  assert_true(items[3].error() is Some(_))
  let summary = batch.summary()
  assert_eq(summary.total(), 4)
  assert_eq(summary.successes(), 2)
  assert_eq(summary.failures(), 2)
  assert_eq(summary.successes() + summary.failures(), summary.total())
  assert_eq(summary.formatter_count("GGA"), 1)
  assert_eq(summary.formatter_count("VDM"), 1)
  assert_eq(summary.talker_count("GP"), 1)
  assert_eq(summary.talker_count("AI"), 1)
  assert_eq(summary.checksum_count(PresentValid), 3)
  assert_eq(summary.checksum_count(PresentInvalid), 1)
  assert_eq(summary.error_count("checksum.mismatch"), 1)
  assert_eq(summary.error_count("field.missing"), 1)
}

///|
test "batch parsing honors lenient missing checksum policy" {
  let batch = parse_batch(["$GPTXT,plain\n"], policy=Lenient)
  assert_eq(batch.summary().successes(), 1)
  assert_eq(batch.summary().checksum_count(MissingChecksum), 1)
  assert_eq(batch.items()[0].value().unwrap().formatter(), "TXT")
}

///|
test "frame batch analysis does not reparse supplied frames" {
  let frames = [
    NmeaFrame::new(36, "GP", "TXT", ["one"]),
    NmeaFrame::new(33, "AI", "VDM", ["two"]),
  ]
  let batch = analyze_frame_batch(frames)
  assert_eq(batch.summary().total(), 2)
  assert_eq(batch.summary().successes(), 2)
  assert_eq(batch.summary().checksum_count(NotChecked), 2)
  assert_eq(batch.summary().formatter_entries()[0].key(), "TXT")
  assert_eq(batch.summary().formatter_entries()[1].key(), "VDM")
}

///|
test "empty batch produces empty reproducible evidence" {
  let batch = parse_batch([])
  assert_eq(batch.items(), [])
  assert_eq(batch.summary().total(), 0)
  assert_eq(batch.summary().formatter_entries(), [])
  assert_eq(batch.summary().error_entries(), [])
}
