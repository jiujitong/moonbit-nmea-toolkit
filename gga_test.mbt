///|
fn standard_gga_frame() -> NmeaFrame {
  parse_frame(
    "$GPGGA,123519,4807.038,N,01131.000,E,1,08,0.9,545.4,M,46.9,M,,*47\r\n",
  ).unwrap()
}

///|
test "GGA parser builds a typed fix from a standard vector" {
  let gga = parse_gga(standard_gga_frame()).unwrap()
  assert_eq(gga.time().hour(), 12)
  assert_true((gga.latitude().unwrap().degrees() - 48.1173).abs() < 0.000001)
  assert_eq(gga.quality(), GpsFix)
  assert_eq(gga.satellites(), 8)
  assert_eq(gga.hdop().unwrap().to_string(), "0.9")
  assert_eq(gga.altitude().unwrap().to_string(), "545.4")
  assert_eq(gga.geoid_separation().unwrap().to_string(), "46.9")
}

///|
test "GGA parser preserves no-fix optional position absence" {
  let frame = parse_frame(
    "$GPGGA,123519,,,,,0,00,,,,,,,*6B\r\n",
    policy=Lenient,
  ).unwrap()
  let gga = parse_gga(frame).unwrap()
  assert_eq(gga.quality(), InvalidFix)
  assert_eq(gga.latitude(), None)
  assert_eq(gga.longitude(), None)
  assert_eq(gga.satellites(), 0)
}

///|
test "GGA encoding recomputes checksum and round trips" {
  let original = standard_gga_frame()
  let gga = parse_gga(original).unwrap()
  let encoded = gga.encode().unwrap()
  let reparsed = parse_gga(parse_frame(encoded).unwrap()).unwrap()
  assert_eq(reparsed.quality(), GpsFix)
  assert_eq(reparsed.satellites(), 8)
  assert_eq(reparsed.altitude().unwrap().to_string(), "545.4")
}

///|
test "GGA parser returns an error for malformed optional decimals" {
  let frame = parse_frame(
    "$GPGGA,123519,4807.038,N,01131.000,E,1,08,0.9,bad,M,46.9,M,,*0E\r\n",
  ).unwrap()
  assert_true(
    parse_gga(frame) is Err(error) && error.code() == "field.invalid_decimal",
  )
}
