///|
test "GSV parser exposes multipart metadata and observations" {
  let frame = NmeaFrame::new(36, "GP", "GSV", [
    "2", "1", "08", "01", "40", "083", "41", "02", "17", "308", "42", "03", "07",
    "123", "", "04", "13", "172", "42",
  ])
  let gsv = parse_gsv(frame).unwrap()
  assert_eq(gsv.total_messages(), 2)
  assert_eq(gsv.message_number(), 1)
  assert_eq(gsv.total_satellites(), 8)
  assert_eq(gsv.observations().length(), 4)
  assert_eq(gsv.observations()[0].satellite_id(), "01")
  assert_eq(gsv.observations()[2].snr(), None)
}

///|
test "GSV parser accepts a signal identifier and partial final group" {
  let frame = NmeaFrame::new(36, "GN", "GSV", [
    "3", "3", "09", "12", "30", "210", "35", "1",
  ])
  let gsv = parse_gsv(frame).unwrap()
  assert_eq(gsv.signal_id(), Some("1"))
  assert_eq(gsv.observations().length(), 1)
}

///|
test "GSV parser rejects impossible multipart numbering" {
  let frame = NmeaFrame::new(36, "GP", "GSV", ["2", "3", "08"])
  assert_true(parse_gsv(frame) is Err(_))
}
