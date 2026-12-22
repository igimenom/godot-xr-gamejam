# Ejecuta el juego sin ventana N frames y muestra errores/avisos de script (ignora los de OpenXR sin casco).
param([int]$frames = 120)
$g = "C:\Users\igimenom\Downloads\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64_console.exe"
Set-Location (Split-Path $PSScriptRoot -Parent)
& $g --headless --path . --import *> $null
$out = & $g --headless --path . --quit-after $frames 2>&1 | ForEach-Object { "$_" }
$out | Where-Object { $_ -notmatch "OpenXR|xrEnumerate|HMD was not|Windows Mixed|SteamVR|Godot will start|Check logged|initialize_openxr|load_supported|RemoteException|NativeCommandError|CategoryInfo|FullyQualified|En l.nea|^\s*\+|^\s*~|Godot Engine v" } | Select-Object -First 50

