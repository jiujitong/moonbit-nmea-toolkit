///|
fn track_datetime(day : Int, time : String) -> UtcDateTime {
  UtcDateTime::new(
    UtcDate::new(2026, 8, day, SourceRef::sentence(0)).unwrap(),
    UtcTime::parse(time, SourceRef::sentence(0)).unwrap(),
  )
}

///|
fn track_point(
  latitude : Double,
  longitude : Double,
  datetime : UtcDateTime?,
  source_index : Int,
) -> TrackPoint {
  TrackPoint::new(latitude, longitude, datetime~, source_record_indexes=[
    source_index,
  ]).unwrap()
}

///|
test "track summarizes empty and single point inputs" {
  let empty = Track::from_points([]).unwrap()
  assert_eq(empty.points().length(), 0)
  assert_eq(empty.segments().length(), 0)
  assert_eq(empty.summary().point_count(), 0)
  assert_eq(empty.summary().bounds(), None)
  assert_true(empty.summary().total_distance_meters().abs() < 0.000001)

  let single = Track::from_points([track_point(10.0, 20.0, None, 3)]).unwrap()
  assert_eq(single.segments().length(), 0)
  let bounds = single.summary().bounds().unwrap()
  assert_eq(bounds.minimum_latitude(), 10.0)
  assert_eq(bounds.maximum_longitude(), 20.0)
}

///|
test "track builds adjacent segments bounds and aggregates" {
  let points = [
    track_point(0.0, 0.0, Some(track_datetime(1, "000000")), 10),
    track_point(0.0, 1.0, Some(track_datetime(1, "010000")), 11),
    track_point(1.0, 1.0, Some(track_datetime(1, "020000")), 12),
  ]
  let track = Track::from_points(points).unwrap()
  assert_eq(track.points().length(), 3)
  assert_eq(track.segments().length(), 2)
  assert_true((track.segments()[0].bearing_degrees() - 90.0).abs() < 0.000001)
  assert_eq(track.segments()[0].duration_millis(), Some(3600000L))
  assert_true(track.segments()[0].derived_speed_mps() is Some(_))
  assert_true((track.summary().total_distance_meters() - 222390.16).abs() < 2.0)
  assert_eq(track.summary().total_duration_millis(), Some(7200000L))
  let bounds = track.summary().bounds().unwrap()
  assert_eq(bounds.minimum_latitude(), 0.0)
  assert_eq(bounds.maximum_latitude(), 1.0)
  assert_eq(bounds.minimum_longitude(), 0.0)
  assert_eq(bounds.maximum_longitude(), 1.0)
  assert_eq(track.points()[1].source_record_indexes(), [11])
}

///|
test "track preserves non monotonic time as segment evidence" {
  let first = track_point(0.0, 0.0, Some(track_datetime(1, "000010")), 20)
  let second = track_point(0.0, 0.1, Some(track_datetime(1, "000005")), 21)
  let track = Track::from_points([first, second]).unwrap()
  assert_eq(track.segments()[0].duration_millis(), Some(-5000L))
  assert_eq(track.segments()[0].derived_speed_mps(), None)
  assert_eq(track.points()[0].source_record_indexes(), [20])
  assert_eq(track.points()[1].source_record_indexes(), [21])
}

///|
test "track points reject invalid explicit coordinates" {
  assert_true(
    TrackPoint::new(91.0, 0.0) is Err(error) && error.code() == "geo.invalid",
  )
  assert_true(
    TrackPoint::new(0.0 / 0.0, 0.0) is Err(error) &&
    error.code() == "geo.invalid",
  )
}

///|
test "track point can preserve fused fix fields and provenance" {
  let fusion = FixFusion::new()
  let rmc = fusion_rmc()
  fusion.add_rmc(rmc, record_index=30)
  let fix = fusion.finish()[0]
  let point = TrackPoint::from_fused(fix).unwrap()
  assert_true((point.latitude() - 48.1173).abs() < 0.000001)
  assert_eq(point.datetime().unwrap().date().day(), 23)
  assert_eq(point.reported_speed_knots().unwrap().to_string(), "22.4")
  assert_eq(point.source_record_indexes(), [30])
}
