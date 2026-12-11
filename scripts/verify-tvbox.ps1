<#
.SYNOPSIS
    Comprueba por ADB (solo lectura) los ajustes aplicados, memoria, Wi-Fi y restricciones en Xiaomi TV Box S 3rd Gen.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$TvBoxIp,

    [int]$Port = 5555,

    [string]$AdbPath = ""
)

$ErrorActionPreference = "Stop"

if (-not $AdbPath) {
    $cmd = Get-Command adb -ErrorAction SilentlyContinue
    if ($cmd) { $AdbPath = $cmd.Source }
    else { $AdbPath = Join-Path $env:LOCALAPPDATA "Android\Sdk\platform-tools\adb.exe" }
}
if (-not (Test-Path $AdbPath)) { throw "No se encontró 'adb'." }

$target = "${TvBoxIp}:${Port}"
& $AdbPath connect $target

Write-Host "`n--- MODELO & SISTEMA ---" -ForegroundColor Cyan
& $AdbPath -s $target shell "getprop ro.product.model; getprop ro.build.version.release"

Write-Host "`n--- SETTINGS CLAVE ---" -ForegroundColor Cyan
$keys = @(
    "global private_dns_mode",
    "global private_dns_specifier",
    "global window_animation_scale",
    "global transition_animation_scale",
    "global animator_duration_scale",
    "global wifi_scan_always_enabled",
    "global wifi_networks_available_notification_on",
    "secure location_mode",
    "system sound_effects_enabled",
    "global hdr_conversion_mode",
    "secure match_content_frame_rate",
    "secure screensaver_enabled",
    "system screen_off_timeout",
    "secure sleep_timeout",
    "global nuvio_tvbox_config_version"
)
foreach ($k in $keys) {
    $val = (& $AdbPath -s $target shell "settings get $k").Trim()
    Write-Host ("  {0,-44} = {1}" -f $k, $val)
}

Write-Host "`n--- MEMORIA LIBRE ---" -ForegroundColor Cyan
& $AdbPath -s $target shell "free -m"

Write-Host "`n--- DOZE WHITELIST (Nuvio) ---" -ForegroundColor Cyan
& $AdbPath -s $target shell "dumpsys deviceidle whitelist" | Select-String -Pattern "com.nuvio.tv"

Write-Host "`n--- WIFI ACTUAL (banda / estandar / velocidad) ---" -ForegroundColor Cyan
& $AdbPath -s $target shell "cmd wifi status" | Select-String -Pattern "Wifi is connected|Wi-Fi standard|Frequency|Link speed|RSSI"

Write-Host "`n--- PAQUETES DESHABILITADOS ---" -ForegroundColor Cyan
& $AdbPath -s $target shell "pm list packages -d"
