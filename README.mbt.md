# jiujitong/nmea-toolkit

Typed NMEA 0183 parsing and GNSS evidence analysis for MoonBit.

The package supports GGA, RMC, GSA, GSV, VTG, ZDA and GLL records, bounded
stream decoding, multipart GSV assembly, explicit-time fix fusion, geographic
metrics, tracks, quality findings, batch summaries and deterministic reports.

```moonbit nocheck
let record = @nmea.parse_sentence(
  "$GPGGA,123519,4807.038,N,01131.000,E,1,08,0.9,545.4,M,46.9,M,,*47\r\n",
).unwrap()
guard record is @nmea.GgaRecordValue(gga) else { abort("expected GGA") }
println(gga.satellites())
```

See `README.md` and the five packages under `examples/` for complete usage.
