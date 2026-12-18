# Ejecuta la prueba automática (tools/autotest.gd) y muestra resultados y errores.
$g = "C:\Users\igimenom\Downloads\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64_console.exe"
Set-Location (Split-Path $PSScriptRoot -Parent)
& $g --headless --path . --import *> $null
$p = Start-Process $g -ArgumentList "--headless", "--path", ".", "--quit-after", "20000", "--", "--autotest" -RedirectStandardOutput out.log -RedirectStandardError err.log -PassThru -NoNewWindow
if (-not $p.WaitForExit(170000)) { $p.Kill(); "KILLED (timeout)" }
Get-Content out.log, err.log | Where-Object { $_ -match "AUTOTEST|SCRIPT ERROR|at: |Parse|ERROR" -and $_ -notmatch "OpenXR|xrEnum|openxr" } | Select-Object -First 70
Remove-Item out.log, err.log -ErrorAction SilentlyContinue
