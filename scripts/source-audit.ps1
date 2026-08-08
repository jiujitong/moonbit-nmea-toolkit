$ErrorActionPreference = "Stop"

$root = Split-Path -Parent $PSScriptRoot
$sources = Get-ChildItem -LiteralPath $root -File -Filter "*.mbt" |
  Where-Object { $_.Name -notmatch "(_test|_wbtest)\.mbt$" }
$lineCount = ($sources | Get-Content | Measure-Object -Line).Lines

if ($lineCount -lt 4500 -or $lineCount -gt 10000) {
  throw "Substantive root MoonBit source count $lineCount is outside 4500..10000."
}

$scanFiles = @($sources.FullName)
$scanFiles += Join-Path $root "README.md"
$scanFiles += Join-Path $root "README.mbt.md"
$forbidden = Select-String -Path $scanFiles -Pattern "TODO|TBD|stub|fake|MVP" -CaseSensitive:$false
if ($forbidden) {
  $forbidden | ForEach-Object { Write-Error $_.ToString() }
  throw "Forbidden unfinished-work marker found in production source or public README."
}

foreach ($required in @("LICENSE", "NOTICE", "README.md", "README.mbt.md")) {
  if (-not (Test-Path -LiteralPath (Join-Path $root $required) -PathType Leaf)) {
    throw "Required file is missing: $required"
  }
}

Write-Output "Substantive root MoonBit lines: $lineCount"
Write-Output "Source and license audit passed."
