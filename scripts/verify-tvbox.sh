#!/usr/bin/env bash
set -euo pipefail

TVBOX_IP="${1:-}"
PORT="${2:-5555}"

if [[ -z "$TVBOX_IP" ]]; then
  echo "Uso: $0 <IP_TV_BOX> [PUERTO_ADB=5555]"
  exit 1
fi

TARGET="${TVBOX_IP}:${PORT}"
command -v adb >/dev/null 2>&1 || { echo "Error: 'adb' no está en PATH."; exit 1; }

adb connect "${TARGET}"

echo -e "\n--- MODELO & ANDROID ---"
adb -s "${TARGET}" shell "getprop ro.product.model; getprop ro.build.version.release"

echo -e "\n--- SETTINGS CLAVE ---"
for pair in \
  "global private_dns_mode" \
  "global private_dns_specifier" \
  "global window_animation_scale" \
  "global transition_animation_scale" \
  "global animator_duration_scale" \
  "global wifi_scan_always_enabled" \
  "global wifi_networks_available_notification_on" \
  "secure location_mode" \
  "system sound_effects_enabled" \
  "global hdr_conversion_mode" \
  "secure match_content_frame_rate" \
  "secure screensaver_enabled" \
  "system screen_off_timeout" \
  "secure sleep_timeout" \
  "global nuvio_tvbox_config_version"; do
  val="$(adb -s "${TARGET}" shell "settings get ${pair}" | tr -d '\r')"
  printf "  %-44s = %s\n" "${pair}" "${val}"
done

echo -e "\n--- MEMORIA LIBRE ---"
adb -s "${TARGET}" shell "free -m"

echo -e "\n--- DOZE WHITELIST (Nuvio) ---"
adb -s "${TARGET}" shell "dumpsys deviceidle whitelist" | grep -i "com.nuvio.tv" || echo "(no incluido)"

echo -e "\n--- WIFI ACTUAL ---"
adb -s "${TARGET}" shell "cmd wifi status" | grep -E "Wifi is connected|Wi-Fi standard|Frequency|Link speed|RSSI" || true

echo -e "\n--- PAQUETES DESHABILITADOS ---"
adb -s "${TARGET}" shell "pm list packages -d"
