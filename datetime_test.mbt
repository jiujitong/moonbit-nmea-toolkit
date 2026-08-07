///|
test "UTC time parses whole and fractional seconds" {
  let time = UtcTime::parse("123519.250", SourceRef::field(0, 0)).unwrap()
  assert_eq(time.hour(), 12)
  assert_eq(time.minute(), 35)
  assert_eq(time.second(), 19)
  assert_eq(time.nanosecond(), 250000000)
  assert_eq(time.to_string(), "12:35:19.250")
}

///|
test "UTC time rejects invalid fields" {
  assert_true(UtcTime::parse("240000", SourceRef::field(0, 0)) is Err(_))
  assert_true(UtcTime::parse("126000", SourceRef::field(0, 0)) is Err(_))
  assert_true(UtcTime::parse("123561", SourceRef::field(0, 0)) is Err(_))
  assert_true(UtcTime::parse("1235", SourceRef::field(0, 0)) is Err(_))
}

///|
test "RMC date uses documented year pivot and validates leap days" {
  assert_eq(
    UtcDate::parse_rmc("010179", SourceRef::field(0, 0)).unwrap().year(),
    2079,
  )
  assert_eq(
    UtcDate::parse_rmc("010180", SourceRef::field(0, 0)).unwrap().year(),
    1980,
  )
  assert_eq(
    UtcDate::new(2024, 2, 29, SourceRef::field(0, 0)).unwrap().day(),
    29,
  )
  assert_true(UtcDate::new(2023, 2, 29, SourceRef::field(0, 0)) is Err(_))
}

///|
test "UTC datetime computes deterministic millisecond differences" {
  let date = UtcDate::new(2026, 8, 7, SourceRef::field(0, 0)).unwrap()
  let first = UtcDateTime::new(
    date,
    UtcTime::parse("120000.000", SourceRef::field(0, 1)).unwrap(),
  )
  let second = UtcDateTime::new(
    date,
    UtcTime::parse("120001.250", SourceRef::field(0, 1)).unwrap(),
  )
  assert_eq(second.millis_since(first), 1250L)
  assert_eq(first.compare(second), -1)
}
