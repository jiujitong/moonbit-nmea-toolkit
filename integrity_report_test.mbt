///|
test "integrity validators detect inconsistent supplied evidence" {
  let valid_batch = parse_batch([
    NmeaFrame::new(36, "GP", "TXT", ["ok"]).encode(),
  ])
  let summary = valid_batch.summary()
  let bad_batch : NmeaBatch = {
    items_value: valid_batch.items(),
    summary_value: {
      total_value: 9,
      successes_value: summary.successes(),
      failures_value: summary.failures(),
      formatter_entries_value: summary.formatter_entries(),
      talker_entries_value: summary.talker_entries(),
      checksum_entries_value: summary.checksum_entries(),
      error_entries_value: summary.error_entries(),
    },
  }
  assert_eq(validate_batch_integrity(valid_batch), [])
  assert_eq(validate_batch_integrity(bad_batch)[0].code(), "integrity.invalid")

  let bad_gsv : GsvAssembly = {
    talker_value: "GP",
    signal_id_value: None,
    total_messages_value: 2,
    total_satellites_value: 2,
    observations_value: [
      {
        satellite_id_value: "01",
        elevation_degrees_value: None,
        azimuth_degrees_value: None,
        snr_value: None,
      },
    ],
    source_record_indexes_value: [3],
  }
  assert_eq(validate_gsv_integrity(bad_gsv)[0].code(), "integrity.invalid")

  let fusion = FixFusion::new()
  fusion.add_rmc(fusion_rmc(), record_index=5)
  let valid_fix = fusion.finish()[0]
  let bad_fix : FusedFix = {
    time_value: valid_fix.time(),
    date_value: valid_fix.date(),
    latitude_value: valid_fix.latitude(),
    longitude_value: valid_fix.longitude(),
    altitude_value: valid_fix.altitude(),
    quality_value: valid_fix.quality(),
    satellites_value: valid_fix.satellites(),
    speed_knots_value: valid_fix.speed_knots(),
    course_value: valid_fix.course(),
    usable_value: valid_fix.usable(),
    provenance_value: [],
    diagnostics_value: valid_fix.diagnostics(),
    source_record_indexes_value: valid_fix.source_record_indexes(),
  }
  assert_eq(validate_fused_fix_integrity(valid_fix), [])
  assert_eq(
    validate_fused_fix_integrity(bad_fix)[0].code(),
    "integrity.invalid",
  )

  let valid_track = Track::from_points([
    track_point(0.0, 0.0, Some(track_datetime(1, "000000")), 7),
  ]).unwrap()
  let bad_track : Track = {
    points_value: valid_track.points(),
    segments_value: valid_track.segments(),
    summary_value: {
      point_count_value: 99,
      segment_count_value: 0,
      total_distance_meters_value: 12.0,
      total_duration_millis_value: None,
      bounds_value: None,
    },
  }
  assert_eq(validate_track_integrity(valid_track), [])
  assert_true(validate_track_integrity(bad_track).length() >= 2)
}

///|
test "batch text and JSON reports are deterministic" {
  let batch = parse_batch([NmeaFrame::new(36, "GP", "TXT", ["ok"]).encode()])
  let expected_text = "NMEA batch summary\ntotal: 1\nsuccesses: 1\nfailures: 0\nformatters:\n- TXT: 1\ntalkers:\n- GP: 1\nerrors:\n"
  assert_eq(render_batch_text(batch), expected_text)
  let json = render_batch_json(batch)
  assert_true(@json.valid(json))
  assert_eq(json, render_batch_json(batch))
  assert_true(json.contains("\"total\":1"))
  assert_true(json.contains("\"formatter\":\"TXT\""))
}

///|
test "GSV fusion and quality reports expose stable evidence" {
  let assembler = GsvAssembler::new()
  let assembly = assembler
    .push(gsv_fragment("GP", 1, 1, 1, ["0\"1"], Some("1")), record_index=8)
    .unwrap()
    .unwrap()
  assert_eq(
    render_gsv_text(assembly),
    "GSV assembly\ntalker: GP\nsignal_id: 1\ntotal_satellites: 1\nobservations: 1\nsource_records: 8\n",
  )
  assert_true(@json.valid(render_gsv_json(assembly)))
  assert_true(render_gsv_json(assembly).contains("0\\\"1"))

  let fusion = FixFusion::new()
  fusion.add_rmc(fusion_rmc(), record_index=9)
  let fix = fusion.finish()[0]
  assert_true(render_fused_fix_text(fix).contains("usable: true"))
  assert_true(@json.valid(render_fused_fix_json(fix)))

  let track = Track::from_points([
    quality_point(0.0, 0.0, "000000", InvalidFix, 2, false, None, 10),
  ]).unwrap()
  let report = analyze_track_quality(track, quality_thresholds())
  assert_true(render_track_quality_text(report).contains("findings: 3"))
  assert_true(@json.valid(render_track_quality_json(report)))
  assert_eq(
    render_track_quality_json(report),
    render_track_quality_json(report),
  )
}
