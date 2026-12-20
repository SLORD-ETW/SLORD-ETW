# Camper Integration Plan

Bringing the camper's existing kit together: **power monitoring, heating, internet,
entertainment and a single dashboard**, with **no paid connectivity plans**.

> Status legend: ✅ known · 🔧 to check/confirm · ❓ unknown · 💡 suggestion
>
> Companion doc: [Fire TV Stick guide](fire-tv-stick-guide.md) (SmartTube, no Shorts, debloat).

---

## Contents

1. [Equipment status](#1-equipment-status)
2. [Target setup (overview)](#2-target-setup-overview)
3. [Network: 5G hub](#3-network-5g-hub)
4. [Victron (no GX device)](#4-victron-no-gx-device)
5. [Truma Combi D 6](#5-truma-combi-d-6)
6. [Home Assistant: the glue](#6-home-assistant-the-glue)
7. [Remote access (Tailscale)](#7-remote-access-tailscale)
8. [Android head unit](#8-android-head-unit)
9. [Entertainment](#9-entertainment)
10. [Old Apple TV](#10-old-apple-tv)
11. [Power budget & wiring](#11-power-budget--wiring)
12. [Shopping list](#12-shopping-list)
13. [Build order](#13-build-order)
14. [Open questions](#14-open-questions)

---

## 1. Equipment status

| Item | Status | Details / to do |
|---|---|---|
| 5G hub | ✅ Generic rebadged Chinese CPE (branded splash screen) | 🔧 Model/chipset, 12V input range, LAN port, SIM lock |
| Heater | ✅ Truma Combi D 6 (diesel heating + hot water) | 🔧 Panel type: CP classic / CP plus / iNet X |
| Victron | ✅ No GX device | 🔧 List devices (SmartShunt, MPPT, Orion, inverter…) and ports (Bluetooth / VE.Direct) |
| Vehicle | ✅ **Mercedes Sprinter W907, 4WD** (3rd gen, 2018+) | – |
| Head unit | ✅ 10.1" budget quad-core, model **K2401P**, sold as "Android 15", 4+64 GB, wireless CarPlay/AA, GPS, Wi-Fi. USB updater app V3.7.6. On the hub's Wi-Fi (`192.168.0.x`) | ✅ CPU-Z: 4× Cortex-A53 1.8 GHz, PowerVR GE8300, **real Android 10 (API 29)**, 32-bit, patch 2021-01. 🔧 Exact chip name, MCU version. Limited settings, voice broken, mic not switchable, weak Bluetooth |
| Apple TV | ❓ ~15 years old | 🔧 Model number on underside |
| TV / screen | ❓ | 🔧 Size, 12V or 230V, 4K or HD |
| Camper Fire Stick | 💡 Use a spare from home | Pick model to match TV (see section 9) |
| Small computer | 💡 Raspberry Pi (if owned) | For Home Assistant |

---

## 2. Target setup (overview)

```
                         ┌───────────────────────────┐
     Internet ◄── 5G ───►│   5G hub (Wi-Fi + LAN)     │
                         └──────┬─────────┬───────────┘
                    Wi-Fi/LAN   │         │   Wi-Fi
          ┌─────────────────────┘         └──────────────────────┐
          ▼                                                      ▼
 ┌──────────────────┐   Wi-Fi   ┌───────────────────┐   ┌──────────────────┐
 │ Raspberry Pi     │◄─────────►│ ESP32 (near        │   │ Head unit        │
 │ Home Assistant   │           │ battery/heater)    │   │ HA dashboard,    │
 │ + Tailscale      │           │ • Victron BLE read │   │ SmartTube, maps  │
 └──────────────────┘           │ • Truma LIN bus    │   └──────────────────┘
          ▲                     └───┬──────────┬─────┘   ┌──────────────────┐
          │ Tailscale               │BLE       │LIN      │ Fire Stick + TV  │
          ▼                         ▼          ▼         │ SmartTube, HA,   │
   Phone (anywhere)          Victron devices  Truma      │ Jellyfin         │
                                              CP plus    └──────────────────┘
```

- **5G hub** = the only internet connection. Everything joins its Wi-Fi.
- **ESP32** sits near the Victron gear (and Truma panel), reads them locally, and sends data over Wi-Fi. This solves the head unit's weak Bluetooth range.
- **Home Assistant** on a Pi pulls it all into one dashboard and runs automations.
- **Tailscale** gives remote access from your phone despite mobile CGNAT.
- **Head unit / Fire Stick / phone** all show the same dashboard.

---

## 3. Network: 5G hub

### Identified: Vodafone MU5001 (ZTE-made)
- **Portable MiFi**, Wi-Fi 6, dual-band 2.4/5 GHz. FCC ID SRQ-MU5001 (SRQ = ZTE). HW T3.
- **Power: USB-C 5 V / 3 A** (not a 12 V barrel) — has an **internal battery**.
- Admin page: `http://VodafoneMobile.wifi`. (Label credentials kept out of this repo; consider changing them.)

### Setup for the camper
- [ ] **Power:** run from the leisure battery via a **12 V→5 V USB-C buck** (same family as the Pi supply). Internal battery covers brief gaps.
- [ ] **Disable Wi-Fi sleep / power-saving** in the admin page so it stays up 24/7 (portable MiFis sleep by default).
- [ ] **External antenna:** two **TS-9 sockets** under a flap → add a **TS-9 roof/external 5G antenna** for much better signal when parked. Big, cheap win.
- [ ] **Splash/captive page:** only affects a browser's first page, not the Fire Stick/Victron/HA.
- [ ] **DHCP reservations:** fix addresses for the Pi, ESP32s, head unit, tablet.

### Notes
- Mobile networks use **CGNAT**, so **port forwarding won't work**. See [section 7](#7-remote-access-tailscale) → **Tailscale**.
- Draw is modest (USB-C, a few watts) — well within what the lithium/solar replaces.

### Pull router stats into Home Assistant
The MU5001 (ZTE) admin UI is a front-end to a hidden web API: `http://192.168.0.1/goform/goform_get_cmd_process?isTest=false&cmd=<fields>&multi_data=1` (send `Referer: http://192.168.0.1/`). HA **RESTful sensors** can poll it for: **signal** (rssi/rsrp/rsrq/SINR + bars), **network type/band** (5G/4G), **data used vs cap** (great for the plan limit — add a low-data alert), **router battery**, **connected clients**, **SMS**. Some fields may need a login-cookie session. Confirm exact field names per firmware with `curl` first, then template into sensors. Seen: SIM running on **EE**, ~10/50 GB used.

---

## 4. Victron (no GX device)

| Option | How | Cost | Notes |
|---|---|---|---|
| **A. ESP32 reading Victron BLE** ⭐ | Small board near the battery reads the Bluetooth "Instant readout" broadcasts and sends them over Wi-Fi to Home Assistant | ~£5–10 | Needs each device's **encryption key**: VictronConnect → device → ⚙ → *Product info → Instant readout*. No wiring into the Victron system. |
| B. Home Assistant Victron BLE integration | Pi reads the broadcasts directly | Pi only | Pi must be in Bluetooth range of the Victron devices. |
| C. Pi running Venus OS + VE.Direct cables | Pi acts like a Cerbo GX: VRM portal, Remote Console, full data | Pi + ~£15–30 per cable | Wired, most reliable. Only for devices with a VE.Direct port. "Large" image adds Node-RED and Signal K. |

### ⚠️ Revised plan — there's a MultiPlus, so Venus OS is the route

A **Victron "Multi Control" panel** was found (charger + inverter LEDs, current limit) → the system has a **MultiPlus inverter/charger** on **VE.Bus**. VE.Bus **cannot be read over Bluetooth**, so the simple ESP32-BLE plan would miss the inverter/charger (the heart of the system). Use the official GX approach instead:

**Raspberry Pi running Venus OS = a free "virtual Cerbo GX":**
- **MultiPlus** via an **MK3-USB** VE.Bus interface → read **and control** inverter/charger
- **BMV-712 + SmartSolar** via **VE.Direct → USB** cables (both have VE.Direct ports)
- **Orions / BatteryProtect / Blue Smart** (BLE-only) via Venus OS Bluetooth, or leave on VictronConnect
- Gives **VRM** (free remote monitoring), a **Remote Console** web page, and **MQTT** → into Home Assistant for the unified panel (with the Truma ESP32 + weather).

One Pi can run HA with Victron via MQTT, or run two Pis (Venus OS + HA) — decide at build time. The ESP32-BLE option still works for a *quick* subset but can't see the MultiPlus.

**Managed lithium — a VE.Bus BMS is present.** A **Victron VE.Bus BMS** was found → the house bank is **Victron lithium (LiFePO4)**, with the BMS controlling the MultiPlus + charge/load disconnect. Consequences:
- The GX **must** be wired per Victron's "GX device + VE.Bus BMS" topology (specific VE.Bus connection order so the GX, BMS and MultiPlus don't conflict). Follow the official diagram exactly.
- Venus OS/GX then reads the **MultiPlus and the battery/BMS state**.
- **Hub choice, revised for managed lithium:**
  - Pi + Venus OS + **MK3-USB** + VE.Direct cables (~£115) — cheapest, more dongles.
  - **Cerbo GX** (~£250) — turnkey, built-in VE.Bus + VE.Direct ports, cleanest with a VE.Bus BMS. For a system this nice, often worth it.
- ⚠️ Confirm the **battery type** (Victron Smart Lithium cells?) and the **MultiPlus model/rating** before buying the GX/MK3.

### Fleet (as-built, Nov 2026)

| Device | Serial / model | Role | Integration |
|---|---|---|---|
| **MultiPlus** inverter/charger | 230 V AC-in (model/rating TBC) | 230 V inverter + mains charger | **VE.Bus → MK3-USB → Venus OS** |
| **VE.Bus BMS** | 10R-05 4003 | Manages the **lithium bank**, controls MultiPlus + charge/load disconnect | VE.Bus (read via GX) |
| House battery | Victron lithium (LiFePO4) — confirm cells | Managed by VE.Bus BMS | via BMS/GX |
| Digital Multi Control | — | MultiPlus on/off + input current limit (set 16 A) | VE.Bus |
| BMV-712 Smart | HQ2023WN5JS | Battery monitor (SOC/V/A/W) + relay | VE.Direct or BLE |
| SmartSolar MPPT 75/15 | HQ2031A2JHW | Solar charge controller | VE.Direct or BLE |
| Orion-Tr Smart 12/12-30 ×2 | HQ20309ARM1, HQ2110LRRUC (under pass. seat) | Alternator/DC-DC chargers (360 W/30 A) | BLE only |
| BatteryProtect | HQ2002V8CSQ | Low-voltage load disconnect | BLE only |
| Blue Smart IP65 12/5 | — | Small mains charger | BLE only |
| VE.Smart Network "Rebel ve" | — | links BMV ↔ SmartSolar | — |

Live sample: BMV 100% SOC, 14.00 V, 44.75 A, **627 W in**.

### 12 V distribution (already in van — use it)
- **CBE fuse panel** — labelled circuits incl. **two Spare 10 A**, USB/12V sockets 10 A, Water/Temp sensors 10 A, Fridge 20 A, Water Pump 20 A, Heating/Water 20 A.
- **RP fuse panel** (second box) + an existing add-a-fuse tap.
- **An existing DC-DC buck converter** already in the bay.
- → **Power the Pi from a Spare 10 A fused slot** via a buck converter; no new distribution needed.

### To do
- [ ] Photograph the **MultiPlus** unit (rear) for model/rating → sizes the MK3-USB plan
- [ ] For BLE-only devices: VictronConnect → ⚙ → Product info → **Instant Readout ON** + copy **encryption key** (keep private; not in this repo)

> **Why not read Victron on the tablet/head unit directly:** the head unit's Android Bluetooth is `null` (unusable). The Fire tablet's Bluetooth *works* with VictronConnect (per-device viewing), but it **cannot feed a custom web panel** — Fully Kiosk's webview can't scan BLE adverts, and Termux/Python can't use Android's Bluetooth stack. So a **unified custom dashboard needs a BLE gateway** (ESP32 ESPHome `victron_ble`, or a Pi) → Home Assistant → tablet/head-unit browser. VictronConnect remains the quick per-device view.

---

## 5. Truma Combi D 6

Integration depends on the **control panel**:

| Panel | How to recognise | Options |
|---|---|---|
| **CP classic** | Two analog rotary dials | No digital interface. Not worth hacking. |
| **CP plus** | One rotary knob + small digital display ("iNet ready") | **Truma iNet Box** (official, Bluetooth app) or **DIY ESP32 + LIN transceiver running the community ESPHome `truma_inetbox` project**, plugged into the panel's spare LIN port → Combi in Home Assistant |
| **iNet X** | Large colour touchscreen | Truma app over Bluetooth. HA support is newer and more limited. |

- With **CP plus + ESP32**: control heating and hot water from your phone over 5G, with no Truma subscription or SIM.
- The **same ESP32** may be able to do both the Truma LIN bus and Victron BLE. Check the projects support that combination; otherwise use two boards.
- 🔧 Confirm the community project lists the **Combi D 6** (diesel) as supported before buying parts.

### ✅ Confirmed (Nov 2026): CP plus

Panel board labelled **Truma CP plus — HW 04.00, SW C 04.03.00**; wall panel shows **"iNet ready"**; the **CI-BUS connector** (black RJ-style socket) is present and accessible behind the panel. → Full monitor **and** control via **ESP32 + ESPHome `truma_inetbox`** tapping the CI-BUS. Still verify the project lists **Combi D 6 (diesel)** before buying the LIN transceiver.

### To do
- [x] Identify panel type → **CP plus**
- [x] CI-BUS connector present behind panel ✅
- [ ] Confirm `truma_inetbox` supports Combi D 6 (diesel)

### As-built van catalog (Nov 2026)

**Victron (power)** — all Bluetooth → ESP32 `victron_ble`:
- BMV-712 Smart (SN HQ2023WN5JS, PN BAM030712000R) — head at the Truma/Victron panel, shunt at battery; has a NO/COM/NC relay. PUK recorded privately (not in repo).
- SmartSolar MPPT 75/15 (HQ2031A2JHW)
- 2× Orion Smart DC-DC (HQ20309ARM1, HQ2110LRRUC) — **under passenger seat**
- BatteryProtect (HQ2002V8CSQ)
- VE.Smart Network "Rebel ve" links BMV ↔ SmartSolar.

**Truma (heat):** CP plus panel (above) + Combi D 6 diesel + Truma Gasfernschalter (gas remote switch).

**CBE (van 12 V control system) — separate, more closed:**
- CBE **PT622** — tank levels (fresh/waste)
- CBE **PT638** — temperature (Int/Ext sensors)
- CBE distribution/charger behind the panel.
- Integration is harder (CBE bus is not well documented). **Easier path:** take room temp from Truma, add a DS18B20 on an ESP32 for outside temp, add own tank senders later — rather than tapping CBE.

**Install bay:** the Victron BMV head and Truma CP plus are **side by side** with a large accessible void behind — fits the Pi + ESP32(s). Orions are a separate location (passenger seat), so a 2nd ESP32 there may be needed if BLE range from the main bay doesn't reach them.

---

## 6. Home Assistant: the glue

Run **Home Assistant OS** on a Raspberry Pi (Pi 4 or 5 recommended; a Pi 3 works for a light setup).

### Integrations
- **ESPHome:** the ESP32 (Victron data + Truma control)
- **Victron BLE** (option B), if not using the ESP32 for Victron
- **Tailscale** add-on for remote access
- Optional: temperature/humidity sensors, tank levels, door sensors, 5G hub (if it exposes an API)

### Dashboard ideas
- Battery % and voltage, solar input, load, time remaining
- Heater: mode, target temperature, hot water on/off, current temperature
- Inside/outside temperature
- Data usage (if the hub exposes it)

Keep a **simple, light dashboard** for the head unit; it's a low-power device.

### Automation ideas
- Battery below X% → turn off 5G hub / TV (via a 12V relay or smart switch)
- Pre-heat before arrival (from your phone over Tailscale)
- Frost protection: heater on if inside temperature drops below 5°C
- Alert to phone if battery is low or temperature is out of range

---

## 7. Remote access (Tailscale)

Mobile networks use **CGNAT**, so you can't open ports to reach the camper.

- **Tailscale** (free for personal use): install the add-on in Home Assistant and the app on your phone. Open the HA app from anywhere as if you were in the camper.
- Alternative: **Home Assistant Cloud (Nabu Casa)**, paid.
- **VRM** works without either (outbound connection) – but only with a GX device or Venus OS (option C in section 4).

---

## 8. Android head unit

### What it probably is
"4-core, 4+64 GB, Android 15, entry-level" fits the cheapest class of Chinese head units (budget quad-core such as AC8227L/MTK, Allwinner or Rockchip). The "Android 15" label is often an older Android underneath. That explains partial settings, broken voice and fixed mic routing.

- [ ] Install **CPU-Z**: note real SoC, Android version and RAM
- [ ] Note **MCU version** (Settings → About)

### Findings so far
- **Model:** K2401P (Settings → About car device). Storage 64 GB.
- **CPU-Z results (confirmed):**

  | Item | Value | Meaning |
  |---|---|---|
  | CPU | 4× ARM Cortex-A53 @ 1.8 GHz | Entry-level quad-core |
  | GPU | PowerVR Rogue GE8300 | Budget GPU. Consistent with a MediaTek MT8766-class (or Allwinner A133-class) chip; `getprop ro.board.platform` will name it |
  | Android version shown | 15 | **Fake label** |
  | API level | **29** | **Real version: Android 10** |
  | Security patch | 2021-01-05 | Old; avoid sensitive logins (banking etc.) on this unit |
  | Build | K2401_NWD_S212802.20251217 | Firmware built Dec 2025 |
  | Kernel | 4.9.170, armv8l | **32-bit Android** on 64-bit cores |
  | Root | No | |
  | Google Play Services | 26.32.34 | Up to date, Play Store works |
  | Uptime | 12 days | Unit sleeps rather than powering off with the ignition |

- **What this means:**
  - Choose **32-bit (armeabi-v7a / arm)** APK versions when sideloading (e.g. SmartTube's armeabi-v7a build). A few newer apps are 64-bit only and won't install.
  - Fine for maps, music, VictronConnect, a light Home Assistant dashboard, and SmartTube at **720p/1080p** (set codec to AVC/VP9; no AV1).
  - No community ROMs for this hardware: **don't flash**. Debloat with ADB `pm disable-user` instead (same as the Fire Sticks).
  - Because it sleeps instead of powering off, check its standby draw on whichever battery feeds it.
- **USB updater** (runs automatically when a USB stick is plugged in), translated:

  | On screen | Meaning | Result |
  |---|---|---|
  | MCU升级状态 | MCU upgrade | No upgrade file found |
  | 拷贝固件 | Copy firmware | No upgrade file found |
  | 工厂设置 | Factory settings (import config) | No factory config found |
  | 拷贝地图 | Copy map data | No map data found |
  | 清除文件 | Delete files | No delete config found |
  | APP版本 | Updater version | V3.7.6 |
  | 所有操作已完成，设备可拔出! | All done, USB can be removed | Nothing was changed |

  The updater looks for specific files on the stick (MCU update, firmware, a factory config file, maps). **Only use files supplied by the seller for the K2401P.** A factory config file from the seller is a safe way to change hidden settings such as microphone routing.

### Find the real chip with ADB (same method as the Fire Sticks)
1. Settings → About car device → tap **Build number** 7 times → Developer options.
2. Turn on **USB debugging** / **ADB over network** (if offered).
3. From a laptop on the same Wi-Fi:
   ```bash
   adb connect <head-unit-ip>:5555
   adb shell getprop ro.board.platform      # chip family
   adb shell getprop ro.build.version.release  # real Android version
   adb shell getprop | grep -i -E "mcu|hardware|product"
   ```

### Ask the seller for
- [ ] Factory settings password
- [ ] A factory config file that sets the **external microphone**
- [ ] The correct firmware for the K2401P (only if a fix is needed)

### Don't flash firmware
Community ROMs and mods (XDA) are for **FYT / UIS7862** 8-core units, not these. Wrong firmware is the most common way to brick a unit. Treat this one as a **screen for native Android apps and the camper dashboard**. 💡 If you ever want a moddable unit, an 8-core UIS7862 (FYT) is the step up.

### CarPlay is too restrictive → use native apps instead
CarPlay only allows Apple-approved driving apps (no YouTube, browser, Home Assistant…). The head unit runs Android, so install apps on it directly and connect it to the **5G hub's Wi-Fi** (or a phone hotspot when the hub is off).

| Need | App on head unit |
|---|---|
| YouTube | **SmartTube** (Shorts hidden, no ads, SponsorBlock) – see Fire TV guide |
| Camper dashboard | **Home Assistant** app or browser |
| Victron | **VictronConnect**, or the HA dashboard |
| Heater | HA (via ESP32), or Truma app if supported |
| Navigation | Google Maps, Waze, **OsmAnd / Organic Maps** (offline) |
| Offline films | **Jellyfin** or **VLC** (USB stick or Pi) |
| Music | Spotify, YouTube Music, etc. |

### Fixes without flashing
- [ ] **Full Android Settings:** install **Activity Launcher** → find `com.android.settings`
- [ ] **Factory settings** (often Car settings → Factory, behind a code; try `8888`, `1234`, `3368`, `1617`, `0000`): look for **MIC internal/external** and mic gain
- [ ] **Voice:** unit's mic is often wired to the Bluetooth phone module only, so Android apps can't use it. Try:
  - Pair the iPhone as a plain Bluetooth phone; long-press the voice button (unit or steering wheel) to trigger **Siri** over hands-free
  - A **USB microphone** for Android apps that need voice input
- [ ] **iPhone screen:** check the CarPlay app (ZLink / AutoKit) for an **AirPlay / Mirror** mode – shows the full iPhone screen without CarPlay's restrictions (usually no touch control, some lag)
- [ ] Optional cleaner home screen: **AGAMA Car Launcher** or **Car Launcher Pro** (check it works with the unit's custom interface)
- [ ] Give the unit a fixed IP on the hub

### Notes
- Weak Bluetooth range doesn't matter for Victron/Truma – the ESP32 relays over Wi-Fi.
- Set SmartTube quality to **720p/1080p** to save mobile data.
- **UK law:** no video while driving. SmartTube when parked only.

### Teardown & ADB investigation (deep dive, Nov 2026)

Confirmed hardware/firmware identity:

| Attribute | Value |
|---|---|
| Model | **K2401P** |
| Platform | **NWD** (packages `com.nwd.*`, `nwdapp`; build string `K2401_NWD_S212802`) |
| SoC | **Allwinner A133** (`sun50iw10p1`; 4× Cortex-A53 @1.8 GHz, PowerVR GE8300) |
| OS | **Android 10** (API 29) — falsely labelled "Android 15"; 32-bit userspace (armv8l) |
| RAM/Storage | 4 GB / 64 GB |
| Firmware builds seen | running `...20251217`; newer `...20260324`, `...20261017` present on device |

**Vehicle / CAN profile** (from `canconfig.xml` on the file share):
- CAN decoder = **"Oudi"**, protocol family **2E**, UART at **38400 baud** (matches the live `du <- 2E 08 ...` packets in the unit's Debug→Log monitor; those carry the RTC clock, etc.)
- Profile: **Benz Sprinter "2006–2018 (2nd gen / W906)"** — this profile only appeared *after* a firmware update.
- ⚠️ **Generation mismatch:** the van is a **W907 (3rd gen)**, but the only Sprinter profile the unit offers is **W906 (2nd gen)**. That's why climate/reverse don't integrate (next line) — expected, not a fault. No W907 profile is available on this firmware; leave it on W906 for the clock/basic data and get vehicle data elsewhere.
- Flags: `hasAir:false`, `hasReverseControlSystem:false` → climate/reverse not integrated via CAN.
- ⚠️ For Home Assistant vehicle data, don't tap this UART (the head unit owns it). Use a separate OBD-II BLE dongle or CAN reader.

**Built-in file-share server** — the unit runs a web file server (Settings → the FileShare feature) on a **high port (e.g. :36715)**, a Vue/Vite SPA called "FileShare". It serves **/sdcard read-write** (download + upload). Useful folders: `Boot Logo`/`boot.logo`/`.boot_logo` (splash), `themeData` (UI skin), `canconfig.xml`, `upgrade` (holds the full firmware .zip packages), `preset_install`. ⚠️ It exposes storage to anyone on the Wi-Fi — don't leave it running; keep the hotspot password private.

**ADB enablement — methods tried and results:**

| Method | Result |
|---|---|
| Developer options (tap Build number ×7) | ✅ **Unlocked with `345543`** — confirmed working (was "Please Input Password") |
| `need_enable_console` empty file on USB (known NWD trick) | **No effect**, even after reboot with stick inserted |
| USB-A ↔ USB-A cable + `adb devices` | Empty — **port is host-only** (a `filter_usb` sysfs node exists, may be why) |
| Network scan (`nmap -p-`) | Only ports 3152 / 14035 / 57677 open; **5555 closed**. Those three are vendor services, **not** ADB (adb shows `offline`) |
| boot.img inspection | System-as-root ramdisk (`fstab.sun50iw10p1`), no ADB props present |
| vendor.img inspection | **Stock Allwinner**, no `nwd` customisation → console/adb gate is elsewhere |
| system.img inspection | No adb/console trigger in `init.rc`; `nwd` settings/factory app is in the **product** partition |

**✅ Confirmed dev-options password: `345543`** — unlocks **Developer options** after tapping Build number ×7 (verified on this K2401P, Dec 2026).

**Other candidate factory/developer passwords** (community-reported for K2401/NWD; unverified — try in the relevant box): `16176699` + `1617` (factory), `111333` (UI/style), `7890`, `8888`, `1234`, `0000`; some NWD firmware also accepts **today's date** as `YYYY.MM.DD` or `7890`+current hour.

**Firmware package internals** (Allwinner "sunxi" OTA, ~1.1 GB zip). Reusable extraction recipe on a Linux laptop:
```bash
sudo apt install -y brotli p7zip-full
wget https://raw.githubusercontent.com/xpirt/sdat2img/master/sdat2img.py
# per partition (system / vendor / product):
brotli -d <part>.new.dat.br
python3 sdat2img.py <part>.transfer.list <part>.new.dat <part>.img
7z x -o<part>_out <part>.img          # 7z reads ext4 without mounting/root
```
`boot.img` unpacks with `abootimg -x`; ramdisk is system-as-root (no props). `boot-resource.fex` holds boot-logo resources.

**Key sysfs controls found in `/system/init.rc`** (most are `chmod 0666`, i.e. writable from a shell once ADB works):
- **`/sys/devices/platform/nwdpower/mic_select`** → **internal/external microphone switch**. This is the fix for the broken voice input: `echo 1 > …/mic_select` (or `0`). Writable by any shell; MacroDroid (pre-installed) may also be able to toggle it.
- `/sys/kernel/nwdtest_common/config_logo` → boot-logo control (custom splash).
- `/sys/kernel/nwdtest_common/config_car` → car/CAN config.
- `/sys/kernel/nwdtest_common/filter_usb` → USB filter (suspected cause of the host-only USB port).
- Car/CAN config partitions mounted at `/data/nwdconfig` and `/data/nwdappconfig` (from `/dev/block/by-name/nwdconfig`, `carconfig`).

**Breakthrough — ADB is pre-configured, just gated.** `/system/build.prop` ships with:
```
persist.service.adb.enable=1     # adbd meant to run
service.adb.tcp.port=5555        # on TCP 5555
ro.adb.secure=0                  # NO "Allow debugging?" prompt
ro.debuggable=1                  # adb shell runs as ROOT
```
So when ADB comes up it is **root, no auth, over the network** — the best case. It's held off only by an `init.rc` gate:
```
on property:persist.sys.nwd.console.enable=1   # (init.rc ~line 973)
on property:persist.sys.nwd.console.enable=0   # default 0 → port 5555 closed
```
The `need_enable_console` USB file is meant to set that property to 1 but did **not** fire on this firmware.

**No-password route to try next.** The USB updater scans for a factory-config file ("工厂设置 / import factory config"), and `/system/config/app/FactoryConfig.ini` already sets `persist.sys.nwd.*` properties. Adding `persist.sys.nwd.console.enable=1` through that import path should flip the gate and bring up **root ADB with no seller password**. Still to confirm: the exact factory-config filename/format the updater imports (grep the images for `FactoryConfig` / the import handler).

**Fallbacks:** the factory/developer password from the eBay seller, or decompile the nwd settings/car app (`pout/app/SettingsSetup`, `pout/priv-app/SettingsIntelligence`) to read the password check.

**Status:** ✅ **Developer options now unlocked** (`345543`). Next test: inside Developer options, turn on **USB debugging** / **ADB over network** and try `adb connect <head-unit-ip>:5555` — if the firmware honours it, that's a simpler route to ADB than the factory-config import. (Earlier scans showed 5555 closed, so this may still need the `persist.sys.nwd.console.enable=1` import; worth re-checking now that dev options are reachable.) **ADB is only needed for debloating** — SmartTube, Victron, maps and the custom boot logo all work without it.

### Bluetooth (head unit) — no usable Android radio

- Android's "Pair new device" shows **"Bluetooth address: null"** and finds nothing → the SoC's Android Bluetooth adapter is **non-functional**.
- The only working Bluetooth is a **separate hands-free call module** wired to the MCU, used by the unit's own BT/Phone app. It pairs a **phone** for calls / voice / A2DP music only — **not** arbitrary BLE devices.
- **Consequence:** VictronConnect (or any BLE app) **cannot** run on the head unit over its own Bluetooth. Victron data must come via the **ESP32 → Home Assistant** relay, with the head unit showing the HA dashboard in a browser over Wi-Fi (visible while driving or parked — and no Bluetooth needed).
- **USB Bluetooth dongle (maybe):** an OTG dongle *might* give Android a real adapter. Verify before buying by checking the extracted firmware for a USB BT driver:
  ```bash
  find ~/Downloads/fw/vout ~/Downloads/fw/sout -iname 'btusb*' -o -iname '*bluetooth*'
  find ~/Downloads/fw -iname '*rtl8761*' -o -iname '*.hcd' -o -iname 'rtlbt*'
  ```
  Prefer a **CSR8510 (BT 4.0)** dongle (generic `btusb`, no firmware upload) over Realtek RTL8761 units (e.g. **TP-Link UB600**), which need `btrtl` + a firmware file these kernels usually lack. BT 4.0 is plenty for Victron BLE.

### Troubleshooting log

- **Google apps (Maps/Waze) start then crash:** caused by out-of-date **Google Play Services**. Fix: Play Store → update Google Play Services (+ Maps/Waze). Clock being wrong causes the same symptom (SSL fails) — check date/time first.
- **Wi-Fi fails authentication on ALL networks (phone connects fine):** wedged Wi-Fi supplicant. Forget-all + reboot, disabling MacroDroid, and freeing storage did **not** fix it; no MAC-randomisation toggle on this firmware; Android Settings has no Reset menu; Activity Launcher crashed. **Cure:** the unit's own car-settings **"Restore Factory" (password `1234`)** → reboot. Wi-Fi returned. **CAN/vehicle config survived** (separate partition). Reinstall apps after.

### Revised role (Dec 2026): keep it lean

These NWD units are flaky, and piling on apps invites breakage. Treat the head unit as **a screen**, not a smart hub:
- **Nav / music / voice → phone via CarPlay / Android Auto** (ZLink/AutoKit). Phone does the smarts; nothing to maintain on the unit.
- **Camper data → the unit's browser** pointed at the Home Assistant dashboard, when wanted (no app to break).
- **The Fire HD 8 tablet is the real smart panel** (always-on HA dashboard, SmartTube, etc.) — far more stable.
- Keep head-unit installs minimal (Gboard, the CarPlay module, a browser; optionally VictronConnect/SmartTube). Less to rebuild after a reset.

### Dedicated Android Auto phone (chosen approach)

Rather than plug the iPhone in each drive, leave a **cheap used Android phone in the dash as the permanent Android Auto source**. The iPhone never connects, so **CarPlay is never used**.

- **Why avoid CarPlay specifically:** once connected it pulls the phone into a locked "car" state and can override its behaviour — suppressing notifications, grabbing audio focus, and stepping on background apps (e.g. it can kill a bike-alarm app that needs to stay alive). Android Auto is a lighter *projection* layer that leaves the phone more itself.
- **Wireless AA is available** — the K2401P does wireless CarPlay **and** Android Auto (see Findings). So the phone can sit in the dash with no cable; it just needs to be **Android 11/12+** for wireless AA. You never look at the phone's own screen — maps/media show on the head unit.

**Phone choice:**

| Option | For | Notes |
|---|---|---|
| **Samsung Galaxy A34 5G** (`SM-A346B`) ⭐ value | Set-and-forget | Android 13+, 5 GHz Wi-Fi, decent GPS, long updates, **eSIM-capable** (UK model). Has **"Protect battery"** charge cap — the key feature here. ~£95 refurb. |
| **Pixel 7a** | Best GPS + voice | Stronger GPS reputation, clean "Hey Google", eSIM, and an **Android-15 charge limit**. Costs more; only worth it if GPS/voice is a priority. |

- **GPS reality check:** for road nav, AA **map-matches you to the road**, so dual-band (L1+L5) GNSS barely shows — it only helps walking/off-road/urban canyons. The A34's GPS is fine for van use. To check any actual unit, install **GPSTest** and look for **L5 / E5a** in the carrier-frequency column (beats any spec sheet).
- **4WD / off-road:** off-road there's no road to map-match to, so raw GPS matters *more* — but dual-band's real benefit is **multipath rejection in canyons**, which this van won't see. Open-sky off-road (tracks, moorland) gives a good single-band fix anyway, so the A34 is fine. Off-grid, use **offline maps (OsmAnd / Organic Maps)** on the phone, not Android Auto — AA is road/data-centric; offline apps use the raw GPS directly and work with the 5G hub off.
- **eSIM bonus:** load a cheap **data-only eSIM** as backup internet, so nav still works if the 5G hub is ever off — no physical SIM needed. (Second physical slot is usually hybrid: nano-SIM *or* microSD, not both.)

**Power — don't trust the wiring, let the phone self-limit:**
- The unit **sleeps rather than powers off**, so a USB port on it may stay **live in standby** → a plugged-in phone would trickle at 100% 24/7. Going wireless instead means the phone needs its **own ignition-switched USB socket** (the CBE panel sockets are mostly permanent-live — confirm one dies when parked).
- Either way, **turn on the charge cap** (Samsung "Protect battery" 85%, or Pixel Android-15 limit) and the standby-power quirk stops mattering.
- **Heat:** shade/ventilate it in the dash shelf even when off. **Long gaps:** if the van sits for weeks, leave it in airplane/low-power so it doesn't deep-discharge.

**Microphone — use the phone's mic, bypass the head unit's:**
- The K2401P mic is the broken bit (wired to the BT phone module only; Android BT dead; voice unreliable). Don't depend on it.
- **Enable "Hey Google" / Voice Match on the phone** → it listens on its *own* good mic; audio out still goes to the van speakers via AA. The head unit becomes just a screen + speakers.
- If road noise swamps the phone mic, add a **cheap USB-C external mic** (or clip-on) to the phone — far simpler than wiring a mic into the flaky head unit.
- **Fallback** (only if you want AA's native on-screen voice button): a **USB microphone into the head unit** so its Android has a working input. Try the phone-mic route first.

---

## 9. Entertainment

- **Fire Stick on the camper TV:** SmartTube with Shorts hidden, SponsorBlock on (see [Fire TV guide](fire-tv-stick-guide.md)).
  - 4K TV → 4K Max (AV1). HD TV → any Fire OS stick (set codec VP9/AVC on older ones).
  - Powered from 5V USB – use a quality 12V USB socket.
- **Save data:** cap SmartTube at 720p/1080p.
- **No signal:** films on a USB drive or the Pi via **Jellyfin** (or a network share), played on the Fire Stick (Jellyfin/Kodi) or head unit.
- **Home Assistant on the TV:** browser or an HA TV app on the Fire Stick.
- **AirPlay:** old Apple TV as a receiver for iPhones (section 10).

---

## 10. Old Apple TV

Check model number on the underside:

| Model | Year | What it can still do |
|---|---|---|
| **A1218** (silver, hard drive) | 2007 | Small PC inside; can run Linux/Kodi, but slow and power-hungry. Not worth it. |
| **A1378** (small black box), 2nd gen | 2010 | Apps mostly dead. Works as an **AirPlay receiver** (up to 720p). Older firmware can be jailbroken for an old Kodi – hobby project. |
| **A1427 / A1469**, 3rd gen | 2012–13 | AirPlay receiver, 1080p, very limited apps. |

**Verdict:** AirPlay target for iPhones, otherwise use a spare Fire Stick. Needs 230V (inverter) – another reason to prefer a USB-powered Fire Stick.

- [ ] Model number: ________

---

## 11. Power budget & wiring

### Estimated draw (fill in real figures)

| Device | Approx. power | Hours/day | Ah/day @12V |
|---|---|---|---|
| 5G hub | 8–15 W | 24 | 15–30 |
| Raspberry Pi 4 | 3–6 W | 24 | 6–12 |
| ESP32 | <1 W | 24 | ~1–2 |
| Head unit (in use) | 10–20 W | ? | |
| TV (12V) | 15–40 W | ? | |
| Fire Stick | 3–5 W | ? | |
| **Total** | | | |

### Wiring notes
- Fuse every feed at the distribution point; size cable for the current and run length.
- Use a **regulated 12V DC-DC converter** for anything sensitive to voltage swing (hub, possibly TV).
- Use a good-quality **5V USB-C supply** for the Pi (undervoltage causes crashes and SD card corruption).
- 💡 A **12V relay** (switched by an ESP32 or a Victron device's relay/load output) lets Home Assistant turn the hub/TV off at low battery.
- Consider a **separate always-on circuit** for hub + Pi + ESP32 so they survive when the main 12V is switched off.

---

## 12. Shopping list (itemised)

Prices approximate (UK). Built around the **Pi + Venus OS (route A)** hub; Cerbo alternative noted.

### Brain + Victron (route A: Pi + Venus OS)
| Item | Purpose | ~£ |
|---|---|---|
| Raspberry Pi 4 (4 GB) *(or Pi 5)* | runs Venus OS (Victron) — a 2nd Pi runs Home Assistant | 55 |
| Raspberry Pi 4 (4 GB) #2 | Home Assistant (dashboard, Truma, lights, router, MQTT) | 55 |
| **Argon ONE M.2** case ×2 (V3 NVMe for Pi 5) | integrated SSD + cooling + tidy ports | 25 ea |
| 250 GB SSD (M.2 SATA, or NVMe for Pi 5) ×2 | reliable storage (no SD corruption) | 22 ea |
| **MK3-USB** (VE.Bus interface) | read/control the **MultiPlus** | 60 |
| **VE.Direct→USB** cable ×2 | BMV-712 + SmartSolar into Venus | 28 ea |
| RJ45 patch lead (spare) | VE.Bus-BMS topology | 3 |
| *Alt: Victron **Cerbo GX** (~£230) replaces Pi#1 + MK3-USB + USB cables; needs VE.Direct→VE.Direct leads ~£10 ea* | | |

### Truma (CP plus → control)
| Item | Purpose | ~£ |
|---|---|---|
| ESP32-WROOM-32 DevKitC *(or S3)* | runs ESPHome `truma_inetbox` | 6 |
| **LIN transceiver** (TJA1020/MCP2003 module) | CI-BUS interface | 7 |
| Truma CI-BUS lead / connector | tap the panel's spare port | 5 |
| Dupont jumper leads | ESP32 ↔ transceiver | 3 |

### Victron BLE extras (optional — Orions/BatteryProtect/BlueSmart)
| Item | Purpose | ~£ |
|---|---|---|
| ESP32-WROOM-32 *(or S3)* | ESPHome `victron_ble` (powered off the Pi's USB) | 6 |

### Power (one feed, few adapters)
| Item | Purpose | ~£ |
|---|---|---|
| 12 V→5 V multi-USB converter (40–60 W, USB-C+A) | powers Pi(s), MiFi, tablet from one unit | 18 |
| Add-a-fuse / inline fuse holder + fuses | fused tap off a **Spare 10 A** slot | 8 |
| *ESP32s power from the Pi's USB-A ports — no extra adapters* | | |

### Enclosure + connections (the "glue")
| Item | Purpose | ~£ |
|---|---|---|
| ABS project box | house ESP32(s) + LIN transceiver | 7 |
| WAGO 221 lever connectors (pack) | tidy joints | 8 |
| Bootlace ferrules + crimper | clean terminations | 12 |
| Heatshrink, 12 V cable reel, cable ties, ring terminals | wiring | 15 |
| Short USB-C / USB-A cables | 5 V runs | 8 |

### Optional
| Item | Purpose | ~£ |
|---|---|---|
| TS-9 external 5G antenna | MiFi signal when parked | 15 |
| ESP32 + 4/8-ch 12 V relay board | switch light circuits from HA | 12 |
| 12 V MOSFET dimmer board | dim LED strips (ESPHome PWM) | 10 |

**Rough total (route A, core):** ~£330–360. Cerbo route: ~£20–40 more. Lights/antenna extra.

### ESP32 board choice (reference)
| Variant | Wi-Fi | BLE | Verdict |
|---|---|---|---|
| ESP32 (WROOM-32) | ✓ | 4.2 | **Default** — cheapest, proven, does BLE + LIN |
| ESP32-S3 | ✓ | 5.0 | **Best** — BLE 5 + more RAM (nice for the Victron reader) |
| ESP32-C3 | ✓ | 5.0 | Cheapest modern; one free UART (tight if combining BLE+LIN) |
| ESP32-S2 | ✓ | ✗ | Avoid — no Bluetooth |
| ESP32-H2 | ✗ | 5.0 | Avoid — no Wi-Fi |

---

## 13. Build order

1. **Network**
   - [ ] Identify hub, sort 12V power, disable splash screen if possible
   - [ ] Set fixed IPs for key devices
2. **Head unit**
   - [ ] CPU-Z, Activity Launcher, factory settings (mic)
   - [ ] Connect to hub Wi-Fi; install SmartTube, maps, VictronConnect
3. **Entertainment**
   - [ ] Set up a spare Fire Stick for the camper TV (Fire TV guide)
4. **Home Assistant**
   - [ ] Pi with Home Assistant OS; Tailscale add-on; phone app
5. **Victron**
   - [ ] ESP32 with Victron BLE (keys from VictronConnect) → ESPHome → HA
6. **Truma**
   - [ ] Identify panel; if CP plus, ESP32 + LIN → ESPHome `truma_inetbox` → HA
7. **Dashboard & automations**
   - [ ] Light dashboard for head unit; phone dashboard; low-battery and frost automations
8. **Power tidy-up**
   - [ ] Measure real draw, fill in section 11, add relay auto-off if needed

---

## 14. Open questions

- [ ] 5G hub model / chipset, 12V range, LAN port, SIM lock
- [ ] Truma panel type (CP classic / CP plus / iNet X)
- [ ] Victron device list and ports
- [ ] Head unit real SoC, Android version, MCU version
- [ ] Apple TV model number
- [ ] Camper TV: size, 12V or 230V, 4K or HD
- [ ] Is there a Raspberry Pi already, or buy one?
- [ ] iPhone or Android phone(s) in use? (affects mirroring/voice options)
