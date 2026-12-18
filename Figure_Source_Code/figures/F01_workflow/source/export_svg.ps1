param([string]$Python='python',[string]$OutDirectory,[string]$Master,[string]$PowerPointPath)
$ErrorActionPreference='Stop'
& (Join-Path $PSScriptRoot 'build_native.ps1') -ExportOnly -Master $Master -Python $Python -OutDirectory $OutDirectory -PowerPointPath $PowerPointPath
