///|
test "RMC parser builds an active navigation record" {
  let frame = parse_frame(
    "$GPRMC,123519,A,4807.038,N,01131.000,E,022.4,084.4,230394,003.1,W*6A\r\n",
  ).unwrap()
  let rmc = parse_rmc(frame).unwrap()
  assert_eq(rmc.status(), Active)
  assert_eq(rmc.date().year(), 1994)
  assert_true((rmc.speed_knots().unwrap().to_double() - 22.4).abs() < 0.000001)
  assert_eq(rmc.course().unwrap().to_string(), "84.4")
  assert_eq(rmc.magnetic_variation().unwrap().to_string(), "3.1")
}

///|
test "RMC void status preserves missing position and optional values" {
  let frame = parse_frame("$GPRMC,123519,V,,,,,,,230394,,,*1F\r\n").unwrap()
  let rmc = parse_rmc(frame).unwrap()
  assert_eq(rmc.status(), Void)
  assert_eq(rmc.latitude(), None)
  assert_eq(rmc.speed_knots(), None)
}

///|
test "RMC encoding round trips active records" {
  let frame = parse_frame(
    "$GPRMC,123519,A,4807.038,N,01131.000,E,022.4,084.4,230394,003.1,W*6A\r\n",
  ).unwrap()
  let rmc = parse_rmc(frame).unwrap()
  let reparsed = parse_rmc(parse_frame(rmc.encode().unwrap()).unwrap()).unwrap()
  assert_eq(reparsed.status(), Active)
  assert_eq(reparsed.date().year(), 1994)
  assert_eq(reparsed.course().unwrap().to_string(), "84.4")
}
