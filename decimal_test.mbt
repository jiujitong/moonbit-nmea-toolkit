///|
test "exact decimal normalizes and renders" {
  let value = ExactDecimal::parse("-0012.3400").unwrap()
  assert_eq(value.coefficient(), -123400L)
  assert_eq(value.scale(), 4)
  assert_eq(value.to_string(), "-12.3400")
}

///|
test "exact decimal compares equivalent scales" {
  let left = ExactDecimal::parse("1.0").unwrap()
  let right = ExactDecimal::parse("1.00").unwrap()
  assert_eq(left.compare(right), 0)
  assert_eq(left.to_string(), "1.0")
  assert_eq(right.to_string(), "1.00")
}

///|
test "exact decimal rejects malformed and over-precise input" {
  assert_true(ExactDecimal::parse("") is Err(_))
  assert_true(ExactDecimal::parse("+") is Err(_))
  assert_true(ExactDecimal::parse("1.2.3") is Err(_))
  assert_true(ExactDecimal::parse("1e3") is Err(_))
  assert_true(ExactDecimal::parse("1.234", max_scale=2) is Err(_))
}

///|
test "exact decimal converts to double for derived metrics" {
  let value = ExactDecimal::parse("-0.125").unwrap()
  assert_eq(value.to_double(), -0.125)
}
