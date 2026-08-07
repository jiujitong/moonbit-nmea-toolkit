///|
fn fusion_gga() -> GgaRecord {
  parse_gga(
    parse_frame(
      "$GPGGA,123519,4807.038,N,01131.000,E,1,08,0.9,545.4,M,46.9,M,,*47\r\n",
    ).unwrap(),
  ).unwrap()
}

///|
fn fusion_rmc() -> RmcRecord {
  parse_rmc(
    parse_frame(
      "$GPRMC,123519,A,4807.038,N,01131.000,E,022.4,084.4,230394,003.1,W*6A\r\n",
    ).unwrap(),
  ).unwrap()
}

///|
fn fusion_vtg(speed : String, course : String) -> VtgRecord {
  parse_vtg(
    NmeaFrame::new(36, "GP", "VTG", [
      course, "T", "", "M", speed, "N", "", "K", "A",
    ]),
  ).unwrap()
}

///|
test "fusion preserves a GGA-only fix and its provenance" {
  let fusion = FixFusion::new()
  fusion.add_gga(fusion_gga(), record_index=4)
  let fixes = fusion.finish()
  assert_eq(fixes.length(), 1)
  assert_eq(fixes[0].date(), None)
  assert_true(fixes[0].latitude() is Some(_))
  assert_eq(fixes[0].altitude().unwrap().to_string(), "545.4")
  assert_eq(fixes[0].source_record_indexes(), [4])
  assert_true(fixes[0].usable())
}

///|
test "fusion combines explicitly dated GGA RMC and VTG evidence" {
  let fusion = FixFusion::new()
  let rmc = fusion_rmc()
  let date = rmc.date()
  let time = rmc.time()
  fusion.add_gga(fusion_gga(), record_index=10, date=Some(date))
  fusion.add_rmc(rmc, record_index=11)
  fusion.add_vtg(
    fusion_vtg("022.4", "084.4"),
    time,
    record_index=12,
    date=Some(date),
  )
  let fixes = fusion.finish()
  assert_eq(fixes.length(), 1)
  assert_eq(fixes[0].date(), Some(date))
  assert_eq(fixes[0].speed_knots().unwrap().to_string(), "22.4")
  assert_eq(fixes[0].course().unwrap().to_string(), "84.4")
  assert_eq(fixes[0].source_record_indexes(), [10, 11, 12])
  assert_eq(fixes[0].diagnostics(), [])
  assert_eq(fixes[0].provenance().length(), 8)
}

///|
test "fusion reports position and velocity conflicts without averaging" {
  let fusion = FixFusion::new()
  let rmc = parse_rmc(
    NmeaFrame::new(36, "GP", "RMC", [
      "123519", "A", "4900.000", "N", "01200.000", "E", "10.0", "90.0", "230394",
      "", "",
    ]),
  ).unwrap()
  let date = rmc.date()
  fusion.add_gga(fusion_gga(), record_index=20, date=Some(date))
  fusion.add_rmc(rmc, record_index=21)
  fusion.add_vtg(
    fusion_vtg("12.0", "100.0"),
    UtcTime::parse("123519", SourceRef::sentence(22)).unwrap(),
    record_index=22,
    date=Some(date),
  )
  let fix = fusion.finish()[0]
  assert_true((fix.latitude().unwrap() - 48.1173).abs() < 0.000001)
  assert_eq(fix.speed_knots().unwrap().to_string(), "10.0")
  assert_eq(fix.diagnostics().length(), 3)
  for diagnostic in fix.diagnostics() {
    assert_eq(diagnostic.code(), "fusion.conflict")
  }
}

///|
test "fusion keeps no-fix evidence unusable" {
  let fusion = FixFusion::new()
  let gga = parse_gga(
    NmeaFrame::new(36, "GP", "GGA", ["123519", "", "", "", "", "0", "00"]),
  ).unwrap()
  let rmc = parse_rmc(
    NmeaFrame::new(36, "GP", "RMC", [
      "123519", "V", "", "", "", "", "", "", "230394",
    ]),
  ).unwrap()
  fusion.add_gga(gga, record_index=30, date=Some(rmc.date()))
  fusion.add_rmc(rmc, record_index=31)
  let fix = fusion.finish()[0]
  assert_eq(fix.latitude(), None)
  assert_eq(fix.longitude(), None)
  assert_true(!fix.usable())
}

///|
test "fusion never infers dates and separates equal times on different dates" {
  let fusion = FixFusion::new()
  let first = fusion_rmc()
  let second = parse_rmc(
    NmeaFrame::new(36, "GP", "RMC", [
      "123519", "A", "4807.038", "N", "01131.000", "E", "", "", "240394", "", "",
    ]),
  ).unwrap()
  fusion.add_gga(fusion_gga(), record_index=40)
  fusion.add_rmc(first, record_index=41)
  fusion.add_rmc(second, record_index=42)
  let fixes = fusion.finish()
  assert_eq(fixes.length(), 3)
  assert_eq(fixes[0].date(), None)
  assert_eq(fixes[1].date().unwrap().day(), 23)
  assert_eq(fixes[2].date().unwrap().day(), 24)
}
