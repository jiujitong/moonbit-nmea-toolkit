///|
test "latitude and longitude normalize degree minute values" {
  let latitude = parse_latitude("4807.038", "N", SourceRef::field(0, 2)).unwrap()
  let longitude = parse_longitude("01131.000", "E", SourceRef::field(0, 4)).unwrap()
  assert_true((latitude.degrees() - 48.1173).abs() < 0.000001)
  assert_true((longitude.degrees() - 11.5166666667).abs() < 0.000001)
  assert_eq(latitude.hemisphere(), 78)
  assert_eq(longitude.axis(), Longitude)
}

///|
test "south and west coordinates are negative" {
  let latitude = parse_latitude("3351.000", "S", SourceRef::field(0, 0)).unwrap()
  let longitude = parse_longitude("15112.000", "W", SourceRef::field(0, 1)).unwrap()
  assert_true((latitude.degrees() + 33.85).abs() < 0.000001)
  assert_true((longitude.degrees() + 151.2).abs() < 0.000001)
}

///|
test "coordinates reject invalid hemisphere minutes and degree bounds" {
  assert_true(
    parse_latitude("4807.038", "X", SourceRef::field(0, 0)) is Err(error) &&
    error.code() == "coordinate.invalid",
  )
  assert_true(parse_latitude("4860.000", "N", SourceRef::field(0, 0)) is Err(_))
  assert_true(
    parse_longitude("18100.000", "E", SourceRef::field(0, 0)) is Err(_),
  )
  assert_true(parse_latitude("9000.001", "N", SourceRef::field(0, 0)) is Err(_))
}
