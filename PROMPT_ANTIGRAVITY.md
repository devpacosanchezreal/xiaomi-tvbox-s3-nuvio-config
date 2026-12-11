# Prompts listos para Antigravity o cualquier otra IA / Copy-Paste Prompts for Antigravity or Any AI

🇪🇸 **Español** | 🇬🇧 [English prompt below](#english-prompt)

Copia todo el bloque siguiente y pégalo en **Antigravity** o en cualquier otro asistente de IA (**Claude Code, Codex, Cursor, Claude**, etc.):

```text
Tengo un Xiaomi TV Box S 3rd Gen (modelo MiTV-AFMU0, Android 14, 2 GB de RAM) en mi red local con Depuración por red / ADB activada, y la app Nuvio (com.nuvio.tv) instalada.

Quiero que apliques exactamente esta optimización de sistema, memoria, pantalla, red y reproducción pensada específicamente para los 2 GB de RAM de este modelo. Antes de ejecutar nada por ADB, pídeme la IP local de mi TV Box (conecta con `<IP>:5555` y dime que acepte el aviso en pantalla si sale) y comprueba que `ro.product.model` corresponde a `MiTV-AFMU0`.

### 1. Debloat seguro (deshabilitar bloatware de Xiaomi y telemetría)
Deshabilita para el usuario `0` (`pm disable-user --user 0 <paquete>`) estos paquetes innecesarios de Xiaomi/Google que consumen RAM y segundo plano (solo si existen en el dispositivo):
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

*(Opcional, muy recomendado — Launcher ligero CleanYourTV):* Pregúntame primero si quiero sustituir el launcher oficial de Google TV (que consume bastante RAM con anuncios y recomendaciones) por **CleanYourTV** (`com.gathin.tvhome`, https://github.com/Gathin23/cleanyourtv). No es obligatorio para que Nuvio vaya fluido, pero ayuda bastante a liberar RAM en este modelo de 2 GB. Si te digo que sí:
1. Comprueba primero si `com.gathin.tvhome` ya está instalado (`pm list packages com.gathin.tvhome`).
2. Si **no** está instalado, clona `https://github.com/Gathin23/cleanyourtv` en una carpeta temporal y compílalo e instálalo por ADB usando su script oficial (`launcher/build-and-install.ps1 -TvHost <IP>` en Windows o `export TV_HOST=<IP>; launcher/build-and-install.sh` en macOS/Linux; requiere JDK 17–22 y Android SDK platform 34 + build-tools 34, o bien Docker mediante `tools/docker-build.sh`).
3. Configúralo como launcher por defecto (`cmd package set-home-activity com.gathin.tvhome/.MainActivity`), activa sus servicios de accesibilidad (`settings put secure enabled_accessibility_services com.gathin.tvhome/.InputKeyService:com.gathin.tvhome/.HomeKeyService` y `settings put secure accessibility_enabled 1`), comprueba con `cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.HOME` que responde `com.gathin.tvhome/.MainActivity`, y **solo después** deshabilita `com.google.android.apps.tv.launcherx` (nunca antes de confirmar que CleanYourTV ya funciona como Home).

### 2. Ajustes de sistema, pantalla, animaciones y red (por ADB)
Aplica estos ajustes exactamente:
- **DNS Privado (opcional):** pregúntame antes si quiero configurar `settings put global private_dns_mode hostname` y `settings put global private_dns_specifier lite.xdp.es` o dejar el mío.
- **Animaciones ágiles a 0.5x:**
  - `settings put global window_animation_scale 0.5`
  - `settings put global transition_animation_scale 0.5`
  - `settings put global animator_duration_scale 0.5`
- **Wi-Fi sin escaneos en segundo plano (sin romper el nombre del SSID en launchers):**
  - `settings put global wifi_scan_always_enabled 0`
  - `settings put global wifi_networks_available_notification_on 0`
  - `settings put secure location_mode 3` (mantener en `3` para que los launchers muestren el nombre del Wi-Fi en lugar de "Wi-Fi" genérico).
- **Sonidos de navegación:** mantener `settings put system sound_effects_enabled 1` (pregúntame si prefiero desactivarlo).
- **HDR y Frame Rate (clave para evitar saltos y lavados de color):**
  - `settings put global hdr_conversion_mode 1` (equivale a *Adaptarse al rango dinámico del contenido* / Passthrough).
  - `settings put secure match_content_frame_rate 2`
- **Energía y salvapantallas:**
  - `settings put secure screensaver_enabled 0`
  - `settings put system screen_off_timeout 1800000` (30 min)
  - `settings put secure sleep_timeout 3600000` (60 min)

### 3. Liberación de RAM y prioridad para Nuvio (`com.nuvio.tv`)
Como el TV Box tiene ~1917 MB de RAM total, protege a Nuvio y frena las apps que comen memoria oculta:
1. Añade `com.nuvio.tv` a la lista blanca de Doze y permite ejecución en segundo plano:
   - `dumpsys deviceidle whitelist +com.nuvio.tv`
   - `cmd appops set com.nuvio.tv RUN_IN_BACKGROUND allow`
   - `cmd appops set com.nuvio.tv RUN_ANY_IN_BACKGROUND allow`
2. Si tengo instaladas algunas de estas apps, restringe su segundo plano (`RUN_IN_BACKGROUND ignore`, `RUN_ANY_IN_BACKGROUND ignore`) y fuerza su cierre (`am force-stop`):
   - `com.google.android.youtube.tv` (evita también el proceso `youtube.tv.recommendations`)
   - `com.spotify.tv.android`
   - `com.amazon.amazonvideo.livingroom` (Prime Video)

### 4. Configuración exacta de Nuvio (`com.nuvio.tv`) para reproducción 4K Remux (hasta ~150 GB; probado en archivos de 120 GB) sin tirones
Guíame por la interfaz (o abre Nuvio por ADB y ve revisando con capturas de pantalla si quieres) para dejar **Configuración > Reproducción** así:
- **Vídeo:**
  - `Ajuste de frecuencia de fotogramas`: **Al iniciar/parar**
  - `Coincidencia de resolución`: **OFF**
  - `Gestión de Dolby Vision`: **Automático (recomendado)**
- **Búfer & Red:**
  - `Memoria nativa de ExoPlayer`: **ON**
  - `Búferes de reproducción personalizados`: **ON**
  - `Duración mínima del búfer`: **15s**
  - `Duración máxima del búfer`: **35s**
  - `Búfer inicial`: **5s**
  - `Búfer tras un corte`: **5s**
  - `Duración del búfer de retroceso`: **0s**
  - `Presupuesto de memoria gestionado`: **ON**
  - `Tamaño del búfer objetivo`: **150 MB (134+16 MB)** *(MUY IMPORTANTE: no subir a 200 MB porque en este Xiaomi de 2 GB de RAM el presupuesto seguro de Nuvio es ~174 MB; pasarse provoca pausas largas del Garbage Collector de Android y cortes/microtirones de imagen).*
  - `Permitir búfer objetivo mayor`: **OFF**
  - `Caché de disco VOD`: **OFF**
  - `Red personalizada`: **ON**
  - `Conexiones paralelas`: **ON**
  - `Número de conexiones`: **2**
  - `Tamaño de fragmento`: **4 MB**

### 5. Buenas prácticas de red (solo comprobación en el TV Box)
- Revisa con `dumpsys wifi` en qué banda está conectado el chip `aml_w2` del TV Box. Si ves que está en 2.4 GHz (o en una red mezclada 2.4/5 GHz con riesgo de caer a 2.4 GHz), avísame para conectarlo a un SSID exclusivo de 5 GHz y olvidar las redes de 2.4 GHz desde el propio TV Box.
- Si uso **TorBox**, recuérdame que cuando haga el test de velocidad desde mi cuenta, ponga directamente el servidor que mejores datos me dé.

### 6. Verificación final
Cuando termines todo:
1. Comprueba con ADB todos los `settings` aplicados, la lista blanca de `deviceidle`, las restricciones `appops` y la memoria libre (`free -m` / `dumpsys meminfo`).
2. Pídeme poner una película pesada en 4K en Nuvio y revisa `logcat` unos segundos para confirmar `mActiveRenderFrameRate` acorde al vídeo (p. ej. 23.976 Hz), ausencia de eventos `Davey!` / GC largos y reproducción fluida sin buffering.
```

---

<a id="english-prompt"></a>
## 🇬🇧 English Prompt

Copy the entire block below and paste it into **Antigravity** or any other AI assistant (**Claude Code, Codex, Cursor, Claude**, etc.):

```text
I have a Xiaomi TV Box S 3rd Gen (model MiTV-AFMU0, Android 14, 2 GB RAM) on my local network with Network Debugging / ADB enabled, and the Nuvio app (com.nuvio.tv) installed.

Please apply this exact system, memory, display, network, and playback optimization tailored specifically for this 2 GB RAM model. Before running anything over ADB, ask me for my TV Box local IP address (connect with `<IP>:5555` and tell me to accept the on-screen RSA prompt if shown) and verify that `ro.product.model` is `MiTV-AFMU0`.

### 1. Safe Debloat (disable Xiaomi bloatware and telemetry)
Disable for user `0` (`pm disable-user --user 0 <package>`) these unnecessary Xiaomi/Google packages that waste RAM and background resources (only if installed on the device):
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

*(Optional, strongly recommended — Lightweight CleanYourTV Launcher):* Ask me first if I want to replace the stock Google TV launcher (which uses significant RAM on ads and recommendations) with **CleanYourTV** (`com.gathin.tvhome`, https://github.com/Gathin23/cleanyourtv). It is not mandatory for smooth Nuvio playback, but it helps free RAM on this 2 GB model. If I say yes:
1. Check first if `com.gathin.tvhome` is already installed (`pm list packages com.gathin.tvhome`).
2. If it is **not** installed, clone `https://github.com/Gathin23/cleanyourtv` into a temporary folder and build/install it over ADB using its official installer (`launcher/build-and-install.ps1 -TvHost <IP>` on Windows or `export TV_HOST=<IP>; launcher/build-and-install.sh` on macOS/Linux; requires JDK 17–22 and Android SDK platform 34 + build-tools 34, or Docker via `tools/docker-build.sh`).
3. Set it as the default Home launcher (`cmd package set-home-activity com.gathin.tvhome/.MainActivity`), enable its accessibility services (`settings put secure enabled_accessibility_services com.gathin.tvhome/.InputKeyService:com.gathin.tvhome/.HomeKeyService` and `settings put secure accessibility_enabled 1`), verify `cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.HOME` resolves to `com.gathin.tvhome/.MainActivity`, and **only afterward** disable `com.google.android.apps.tv.launcherx` (never before confirming CleanYourTV works as Home).

### 2. System, Display, Animation & Network Settings (via ADB)
Apply these exact settings:
- **Private DNS (optional):** ask me first whether I want to set `settings put global private_dns_mode hostname` and `settings put global private_dns_specifier lite.xdp.es` or keep my current DNS.
- **Snappier 0.5x animations:**
  - `settings put global window_animation_scale 0.5`
  - `settings put global transition_animation_scale 0.5`
  - `settings put global animator_duration_scale 0.5`
- **Stop background Wi-Fi scans (without breaking SSID display in launchers):**
  - `settings put global wifi_scan_always_enabled 0`
  - `settings put global wifi_networks_available_notification_on 0`
  - `settings put secure location_mode 3` (keep at `3` so launchers display the actual Wi-Fi SSID instead of generic "Wi-Fi").
- **Navigation sounds:** keep `settings put system sound_effects_enabled 1` (ask me if I prefer disabling it).
- **HDR & Frame Rate (essential to avoid stutter and washed-out colors):**
  - `settings put global hdr_conversion_mode 1` (matches content dynamic range / Passthrough).
  - `settings put secure match_content_frame_rate 2`
- **Power & Screensaver:**
  - `settings put secure screensaver_enabled 0`
  - `settings put system screen_off_timeout 1800000` (30 min)
  - `settings put secure sleep_timeout 3600000` (60 min)

### 3. RAM Relief & Priority for Nuvio (`com.nuvio.tv`)
Since this TV Box only has ~1917 MB total RAM, protect Nuvio and restrict heavy background apps:
1. Whitelist `com.nuvio.tv` from Doze and allow background execution:
   - `dumpsys deviceidle whitelist +com.nuvio.tv`
   - `cmd appops set com.nuvio.tv RUN_IN_BACKGROUND allow`
   - `cmd appops set com.nuvio.tv RUN_ANY_IN_BACKGROUND allow`
2. If any of these apps are installed, restrict their background execution (`RUN_IN_BACKGROUND ignore`, `RUN_ANY_IN_BACKGROUND ignore`) and force-stop them (`am force-stop`):
   - `com.google.android.youtube.tv` (also prevents `youtube.tv.recommendations`)
   - `com.spotify.tv.android`
   - `com.amazon.amazonvideo.livingroom` (Prime Video)

### 4. Exact Nuvio (`com.nuvio.tv`) Settings for Smooth 4K Remux Playback (up to ~150 GB; tested smoothly with 120 GB files)
Guide me through the UI (or open Nuvio over ADB and verify with screenshots if helpful) to configure **Settings > Playback** (`Configuración > Reproducción`) as follows:
- **Video:**
  - Frame rate matching (`Ajuste de frecuencia de fotogramas`): **Start/Stop** (`Al iniciar/parar`)
  - Resolution matching (`Coincidencia de resolución`): **OFF**
  - Dolby Vision handling (`Gestión de Dolby Vision`): **Auto (recommended)** (`Automático (recomendado)`)
- **Buffer & Network:**
  - ExoPlayer native memory (`Memoria nativa de ExoPlayer`): **ON**
  - Custom playback buffers (`Búferes de reproducción personalizados`): **ON**
  - Minimum buffer (`Duración mínima del búfer`): **15s**
  - Maximum buffer (`Duración máxima del búfer`): **35s**
  - Initial buffer (`Búfer inicial`): **5s**
  - Buffer after rebuffer (`Búfer tras un corte`): **5s**
  - Back buffer (`Duración del búfer de retroceso`): **0s**
  - Managed memory budget (`Presupuesto de memoria gestionado`): **ON**
  - Target buffer size (`Tamaño del búfer objetivo`): **150 MB (134+16 MB)** *(VERY IMPORTANT: do NOT raise this to 200 MB because on this 2 GB RAM Xiaomi box Nuvio's safe low-RAM ceiling is ~174 MB; exceeding it causes long Android GC pauses and visual micro-stutters).*
  - Allow larger target buffer (`Permitir búfer objetivo mayor`): **OFF**
  - VOD disk cache (`Caché de disco VOD`): **OFF**
  - Custom network (`Red personalizada`): **ON**
  - Parallel connections (`Conexiones paralelas`): **ON**
  - Connection count (`Número de conexiones`): **2**
  - Chunk size (`Tamaño de fragmento`): **4 MB**

### 5. Network Best Practices (TV Box check only)
- Check `dumpsys wifi` to see which band the `aml_w2` chip is connected on. If it is on 2.4 GHz (or a mixed 2.4/5 GHz / MLO SSID that risks falling back to 2.4 GHz), warn me so I can connect it to a dedicated 5 GHz SSID and forget 2.4 GHz networks on the box.
- If I use **TorBox**, remind me that after running the speed test from my TorBox account, I should directly select whichever server gives me the best results.

### 6. Final Verification
Once everything is applied:
1. Check via ADB all applied `settings`, the `deviceidle` whitelist, `appops` restrictions, and free memory (`free -m` / `dumpsys meminfo`).
2. Ask me to play a heavy 4K movie in Nuvio and inspect `logcat` for a few seconds to confirm `mActiveRenderFrameRate` matches the video (e.g., 23.976 Hz), zero `Davey!` / long GC freezes, and smooth playback with no buffering.
```
