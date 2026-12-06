<#
  One-shot clean start for the Kanban pet.

  Stops any running instance, deletes the saved garden/care state
  (%APPDATA%\ShilvKanban\pet-garden.json* and the dead legacy pet-state.json),
  keeps position.txt so the window stays where you put it, then relaunches.

  Usage:
    powershell -NoProfile -ExecutionPolicy Bypass -File _reset_save.ps1
    powershell -NoProfile -STA -ExecutionPolicy Bypass -File _reset_save.ps1 -NoLaunch
#>
param([switch]$NoLaunch)

$ErrorActionPreference = 'Stop'
$here = $PSScriptRoot
$stateDir = Join-Path $env:APPDATA 'ShilvKanban'

Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" |
  Where-Object { $_.CommandLine -like '*kanban-pet.ps1*' -and $_.ProcessId -ne $PID } |
  ForEach-Object {
    Write-Output ("STOP " + $_.ProcessId)
    Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue
  }
Start-Sleep -Milliseconds 700

if (Test-Path -LiteralPath $stateDir) {
  Get-ChildItem -LiteralPath $stateDir -File | Where-Object {
    $_.Name -like 'pet-garden.json*' -or $_.Name -eq 'pet-state.json'
  } | ForEach-Object {
    Remove-Item -LiteralPath $_.FullName -Force
    Write-Output ("DELETED " + $_.Name)
  }
} else {
  Write-Output "no state dir yet: $stateDir"
}

if (-not $NoLaunch) {
  $vbs = Get-ChildItem -LiteralPath $here -Filter '*.vbs' | Select-Object -First 1
  if ($vbs) {
    Start-Process -FilePath $vbs.FullName -WorkingDirectory $here
    Write-Output ("LAUNCHED " + $vbs.Name)
  }
}
