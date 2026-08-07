///|
test "supported navigation records encode and round trip" {
  let inputs = [
    NmeaFrame::new(36, "GP", "GSA", [
      "A", "3", "04", "05", "", "09", "12", "", "", "", "", "", "", "", "1.8", "1.0",
      "1.2",
    ]),
    NmeaFrame::new(36, "GN", "GSV", [
      "3", "3", "09", "12", "30", "210", "35", "1",
    ]),
    NmeaFrame::new(36, "GP", "VTG", [
      "054.7", "T", "034.4", "M", "005.5", "N", "010.2", "K", "A",
    ]),
    NmeaFrame::new(36, "GP", "ZDA", [
      "201530.00", "04", "07", "2002", "00", "00",
    ]),
    NmeaFrame::new(36, "GP", "GLL", [
      "4916.45", "N", "12311.12", "W", "225444", "A", "A",
    ]),
  ]
  for input in inputs {
    let original = parse_record(input).unwrap()
    let encoded = original.encode().unwrap()
    let reparsed = parse_sentence(encoded).unwrap()
    assert_eq(reparsed, original)
  }
}

///|
test "generic record encoding covers GGA and RMC" {
  let inputs = [
    "$GPGGA,123519,4807.038,N,01131.000,E,1,08,0.9,545.4,M,46.9,M,,*47\r\n", "$GPRMC,123519,A,4807.038,N,01131.000,E,022.4,084.4,230394,003.1,W*6A\r\n",
  ]
  for input in inputs {
    let original = parse_sentence(input).unwrap()
    let reparsed = parse_sentence(original.encode().unwrap()).unwrap()
    assert_eq(reparsed, original)
  }
}

///|
test "raw record encoding preserves validated identifier and fields" {
  let original = parse_record(
    NmeaFrame::new(33, "AI", "VDM", ["1", "1", "", "A", "payload", "0"]),
  ).unwrap()
  let reparsed = parse_sentence(original.encode().unwrap()).unwrap()
  assert_eq(reparsed.talker(), "AI")
  assert_eq(reparsed.formatter(), "VDM")
  assert_true(
    reparsed is RawRecordValue(raw) &&
    raw.frame().fields() == ["1", "1", "", "A", "payload", "0"],
  )
}
