# Xiaomi TV Box S (3rd Gen) + Nuvio — Configuración Fácil

🇪🇸 **Español** | 🇬🇧 [English version below](#english-version)

Optimización probada para **Xiaomi TV Box S 3rd Gen** (`MiTV-AFMU0`) y **Nuvio**, pensada para ver películas **4K Remux muy pesadas (hasta ~150 GB; probado con 120 GB sin un solo corte)** y dejar el aparato rápido, limpio y sin anuncios.

> [!TIP]
> **No necesitas saber informática.** Solo dale este enlace a tu IA y ella se encarga de casi todo paso a paso.

---

## Cómo hacerlo en 3 pasos (sin saber informática)

### Paso 1 — Mini-tutorial: Cómo activar el modo depuración en tu Xiaomi TV Box
Para que tu ordenador (y tu IA) puedan conectarse al TV Box por Wi-Fi sin cables:

1. **Desbloquear las opciones ocultas (solo se hace una vez):**
   - En la pantalla principal de la tele, sube arriba a la derecha y entra en **Ajustes** / **Configuración** (icono de la rueda dentada).
   - Entra en **Sistema** → **Información** (en algunas versiones aparece como *Preferencias del dispositivo* → *Información*).
   - Baja del todo hasta **Compilación del SO Android TV** (o *Compilación*) y pulsa el botón **OK** del mando **7 veces seguidas** hasta que abajo salga *"Ahora eres desarrollador"*.
2. **Activar la depuración:**
   - Pulsa **Atrás** en el mando para volver a **Sistema** y entra en la nueva opción **Opciones para desarrolladores** (sale abajo del todo).
   - Activa **Depuración USB** (acepta el aviso si sale; en Xiaomi TV Box esto habilita también la conexión ADB por Wi-Fi).
   - Si además ves **Depuración inalámbrica** o **Depuración por red**, actívala también.
3. **Ver la IP de tu TV Box (opcional — tu IA también la puede buscar sola):**
   - En **Ajustes** → **Red e Internet**, pulsa sobre tu Wi-Fi actual: ahí verás la **Dirección IP** (algo tipo `192.168.1.XXX`).

*(Deja el TV Box encendido y conectado al mismo Wi-Fi que tu ordenador).*

### Paso 2 — Pídeselo a tu IA
Abre **Antigravity** (o **Claude Code, Codex, Cursor, Claude, ChatGPT**, etc.) y envíale exactamente este mensaje:

```text
Lee este repositorio y aplícame toda la configuración por control remoto completo (tanto en el Xiaomi TV Box S 3rd Gen como dentro de los menús de Nuvio, usando ADB, pulsaciones de mando y capturas de pantalla) siguiendo exactamente PROMPT_ANTIGRAVITY.md. No soy informático, así que haz tú todo en automático y explícame solo lo imprescindible en lenguaje sencillo:
https://github.com/devpacosanchezreal/xiaomi-tvbox-s3-nuvio-config
```

*(Si prefieres copiar el prompt entero directamente en lugar de pasar el enlace, ábrelo en [`PROMPT_ANTIGRAVITY.md`](./PROMPT_ANTIGRAVITY.md)).*

### Paso 3 — Acepta el aviso en la tele y deja que tu IA maneje todo sola
1. Cuando salga una ventanita en la tele (*¿Permitir depuración...?*), marca **"Permitir siempre desde este ordenador"** y pulsa **Aceptar**.
2. Tu IA solo te hará 4 preguntas sencillas:
   - Si quieres quitar la pantalla llena de anuncios de Google TV poniendo el menú limpio **CleanYourTV** (no es obligatorio, pero sí **muy recomendado** para ahorrar memoria; si le dices que sí, tu IA comprueba si lo tienes y lo instala).
   - Si tu tele soporta bien **Dolby Vision** moderno o si es una tele sin Dolby Vision / más antigua (p. ej. LG antigua) donde la imagen va rara o poco fluida y conviene desactivar Dolby Vision **dentro de Nuvio**.
   - Si quieres activar bloqueo básico de publicidad con DNS Privado (`lite.xdp.es`).
   - Si prefieres mantener los soniditos del mando.
3. **¡Sin tocar el mando!** Si usas Antigravity (o cualquier IA con acceso a terminal como Claude Code, Codex o Cursor), la propia IA abrirá **Nuvio** en tu tele, irá viendo la pantalla por capturas y pulsará los botones virtualmente por control remoto para dejarte todos los menús y búferes configurados para pelis de hasta ~150 GB. *(Si usas un chat sin terminal como `claude.ai`, te irá dando los pasos exactos uno a uno).*

---

## ¿Ya lo hiciste antes y solo quieres instalar lo nuevo?
No hace falta repetir todo desde cero ni volver a tocar Nuvio si no ha cambiado nada ahí. Cuando haya novedades en este repositorio, dile simplemente a tu IA:

```text
Compara mi TV Box con el CHANGELOG.md y PROMPT_ANTIGRAVITY.md de este repositorio y aplícame SOLO las cosas nuevas o que me falten, sin repetir lo que ya está puesto:
https://github.com/devpacosanchezreal/xiaomi-tvbox-s3-nuvio-config
```

Puedes consultar el historial de cambios por versión en [`CHANGELOG.md`](./CHANGELOG.md).

---

## Consejos extra (Wi-Fi, Dolby Vision y TorBox)
- **Wi-Fi 5 GHz:** Si en casa tienes dos redes Wi-Fi (una normal y otra `5G` / `Plus`), conecta el TV Box **solo a la de 5 GHz** y dale a *"Olvidar red"* en la normal de 2.4 GHz para que nunca baje de velocidad.
- **¿Quieres mejorar aún más la señal Wi-Fi? Dale acceso a tu IA al router (opcional):** Los routers de las operadoras suelen venir de fábrica con una configuración mediocre (bandas 2.4 y 5 GHz mezcladas, canales saturados o *Band Steering* / MLO agresivo). Si le pasas la dirección de tu router y entras con tu usuario/contraseña cuando te lo pida, tu IA puede revisarlo y optimizarlo (separar 5 GHz exclusivo, elegir un canal limpio, ajustar potencia/ancho de banda de 80 MHz, etc.) para exprimir aún más la señal que llega al TV Box.
- **Velocidad máxima normal (~200–300 Mbps):** Aunque tengas fibra de 1 GB o 2 GB, este Xiaomi tiene el Wi-Fi conectado internamente por USB 2.0, así que es completamente normal que los tests marquen ~200–290 Mbps (sobra para películas de 120–150 GB sin cortes).
- **¿Y si tu tele NO tiene Dolby Vision, o es antigua (ej. LG antigua) y notas la imagen rara / poco fluida?** Deja el TV Box en **Automático** (*Adaptarse al rango dinámico del contenido*), y cambia el ajuste **dentro de Nuvio** (*Configuración → Reproducción → Vídeo → Gestión de Dolby Vision*): en lugar de `Automático (recomendado)`, **desactívalo / pon el fallback a HEVC-HDR10 dentro del propio Nuvio** (y elige enlaces **HDR10 / HDR** o híbridos `DV + HDR10`, evitando enlaces de solo `DV` puro sin HDR10 para no ver colores morados/verdes). Así toda película saldrá en **HDR10 normal, mucho más fluido y sin efectos raros**.
- **Si usas TorBox:** Cuando hagas el test de velocidad desde tu cuenta, pon directamente el servidor que mejores datos te dé.

---

<details>
<summary><b>Detalles técnicos avanzados y scripts manuales (no hace falta abrirlo si usas IA)</b></summary>

### Opción manual por script ADB
Si prefieres lanzarlo sin IA con `adb` instalado:

**Windows (PowerShell):**
```powershell
.\scripts\apply-tvbox-config.ps1 -TvBoxIp "<IP_DE_TU_TV_BOX>"
```

**macOS / Linux (Bash):**
```bash
chmod +x ./scripts/apply-tvbox-config.sh ./scripts/verify-tvbox.sh
./scripts/apply-tvbox-config.sh "<IP_DE_TU_TV_BOX>"
```

Opciones del script:
- `-PrivateDns "lite.xdp.es"` / `--private-dns lite.xdp.es`: configura DNS Privado.
- `-IncludeLauncherDebloat` / `--include-launcher-debloat`: fija **CleanYourTV** (`com.gathin.tvhome`) como launcher y deshabilita `com.google.android.apps.tv.launcherx` **solo si ya está instalado**.
- `-DisableNavSounds` / `--disable-nav-sounds`: desactiva los clics de navegación.

Comprobación rápida en modo lectura:
```powershell
.\scripts\verify-tvbox.ps1 -TvBoxIp "<IP_DE_TU_TV_BOX>"
```

### Qué cambia exactamente en el TV Box y en Nuvio
1. **Debloat seguro:** deshabilita para el usuario `0` (`pm disable-user --user 0`) 26 paquetes de Xiaomi y telemetría que consumen RAM en segundo plano (ver lista completa en [`PROMPT_ANTIGRAVITY.md`](./PROMPT_ANTIGRAVITY.md) o [`scripts/apply-tvbox-config.ps1`](./scripts/apply-tvbox-config.ps1)).
2. **Launcher limpio CleanYourTV (`com.gathin.tvhome`, opcional pero muy recomendado):** disponible en https://github.com/Gathin23/cleanyourtv (~572 KB). No está en Play Store; se compila e instala desde su repo (`launcher/build-and-install.ps1` / `.sh` con JDK 17–22 + Android SDK 34, o `tools/docker-build.sh`).
3. **Ajustes ADB:** animaciones a `0.5`, `hdr_conversion_mode=1` (Passthrough), `match_content_frame_rate=2`, `wifi_scan_always_enabled=0`, `wifi_networks_available_notification_on=0`, `location_mode=3` (para que CleanYourTV siga mostrando el nombre del Wi-Fi), `screensaver_enabled=0`, `screen_off_timeout=1800000`, `sleep_timeout=3600000`.
4. **Prioridad RAM (~1.9 GB reales):** `com.nuvio.tv` en lista blanca de Doze + `RUN_IN_BACKGROUND allow`; restricción en segundo plano + `force-stop` para `com.google.android.youtube.tv`, `com.spotify.tv.android` y `com.amazon.amazonvideo.livingroom`.
5. **Nuvio (`Configuración > Reproducción`):**
   - **Vídeo:** Ajuste de frecuencia de fotogramas `Al iniciar/parar` · Coincidencia de resolución `OFF` · Dolby Vision `Automático (recomendado)`.
   - **Búfer & Red:** Memoria nativa ExoPlayer `ON` · Búferes personalizados `ON` (`15s / 35s / 5s / 5s / 0s`) · Presupuesto de memoria gestionado `ON` · Tamaño del búfer objetivo `150 MB (134+16 MB)` *(no subir a 200 MB porque en 2 GB de RAM el techo seguro es ~174 MB y pasarse causa microtirones por GC)* · Permitir búfer mayor `OFF` · Caché de disco VOD `OFF` · Red personalizada `ON` · Conexiones paralelas `ON` (`2` conexiones × `4 MB`).

</details>

> [!NOTE]
> **Privacidad:** Este repositorio no incluye direcciones IP, MACs, redes Wi-Fi, configuración de router ni credenciales personales.

---

<a id="english-version"></a>
## 🇬🇧 English Version — Easy Setup

Tested optimization for **Xiaomi TV Box S (3rd Gen)** (`MiTV-AFMU0`) and **Nuvio**, tuned for ultra-heavy **4K Remux playback (up to ~150 GB; tested smoothly with 120 GB files)** with zero stutter, faster menus, and no home-screen clutter.

> [!TIP]
> **No technical knowledge needed.** Just share this link with your AI assistant and let it handle the setup step by step.

### 3-Step Setup (Non-Technical Guide)

#### Step 1 — Mini-Tutorial: How to enable debugging mode on your Xiaomi TV Box
So your computer (and your AI) can connect to the TV Box over Wi-Fi without cables:

1. **Unlock Developer Options (one-time step):**
   - On the Google TV home screen, go to the top-right **Settings** (gear icon).
   - Open **System** → **About** (on some versions *Device Preferences* → *About*).
   - Scroll down to **Android TV OS build** (or *Build*) and press **OK** on your remote **7 times in a row** until a toast says *"You are now a developer"*.
2. **Turn on debugging:**
   - Press **Back** to return to **System** and open the new **Developer options** menu at the bottom.
   - Turn on **USB debugging** (confirm any prompt; on Xiaomi TV Box this also enables ADB over Wi-Fi).
   - If you also see **Wireless debugging** or **Network debugging**, turn that on too.
3. **Check your TV Box IP (optional — your AI can also find it automatically):**
   - Go to **Settings** → **Network & Internet**, click your connected Wi-Fi network, and look for **IP address** (e.g., `192.168.1.XXX`).

*(Keep the TV Box turned on and connected to the same Wi-Fi network as your computer).*

#### Step 2 — Tell your AI to do it
Open **Antigravity** (or **Claude Code, Codex, Cursor, Claude, ChatGPT**, etc.) and send this short message:

```text
Read this repository and apply the full configuration via complete remote control (controlling both my Xiaomi TV Box S 3rd Gen and Nuvio's internal menus using ADB, remote D-pad events, and screenshots) following PROMPT_ANTIGRAVITY.md. I am not technical, so do everything automatically and explain only what I need in simple language:
https://github.com/devpacosanchezreal/xiaomi-tvbox-s3-nuvio-config
```

*(Or copy the full prompt directly from [`PROMPT_ANTIGRAVITY.md`](./PROMPT_ANTIGRAVITY.md#english-prompt)).*

#### Step 3 — Allow the TV popup and let your AI handle everything
1. When a popup appears on your TV (*Allow debugging?*), check **"Always allow from this computer"** and click **OK**.
2. Your AI will only ask 4 simple questions:
   - Whether you want to replace the ad-heavy Google TV home screen with the clean, lightweight **CleanYourTV** launcher (optional, **strongly recommended** to save RAM; if you say yes, your AI checks if it is installed and installs it for you).
   - Whether your TV handles modern **Dolby Vision** cleanly, or lacks it / is an older TV (e.g., older LG) where video looks weird or choppy and it is better to turn Dolby Vision off **inside Nuvio**.
   - Whether you want basic ad-blocking via Private DNS (`lite.xdp.es`).
   - Whether you want to keep remote navigation click sounds.
3. **Hands-free setup:** With Antigravity (or any terminal-capable AI like Claude Code, Codex, or Cursor), your AI will open **Nuvio** on your TV, inspect the screen via screenshots, and press remote buttons virtually via ADB to configure every playback/buffer option for ~150 GB 4K Remuxes. *(Chat-only AIs without terminal access will guide you step by step instead).*

### Already ran this before? Update only what's new
You don't need to start over from scratch or touch Nuvio again if nothing changed there. Whenever new tweaks are added here, just tell your AI:

```text
Compare my TV Box against CHANGELOG.md and PROMPT_ANTIGRAVITY.md in this repository and apply ONLY new or missing changes without redoing what is already set:
https://github.com/devpacosanchezreal/xiaomi-tvbox-s3-nuvio-config
```

See version history in [`CHANGELOG.md`](./CHANGELOG.md#english-changelog).

### Extra Tips (Wi-Fi, Dolby Vision & TorBox)
- **5 GHz Wi-Fi:** If your router has separate 2.4 GHz and 5 GHz networks, connect the TV Box **only to 5 GHz** and "Forget" the 2.4 GHz network so it never drops speed.
- **Want even stronger Wi-Fi? Give your AI access to your router (optional):** ISP routers often ship with mediocre default settings (mixed 2.4/5 GHz SSIDs, congested channels, or aggressive Band Steering / MLO). If you give your AI your router's local address and log in when prompted, it can tune the Wi-Fi settings (split out a dedicated 5 GHz SSID, pick a clean channel, set 80 MHz channel width, optimize transmit power, etc.) so your TV Box gets a much cleaner, stronger signal.
- **Normal max speed (~200–300 Mbps):** Even on 1 Gbps or 2 Gbps fiber, Xiaomi wired this box's Wi-Fi chip over an internal USB 2.0 bus, so ~200–290 Mbps in speed tests is completely normal and more than double what 120–150 GB Remuxes need.
- **What if your TV does NOT have Dolby Vision, or is an older TV (e.g., older LG) where Dolby Vision looks weird / stuttery?** Keep the Xiaomi TV Box itself on **Automatic** (*Match content dynamic range*), and change the setting **inside Nuvio** (*Settings → Playback → Video → Dolby Vision handling*): instead of `Auto (recommended)`, **disable Dolby Vision / switch to HEVC-HDR10 fallback inside Nuvio** (and pick **HDR10 / HDR** or hybrid `DV + HDR10` links, avoiding `DV-only` Profile 5 links so colors don't turn purple/green). Everything will play in clean, smooth **HDR10** instead.
- **TorBox:** When you run the speed test from your TorBox account, directly select whichever server gives you the best results.

<details>
<summary><b>Advanced technical details & manual scripts (skip if using an AI assistant)</b></summary>

- **PowerShell:** `.\scripts\apply-tvbox-config.ps1 -TvBoxIp "<YOUR_TV_BOX_IP>"` (optional: `-PrivateDns "lite.xdp.es"`, `-IncludeLauncherDebloat`, `-DisableNavSounds`)
- **Bash:** `./scripts/apply-tvbox-config.sh "<YOUR_TV_BOX_IP>"` (optional: `--private-dns lite.xdp.es`, `--include-launcher-debloat`, `--disable-nav-sounds`)
- **Verify:** `.\scripts\verify-tvbox.ps1 -TvBoxIp "<YOUR_TV_BOX_IP>"`
- **CleanYourTV (`com.gathin.tvhome`):** https://github.com/Gathin23/cleanyourtv — compiled & installed from source (`launcher/build-and-install.ps1` / `.sh` with JDK 17–22 + Android SDK 34, or `tools/docker-build.sh`) before disabling `com.google.android.apps.tv.launcherx`.
- **ADB settings:** `0.5` animations, `hdr_conversion_mode=1` (Passthrough), `match_content_frame_rate=2`, `wifi_scan_always_enabled=0`, `wifi_networks_available_notification_on=0`, `location_mode=3`, `screensaver_enabled=0`, `1800000` / `3600000` timeouts, Doze whitelist + background allow for `com.nuvio.tv`, background ignore + force-stop for `com.google.android.youtube.tv`, `com.spotify.tv.android`, `com.amazon.amazonvideo.livingroom`.
- **Nuvio (`Settings > Playback`):** Frame rate `Start/Stop` · Resolution matching `OFF` · Dolby Vision `Auto` · ExoPlayer native memory `ON` · Custom buffers `ON` (`15s/35s/5s/5s/0s`) · Managed memory budget `ON` · Target buffer `150 MB (134+16 MB)` · Allow larger target buffer `OFF` · VOD disk cache `OFF` · Custom network `ON` · Parallel connections `ON` (`2` × `4 MB`).

</details>
