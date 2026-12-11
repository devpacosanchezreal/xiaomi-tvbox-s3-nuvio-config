# Xiaomi TV Box S (3rd Gen) + Nuvio — Configuración Optimizada / Optimized Configuration

🇪🇸 **Español** | 🇬🇧 [English version below](#english-version)

Configuración completa probada en **Xiaomi TV Box S 3rd Gen** (`MiTV-AFMU0`, Android 14, 2 GB de RAM, Wi-Fi 6 `aml_w2`) y **Nuvio** (`com.nuvio.tv`), optimizada para reproducción fluida **4K Remux (hasta ~150 GB; probado con archivos de 120 GB sin cortes)** sin microcortes, ni congelaciones por falta de memoria, ni saltos de refresco o color.

> [!NOTE]
> **Privacidad:** Este repositorio no incluye direcciones IP, MACs, redes Wi-Fi, configuración de router ni credenciales personales.

---

## Formas de aplicarlo

### Opción A — Usando Antigravity o cualquier otro asistente de IA (recomendado)
1. Abre [`PROMPT_ANTIGRAVITY.md`](./PROMPT_ANTIGRAVITY.md).
2. Copia todo el bloque del prompt y pégalo en **Antigravity** o en cualquier otro agente/asistente de IA (como **Claude Code, Codex, Cursor, Claude**, etc.).
   - Si tu agente tiene acceso a terminal, ejecutará los comandos `adb` directamente; si usas un chat sin terminal (como `claude.ai`), te irá dando los comandos exactos paso a paso para copiar y pegar.
3. Cuando te lo pida, dale la IP local de tu TV Box (con **Depuración por red** activada en *Opciones para desarrolladores*) y acepta el aviso RSA en la tele.

### Opción B — Mediante script ADB directo
Con `adb` instalado en tu PC y la depuración por red activada en el TV Box:

**Windows (PowerShell):**
```powershell
.\scripts\apply-tvbox-config.ps1 -TvBoxIp "<IP_DE_TU_TV_BOX>"
```

**macOS / Linux (Bash):**
```bash
chmod +x ./scripts/apply-tvbox-config.sh ./scripts/verify-tvbox.sh
./scripts/apply-tvbox-config.sh "<IP_DE_TU_TV_BOX>"
```

Opciones útiles del script:
- `-PrivateDns "lite.xdp.es"` / `--private-dns lite.xdp.es`: configura DNS Privado (opcional).
- `-IncludeLauncherDebloat` / `--include-launcher-debloat`: deshabilita `com.google.android.apps.tv.launcherx` y configura **CleanYourTV** (`com.gathin.tvhome`) **solo si ya lo tienes instalado**.
- `-DisableNavSounds` / `--disable-nav-sounds`: desactiva los clics de navegación (por defecto se mantienen activos).

Para verificar después que todo quedó aplicado y ver estado de RAM / Wi-Fi / reproducción en directo:
```powershell
.\scripts\verify-tvbox.ps1 -TvBoxIp "<IP_DE_TU_TV_BOX>"
```

---

## Qué incluye esta optimización

### 1. Debloat seguro (26 paquetes de Xiaomi y telemetría)
Deshabilita para el usuario `0` (`pm disable-user --user 0`) apps y servicios preinstalados de Xiaomi/Google que consumen RAM en segundo plano sin romper el sistema ni la tienda. Consulta la lista exacta en [`PROMPT_ANTIGRAVITY.md`](./PROMPT_ANTIGRAVITY.md) o en [`scripts/apply-tvbox-config.ps1`](./scripts/apply-tvbox-config.ps1).

#### ¿Hace falta instalar CleanYourTV?
- **No es obligatorio** para que funcione el ajuste de vídeo, búfer y red en Nuvio, **pero sí muy recomendable**: el launcher oficial de Google TV (`com.google.android.apps.tv.launcherx`) consume bastante RAM con banners y recomendaciones en segundo plano.
- **CleanYourTV** (`com.gathin.tvhome`, https://github.com/Gathin23/cleanyourtv) es un launcher limpio y ligero (~572 KB) pensado para ahorrar memoria en estos 2 GB de RAM. No se descarga de Play Store: se compila e instala desde su repo (`launcher/build-and-install.ps1` en Windows o `launcher/build-and-install.sh` en macOS/Linux con JDK 17–22 y Android SDK 34, o bien con Docker mediante `tools/docker-build.sh`).
- **Con el prompt de IA (`PROMPT_ANTIGRAVITY.md`):** tu IA comprueba si `com.gathin.tvhome` ya está instalado y, si le dices que quieres ponerlo, clona su repo y lo compila/instala automáticamente por ADB antes de deshabilitar `com.google.android.apps.tv.launcherx`. Si ejecutas el script ADB manual (`-IncludeLauncherDebloat`), instálalo antes para no deshabilitar el launcher de Google TV sin reemplazo.

### 2. Sistema, pantalla y agilidad (ADB)
| Ajuste | Valor | Motivo |
| --- | --- | --- |
| `window_animation_scale` / `transition_animation_scale` / `animator_duration_scale` | `0.5` | Interfaz más rápida sin eliminar animaciones |
| `hdr_conversion_mode` | `1` (Passthrough) | Equivale a *Adaptarse al rango dinámico del contenido*; evita lavados de color y conversiones forzadas |
| `match_content_frame_rate` | `2` | Igualado de frecuencia de fotogramas según el contenido |
| `wifi_scan_always_enabled` | `0` | Evita escaneos Wi-Fi en segundo plano |
| `wifi_networks_available_notification_on` | `0` | Sin notificaciones de redes abiertas |
| `location_mode` | `3` | **Mantener en 3** para que Android muestre el nombre real del Wi-Fi (SSID) en launchers como CleanYourTV en vez de "Wi-Fi" genérico |
| `screensaver_enabled` | `0` | Desactiva salvapantallas automático |
| `screen_off_timeout` / `sleep_timeout` | `1800000` / `3600000` | 30 min pantalla / 60 min reposo |

### 3. Gestión de RAM (~1.9 GB reales) y segundo plano
- **Prioridad para Nuvio (`com.nuvio.tv`):** añadido a la lista blanca de Doze (`deviceidle whitelist`) + permisos `RUN_IN_BACKGROUND allow` y `RUN_ANY_IN_BACKGROUND allow`.
- **Contención de apps tragonas en segundo plano** (`RUN_IN_BACKGROUND ignore`, `RUN_ANY_IN_BACKGROUND ignore` + `am force-stop`):
  - `com.google.android.youtube.tv` (evita el servicio persistente `youtube.tv.recommendations`)
  - `com.spotify.tv.android`
  - `com.amazon.amazonvideo.livingroom` (Prime Video)

### 4. Ajustes exactos dentro de Nuvio (`Configuración > Reproducción`)

#### Vídeo
- **Ajuste de frecuencia de fotogramas:** `Al iniciar/parar`
- **Coincidencia de resolución:** `OFF`
- **Gestión de Dolby Vision:** `Automático (recomendado)`

#### Búfer & Red (clave para los 2 GB de RAM)
- **Memoria nativa de ExoPlayer:** `ON`
- **Búferes de reproducción personalizados:** `ON`
- **Duración mínima del búfer:** `15s`
- **Duración máxima del búfer:** `35s`
- **Búfer inicial:** `5s`
- **Búfer tras un corte:** `5s`
- **Duración del búfer de retroceso:** `0s`
- **Presupuesto de memoria gestionado:** `ON`
- **Tamaño del búfer objetivo:** `150 MB (134+16 MB)`
- **Permitir búfer objetivo mayor:** `OFF`
- **Caché de disco VOD:** `OFF`
- **Red personalizada:** `ON`
- **Conexiones paralelas:** `ON`
- **Número de conexiones:** `2`
- **Tamaño de fragmento:** `4 MB`

> [!IMPORTANT]
> **Por qué 150 MB y 2×4 MB en lugar de 200 MB / 4×8 MB:** en el Xiaomi TV Box S 3rd Gen (2 GB de RAM), el techo seguro de memoria gestionada de Nuvio (`MemoryBudget`) es ~174 MB. Subir el búfer a 200 MB o activar la caché de disco VOD provoca pausas largas del Garbage Collector de Android (500–700 ms) y eventos `Davey!` / microcortes en imagen aunque la conexión de internet vaya sobrada. Con **150 MB (134+16 MB)** + **2×4 MB** + **Caché VOD OFF** el streaming a ~126 Mbps funciona sin cortes.

---

## Notas sobre Wi-Fi y velocidad máxima en este modelo
- **Conecta solo a 5 GHz dedicado:** el chip `aml_w2` puede ser rechazado en redes dual-band/MLO combinadas y caer a 2.4 GHz (~60–95 Mbps reales). Conviene conectar el TV Box a un SSID exclusivo de 5 GHz (WPA2 o WPA2/WPA3 compatible) y olvidar la red de 2.4 GHz.
- **Por qué no supera ~200–300 Mbps aunque tengas fibra de 1–2 Gbps:** el módulo Wi-Fi 6 interno va conectado al SoC por bus **USB 2.0** (techo físico bruto de 480 Mbps) con radio de 80 MHz (`1200 Mbps` PHY máximo). Lo normal y saludable en uso real son **200–290 Mbps**, más del doble de lo que necesita cualquier Remux 4K HDR (~80–130 Mbps).
- **TorBox (si lo usas):** cuando hagas el test de velocidad desde tu cuenta, pon directamente el servidor que mejores datos te dé.

---

<a id="english-version"></a>
## 🇬🇧 English Version

Full configuration tested on **Xiaomi TV Box S (3rd Gen)** (`MiTV-AFMU0`, Android 14, 2 GB RAM, `aml_w2` Wi-Fi 6) and **Nuvio** (`com.nuvio.tv`), tuned for smooth **4K Remux playback (up to ~150 GB; tested smoothly with 120 GB files)** with zero micro-stutter, no out-of-memory GC freezes, and proper frame-rate / HDR matching.

> [!NOTE]
> **Privacy:** This repository contains no personal IP addresses, MAC addresses, Wi-Fi SSIDs, router configs, or credentials.

### How to Apply

#### Option A — Using Antigravity or any other AI assistant (recommended)
1. Open [`PROMPT_ANTIGRAVITY.md`](./PROMPT_ANTIGRAVITY.md) and copy the [English prompt](./PROMPT_ANTIGRAVITY.md#english-prompt).
2. Paste it into **Antigravity** or any other AI agent/assistant (**Claude Code, Codex, Cursor, Claude**, etc.).
   - Terminal-capable agents run the `adb` commands directly; chat-only assistants (like `claude.ai`) will walk you through the exact commands step by step.
3. When asked, provide your TV Box local IP (with **Network debugging** enabled in *Developer options*) and accept the RSA prompt on your TV.

#### Option B — Direct ADB Script
With `adb` installed on your PC and Network debugging enabled on the TV Box:

**Windows (PowerShell):**
```powershell
.\scripts\apply-tvbox-config.ps1 -TvBoxIp "<YOUR_TV_BOX_IP>"
```

**macOS / Linux (Bash):**
```bash
chmod +x ./scripts/apply-tvbox-config.sh ./scripts/verify-tvbox.sh
./scripts/apply-tvbox-config.sh "<YOUR_TV_BOX_IP>"
```

Useful script flags:
- `-PrivateDns "lite.xdp.es"` / `--private-dns lite.xdp.es`: sets Private DNS (optional).
- `-IncludeLauncherDebloat` / `--include-launcher-debloat`: sets **CleanYourTV** (`com.gathin.tvhome`) as default launcher and disables `com.google.android.apps.tv.launcherx` **only if CleanYourTV is already installed**.
- `-DisableNavSounds` / `--disable-nav-sounds`: disables navigation click sounds (enabled by default).

Verify everything afterward (settings, free RAM/swap, Wi-Fi band, Doze whitelist):
```powershell
.\scripts\verify-tvbox.ps1 -TvBoxIp "<YOUR_TV_BOX_IP>"
```

### What This Optimization Includes

#### 1. Safe Debloat (26 Xiaomi & telemetry packages)
Disables bloatware and background telemetry packages for user `0` (`pm disable-user --user 0`) without breaking system stability or the Play Store. See the full package list in [`PROMPT_ANTIGRAVITY.md`](./PROMPT_ANTIGRAVITY.md) or [`scripts/apply-tvbox-config.ps1`](./scripts/apply-tvbox-config.ps1).

##### Do I need to install CleanYourTV?
- **Not mandatory** for Nuvio video, buffer, and network tuning to work, **but strongly recommended**: the stock Google TV launcher (`com.google.android.apps.tv.launcherx`) consumes significant RAM with background banners and recommendations.
- **CleanYourTV** (`com.gathin.tvhome`, https://github.com/Gathin23/cleanyourtv) is a clean, lightweight launcher (~572 KB) that frees memory on this 2 GB RAM box. It is not on the Play Store—it builds and installs from source via its repo (`launcher/build-and-install.ps1` on Windows or `launcher/build-and-install.sh` on macOS/Linux using JDK 17–22 + Android SDK 34, or via Docker with `tools/docker-build.sh`).
- **Using the AI prompt (`PROMPT_ANTIGRAVITY.md`):** your AI checks whether `com.gathin.tvhome` is already installed and, if you say yes, clones CleanYourTV and builds/installs it over ADB before disabling `com.google.android.apps.tv.launcherx`. If running the manual ADB script (`-IncludeLauncherDebloat`), install CleanYourTV first so you never disable Google TV's launcher without a replacement.

#### 2. System, Display & UI Speed (ADB)
| Setting | Value | Reason |
| --- | --- | --- |
| `window_animation_scale` / `transition_animation_scale` / `animator_duration_scale` | `0.5` | Snappier UI without disabling animations |
| `hdr_conversion_mode` | `1` (Passthrough) | Matches content dynamic range; prevents washed-out colors and forced HDR conversions |
| `match_content_frame_rate` | `2` | Matches display refresh rate to content |
| `wifi_scan_always_enabled` | `0` | Stops background Wi-Fi scanning |
| `wifi_networks_available_notification_on` | `0` | Disables open network notifications |
| `location_mode` | `3` | **Keep at 3** so Android displays the real Wi-Fi SSID in launchers like CleanYourTV instead of generic "Wi-Fi" |
| `screensaver_enabled` | `0` | Disables automatic screensaver |
| `screen_off_timeout` / `sleep_timeout` | `1800000` / `3600000` | 30 min screen / 60 min sleep |

#### 3. RAM Management (~1.9 GB total) & Background Limits
- **Priority for Nuvio (`com.nuvio.tv`):** added to Doze whitelist (`deviceidle whitelist`) + `RUN_IN_BACKGROUND allow` and `RUN_ANY_IN_BACKGROUND allow`.
- **Restrict memory-heavy background apps** (`RUN_IN_BACKGROUND ignore`, `RUN_ANY_IN_BACKGROUND ignore` + `am force-stop`):
  - `com.google.android.youtube.tv` (also prevents persistent `youtube.tv.recommendations` process)
  - `com.spotify.tv.android`
  - `com.amazon.amazonvideo.livingroom` (Prime Video)

#### 4. Exact Nuvio Settings (`Settings > Playback` / `Configuración > Reproducción`)

##### Video
- **Frame rate matching (`Ajuste de frecuencia de fotogramas`):** `Start/Stop` (`Al iniciar/parar`)
- **Resolution matching (`Coincidencia de resolución`):** `OFF`
- **Dolby Vision handling (`Gestión de Dolby Vision`):** `Auto (recommended)` (`Automático (recomendado)`)

##### Buffer & Network (critical for 2 GB RAM)
- **ExoPlayer native memory (`Memoria nativa de ExoPlayer`):** `ON`
- **Custom playback buffers (`Búferes de reproducción personalizados`):** `ON`
- **Minimum buffer (`Duración mínima del búfer`):** `15s`
- **Maximum buffer (`Duración máxima del búfer`):** `35s`
- **Initial buffer (`Búfer inicial`):** `5s`
- **Buffer after rebuffer (`Búfer tras un corte`):** `5s`
- **Back buffer (`Duración del búfer de retroceso`):** `0s`
- **Managed memory budget (`Presupuesto de memoria gestionado`):** `ON`
- **Target buffer size (`Tamaño del búfer objetivo`):** `150 MB (134+16 MB)`
- **Allow larger target buffer (`Permitir búfer objetivo mayor`):** `OFF`
- **VOD disk cache (`Caché de disco VOD`):** `OFF`
- **Custom network (`Red personalizada`):** `ON`
- **Parallel connections (`Conexiones paralelas`):** `ON`
- **Connection count (`Número de conexiones`):** `2`
- **Chunk size (`Tamaño de fragmento`):** `4 MB`

> [!IMPORTANT]
> **Why 150 MB and 2×4 MB instead of 200 MB / 4×8 MB:** On the 2 GB RAM Xiaomi TV Box S (3rd Gen), Nuvio's safe `MemoryBudget` ceiling is ~174 MB. Raising the target buffer to 200 MB or enabling VOD disk cache triggers long Android Garbage Collector pauses (500–700 ms) and `Davey!` frame drops / visual stutter even when your internet speed is fast. With **150 MB (134+16 MB)** + **2×4 MB** + **VOD disk cache OFF**, ~126 Mbps streams play smoothly with zero stutter.

### Wi-Fi & Speed Notes on This Device
- **Use a dedicated 5 GHz SSID:** The `aml_w2` Wi-Fi chip can get rejected on combined dual-band/MLO SSIDs and fall back to 2.4 GHz (~60–95 Mbps). Connect the box to a dedicated 5 GHz SSID (WPA2 or compatible WPA2/WPA3) and forget 2.4 GHz networks.
- **Why speed caps around ~200–300 Mbps even on 1–2 Gbps fiber:** Xiaomi wired the internal Wi-Fi 6 chip over an internal **USB 2.0** bus (480 Mbps theoretical raw ceiling) with 80 MHz channel width (`1200 Mbps` max PHY link). Real-world throughput of **200–290 Mbps** is completely normal for this hardware—and still over double the bitrate needed for heavy 4K HDR Remux playback (~80–130 Mbps).
- **TorBox (if used):** When you run the speed test from your TorBox account, directly select whichever server gives you the best results.
