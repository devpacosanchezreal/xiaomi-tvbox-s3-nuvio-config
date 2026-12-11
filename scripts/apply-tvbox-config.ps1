<#
.SYNOPSIS
    Aplica la optimización de sistema, RAM, pantalla y red por ADB para Xiaomi TV Box S 3rd Gen (MiTV-AFMU0).
.PARAMETER TvBoxIp
    Dirección IP local del TV Box (con Depuración por red activada).
.PARAMETER Port
    Puerto ADB (por defecto 5555).
.PARAMETER AdbPath
    Ruta al ejecutable adb (por defecto busca `adb` en PATH o Android SDK local).
.PARAMETER PrivateDns
    Hostname de DNS Privado opcional (por ejemplo: "lite.xdp.es"). Si se omite, no modifica el DNS Privado.
.PARAMETER IncludeLauncherDebloat
    Solo usar si CleanYourTV (com.gathin.tvhome) ya está instalado. Lo fija como launcher, activa accesibilidad y deshabilita launcherx.
.PARAMETER DisableNavSounds
    Desactiva los sonidos de navegación del sistema (por defecto se mantienen en 1).
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$TvBoxIp,

    [int]$Port = 5555,

    [string]$AdbPath = "",

    [string]$PrivateDns = "",

    [switch]$IncludeLauncherDebloat,

    [switch]$DisableNavSounds
)

$ErrorActionPreference = "Stop"

function Resolve-AdbExecutable {
    param([string]$RequestedPath)
    if ($RequestedPath -and (Test-Path $RequestedPath)) {
        return $RequestedPath
    }
    $cmd = Get-Command adb -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    $sdkAdb = Join-Path $env:LOCALAPPDATA "Android\Sdk\platform-tools\adb.exe"
    if (Test-Path $sdkAdb) { return $sdkAdb }
    throw "No se encontró 'adb'. Instálalo o pásalo con -AdbPath."
}

$adb = Resolve-AdbExecutable -RequestedPath $AdbPath
$target = "${TvBoxIp}:${Port}"

Write-Host "Conectando a $target ..." -ForegroundColor Cyan
& $adb connect $target
if ($LASTEXITCODE -ne 0) {
    throw "No se pudo conectar por ADB a $target"
}

$model = (& $adb -s $target shell getprop ro.product.model).Trim()
if ($model -ne "MiTV-AFMU0") {
    Write-Warning "El modelo detectado es '$model' (este perfil está validado para 'MiTV-AFMU0')."
    $reply = Read-Host "¿Deseas continuar igualmente? (s/N)"
    if ($reply -notin @("s", "S", "si", "SI")) {
        Write-Host "Cancelado sin cambios."
        exit 0
    }
}

Write-Host "1/4 Aplicando debloat seguro..." -ForegroundColor Cyan
$bloatPackages = @(
    "com.mitv.videoplayer",
    "com.xiaomi.mitv.mediaexplorer",
    "com.xiaomi.tvqs.overseas.y24",
    "com.android.adservices.api",
    "com.xiaomi.mitv.smartshare",
    "com.xiaomi.wfdsinkhelperservice",
    "com.xiaomi.mi_connect_service",
    "com.google.android.marvin.talkback",
    "com.google.android.tungsten.setupwraith",
    "com.xm.webcontent",
    "com.xiaomi.mimusic2",
    "com.mitv.gallery",
    "com.xiaomi.statistic",
    "com.android.printspooler",
    "com.android.ondevicepersonalization.services",
    "android.autoinstalls.config.soc.amlogic",
    "com.google.android.syncadapters.calendar",
    "com.mitv.tvhome.oemtab",
    "com.mitv.tvhome.michannel",
    "com.android.federatedcompute.services",
    "com.android.tv.feedbackconsent",
    "com.miui.tv.analytics",
    "com.google.android.feedback",
    "com.google.android.play.games",
    "com.mitv.tvhome.atv",
    "com.mitv.tvhome.mitvplus"
)

$installedAll = (& $adb -s $target shell pm list packages) -replace "^package:", "" | ForEach-Object { $_.Trim() }
foreach ($pkg in $bloatPackages) {
    if ($installedAll -contains $pkg) {
        & $adb -s $target shell pm disable-user --user 0 $pkg | Out-Null
        Write-Host "  - Deshabilitado: $pkg"
    }
}

if ($IncludeLauncherDebloat) {
    if ($installedAll -contains "com.gathin.tvhome") {
        Write-Host "  - Configurando CleanYourTV (com.gathin.tvhome) como launcher..."
        & $adb -s $target shell cmd package set-home-activity "com.gathin.tvhome/.MainActivity"
        & $adb -s $target shell settings put secure enabled_accessibility_services "com.gathin.tvhome/.InputKeyService:com.gathin.tvhome/.HomeKeyService"
        & $adb -s $target shell settings put secure accessibility_enabled 1
        if ($installedAll -contains "com.google.android.apps.tv.launcherx") {
            & $adb -s $target shell pm disable-user --user 0 com.google.android.apps.tv.launcherx | Out-Null
            Write-Host "  - Deshabilitado launcher oficial: com.google.android.apps.tv.launcherx"
        }
    } else {
        Write-Warning "CleanYourTV (com.gathin.tvhome) no está instalado; NO se deshabilita launcherx."
    }
}

Write-Host "2/4 Aplicando ajustes de sistema, pantalla y red..." -ForegroundColor Cyan
$navSoundVal = if ($DisableNavSounds) { "0" } else { "1" }
$settingsCommands = @(
    "settings put global window_animation_scale 0.5",
    "settings put global transition_animation_scale 0.5",
    "settings put global animator_duration_scale 0.5",
    "settings put global wifi_scan_always_enabled 0",
    "settings put global wifi_networks_available_notification_on 0",
    "settings put secure location_mode 3",
    "settings put system sound_effects_enabled $navSoundVal",
    "settings put global hdr_conversion_mode 1",
    "settings put secure match_content_frame_rate 2",
    "settings put secure screensaver_enabled 0",
    "settings put system screen_off_timeout 1800000",
    "settings put secure sleep_timeout 3600000",
    "settings put global nuvio_tvbox_config_version 1.0"
)
if ($PrivateDns) {
    $settingsCommands += "settings put global private_dns_mode hostname"
    $settingsCommands += "settings put global private_dns_specifier $PrivateDns"
}

foreach ($cmd in $settingsCommands) {
    & $adb -s $target shell $cmd
}

Write-Host "3/4 Configurando prioridad y Doze whitelist para Nuvio..." -ForegroundColor Cyan
if ($installedAll -contains "com.nuvio.tv") {
    & $adb -s $target shell dumpsys deviceidle whitelist +com.nuvio.tv
    & $adb -s $target shell cmd appops set com.nuvio.tv RUN_IN_BACKGROUND allow
    & $adb -s $target shell cmd appops set com.nuvio.tv RUN_ANY_IN_BACKGROUND allow
} else {
    Write-Warning "Nuvio (com.nuvio.tv) no detectado aún; instala Nuvio y vuelve a ejecutar."
}

Write-Host "4/4 Restringiendo segundo plano de apps pesadas..." -ForegroundColor Cyan
$bgRestrictPackages = @(
    "com.google.android.youtube.tv",
    "com.spotify.tv.android",
    "com.amazon.amazonvideo.livingroom"
)
foreach ($pkg in $bgRestrictPackages) {
    if ($installedAll -contains $pkg) {
        & $adb -s $target shell cmd appops set $pkg RUN_IN_BACKGROUND ignore
        & $adb -s $target shell cmd appops set $pkg RUN_ANY_IN_BACKGROUND ignore
        & $adb -s $target shell am force-stop $pkg
        Write-Host "  - Restringido y detenido: $pkg"
    }
}

Write-Host "`nListo. Recuerda configurar Nuvio > Reproducción según el README.md (Búfer objetivo: 150 MB, Conexiones: 2x4 MB, Caché VOD: OFF)." -ForegroundColor Green
