///|
test "checksum matches the standard GGA vector" {
  let payload = "GPGGA,123519,4807.038,N,01131.000,E,1,08,0.9,545.4,M,46.9,M,,"
  assert_eq(NmeaChecksum::calculate(payload), 0x47)
  assert_eq(NmeaChecksum::hex(0x47), "47")
  assert_true(NmeaChecksum::verify(payload, "47"))
  assert_false(NmeaChecksum::verify(payload, "46"))
}

///|
test "frame parser exposes talker formatter fields and valid checksum" {
  let text = "$GPGGA,123519,4807.038,N,01131.000,E,1,08,0.9,545.4,M,46.9,M,,*47\r\n"
  let frame = parse_frame(text).unwrap()
  assert_eq(frame.prefix(), '$')
  assert_eq(frame.talker(), "GP")
  assert_eq(frame.formatter(), "GGA")
  assert_eq(frame.fields()[0], "123519")
  assert_eq(frame.checksum_status(), PresentValid)
}

///|
test "frame parser rejects wrong checksum and malformed envelope" {
  let wrong = "$GPGGA,1*46\r\n"
  assert_true(parse_frame(wrong) is Err(_))
  assert_true(parse_frame("GPGGA,1*47\r\n") is Err(_))
  assert_true(parse_frame("$GPGGA,1*GG\r\n") is Err(_))
}

///|
test "lenient frame policy preserves absent checksum evidence" {
  let frame = parse_frame("!PTEST,a,b\n", policy=Lenient).unwrap()
  assert_eq(frame.prefix(), '!')
  assert_eq(frame.talker(), "PT")
  assert_eq(frame.formatter(), "EST")
  assert_eq(frame.checksum_status(), MissingChecksum)
  assert_eq(frame.fields(), ["a", "b"])
}
