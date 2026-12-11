# Historial de cambios / Changelog

🇪🇸 **Español** | 🇬🇧 [English below](#english-changelog)

Este archivo permite que tus amigos actualicen su TV Box **aplicando solo las novedades**, sin tener que repetir todo desde cero.

---

## v1.0 (Configuración inicial completa)
- **Debloat seguro:** deshabilitados 26 paquetes de Xiaomi/Google en segundo plano (`pm disable-user --user 0`).
- **Launcher limpio (opcional recomendado):** detección e instalación automática de **CleanYourTV** (`com.gathin.tvhome`) + activación de accesibilidad + deshabilitación segura de `com.google.android.apps.tv.launcherx`.
- **Sistema y pantalla:** animaciones `0.5x`, `hdr_conversion_mode=1` (Passthrough), `match_content_frame_rate=2`, `wifi_scan_always_enabled=0`, `wifi_networks_available_notification_on=0`, `location_mode=3`, `screensaver_enabled=0`, `screen_off_timeout=1800000`, `sleep_timeout=3600000`.
- **DNS Privado (opcional):** `lite.xdp.es`.
- **RAM y segundo plano:** `com.nuvio.tv` en lista blanca Doze + `RUN_IN_BACKGROUND allow`; restricción + `force-stop` en `com.google.android.youtube.tv`, `com.spotify.tv.android`, `com.amazon.amazonvideo.livingroom`.
- **Nuvio (`Configuración > Reproducción`):** frecuencia `Al iniciar/parar`, resolución `OFF`, Dolby Vision `Automático`, memoria nativa ExoPlayer `ON`, búfer `15s/35s/5s/5s/0s`, presupuesto gestionado `ON`, objetivo `150 MB (134+16 MB)`, búfer mayor `OFF`, caché disco VOD `OFF`, red personalizada `2 × 4 MB` (probado fluido hasta ~120–150 GB 4K Remux).
- **Red y debrid:** Wi-Fi solo en 5 GHz dedicado; consejo TorBox (elegir el servidor con mejores resultados en su test).

---

<a id="english-changelog"></a>
## 🇬🇧 English Changelog

This file allows friends to update their TV Box by **applying only new changes**, without redoing the full setup from scratch.

### v1.0 (Initial complete setup)
- **Safe debloat:** 26 Xiaomi/Google background bloat packages disabled (`pm disable-user --user 0`).
- **Clean launcher (optional, recommended):** detect/build/install **CleanYourTV** (`com.gathin.tvhome`) + accessibility services + safely disable `com.google.android.apps.tv.launcherx`.
- **System & display:** `0.5x` animations, `hdr_conversion_mode=1` (Passthrough), `match_content_frame_rate=2`, `wifi_scan_always_enabled=0`, `wifi_networks_available_notification_on=0`, `location_mode=3`, `screensaver_enabled=0`, `screen_off_timeout=1800000`, `sleep_timeout=3600000`.
- **Private DNS (optional):** `lite.xdp.es`.
- **RAM & background:** `com.nuvio.tv` Doze whitelist + `RUN_IN_BACKGROUND allow`; restrict & force-stop `com.google.android.youtube.tv`, `com.spotify.tv.android`, `com.amazon.amazonvideo.livingroom`.
- **Nuvio (`Settings > Playback`):** frame rate `Start/Stop`, resolution `OFF`, Dolby Vision `Auto`, ExoPlayer native memory `ON`, buffers `15s/35s/5s/5s/0s`, managed memory budget `ON`, target `150 MB (134+16 MB)`, larger buffer `OFF`, VOD disk cache `OFF`, custom network `2 × 4 MB` (tested smooth up to ~120–150 GB 4K Remux).
- **Network & debrid:** dedicated 5 GHz Wi-Fi; TorBox tip (pick whichever server gives the best speed test results).
