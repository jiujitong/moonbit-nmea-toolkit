///|
test "canonical frame encoding recomputes checksum and line ending" {
  let frame = NmeaFrame::new('$', "GP", "TXT", ["hello", "world"])
  assert_eq(frame.encode(), "$GPTXT,hello,world*4F\r\n")
}
