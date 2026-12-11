# Xiaomi TV Box S (3rd Gen) + Nuvio — Configuración Optimizada

Configuración completa probada en **Xiaomi TV Box S 3rd Gen** (`MiTV-AFMU0`, Android 14, 2 GB de RAM, Wi-Fi 6 `aml_w2`) y **Nuvio** (`com.nuvio.tv`), optimizada para reproducción fluida **4K Remux (hasta ~150 GB; probado con archivos de 120 GB sin cortes)** sin microcortes, ni congelaciones por falta de memoria, ni saltos de refresco o color.

> [!NOTE]
> **Privacidad:** Este repositorio no incluye direcciones IP, MACs, redes Wi-Fi, configuración de router ni credenciales personales.

---

## Formas de aplicarlo

### Opción A — Si usas Antigravity (recomendado)
1. Abre [`PROMPT_ANTIGRAVITY.md`](./PROMPT_ANTIGRAVITY.md).
2. Copia todo el bloque del prompt y pégalo en tu Antigravity.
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
- **CleanYourTV** (`com.gathin.tvhome`, disponible en https://github.com/Gathin23/cleanyourtv) es un launcher limpio y mucho más ligero pensado para ahorrar memoria en estos 2 GB de RAM.
- **Importante:** si decides ponerlo, instálalo y fíjalo primero como launcher predeterminado (o pasa `-IncludeLauncherDebloat` al script solo cuando ya esté instalado); nunca deshabilites `com.google.android.apps.tv.launcherx` sin tener otro launcher funcionando.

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
