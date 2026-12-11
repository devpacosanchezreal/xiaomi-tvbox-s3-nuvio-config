#!/usr/bin/env bash
set -euo pipefail

TVBOX_IP="${1:-}"
PORT="5555"
PRIVATE_DNS=""
INCLUDE_LAUNCHER_DEBLOAT="0"
NAV_SOUNDS="1"

if [[ -z "$TVBOX_IP" ]]; then
  echo "Uso: $0 <IP_TV_BOX> [--port 5555] [--private-dns lite.xdp.es] [--include-launcher-debloat] [--disable-nav-sounds]"
  exit 1
fi
shift

while [[ $# -gt 0 ]]; do
  case "$1" in
    --port) PORT="$2"; shift 2 ;;
    --private-dns) PRIVATE_DNS="$2"; shift 2 ;;
    --include-launcher-debloat) INCLUDE_LAUNCHER_DEBLOAT="1"; shift ;;
    --disable-nav-sounds) NAV_SOUNDS="0"; shift ;;
    *) echo "Opción desconocida: $1"; exit 1 ;;
  esac
done

TARGET="${TVBOX_IP}:${PORT}"
command -v adb >/dev/null 2>&1 || { echo "Error: 'adb' no está en PATH."; exit 1; }

echo "Conectando a ${TARGET}..."
adb connect "${TARGET}"

MODEL="$(adb -s "${TARGET}" shell getprop ro.product.model | tr -d '\r')"
if [[ "$MODEL" != "MiTV-AFMU0" ]]; then
  read -r -p "Modelo detectado '${MODEL}' (esperado 'MiTV-AFMU0'). ¿Continuar igualmente? [s/N] " ans
  if [[ ! "$ans" =~ ^[sS]$ ]]; then
    echo "Cancelado."
    exit 0
  fi
fi

INSTALLED="$(adb -s "${TARGET}" shell pm list packages | tr -d '\r' | sed 's/^package://')"
has_pkg() { grep -Fxq "$1" <<<"$INSTALLED"; }

echo "1/4 Aplicando debloat seguro..."
BLOAT_PKGS=(
  com.mitv.videoplayer
  com.xiaomi.mitv.mediaexplorer
  com.xiaomi.tvqs.overseas.y24
  com.android.adservices.api
  com.xiaomi.mitv.smartshare
  com.xiaomi.wfdsinkhelperservice
  com.xiaomi.mi_connect_service
  com.google.android.marvin.talkback
  com.google.android.tungsten.setupwraith
  com.xm.webcontent
  com.xiaomi.mimusic2
  com.mitv.gallery
  com.xiaomi.statistic
  com.android.printspooler
  com.android.ondevicepersonalization.services
  android.autoinstalls.config.soc.amlogic
  com.google.android.syncadapters.calendar
  com.mitv.tvhome.oemtab
  com.mitv.tvhome.michannel
  com.android.federatedcompute.services
  com.android.tv.feedbackconsent
  com.miui.tv.analytics
  com.google.android.feedback
  com.google.android.play.games
  com.mitv.tvhome.atv
  com.mitv.tvhome.mitvplus
)

for pkg in "${BLOAT_PKGS[@]}"; do
  if has_pkg "$pkg"; then
    adb -s "${TARGET}" shell pm disable-user --user 0 "$pkg" >/dev/null
    echo "  - Deshabilitado: $pkg"
  fi
done

if [[ "$INCLUDE_LAUNCHER_DEBLOAT" == "1" ]]; then
  if has_pkg "com.gathin.tvhome"; then
    adb -s "${TARGET}" shell cmd package set-home-activity "com.gathin.tvhome/.MainActivity"
    adb -s "${TARGET}" shell settings put secure enabled_accessibility_services "com.gathin.tvhome/.InputKeyService:com.gathin.tvhome/.HomeKeyService"
    adb -s "${TARGET}" shell settings put secure accessibility_enabled 1
    if has_pkg "com.google.android.apps.tv.launcherx"; then
      adb -s "${TARGET}" shell pm disable-user --user 0 com.google.android.apps.tv.launcherx >/dev/null
      echo "  - CleanYourTV activado y launcherx deshabilitado."
    fi
  else
    echo "Aviso: com.gathin.tvhome no instalado; no se deshabilita launcherx."
  fi
fi

echo "2/4 Aplicando ajustes de sistema, pantalla y red..."
adb -s "${TARGET}" shell "
  settings put global window_animation_scale 0.5
  settings put global transition_animation_scale 0.5
  settings put global animator_duration_scale 0.5
  settings put global wifi_scan_always_enabled 0
  settings put global wifi_networks_available_notification_on 0
  settings put secure location_mode 3
  settings put system sound_effects_enabled ${NAV_SOUNDS}
  settings put global hdr_conversion_mode 1
  settings put secure match_content_frame_rate 2
  settings put secure screensaver_enabled 0
  settings put system screen_off_timeout 1800000
  settings put secure sleep_timeout 3600000
  settings put global nuvio_tvbox_config_version 1.0
"
if [[ -n "$PRIVATE_DNS" ]]; then
  adb -s "${TARGET}" shell "
    settings put global private_dns_mode hostname
    settings put global private_dns_specifier ${PRIVATE_DNS}
  "
fi

echo "3/4 Configurando prioridad y Doze whitelist para Nuvio..."
if has_pkg "com.nuvio.tv"; then
  adb -s "${TARGET}" shell dumpsys deviceidle whitelist +com.nuvio.tv
  adb -s "${TARGET}" shell cmd appops set com.nuvio.tv RUN_IN_BACKGROUND allow
  adb -s "${TARGET}" shell cmd appops set com.nuvio.tv RUN_ANY_IN_BACKGROUND allow
else
  echo "Aviso: com.nuvio.tv no encontrado."
fi

echo "4/4 Restringiendo segundo plano de apps pesadas..."
for pkg in com.google.android.youtube.tv com.spotify.tv.android com.amazon.amazonvideo.livingroom; do
  if has_pkg "$pkg"; then
    adb -s "${TARGET}" shell cmd appops set "$pkg" RUN_IN_BACKGROUND ignore
    adb -s "${TARGET}" shell cmd appops set "$pkg" RUN_ANY_IN_BACKGROUND ignore
    adb -s "${TARGET}" shell am force-stop "$pkg"
    echo "  - Restringido y detenido: $pkg"
  fi
done

echo "Listo. Configura Nuvio > Reproducción según el README.md."
