$root = $PSScriptRoot
$files = Get-ChildItem -LiteralPath $root -Recurse -Filter *.ps1 -File
$bad = 0
foreach ($f in $files) {
  $tokens = $null
  $errs = $null
  [System.Management.Automation.Language.Parser]::ParseFile($f.FullName, [ref]$tokens, [ref]$errs) | Out-Null
  if ($errs) {
    $bad++
    foreach ($e in $errs) { "{0}:{1}: {2}" -f $f.Name, $e.Extent.StartLineNumber, $e.Message }
  }
}
if ($bad -eq 0) { "PARSE OK (" + $files.Count + " files)" } else { "PARSE FAIL ($bad file(s))" }
