///|
fn quality_point(
  latitude : Double,
  longitude : Double,
  time : String,
  quality : GgaFixQuality,
  satellites : Int,
  usable : Bool,
  reported_speed : String?,
  source_index : Int,
) -> TrackPoint {
  let speed = match reported_speed {
    Some(value) => Some(ExactDecimal::parse(value).unwrap())
    None => None
  }
  TrackPoint::new(
    latitude,
    longitude,
    datetime=Some(track_datetime(1, time)),
    reported_speed_knots=speed,
    quality=Some(quality),
    satellites=Some(satellites),
    usable~,
    source_record_indexes=[source_index],
  ).unwrap()
}

///|
fn quality_thresholds() -> QualityThresholds {
  QualityThresholds::new(
    max_gap_millis=30000L,
    max_segment_distance_meters=500.0,
    max_speed_mps=100.0,
    max_speed_mismatch_mps=10.0,
    minimum_satellites=4,
    minimum_fix_quality_rank=1,
  ).unwrap()
}

///|
test "quality analysis emits stable point and segment findings" {
  let track = Track::from_points([
    quality_point(0.0, 0.0, "000000", GpsFix, 8, true, Some("0.0"), 0),
    quality_point(0.0, 0.01, "000001", InvalidFix, 2, false, Some("1.0"), 1),
  ]).unwrap()
  let findings = analyze_track_quality(track, quality_thresholds()).findings()
  assert_eq(findings.length(), 6)
  assert_eq(findings[0].kind(), NoFixFinding)
  assert_eq(findings[1].kind(), LowSatellitesFinding)
  assert_eq(findings[2].kind(), LowFixQualityFinding)
  assert_eq(findings[3].kind(), CoordinateJumpFinding)
  assert_eq(findings[4].kind(), ExcessiveSpeedFinding)
  assert_eq(findings[5].kind(), SpeedMismatchFinding)
  assert_eq(findings[0].severity(), Error)
  assert_eq(findings[3].segment_index(), Some(0))
  for finding in findings {
    assert_eq(finding.diagnostic().code(), "track.quality_issue")
  }
}

///|
test "quality analysis preserves non monotonic and long gap evidence" {
  let track = Track::from_points([
    quality_point(0.0, 0.0, "000010", GpsFix, 8, true, None, 10),
    quality_point(0.0, 0.0, "000005", GpsFix, 8, true, None, 11),
    quality_point(0.0, 0.0, "000100", GpsFix, 8, true, None, 12),
  ]).unwrap()
  let findings = analyze_track_quality(track, quality_thresholds()).findings()
  assert_eq(findings.length(), 2)
  assert_eq(findings[0].kind(), NonMonotonicTimeFinding)
  assert_eq(findings[0].segment_index(), Some(0))
  assert_eq(findings[1].kind(), LongGapFinding)
  assert_eq(findings[1].segment_index(), Some(1))
}

///|
test "quality thresholds reject invalid bounds" {
  assert_true(
    QualityThresholds::new(max_gap_millis=0L) is Err(error) &&
    error.code() == "track.quality_issue",
  )
  assert_true(
    QualityThresholds::new(max_speed_mps=0.0 / 0.0) is Err(error) &&
    error.code() == "track.quality_issue",
  )
}

///|
test "track filtering uses inclusive time bounds box and quality" {
  let first_time = track_datetime(1, "000100")
  let second_time = track_datetime(1, "000200")
  let track = Track::from_points([
    quality_point(0.0, 0.0, "000000", InvalidFix, 2, false, None, 20),
    quality_point(1.0, 1.0, "000100", GpsFix, 8, true, None, 21),
    quality_point(2.0, 2.0, "000200", GpsFix, 8, true, None, 22),
  ]).unwrap()
  let bounds = BoundingBox::new(0.5, 1.5, 0.5, 1.5).unwrap()
  let criteria = TrackFilter::new(
    start_time=Some(first_time),
    end_time=Some(second_time),
    bounds=Some(bounds),
    minimum_fix_quality_rank=Some(1),
  ).unwrap()
  let filtered = filter_track(track, criteria).unwrap()
  assert_eq(filtered.points().length(), 1)
  assert_eq(filtered.points()[0].source_record_indexes(), [21])
}

///|
test "severity filtering removes points linked to excessive findings" {
  let track = Track::from_points([
    quality_point(0.0, 0.0, "000000", GpsFix, 8, true, None, 30),
    quality_point(0.0, 0.001, "000001", InvalidFix, 2, false, None, 31),
  ]).unwrap()
  let report = analyze_track_quality(track, quality_thresholds())
  let criteria = TrackFilter::new(maximum_severity=Some(Warning)).unwrap()
  let filtered = filter_track(track, criteria, report=Some(report)).unwrap()
  assert_eq(filtered.points().length(), 1)
  assert_eq(filtered.points()[0].source_record_indexes(), [30])
}
