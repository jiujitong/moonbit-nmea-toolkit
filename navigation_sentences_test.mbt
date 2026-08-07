///|
test "VTG parser validates markers and speed values" {
  let frame = NmeaFrame::new(36, "GP", "VTG", [
    "054.7", "T", "034.4", "M", "005.5", "N", "010.2", "K", "A",
  ])
  let vtg = parse_vtg(frame).unwrap()
  assert_eq(vtg.true_course().unwrap().to_string(), "54.7")
  assert_eq(vtg.speed_knots().unwrap().to_string(), "5.5")
  assert_eq(vtg.mode(), Some("A"))
}

///|
test "ZDA parser builds a validated UTC date and zone" {
  let frame = NmeaFrame::new(36, "GP", "ZDA", [
    "201530.00", "04", "07", "2002", "00", "00",
  ])
  let zda = parse_zda(frame).unwrap()
  assert_eq(zda.date().year(), 2002)
  assert_eq(zda.date().month(), 7)
  assert_eq(zda.time().hour(), 20)
  assert_eq(zda.local_zone_hours(), 0)
}

///|
test "GLL parser preserves status mode and position" {
  let frame = NmeaFrame::new(36, "GP", "GLL", [
    "4916.45", "N", "12311.12", "W", "225444", "A", "A",
  ])
  let gll = parse_gll(frame).unwrap()
  assert_eq(gll.status(), Active)
  assert_eq(gll.mode(), Some("A"))
  assert_true((gll.longitude().degrees() + 123.1853333333).abs() < 0.000001)
}

///|
test "navigation sentence parsers reject invalid unit and zone fields" {
  let bad_vtg = NmeaFrame::new(36, "GP", "VTG", [
    "1", "X", "", "M", "", "N", "", "K",
  ])
  assert_true(parse_vtg(bad_vtg) is Err(_))
  let bad_zda = NmeaFrame::new(36, "GP", "ZDA", [
    "120000", "01", "01", "2026", "14", "00",
  ])
  assert_true(parse_zda(bad_zda) is Err(_))
}
