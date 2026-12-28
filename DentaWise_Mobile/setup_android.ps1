# DentaWise mobile: generate platform files, verify the source, then build a debug APK.
# Run this script from a PowerShell prompt on Windows after Flutter and Android SDK setup.
param([switch]$TestOnly)
$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot
function Invoke-Checked {
  param([string]$Command,[string[]]$Arguments)
  & $Command @Arguments
  if ($LASTEXITCODE -ne 0) { throw "$Command failed ($LASTEXITCODE). Review the output before continuing." }
}
if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
  throw "Flutter SDK not found. Install Flutter from https://docs.flutter.dev/get-started/install and add its bin folder to PATH."
}
Invoke-Checked flutter @("doctor","-v")
# Use a separate temporary scaffold so Flutter cannot overwrite project source.
if (-not (Test-Path "android") -or -not (Test-Path "ios")) {
  $tempRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("DentaWiseScaffold-" + [guid]::NewGuid().ToString())
  $tempProject = Join-Path $tempRoot "dentawise"
  New-Item -ItemType Directory -Path $tempRoot | Out-Null
  try {
    Invoke-Checked flutter @("create","--platforms=android,ios","--org","ca.dentawise.demo","--project-name","dentawise","--empty",$tempProject)
    foreach ($folder in @("android","ios")) {
      if (-not (Test-Path $folder)) { Copy-Item (Join-Path $tempProject $folder) -Destination "." -Recurse }
    }
    if (-not (Test-Path ".metadata")) { Copy-Item (Join-Path $tempProject ".metadata") -Destination "." }
    $manifest = "android/app/src/main/AndroidManifest.xml"
    if (Test-Path $manifest) {
      $text = Get-Content $manifest -Raw
      $text = $text.Replace('android:label="dentawise"', 'android:label="DentaWise"')
      [System.IO.File]::WriteAllText((Join-Path $PSScriptRoot $manifest), $text, [System.Text.UTF8Encoding]::new($false))
    }
  } finally {
    # Only remove the temporary scaffold created by this script.
    Remove-Item -LiteralPath $tempRoot -Recurse -Force
  }
}
Invoke-Checked flutter @("pub","get")
Invoke-Checked dart @("format","lib","test")
Invoke-Checked flutter @("analyze","--no-fatal-infos","--no-fatal-warnings")
Invoke-Checked flutter @("test")
if (-not $TestOnly) {
  Invoke-Checked flutter @("build","apk","--debug")
  Write-Host "Debug APK: build/app/outputs/flutter-apk/app-debug.apk"
}
