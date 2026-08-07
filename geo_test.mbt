///|
test "Haversine distance handles zero equator and antimeridian paths" {
  assert_true(
    haversine_distance_meters(0.0, 0.0, 0.0, 0.0).unwrap().abs() < 0.000001,
  )
  let equator = haversine_distance_meters(0.0, 0.0, 0.0, 1.0).unwrap()
  assert_true((equator - 111195.08).abs() < 1.0)
  let antimeridian = haversine_distance_meters(0.0, 179.5, 0.0, -179.5).unwrap()
  assert_true((antimeridian - equator).abs() < 1.0)
}

///|
test "initial bearing is normalized to a compass heading" {
  let east = initial_bearing_degrees(0.0, 0.0, 0.0, 1.0).unwrap()
  let north = initial_bearing_degrees(0.0, 0.0, 1.0, 0.0).unwrap()
  let west_across_date_line = initial_bearing_degrees(0.0, -179.5, 0.0, 179.5).unwrap()
  assert_true((east - 90.0).abs() < 0.000001)
  assert_true(north.abs() < 0.000001)
  assert_true((west_across_date_line - 270.0).abs() < 0.000001)
}

///|
test "derived speed requires a positive elapsed duration" {
  assert_true(
    (speed_meters_per_second(1000.0, elapsed_millis=10000L).unwrap() - 100.0).abs() <
    0.000001,
  )
  assert_true(
    speed_meters_per_second(1.0, elapsed_millis=0L) is Err(error) &&
    error.code() == "geo.invalid",
  )
  assert_true(
    speed_meters_per_second(-1.0, elapsed_millis=1000L) is Err(error) &&
    error.code() == "geo.invalid",
  )
}

///|
test "geographic calculations reject invalid coordinates" {
  assert_true(
    haversine_distance_meters(91.0, 0.0, 0.0, 0.0) is Err(error) &&
    error.code() == "geo.invalid",
  )
  assert_true(
    initial_bearing_degrees(0.0 / 0.0, 0.0, 0.0, 1.0) is Err(error) &&
    error.code() == "geo.invalid",
  )
}
