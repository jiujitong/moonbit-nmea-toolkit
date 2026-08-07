///|
test "GSA parser preserves mode satellites and dilution values" {
  let frame = NmeaFrame::new(36, "GP", "GSA", [
    "A", "3", "04", "05", "", "09", "12", "", "", "", "", "", "", "", "1.8", "1.0",
    "1.2",
  ])
  let gsa = parse_gsa(frame).unwrap()
  assert_eq(gsa.selection(), AutomaticSelection)
  assert_eq(gsa.fix_mode(), ThreeDimensional)
  assert_eq(gsa.satellite_ids(), ["04", "05", "09", "12"])
  assert_eq(gsa.pdop().unwrap().to_string(), "1.8")
  assert_eq(gsa.vdop().unwrap().to_string(), "1.2")
}

///|
test "GSA parser rejects invalid selection and fix mode" {
  let invalid_selection = NmeaFrame::new(36, "GP", "GSA", ["X", "3"])
  assert_true(parse_gsa(invalid_selection) is Err(_))
  let invalid_mode = NmeaFrame::new(36, "GP", "GSA", ["A", "9"])
  assert_true(parse_gsa(invalid_mode) is Err(_))
}
