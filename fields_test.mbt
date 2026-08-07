///|
test "field cursor reads required and optional text by source index" {
  let cursor = FieldCursor::new(["time", "", "mode"], record_index=4)
  assert_eq(cursor.required(0).unwrap(), "time")
  assert_eq(cursor.optional(1).unwrap(), None)
  assert_eq(cursor.optional(2).unwrap(), Some("mode"))
  assert_true(cursor.required(1) is Err(error) && error.code() == "field.empty")
}

///|
test "field cursor parses bounded integers and exact decimals" {
  let cursor = FieldCursor::new(["08", "0.90"], record_index=2)
  assert_eq(cursor.integer(0, min=0, max=32).unwrap(), 8)
  assert_eq(cursor.decimal(1, max_scale=2).unwrap().to_string(), "0.90")
  assert_true(
    cursor.integer(0, min=9, max=32) is Err(error) &&
    error.code() == "field.invalid_integer",
  )
}

///|
test "field cursor reports missing and invalid fields" {
  let cursor = FieldCursor::new(["abc"], record_index=9)
  assert_true(
    cursor.required(2) is Err(error) && error.code() == "field.missing",
  )
  assert_true(
    cursor.integer(0) is Err(error) && error.code() == "field.invalid_integer",
  )
  assert_true(
    cursor.decimal(0) is Err(error) && error.code() == "field.invalid_decimal",
  )
}
