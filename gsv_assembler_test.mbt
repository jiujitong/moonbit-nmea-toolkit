///|
fn gsv_fragment(
  talker : String,
  total_messages : Int,
  message_number : Int,
  total_satellites : Int,
  satellite_ids : Array[String],
  signal_id : String?,
) -> GsvRecord {
  let fields = [
    total_messages.to_string(),
    message_number.to_string(),
    total_satellites.to_string(),
  ]
  for satellite_id in satellite_ids {
    fields.push(satellite_id)
    fields.push("10")
    fields.push("020")
    fields.push("30")
  }
  match signal_id {
    Some(value) => fields.push(value)
    None => ()
  }
  parse_gsv(NmeaFrame::new(36, talker, "GSV", fields)).unwrap()
}

///|
test "GSV assembler completes a sequence with source evidence" {
  let assembler = GsvAssembler::new()
  let first = gsv_fragment("GP", 2, 1, 6, ["01", "02", "03", "04"], Some("1"))
  let second = gsv_fragment("GP", 2, 2, 6, ["05", "06"], Some("1"))
  assert_eq(assembler.push(first, record_index=10).unwrap(), None)
  let assembly = assembler.push(second, record_index=11).unwrap().unwrap()
  assert_eq(assembly.talker(), "GP")
  assert_eq(assembly.signal_id(), Some("1"))
  assert_eq(assembly.total_satellites(), 6)
  assert_eq(assembly.observations().length(), 6)
  assert_eq(assembly.source_record_indexes(), [10, 11])
  assert_eq(assembler.pending_count(), 0)
}

///|
test "GSV assembler keeps talker and signal sequences independent" {
  let assembler = GsvAssembler::new()
  let gp1 = gsv_fragment("GP", 2, 1, 5, ["01", "02", "03", "04"], Some("1"))
  let gn1 = gsv_fragment("GN", 2, 1, 5, ["11", "12", "13", "14"], Some("2"))
  assert_eq(assembler.push(gp1, record_index=0).unwrap(), None)
  assert_eq(assembler.push(gn1, record_index=1).unwrap(), None)
  assert_eq(assembler.pending_count(), 2)
  let gp = assembler
    .push(gsv_fragment("GP", 2, 2, 5, ["05"], Some("1")), record_index=2)
    .unwrap()
    .unwrap()
  let gn = assembler
    .push(gsv_fragment("GN", 2, 2, 5, ["15"], Some("2")), record_index=3)
    .unwrap()
    .unwrap()
  assert_eq(gp.talker(), "GP")
  assert_eq(gn.talker(), "GN")
  assert_eq(assembler.pending_count(), 0)
}

///|
test "GSV assembler rejects missing and changed sequence metadata" {
  let assembler = GsvAssembler::new()
  let missing_first = gsv_fragment("GP", 2, 2, 1, ["01"], None)
  let missing_error = assembler.push(missing_first, record_index=7).unwrap_err()
  assert_eq(missing_error.code(), "gsv.assembly_invalid")
  assert_eq(missing_error.diagnostic().source().record_index(), 7)

  let first = gsv_fragment("GP", 2, 1, 2, ["01"], None)
  assert_eq(assembler.push(first, record_index=8).unwrap(), None)
  let changed = gsv_fragment("GP", 3, 2, 2, ["02"], None)
  assert_true(
    assembler.push(changed, record_index=9) is Err(error) &&
    error.code() == "gsv.assembly_invalid",
  )
  assert_eq(assembler.pending_count(), 0)
}

///|
test "duplicate first fragment reports interruption and starts a new sequence" {
  let assembler = GsvAssembler::new()
  let old_first = gsv_fragment("GP", 2, 1, 2, ["01"], Some("1"))
  let new_first = gsv_fragment("GP", 2, 1, 2, ["11"], Some("1"))
  assert_eq(assembler.push(old_first, record_index=20).unwrap(), None)
  assert_true(
    assembler.push(new_first, record_index=21) is Err(error) &&
    error.code() == "gsv.assembly_invalid",
  )
  let completed = assembler
    .push(gsv_fragment("GP", 2, 2, 2, ["12"], Some("1")), record_index=22)
    .unwrap()
    .unwrap()
  assert_eq(completed.source_record_indexes(), [21, 22])
  assert_eq(completed.observations()[0].satellite_id(), "11")
}

///|
test "GSV assembler validates the announced satellite total" {
  let assembler = GsvAssembler::new()
  let record = gsv_fragment("GP", 1, 1, 3, ["01", "02"], None)
  assert_true(
    assembler.push(record, record_index=30) is Err(error) &&
    error.code() == "gsv.assembly_invalid",
  )
}
