# Prompts listos para Antigravity o cualquier otra IA / Copy-Paste Prompts for Antigravity or Any AI

🇪🇸 **Español** | 🇬🇧 [English prompt below](#english-prompt)

Copia este bloque y pégalo en **Antigravity** o en cualquier otra IA (**Claude Code, Codex, Cursor, Claude, ChatGPT**, etc.):

```text
Tengo un Xiaomi TV Box S 3rd Gen (modelo MiTV-AFMU0, Android 14, 2 GB de RAM) en mi red Wi-Fi con Depuración por USB / red activada y la app Nuvio (com.nuvio.tv) instalada.

IMPORTANTE (Control remoto completo sin esfuerzo): No soy informático. Siempre que tengas acceso a terminal, encárgate de TODO por control remoto completo sobre mi TV Box y dentro de Nuvio usando ADB (`input keyevent` 19=Arriba, 20=Abajo, 21=Izquierda, 22=Derecha, 23=OK, 4=Atrás, 3=Home + capturas con `adb exec-out screencap -p` para ver dónde está el cursor) e instala automáticamente lo que falte en el PC (`adb`, `git`, `JDK 17` o `Android SDK 34`), sin pedirme hacer nada técnico ni usar el mando físico salvo pulsar "Permitir" en el aviso inicial. Explícame todo en lenguaje sencillo. *(Solo si eres un chat sin terminal, dame los pasos exactos uno a uno).*

### Paso 0 — Conexión, detección de cambios previos y 4 preguntas rápidas
1. Pídeme la IP de mi TV Box (y si no sé mirarla, explícame en 2 líneas cómo verla en `Ajustes > Red e Internet`, o búscala tú en la red local escaneando el puerto `5555`). Conecta con `adb connect <IP>:5555`, dime que acepte el aviso en pantalla de la tele y comprueba que `ro.product.model` sea `MiTV-AFMU0`.
2. **Modo actualización (detectar solo lo que falta / solo novedades):**
   - Lee `settings get global nuvio_tvbox_config_version`, revisa `CHANGELOG.md` (última versión: `v1.0`) y haz una comprobación rápida de solo lectura del estado real (`settings get` de los ajustes clave, `pm list packages -d`, `pm list packages com.gathin.tvhome`, `dumpsys deviceidle whitelist`, `cmd appops get`).
   - Si ves que este TV Box **ya tiene todo o parte aplicado** (por ejemplo si el usuario te pide *"aplica solo lo nuevo"*), dime en lenguaje sencillo qué ya está listo y **aplica únicamente lo que falte o haya cambiado** según el `CHANGELOG.md` (no reinstales CleanYourTV si ya está, no repitas ajustes iguales ni me hagas tocar Nuvio si no hubo cambios en Nuvio desde mi versión).
3. Si es la primera vez (o falta configurarlo), hazme estas 4 preguntas rápidas antes de empezar:
   - ¿Quieres quitar la pantalla de inicio con anuncios de Google TV y poner el menú limpio y ligero **CleanYourTV**? (Dime que no es obligatorio para que Nuvio vaya bien, pero sí muy recomendable para ahorrar memoria en este aparato de 2 GB).
   - ¿Tu tele soporta bien Dolby Vision moderno, o prefieres desactivarlo **dentro de Nuvio** (recomendado si la tele no tiene Dolby Vision o es antigua —ej. LG antigua— donde el vídeo va raro o poco fluido, dejando el TV Box en automático)?
   - ¿Quieres activar un DNS privado para bloquear publicidad básica (`lite.xdp.es`) o dejar el tuyo?
   - ¿Quieres mantener los soniditos del mando al moverte por los menús (`1`) o quitarlos (`0`)?

### 1. Debloat seguro (quitar apps basura de Xiaomi y telemetría)
Deshabilita para el usuario `0` (`pm disable-user --user 0 <paquete>`) estos paquetes innecesarios (solo si existen en el dispositivo):
- `com.mitv.videoplayer`
- `com.xiaomi.mitv.mediaexplorer`
- `com.xiaomi.tvqs.overseas.y24`
- `com.android.adservices.api`
- `com.xiaomi.mitv.smartshare`
- `com.xiaomi.wfdsinkhelperservice`
- `com.xiaomi.mi_connect_service`
- `com.google.android.marvin.talkback`
- `com.google.android.tungsten.setupwraith`
- `com.xm.webcontent`
- `com.xiaomi.mimusic2`
- `com.mitv.gallery`
- `com.xiaomi.statistic`
- `com.android.printspooler`
- `com.android.ondevicepersonalization.services`
- `android.autoinstalls.config.soc.amlogic`
- `com.google.android.syncadapters.calendar`
- `com.mitv.tvhome.oemtab`
- `com.mitv.tvhome.michannel`
- `com.android.federatedcompute.services`
- `com.android.tv.feedbackconsent`
- `com.miui.tv.analytics`
- `com.google.android.feedback`
- `com.google.android.play.games`
- `com.mitv.tvhome.atv`
- `com.mitv.tvhome.mitvplus`

**CleanYourTV (`com.gathin.tvhome`, si respondí que SÍ):**
1. Comprueba primero si `com.gathin.tvhome` ya está instalado (`pm list packages com.gathin.tvhome`).
2. Si **no** está instalado, clona `https://github.com/Gathin23/cleanyourtv` en una carpeta temporal y compílalo e instálalo tú mismo por ADB usando su script oficial (`launcher/build-and-install.ps1 -TvHost <IP>` en Windows o `export TV_HOST=<IP>; launcher/build-and-install.sh` en macOS/Linux; usa JDK 17–22 + Android SDK platform 34 + build-tools 34, o Docker con `tools/docker-build.sh`). Limpia los archivos temporales al terminar.
3. Configúralo como launcher por defecto (`cmd package set-home-activity com.gathin.tvhome/.MainActivity`), activa sus servicios de accesibilidad (`settings put secure enabled_accessibility_services com.gathin.tvhome/.InputKeyService:com.gathin.tvhome/.HomeKeyService` y `settings put secure accessibility_enabled 1`), verifica con `cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.HOME` que responde `com.gathin.tvhome/.MainActivity`, y **solo después** deshabilita `com.google.android.apps.tv.launcherx` (nunca antes de verificar que CleanYourTV ya responde al botón Home).

### 2. Ajustes de sistema, pantalla, animaciones y red (por ADB)
Aplica estos ajustes exactamente:
- **DNS Privado (si respondí que sí):** `settings put global private_dns_mode hostname` y `settings put global private_dns_specifier lite.xdp.es`
- **Animaciones rápidas (0.5x):**
  - `settings put global window_animation_scale 0.5`
  - `settings put global transition_animation_scale 0.5`
  - `settings put global animator_duration_scale 0.5`
- **Wi-Fi sin escaneos ocultos (sin perder el nombre del Wi-Fi en pantalla):**
  - `settings put global wifi_scan_always_enabled 0`
  - `settings put global wifi_networks_available_notification_on 0`
  - `settings put secure location_mode 3`
- **Sonidos de navegación:** `settings put system sound_effects_enabled <1 o 0 según elegí>`
- **HDR y fluidez de fotogramas:**
  - `settings put global hdr_conversion_mode 1`
  - `settings put secure match_content_frame_rate 2`
- **Energía y salvapantallas:**
  - `settings put secure screensaver_enabled 0`
  - `settings put system screen_off_timeout 1800000`
  - `settings put secure sleep_timeout 3600000`

### 3. Liberar RAM y priorizar Nuvio (`com.nuvio.tv`)
1. Protege Nuvio del ahorro de energía:
   - `dumpsys deviceidle whitelist +com.nuvio.tv`
   - `cmd appops set com.nuvio.tv RUN_IN_BACKGROUND allow`
   - `cmd appops set com.nuvio.tv RUN_ANY_IN_BACKGROUND allow`
2. Si tengo instaladas estas apps, impide que se queden gastando RAM en segundo plano (`RUN_IN_BACKGROUND ignore`, `RUN_ANY_IN_BACKGROUND ignore` + `am force-stop`):
   - `com.google.android.youtube.tv`
   - `com.spotify.tv.android`
   - `com.amazon.amazonvideo.livingroom`

### 4. Configurar Nuvio por control remoto completo para 4K Remux (hasta ~150 GB; probado con 120 GB sin cortes)
Abre Nuvio tú mismo (`adb shell monkey -p com.nuvio.tv -c android.intent.category.LAUNCHER 1`), usa `adb exec-out screencap -p` para ir viendo la pantalla y navega con `adb shell input keyevent` (`19`/`20`/`21`/`22`/`23`) hasta dejar **Configuración > Reproducción** exactamente así (confirmando visualmente por captura que cada opción quedó guardada y borrando las capturas temporales al terminar):
- **Vídeo:**
  - `Ajuste de frecuencia de fotogramas`: **Al iniciar/parar**
  - `Coincidencia de resolución`: **OFF**
  - `Gestión de Dolby Vision`: **Automático (recomendado)** si mi tele soporta bien Dolby Vision moderno. *(Si te dije que mi tele no tiene Dolby Vision o es antigua y va rara/poco fluida: deja los ajustes de pantalla del TV Box en **Automático** sin tocarlos, pero **dentro de Nuvio** en `Gestión de Dolby Vision` desactiva Dolby Vision / activa el fallback a HEVC-HDR10 para que salga todo fluido en **HDR10**, y recuérdame elegir enlaces **HDR10 / HDR** o `DV + HDR10` evitando enlaces de solo `DV` puro para no ver colores morados/verdes).*
- **Búfer & Red:**
  - `Memoria nativa de ExoPlayer`: **ON**
  - `Búferes de reproducción personalizados`: **ON**
  - `Duración mínima del búfer`: **15s**
  - `Duración máxima del búfer`: **35s**
  - `Búfer inicial`: **5s**
  - `Búfer tras un corte`: **5s**
  - `Duración del búfer de retroceso`: **0s**
  - `Presupuesto de memoria gestionado`: **ON**
  - `Tamaño del búfer objetivo`: **150 MB (134+16 MB)** *(NUNCA subir a 200 MB porque en este Xiaomi de 2 GB provoca tirones al saturar el límite seguro de ~174 MB).*
  - `Permitir búfer objetivo mayor`: **OFF**
  - `Caché de disco VOD`: **OFF**
  - `Red personalizada`: **ON**
  - `Conexiones paralelas`: **ON**
  - `Número de conexiones`: **2**
  - `Tamaño de fragmento`: **4 MB**

### 5. Comprobación Wi-Fi, optimización opcional del router y consejo TorBox
- Revisa con `dumpsys wifi` si el TV Box está en 5 GHz. Si ves que está en 2.4 GHz (o en una red mezclada), avísame en lenguaje sencillo para conectarlo a mi red de 5 GHz y olvidar la de 2.4 GHz.
- **Router (opcional):** pregúntame si quiero darte acceso a mi router (abriendo la puerta de enlace en el navegador y dejando que yo inicie sesión) para optimizar su configuración Wi-Fi de fábrica (separar SSID de 2.4 y 5 GHz si están mezclados, desactivar Band Steering/MLO conflictivo, buscar un canal 5 GHz limpio con 80 MHz y mejorar la potencia/estabilidad hacia el TV Box).
- Si uso **TorBox**, recuérdame que cuando haga el test de velocidad desde mi cuenta, ponga directamente el servidor que mejores datos me dé.

### 6. Guardar versión y verificación final
Guarda la versión aplicada (`settings put global nuvio_tvbox_config_version 1.0`, o la última versión de `CHANGELOG.md`) para futuras actualizaciones incrementales. Comprueba por ADB que todo quedó aplicado, muestra cuánta RAM libre hay (`free -m`) y, si quiero probar una película 4K pesada en Nuvio, revisa `logcat` unos segundos para confirmarme que va fluida y sin tirones.
```

---

<a id="english-prompt"></a>
## 🇬🇧 English Prompt

Copy this block and paste it into **Antigravity** or any other AI assistant (**Claude Code, Codex, Cursor, Claude, ChatGPT**, etc.):

```text
I have a Xiaomi TV Box S 3rd Gen (model MiTV-AFMU0, Android 14, 2 GB RAM) on my Wi-Fi network with USB / Network debugging enabled, and Nuvio (com.nuvio.tv) installed.

IMPORTANT (Full hands-free remote control): I am not technical. Whenever you have terminal access, take FULL remote control over both my TV Box and inside Nuvio via ADB (`input keyevent` 19=Up, 20=Down, 21=Left, 22=Right, 23=OK, 4=Back, 3=Home + screenshots with `adb exec-out screencap -p` to inspect UI focus) and automatically install any missing PC tools (`adb`, `git`, `JDK 17`, or `Android SDK 34`), without asking me to do technical steps or use the TV remote except clicking "Allow" on the initial TV popup. Explain everything in plain, simple language. *(Only if you are a chat without terminal access, walk me through the exact steps one by one).*

### Step 0 — Connect, detect existing setup & 4 quick questions
1. Ask me for my TV Box IP address (if I don't know how to find it, explain in 2 lines how to check `Settings > Network & Internet`, or scan my local network on port `5555`). Connect with `adb connect <IP>:5555`, tell me to accept the TV popup, and verify `ro.product.model` is `MiTV-AFMU0`.
2. **Update Mode (detect only what's missing / new):**
   - Read `settings get global nuvio_tvbox_config_version`, check `CHANGELOG.md` (latest: `v1.0`), and do a quick read-only inspection of current state (`settings get`, `pm list packages -d`, `pm list packages com.gathin.tvhome`, `dumpsys deviceidle whitelist`, `cmd appops get`).
   - If part or all of this setup is **already applied** (or I asked to apply only new updates), tell me clearly what is already configured and **apply ONLY missing or new items** from `CHANGELOG.md` (do not rebuild/reinstall CleanYourTV if already installed, do not repeat matching settings, and skip Nuvio menus if nothing in Nuvio changed since my version).
3. If this is a first-time setup (or items are missing), ask me these 4 quick questions first:
   - Do you want to replace the ad-heavy Google TV home screen with the clean, lightweight **CleanYourTV** launcher? (Tell me it is optional for Nuvio, but strongly recommended to save RAM on this 2 GB device).
   - Does your TV handle modern Dolby Vision smoothly, or should we disable Dolby Vision **inside Nuvio** (while leaving the TV Box on Automatic) because your TV lacks it or is an older model (e.g., older LG) where video looks weird/stuttery?
   - Do you want to enable basic ad-blocking via Private DNS (`lite.xdp.es`), or leave DNS unchanged?
   - Do you want to keep remote click sounds (`1`) or mute them (`0`)?

### 1. Safe Debloat (remove Xiaomi bloatware & telemetry)
Disable for user `0` (`pm disable-user --user 0 <package>`) these unnecessary packages (only if present on the device):
- `com.mitv.videoplayer`
- `com.xiaomi.mitv.mediaexplorer`
- `com.xiaomi.tvqs.overseas.y24`
- `com.android.adservices.api`
- `com.xiaomi.mitv.smartshare`
- `com.xiaomi.wfdsinkhelperservice`
- `com.xiaomi.mi_connect_service`
- `com.google.android.marvin.talkback`
- `com.google.android.tungsten.setupwraith`
- `com.xm.webcontent`
- `com.xiaomi.mimusic2`
- `com.mitv.gallery`
- `com.xiaomi.statistic`
- `com.android.printspooler`
- `com.android.ondevicepersonalization.services`
- `android.autoinstalls.config.soc.amlogic`
- `com.google.android.syncadapters.calendar`
- `com.mitv.tvhome.oemtab`
- `com.mitv.tvhome.michannel`
- `com.android.federatedcompute.services`
- `com.android.tv.feedbackconsent`
- `com.miui.tv.analytics`
- `com.google.android.feedback`
- `com.google.android.play.games`
- `com.mitv.tvhome.atv`
- `com.mitv.tvhome.mitvplus`

**CleanYourTV (`com.gathin.tvhome`, if I answered YES):**
1. Check first if `com.gathin.tvhome` is already installed (`pm list packages com.gathin.tvhome`).
2. If it is **not** installed, clone `https://github.com/Gathin23/cleanyourtv` into a temporary folder and build/install it over ADB yourself using its official script (`launcher/build-and-install.ps1 -TvHost <IP>` on Windows or `export TV_HOST=<IP>; launcher/build-and-install.sh` on macOS/Linux; uses JDK 17–22 + Android SDK platform 34 + build-tools 34, or Docker via `tools/docker-build.sh`). Clean up temporary files when done.
3. Set it as default Home (`cmd package set-home-activity com.gathin.tvhome/.MainActivity`), enable its accessibility services (`settings put secure enabled_accessibility_services com.gathin.tvhome/.InputKeyService:com.gathin.tvhome/.HomeKeyService` and `settings put secure accessibility_enabled 1`), verify `cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.HOME` returns `com.gathin.tvhome/.MainActivity`, and **only afterward** disable `com.google.android.apps.tv.launcherx` (never before confirming CleanYourTV handles the Home button).

### 2. System, Display, Animation & Network Settings (via ADB)
Apply these exact settings:
- **Private DNS (if I said yes):** `settings put global private_dns_mode hostname` and `settings put global private_dns_specifier lite.xdp.es`
- **Snappy 0.5x animations:**
  - `settings put global window_animation_scale 0.5`
  - `settings put global transition_animation_scale 0.5`
  - `settings put global animator_duration_scale 0.5`
- **Stop background Wi-Fi scans (keep Wi-Fi SSID name visible):**
  - `settings put global wifi_scan_always_enabled 0`
  - `settings put global wifi_networks_available_notification_on 0`
  - `settings put secure location_mode 3`
- **Navigation sounds:** `settings put system sound_effects_enabled <1 or 0 per my choice>`
- **HDR & Frame Rate:**
  - `settings put global hdr_conversion_mode 1`
  - `settings put secure match_content_frame_rate 2`
- **Power & Screensaver:**
  - `settings put secure screensaver_enabled 0`
  - `settings put system screen_off_timeout 1800000`
  - `settings put secure sleep_timeout 3600000`

### 3. RAM Relief & Priority for Nuvio (`com.nuvio.tv`)
1. Keep Nuvio unrestricted:
   - `dumpsys deviceidle whitelist +com.nuvio.tv`
   - `cmd appops set com.nuvio.tv RUN_IN_BACKGROUND allow`
   - `cmd appops set com.nuvio.tv RUN_ANY_IN_BACKGROUND allow`
2. If installed, prevent these heavy apps from idling in RAM (`RUN_IN_BACKGROUND ignore`, `RUN_ANY_IN_BACKGROUND ignore` + `am force-stop`):
   - `com.google.android.youtube.tv`
   - `com.spotify.tv.android`
   - `com.amazon.amazonvideo.livingroom`

### 4. Configure Nuvio via full remote control for 4K Remux (up to ~150 GB; tested smoothly with 120 GB files)
Launch Nuvio yourself (`adb shell monkey -p com.nuvio.tv -c android.intent.category.LAUNCHER 1`), inspect the screen with `adb exec-out screencap -p`, and navigate with `adb shell input keyevent` (`19`/`20`/`21`/`22`/`23`) to set **Settings > Playback** (`Configuración > Reproducción`) as shown below (visually confirming each saved value via screenshot and deleting temporary screenshots afterward):
- **Video:**
  - Frame rate matching (`Ajuste de frecuencia de fotogramas`): **Start/Stop** (`Al iniciar/parar`)
  - Resolution matching (`Coincidencia de resolución`): **OFF**
  - Dolby Vision handling (`Gestión de Dolby Vision`): **Auto (recommended)** (`Automático (recomendado)`) if my TV supports modern Dolby Vision cleanly. *(If I told you my TV lacks Dolby Vision or is older and looks weird/choppy: leave the Xiaomi TV Box display setting on **Automatic**, and **inside Nuvio** under `Gestión de Dolby Vision` disable Dolby Vision / switch to HEVC-HDR10 fallback so everything plays smoothly in **HDR10**, and remind me to pick **HDR10 / HDR** or hybrid `DV + HDR10` links instead of `DV-only` links to avoid purple/green colors).*
- **Buffer & Network:**
  - ExoPlayer native memory (`Memoria nativa de ExoPlayer`): **ON**
  - Custom playback buffers (`Búferes de reproducción personalizados`): **ON**
  - Minimum buffer (`Duración mínima del búfer`): **15s**
  - Maximum buffer (`Duración máxima del búfer`): **35s**
  - Initial buffer (`Búfer inicial`): **5s**
  - Buffer after rebuffer (`Búfer tras un corte`): **5s**
  - Back buffer (`Duración del búfer de retroceso`): **0s**
  - Managed memory budget (`Presupuesto de memoria gestionado`): **ON**
  - Target buffer size (`Tamaño del búfer objetivo`): **150 MB (134+16 MB)** *(NEVER raise to 200 MB—on this 2 GB Xiaomi box it crosses the ~174 MB safe limit and causes GC stutter).*
  - Allow larger target buffer (`Permitir búfer objetivo mayor`): **OFF**
  - VOD disk cache (`Caché de disco VOD`): **OFF**
  - Custom network (`Red personalizada`): **ON**
  - Parallel connections (`Conexiones paralelas`): **ON**
  - Connection count (`Número de conexiones`): **2**
  - Chunk size (`Tamaño de fragmento`): **4 MB**

### 5. Wi-Fi Check, Optional Router Tuning & TorBox Tip
- Check `dumpsys wifi` to see if the box is on 5 GHz. If it is on 2.4 GHz (or a mixed SSID), explain clearly how to connect only to 5 GHz and forget 2.4 GHz.
- **Router (optional):** ask me if I want to give you access to my router (opening the local gateway in the browser and letting me sign in) so you can tune its mediocre stock Wi-Fi settings (split 2.4 GHz and 5 GHz SSIDs if merged, disable problematic Band Steering/MLO, pick a clean 80 MHz 5 GHz channel, and boost signal stability for the TV Box).
- If I use **TorBox**, remind me that after running the speed test from my TorBox account, I should directly pick whichever server gives me the best results.

### 6. Save version & Final Check
Save the applied config version (`settings put global nuvio_tvbox_config_version 1.0`, or the latest version in `CHANGELOG.md`) for future incremental updates. Verify over ADB that all settings, permissions, and free RAM (`free -m`) look good, and if I want to play a heavy 4K movie in Nuvio, check `logcat` briefly to confirm smooth playback with zero frame drops.
```
