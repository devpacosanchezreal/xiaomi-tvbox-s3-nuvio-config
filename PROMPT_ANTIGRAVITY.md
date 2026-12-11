# Prompt listo para copiar y pegar en Antigravity

Copia todo el bloque siguiente y pégalo en tu sesión de Antigravity:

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

*(Opcional, muy recomendado — Launcher ligero CleanYourTV):* Pregúntame primero si quiero sustituir el launcher oficial de Google TV (que consume bastante RAM con anuncios y recomendaciones) por **CleanYourTV** (`com.gathin.tvhome`, https://github.com/Gathin23/cleanyourtv). No es obligatorio para que Nuvio vaya fluido, pero ayuda bastante a liberar RAM en este modelo de 2 GB. Si te digo que sí, comprueba primero que `com.gathin.tvhome` está instalado (si no, ayúdame a descargarlo e instalarlo por ADB), configúralo como launcher por defecto (`com.gathin.tvhome/.MainActivity`), activa sus servicios de accesibilidad (`com.gathin.tvhome/.InputKeyService:com.gathin.tvhome/.HomeKeyService`) y **solo después** deshabilita `com.google.android.apps.tv.launcherx` (nunca antes de verificar que el otro launcher funciona).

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
