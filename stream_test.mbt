///|
fn ascii_bytes(text : String) -> Bytes {
  Bytes::makei(text.length(), index => text[index].to_int().to_byte())
}

///|
fn byte_slice(source : Bytes, start : Int, end : Int) -> Bytes {
  Bytes::makei(end - start, index => source[start + index])
}

///|
fn append_results(
  target : Array[SentenceResult[NmeaRecord]],
  source : Array[SentenceResult[NmeaRecord]],
) -> Unit {
  for item in source {
    target.push(item)
  }
}

///|
test "stream decoder accepts every byte split of a sentence" {
  let sentence = NmeaFrame::new(36, "GP", "TXT", ["hello", "world"]).encode()
  let bytes = ascii_bytes(sentence)
  for split = 0; split <= bytes.length(); split = split + 1 {
    let decoder = StreamDecoder::new()
    let results : Array[SentenceResult[NmeaRecord]] = []
    append_results(results, decoder.push(byte_slice(bytes, 0, split)))
    append_results(
      results,
      decoder.push(byte_slice(bytes, split, bytes.length())),
    )
    assert_eq(results.length(), 1)
    assert_eq(results[0].record_index(), 0)
    assert_true(
      results[0].value() is Some(record) && record.formatter() == "TXT",
    )
  }
}

///|
test "stream decoder handles multiple records and line endings" {
  let first = NmeaFrame::new(36, "GP", "TXT", ["one"]).encode()
  let second = NmeaFrame::new(36, "GN", "TXT", ["two"]).encode()
  let first_without_crlf = first[:first.length() - 2].to_owned()
  let second_without_crlf = second[:second.length() - 2].to_owned()
  let input = "\r\n" + first_without_crlf + "\n" + second_without_crlf + "\r"
  let decoder = StreamDecoder::new()
  let results = decoder.push(ascii_bytes(input))
  assert_eq(results.length(), 2)
  assert_eq(results[0].record_index(), 0)
  assert_eq(results[1].record_index(), 1)
  assert_eq(results[0].value().unwrap().talker(), "GP")
  assert_eq(results[1].value().unwrap().talker(), "GN")
  assert_eq(decoder.buffered_bytes(), 0)
}

///|
test "stream finish parses a final unterminated record once" {
  let encoded = NmeaFrame::new(36, "GP", "TXT", ["tail"]).encode()
  let unterminated = encoded[:encoded.length() - 2].to_owned()
  let decoder = StreamDecoder::new()
  assert_eq(decoder.push(ascii_bytes(unterminated)).length(), 0)
  let results = decoder.finish()
  assert_eq(results.length(), 1)
  assert_eq(results[0].value().unwrap().formatter(), "TXT")
  assert_eq(decoder.finish().length(), 0)
}

///|
test "stream limit emits one error and recovers at the next record" {
  let limits = StreamLimits::new(32).unwrap()
  let valid = NmeaFrame::new(36, "GP", "TXT", ["ok"]).encode()
  let input = "$" + String::repeat("X", 40) + "\n" + valid
  let decoder = StreamDecoder::new(limits~)
  let results = decoder.push(ascii_bytes(input))
  assert_eq(results.length(), 2)
  assert_eq(results[0].record_index(), 0)
  assert_true(
    results[0].error() is Some(error) && error.code() == "stream.limit_exceeded",
  )
  assert_eq(results[1].record_index(), 1)
  assert_eq(results[1].value().unwrap().formatter(), "TXT")
  assert_true(decoder.buffered_bytes() <= limits.max_buffer_bytes())
}

///|
test "stream limits reject non-positive buffer bounds" {
  assert_true(
    StreamLimits::new(0) is Err(error) &&
    error.code() == "stream.limit_exceeded",
  )
}

///|
test "stream decoder rejects non ASCII record bytes explicitly" {
  let decoder = StreamDecoder::new()
  let input = Bytes::from_array(
    [36, 71, 80, 84, 88, 84, 44, 255, 10].map(value => value.to_byte()),
  )
  let results = decoder.push(input)
  assert_eq(results.length(), 1)
  assert_true(
    results[0].error() is Some(error) && error.code() == "sentence.invalid",
  )
}
