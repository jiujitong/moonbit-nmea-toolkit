# Contributing

Changes should preserve deterministic behavior and keep public claims aligned with tests and examples.

Before opening a change:

```powershell
moon fmt
moon info
moon check --deny-warn
moon build
moon test
moon run examples/parse
moon run examples/stream
moon run examples/gsv
moon run examples/fusion
moon run examples/track
```

Add a failing behavior test before changing protocol or analysis behavior. Keep commits focused on one engineering unit. Do not add generated interfaces, documentation-only changes or workflow edits solely to increase commit count.

New sentence support must document field validation, optional values, canonical encoding and protocol references. Do not add network, file or device I/O to the portable library package.
