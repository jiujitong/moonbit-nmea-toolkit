///|
test "record dispatcher selects all supported typed variants" {
  assert_true(
    parse_record(
      NmeaFrame::new(36, "GP", "GGA", ["123519", "", "", "", "", "0", "00"]),
    )
    is Ok(GgaRecordValue(_)),
  )
  assert_true(
    parse_record(
      NmeaFrame::new(36, "GP", "RMC", [
        "123519", "V", "", "", "", "", "", "", "230394",
      ]),
    )
    is Ok(RmcRecordValue(_)),
  )
  assert_true(
    parse_record(NmeaFrame::new(36, "GP", "GSA", ["A", "1"]))
    is Ok(GsaRecordValue(_)),
  )
  assert_true(
    parse_record(NmeaFrame::new(36, "GP", "GSV", ["1", "1", "00"]))
    is Ok(GsvRecordValue(_)),
  )
  assert_true(
    parse_record(
      NmeaFrame::new(36, "GP", "VTG", ["", "", "", "", "", "", "", ""]),
    )
    is Ok(VtgRecordValue(_)),
  )
  assert_true(
    parse_record(
      NmeaFrame::new(36, "GP", "ZDA", ["120000", "01", "01", "2026", "00", "00"]),
    )
    is Ok(ZdaRecordValue(_)),
  )
  assert_true(
    parse_record(
      NmeaFrame::new(36, "GP", "GLL", [
        "4916.45", "N", "12311.12", "W", "225444", "A",
      ]),
    )
    is Ok(GllRecordValue(_)),
  )
}

///|
test "record dispatcher preserves validated unknown sentences" {
  let record = parse_record(NmeaFrame::new(33, "PT", "EST", ["a", "b"])).unwrap()
  assert_true(record is RawRecordValue(_))
  assert_eq(record.formatter(), "EST")
  assert_eq(record.talker(), "PT")
}

///|
test "parse sentence validates frame before typed dispatch" {
  let record = parse_sentence(
    "$GPGGA,123519,4807.038,N,01131.000,E,1,08,0.9,545.4,M,46.9,M,,*47\r\n",
  ).unwrap()
  assert_true(record is GgaRecordValue(_))
  assert_true(
    parse_sentence("$GPGGA,1*00\r\n") is Err(error) &&
    error.code() == "checksum.mismatch",
  )
}
