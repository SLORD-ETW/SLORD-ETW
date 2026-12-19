# Home Energy & Automation Plan

Extending the camper setup to the house: **house solar + battery**, smart plugs, and
**tying the van in when it's parked at home**.

> Status legend: ✅ known · 🔧 to check/confirm · ❓ unknown · 💡 suggestion
>
> Companion docs: [Camper integration plan](camper-integration.md) · [Fire TV Stick guide](fire-tv-stick-guide.md)
>
> ⚠️ Anything wired to the house supply or the grid must be designed and signed off by a
> qualified electrician / MCS installer. This doc is for planning and for talking to installers.

---

## Contents

0. [Goals (priority order)](#0-goals-priority-order)
1. [Equipment status](#1-equipment-status)
2. [Target setup (overview)](#2-target-setup-overview)
3. [House solar + battery: choosing a system](#3-house-solar--battery-choosing-a-system)
4. [UK rules and paperwork](#4-uk-rules-and-paperwork)
5. [Tying the van in (and the future EV/PHEV)](#5-tying-the-van-in)
6. [Home Assistant: one brain for house + van](#6-home-assistant-one-brain-for-house--van)
7. [Smart plugs (Eightree / Tuya)](#7-smart-plugs-eightree--tuya)
8. [Automation ideas](#8-automation-ideas)
9. [Network & security](#9-network--security)
10. [Build order](#10-build-order)
11. [Open questions](#11-open-questions)

---

## 0. Goals (priority order)

| # | Goal | Must / nice |
|---|---|---|
| 1 | **Emergency power** for **fridge, freezer and central-heating (boiler + pump)** during a power cut | **Must** |
| 2 | **Cheap overnight electricity**: charge the battery on an off-peak tariff, run the house from it during the day/evening | **Must** |
| 3 | Solar to top up the battery (and the van) | Should |
| 4 | Rest of the house during an **extended** outage | Optional |

### 0.1 Emergency power: fridge, freezer, CH

**Estimated loads (measure to confirm)**

| Load | Running | Start-up surge | Energy/day |
|---|---|---|---|
| Fridge | 50–150 W (cycling) | 5–10× for a second | ~0.5–1 kWh |
| Freezer | 50–150 W (cycling) | 5–10× for a second | ~0.5–1 kWh |
| Gas boiler + CH pump (+ controls/thermostat) | 100–200 W while firing | small | ~1–2 kWh in winter |
| *Optional:* router + a few LED lights | 20–60 W | – | ~0.5 kWh |
| **Total** | **~300–500 W** | **≤ ~1.5 kW** | **~2.5–4.5 kWh/day** |

So: **a few hundred watts is enough**. A 10 kWh battery with a 20–30% reserve gives **~1 day** of essentials;
the whole battery gives **~2–3 days** without sun, and 3 kWp of solar extends that (indefinitely in summer).

**How to wire it (installer to design)**

✅ **Already in our favour:** the fridge, freezer and CH/boiler are **already on their own separate circuit**, and are
physically close together. So no rewiring of appliances is needed:
- The electrician **re-feeds that one existing circuit** from the battery system's **backup (EPS) output** instead of
  directly from the main consumer unit (usually: move its breaker into a small "essential loads" unit next to the
  battery/inverter, with **automatic changeover** and grid isolation).
- The boiler's fused spur, and the fridge/freezer sockets, stay exactly where they are.
- Cost and disruption should be low: one circuit moved, short cable at the consumer-unit end.

**Proposed layout: battery in the boiler room, own consumer unit**

The main consumer unit is ~4 m from the boiler room. The boiler room is a **dedicated ground-floor room** with access to the
**underfloor void** (ventilated suspended floor), and sits next to the essential loads, so it's the natural hub.
The boiler flue goes out through the **smaller single-storey flat roof**, not the main crown roof.

```
 Grid ─► Meter ─► [CT clamp] ─► Main isolator ─► Henley blocks
                                                   │        │
                                      existing main CU      switch-fuse (origin protection)
                                      (all other circuits)    │  ~4 m sub-main
                                                              ▼
                              BOILER ROOM ── new "battery" consumer unit
                                              │
           roof panels ── DC (down outside wall) ─► Battery / inverter (STREAM 5000)
                                              │ backup (EPS) output
                                              ▼
                                   essential-loads section ─► fridge, freezer, boiler/CH (existing circuit, re-terminated here)
```

- **Supply split before the main CU** (Henley blocks / split after the meter) → existing house wiring untouched.
- **> 3 m from the meter**, so the new feed needs **protection at the origin** (switch-fuse) and a properly sized sub-main, not just long meter tails.
- **CT clamp / meter sensor on the incoming tails before the split**, so the battery sees the *whole* house's import/export (essential for overnight charging, solar and zero-export control).
- If there's **no main isolator** after the meter, ask the supplier/DNO to fit one first (often free); work on the meter side is theirs.
- Essentials circuit is re-terminated in the new unit (short run, loads are next door).
- **Sub-main (~4 m)** from the main CU can run through the **underfloor void**: neat, no surface trunking. Cables clipped/supported or in conduit, and **don't block the airbricks** / underfloor ventilation.
- **DC from the crown roof** (two storeys up) to the ground-floor boiler room: run down an **outside wall in UV-rated conduit/trunking** (or via the loft and an internal void), entering the boiler room. Probably ~10–15 m. 🔧 Check the STREAM 5000's PV input voltage: if it's low-voltage (the Ultra X is max 60 V per input), the current is higher, so use thicker solar cable (e.g. 6 mm²) to limit losses, and there may be up to 4 cable pairs (one per input).
- A **DC isolator** near the battery (and as required at the roof end).

**Is the boiler room OK for the battery?** (PAS 63100 / manufacturer)
- [x] Dedicated ground-floor room, not a loft or bedroom. 🔧 Confirm it isn't on an escape route (not the only way out of the house, e.g. via a back door)
- [ ] **Temperature:** boiler rooms run warm; LFP prefers below ~30–35 °C. Check summer temperature and ventilation
- [ ] Clearances from the boiler, flue, gas pipework and any hot-water cylinder (manufacturer distances)
- [ ] **Heat alarm** in the room (linked to the house alarms ideally)
- [x] Ground floor, suspended timber: **47 × 150 mm joists** (self-built). Battery + expansion likely ~100 kg total on a small footprint: well within a domestic floor *if* spread:
  - Stand it on an **18 mm ply plate spanning at least 3 joists**, ideally **near a wall/bearing end**; add **noggins** under the spot
  - Non-combustible plinth/board on top (cement board or paving slab), as many installers do for batteries
  - 🔧 Record joist **spacing** (400/600 mm), **span** and grade (C16/C24) for the installer; get the exact battery weights
- [ ] **Leak history** (floor fully re-joisted after a water leak): keep the battery **raised off the floor** (plinth) and away from below pipe joints / boiler / valves
- [x] **Underfloor void:** joists and floor fully replaced after the leak, treated, cleared and vacuumed, **new concrete oversite base**. Sound route for the sub-main
  - Sub-main clipped to joist sides or in conduit, clear of the water main (blue MDPE); airbricks kept clear
  - Floor is **insulated between the joists** down to the ventilated zone: cables buried in insulation must be **derated** (they run hotter). Either size the sub-main for it or run it **below the insulation** in the ventilated void
  - 🔧 Battery room vs **bedroom** next door: confirm fire separation (full-height plastered wall, no openings; old garage window now blocked), and fit an **interlinked heat alarm** in the battery room
  - Alternative location: the **garage** (see comparison below)

**Battery location: boiler room vs garage** (get installers to quote both)

| | Boiler room | Garage (under the small single-storey roof with the roof lantern) |
|---|---|---|
| Grid feed from main CU | ~4 m ✅ | Longer ❌ |
| Essentials circuit | Next door ✅ | Backup output must run back to it ❌ |
| DC from panels | Long (down outside wall) ❌ | Also long: not under the panel roof ❌ |
| PAS 63100 guidance | OK with separation + heat alarm | **Preferred location** ✅ |
| Next to a bedroom | Yes (needs good separation) | No ✅ |
| Temperature | Warm, but **existing fan pulls in fresh air** ✅ | **Cold in winter** ❌ (charging limited / self-heating uses energy) |
| Other | – | Protect from vehicle impact (barrier/bollard); keep dry; security |

✅ **Decision: boiler room.** Shortest grid feed, essentials next door, warm in winter, ventilated by the existing
supply fan. Garage offers no DC advantage (not under the panel roof) and is cold.
- 🔧 Confirm the boiler is **room-sealed** (almost all modern condensing boilers are). The fan *supplies* air into the room, which is fine; an *extract* fan in a room with an open-flued boiler would not be
- **Replace the existing (oversized) fan** with a small one; it was sized for drying the underfloor void:
  - Need: battery + boiler losses ~100–200 W → **~100–150 m³/h** keeps the room within ~5 °C of incoming air
  - **100 mm (or 125 mm to match existing ducting) inline mixed-flow fan, EC motor**, ~5–15 W, quiet, with speed control: i.e. a **good inline bathroom extractor**, fitted to blow *into* the room. Pick inline mixed-flow over a cheap wall-mounted axial fan, which loses most of its airflow once ducted
  - Backdraught shutter + intake grille/filter
  - Control: plug it into one of the **Eightree plugs** (ideal small load) and let Home Assistant switch it from a temperature sensor next to the battery (e.g. on above 25 °C, off below 22 °C)

🔧 Check before quoting:
- [ ] Turn that breaker off and confirm **only** fridge, freezer and boiler/CH (+ controls) lose power, nothing else (e.g. kitchen sockets, kettle, immersion) that would overload the backup output
- [ ] Note the breaker rating and whether it's RCD/RCBO protected
- [x] Main consumer unit ~4 m from the boiler room → battery in boiler room with its own CU (above)

- Fallback if the chosen system has **no** hardwired backup: off-grid socket on the battery + **boiler on a plug-in changeover** (fused plug & socket or a boiler changeover switch fitted by an electrician). Manual, but works.
- **Never** backfeed through a plug lead (see 5.3).

**Must confirm for the chosen system (e.g. STREAM 5000)**
- [ ] Does it have a **hardwired backup/EPS output**? Automatic or manual switchover? Switchover time (fridges/boilers tolerate a few seconds)
- [ ] Backup output power and **surge** rating (≥ 1.5–2 kW surge for compressors)
- [ ] Can solar keep charging the battery **during** a power cut? (some systems shut solar down off-grid)
- [ ] Adjustable **backup reserve** (minimum % kept for outages)

**Measure first:** put the fridge and freezer on two of the Eightree plugs for a week (energy monitoring) → real kWh/day.
Boiler: check its rating plate (watts) or ask the installer.
Afterwards, plug the fridge/freezer straight into the wall: don't leave essential loads on a smart plug that can be switched off by accident (or turn on the child lock and remove them from automations).

### 0.2 Cheap overnight electricity

- **Tariff:** an off-peak or battery-friendly tariff (e.g. Octopus Flux / Agile / Go-type tariffs, typically ~7–15p overnight vs ~25–30p daytime). Some cheapest tariffs are **EV-only**: check eligibility. Needs a smart meter.
- **Battery charge rate matters:** to fill ~7–8 kWh in a 4–6 h off-peak window you need **≥ 1.5–2 kW AC charging**. 🔧 Check the STREAM 5000's grid-charge rate (the Ultra X is only 1.2 kW).
- **Rough saving:** ~7 kWh/day shifted × ~15p difference ≈ **£1/day, ~£350–400/year**, on top of solar savings (overlaps with solar in summer).
- **Backup reserve vs savings:** keep a minimum (e.g. **30% winter, 20% summer**) so the battery never runs flat before a power cut. Raise it automatically when a storm/weather warning is issued (Home Assistant, section 8).

### 0.3 Rest of the house (optional)
Not designed for. If wanted later: add the router and one lighting circuit to the essential circuit (low load),
or use the van / an off-grid socket for small extras. Whole-house backup needs a bigger inverter and is not worth it here.

---

## 1. Equipment status

| Item | Status | Details / to do |
|---|---|---|
| Home broadband | ✅ Behind ISP **CGNAT** (traceroute hop 2 `100.127.x.x`), IPv6 available, router `192.168.1.1` | No port forwarding → use Tailscale (same as van) |
| Smart plugs | ✅ 4× EIGHTREE 5GHz Smart Plug (Tuya / Smart Life, EU cloud), bought Oct 2025 | 🔧 Pair on 2.4 GHz; move to Tuya Local |
| House solar | ❓ None yet | 🔧 Roof orientation, shading, usable area |
| House battery | ❓ None yet | 🔧 Location (garage/outside wall), size |
| Electricity meter / tariff | ❓ | 🔧 Smart meter? Supplier/tariff? |
| Main fuse | ✅ **100 A** single-phase (~23 kW) | Enough for 7 kW EV charger + battery charging + house; use the charger's load management as a safety net |
| Consumer unit | ❓ | 🔧 Age, spare ways, RCD type, earthing (TN-C-S/PME?) |
| Van | ✅ Sprinter, Victron (no GX), Truma Combi D 6 | 🔧 Van battery kWh, charger/inverter model, hook-up inlet rating, **is the Truma a "D 6 **E**" (electric elements)?** |
| Parking | ❓ | 🔧 Distance from house to van spot (cable run) |

---

## 2. Target setup (overview)

```
                    Grid ──► Meter ──► Consumer unit
                                          │
       Solar panels ──► Hybrid inverter ◄─┤──► House circuits (+ Eightree plugs)
                             │            │
                       House battery      └──► Outdoor 16A hook-up socket (own RCBO)
                                                        │  smart contactor
                                                        ▼
                                              ┌───────────────────┐
                                              │ VAN (parked)      │
                                              │ charger/inverter  │
                                              │ Victron battery   │
                                              │ ESP32 · Truma     │
                                              └───────────────────┘

        Home Assistant (house) ◄── Wi-Fi when parked / Tailscale when away ──► Van ESP32 / Pi
```

- **Energy flows house → van** through an ordinary hook-up lead. Simple, safe and legal.
- **Data flows both ways.** House Home Assistant decides when the van charges, based on solar surplus, house battery level and tariff.
- **Van → house** is for backup power only, via a proper changeover switch (section 5.3).

---

## 3. House solar + battery: choosing a system

**The main rule:** pick kit with **local control** (Modbus / local API / Home Assistant integration).
Avoid systems that can only be controlled through a cloud app.

| Route | Examples | Pros | Cons |
|---|---|---|---|
| **A. Victron ESS** | MultiPlus-II / Quattro + Cerbo GX + MPPT + LFP battery + grid meter | **Same ecosystem as the van**: one VRM portal and app for both. Very configurable, Modbus-TCP and MQTT locally, excellent HA support. | Fewer UK installers do it; more design work; usually dearer. Needs an installer who knows Victron ESS and G99/G98. |
| **B. Mainstream hybrid with good local access** | GivEnergy (GivTCP), Sunsynk/Deye (Solar Assistant), Fox ESS (Modbus), Sigenergy | Many MCS installers, all-in-one, tidy, warranties. Local HA integrations exist. | Different app from the van. Check the exact model has a local option (firmware updates sometimes change this). |
| **C. Cloud-first** | Some all-in-one units, Powerwall | Polished app | Weak or no local control; avoid for this project. |

| **D. Plug-in "balcony" kit** | EcoFlow STREAM Ultra X + 4 panels (see 3.1) | Cheap, DIY, no installer, removable, IP65 | 800 W to the house, no MCS/export payment, cloud app, UK plug-in rules still new |

💡 **Recommendation:** if you enjoy the Victron side of the van, **A** gives one system end to end.
If you want "installer fits it, it just works", choose **B** and confirm local Modbus/HA support *in writing* before buying.

### 3.1 Turnkey option looked at: EcoFlow STREAM Ultra X (eBay, £1,666)

| Spec | Value | Comment |
|---|---|---|
| Battery | 3.84 kWh LFP, 6,000 cycles, 10-yr warranty, IP65, -20 °C | Good chemistry; can go outdoors |
| Solar input | 4 MPPT × 500 W, **max 60 V DC each** | One panel per input. Check panel Voc (cold) < 60 V |
| Power to house (grid-tied) | **800 W** via a 13A socket | Covers base load, not kettle/oven/shower peaks |
| AC charge from grid | 1,200 W | Overnight tariff top-up ≈ 3–4 h |
| Off-grid socket (power cut) | up to 2,300 W (10A) | Backup for fridge, router, etc. |
| Expansion | up to 6 units / 11.5 kWh+ (more with STREAM extras) | Scales, but each unit still small output |
| Control | EcoFlow app (cloud), Wi-Fi/BT; units talk over LAN | HA via community/cloud API; **local HA control not proven** |

**Checks before buying**
- [ ] **Are panels actually included?** Title says 2,000 W panels; the box list shows only the battery and cables. Get panel model, wattage and Voc.
- [ ] **Where do the panels go?** 4 panels ≈ 2 m × 1.1 m each. Garden/ground frame, flat roof, wall or shed is DIY-friendly. A pitched roof needs scaffold + roofer, which kills the "DIY" advantage. Cables are 2.95 m, so the battery sits near the panels.
- [ ] **UK plug-in solar status:** the rules were being changed in 2025–26. Confirm this model is approved for UK plug-in use, and notify your DNO (G98) anyway.
- [ ] Plug **directly into a wall socket** on a circuit with RCD protection. Not via an extension lead or an Eightree smart plug.

**Realistic savings:** 2 kWp in the UK ≈ 1,700–1,900 kWh/year. With the 800 W cap and battery shifting,
expect roughly **£300–500/year** (more with a smart tariff). That's a payback of about 4–6 years.
The listing's "£1,729/year" is not realistic for this kit.

**Fit with this plan**
- ✅ Good **stage 0**: low cost, no electrician, learn real usage, backup socket for power cuts. Can move with you.
- ❌ Not a whole-house system: 800 W output, 3.84 kWh, no export payments, cloud-first.
- Van: can plug the van's hook-up into the off-grid socket (keep the van charger under ~2 kW) for a solar top-up. The outdoor hook-up circuit in section 5.1 is still the better long-term option.
- A later full system (route A or B) makes it partly redundant. It could then move to a shed/garage or the outdoor hook-up spot.

### 3.2 Better EcoFlow option: STREAM 5000 (hardwired)

Bundle looked at: **STREAM 5000 + 1× Expansion Battery 5000 + 6× 500 W rigid panels** (uk.ecoflow.com).

| Item | STREAM 5000 | vs STREAM Ultra X |
|---|---|---|
| Capacity | 5 kWh per unit → **10 kWh** with expansion | 3.84 kWh |
| Output to house | **3 kW** (UK) | 800 W |
| Solar | up to 5 kW, 4 MPPT; bundle = **3 kWp** | 2 kWp |
| Install | **Hardwired by an electrician** (not plug-in in the UK). EcoFlow sells an install service including the DNO application | DIY plug |
| Price (late 2026) | ~£1,599 for the base unit; bundle price 🔧. Installer quote seen from £2,499 fitted for 5 kWh | £1,666 |

**Why it fits better:** 3 kW covers most of the house load, 10 kWh covers an evening + night *and*
a van top-up, and 3 kW stays under the G98 limit (simple DNO notification).

**Check**
- [ ] Bundle price, and whether panel mounting / roof work is in the install price
- [ ] Is the installation **MCS-certified**? (needed for export payments)
- [ ] Backup during power cuts: needs a backup circuit/changeover. What does the install include?
- [ ] Battery location (garage / outside wall, not loft/hallway)
- [ ] Home Assistant: EcoFlow cloud API / community integration. Ask about a local API or Modbus
- [ ] Panel model, Voc, size, and whether 6 panels fit the roof

### 3.3 Proposed panel layout: 6 × 500 W, south-facing, flat crown roof

Estimated from an aerial photo; confirm on the installer survey.
Assumes 500 W panels of about 2.0 × 1.13 m.

```
        N
   ┌──────────── ~7 m ───────────┐
   │  [ panel ][ panel ][ panel ]│  row 2
   │        (gap ≈ 1.3 m)        │  ~4.5 m
   │  [ panel ][ panel ][ panel ]│  row 1
   └─────────────────────────────┘
        S
```

| Item | Value |
|---|---|
| Panels | 6 × 500 W = **3 kWp** (matches the STREAM 5000 bundle) |
| Orientation | Landscape, 3 per row, 2 rows, facing south |
| Tilt | 10–15° on ballasted frames (no roof penetrations) |
| Footprint | ~6 m wide × ~3.5 m deep (row ~1.1 m + gap ~1.3 m + row ~1.1 m); ~0.5 m edge clearance |
| Height | ~0.3–0.4 m above the flat roof; not visible from the street |
| Expected yield | ~2,700–3,000 kWh/year (south-east England) |

**Why south rather than east–west:** more output per panel and best winter yield; 6 panels fits the
bundle. East–west (8–10 panels at low tilt) only wins if adding more panels later.

**Trade-offs:** tilted rows catch more wind (ballast/wind-load check needed); slight row-to-row
shading early/late in midwinter.

**Installer checks**
- [ ] Measure the flat section; confirm material (felt / EPDM / GRP) and condition. Re-roof **before** panels if it's near end of life
- [ ] Roof structure + ballast/wind-load check
- [ ] Permitted development height limit for flat-roof panels
- [ ] Panel Voc and how the 6 panels are wired across the EcoFlow's 4 MPPT inputs
- [ ] Cable route from roof down to battery/inverter on the driveway side
- [x] Boiler flue exits via the **single-storey flat roof**, so the crown roof is clear for the full 6-panel layout
- [ ] DC cable route from crown roof down an outside wall (UV-rated conduit) into the ground-floor boiler room
- 💡 Later: the single-storey flat roof could take extra panels, keeping clear of the flue terminal (manufacturer clearance; exhaust plume)

### Sizing (fill in)

| Item | How to find it | Value |
|---|---|---|
| Annual use (kWh) | Bills / smart meter | |
| Daily evening + overnight use (kWh) | Smart meter half-hourly data (Octopus app etc.) | |
| Roof: orientation, pitch, shading | Look / Google Sunroof-style tools / installer survey | Hipped roof, ~12–13 m × 15 m footprint. **Flat crown section ~7 m (E–W) × 4.5 m (N–S) ≈ 30 m²** (estimated from aerial photo, confirm on survey) |
| Panel array (kWp) | Installer | |
| Battery (kWh) | Roughly evening + overnight use, **plus van top-up** (section 5) | |

Rule of thumb: a battery covering one evening+night of house use, plus the van's battery
capacity if you want to charge the van from stored solar.

### Battery location
UK guidance (PAS 63100) says home batteries should **not** go in lofts, bedrooms or
escape routes (hallways, stairs). Garage, outside wall or a dedicated enclosure is typical.

---

## 4. UK rules and paperwork

| Item | What it means |
|---|---|
| **DNO notification** | **G98**: small systems (up to 16A per phase, ~3.68 kW of inverter) → notify within 28 days. **G99**: bigger → apply *before* installing. Installer normally handles it. |
| **MCS certification** | Needed to get paid for export (**Smart Export Guarantee**). Use an MCS installer. |
| **Part P / Building Regs** | Notifiable electrical work → certified electrician. |
| **Planning** | Most roof solar is permitted development; check if listed building / conservation area. |
| **VAT** | Solar and batteries currently 0% VAT for homes (check it still applies when buying). |
| **Tariff** | Smart import/export tariffs (e.g. Octopus Flux, Agile, Intelligent) pay off with a battery. HA has an Octopus integration. |

### 4.1 DIY install, pay for testing only?

Possible, but **"install, then get it tested" is not enough on its own** in England:

| Issue | What it means |
|---|---|
| **Part P (Building Regs)** | New circuits / new consumer unit / outdoor circuits are notifiable. DIY is allowed **only** if you notify **Building Control before starting** (building notice + fee) or engage a **registered third-party certifier before starting**. An electrician testing afterwards can only give a condition report (EICR), which doesn't make it compliant |
| **Electrician sign-off** | Most won't issue an installation certificate (EIC) for work they didn't oversee. Agree it **in advance** |
| **Meter side** (isolator, Henley blocks) | Supplier/DNO only. Not DIY, not the electrician |
| **DNO notification** (G98 battery/solar, EV charger) | Normally submitted by the installer; needs certified kit and the commissioning details |
| **MCS** | DIY = **no MCS** → no Smart Export Guarantee payments (exports unpaid). Small loss here (zero-export most of the time) but real |
| **Warranty** | EcoFlow says the STREAM 5000 must be hardwired by a qualified electrician. 🔧 Check DIY doesn't void the 10-year warranty |
| **Insurance / selling the house** | Insurers and buyers' solicitors ask for EIC + Building Control completion certificate (+ MCS) |
| **Tariffs** | 🔧 Check whether the EV tariff / charger maker needs a certified install |

**Recommended split: owner does the labour, electrician connects and certifies (agreed before starting)**

| You (DIY) | Electrician (registered, self-certifies) |
|---|---|
| Panel frames + ballast on the roof, laying panels | Anything at the consumer units: new battery CU, Henley/switch-fuse side, re-terminating the essentials circuit |
| Cable containment: conduit down the outside wall, routes under the floor, cables pulled in but **not terminated** | DC terminations/isolators, battery/inverter connection, commissioning |
| Battery plinth, wall fixings, noggins, heat alarm position | EV charger connection + earthing |
| Fan, temperature sensor, Eightree plugs, Home Assistant, all automations | Testing, **EIC**, Part P notification, DNO notifications |
| Outdoor socket/charger mounting boxes and cable routes | Hook-up socket circuit (RCBO) |

Saves most of the labour cost, keeps everything certified, insurable and under warranty.

**Two electrician visits make it work** (this is the "oversight" they need to sign the EIC):
1. **Before closing up:** walk the routes, check cable types/sizes, containment, fixings, battery position. Fix anything flagged.
2. **Second fix:** terminate to torque spec, commission, test, certify, notify.

When asking for quotes, say up front: *"I'll do first fix and containment to your spec; I need you to inspect before I close up, then terminate, test and certify."* Many will agree if asked before work starts.
⚠️ Panels are live whenever there's daylight (DC can arc and doesn't trip like AC): leave DC connections to the electrician or cover the panels.

---

## 5. Tying the van in

### 5.1 House → van charging (do this) ✅

1. Electrician fits an **outdoor 16A blue (BS EN 60309) socket** on its **own RCBO circuit**, near where the van parks.
   - Ask about earthing: on a PME supply, outdoor sockets for vehicles may need extra measures. Let the electrician decide.
2. Van plugs in with a normal hook-up lead. The van's own charger (or MultiPlus) charges the van battery.
3. Put a **smart contactor / DIN-rail smart relay** (e.g. Shelly Pro or similar, rated for 16A continuous) on that circuit so Home Assistant can switch it.
   - **Don't** use an Eightree 13A plug for this: hook-up loads run for hours near the limit.
4. Optional: control the **charge current** rather than just on/off:
   - Van **Victron MultiPlus/Quattro** → input current limit can be set remotely once the van has a GX or Venus OS Pi (camper plan, section 4 option C).
   - Simple standalone charger → on/off only, which is fine.

### 5.2 Smart charging logic
Charge the van when **any** of these is true:
- Solar surplus (house exporting more than X W for Y minutes)
- House battery above e.g. 80% and still sunny
- Cheap tariff slot (overnight / Agile negative or low price)
- Trip planned for tomorrow (calendar or a HA toggle) → charge to 100% regardless

Stop when: van battery full, house battery low in the evening, or expensive tariff slot.

💡 If the heater is a **Combi D 6 E**, its 230V elements can heat the van and hot water from
solar surplus too: free pre-heat before a trip instead of burning diesel.

### 5.3 Van → house (backup only) ⚠️
The van battery is small compared with a house battery, so van→house only makes sense as
**emergency backup** for a few circuits (fridge, router, lights, boiler controls) during a power cut.

- **Only** with an electrician-fitted **changeover switch / interlock** (or a hybrid inverter's own backup/EPS port) that isolates the house from the grid.
- **Never** feed the house through a plug ("suicide lead"): it can energise the grid and kill line workers, and makes plug pins live.
- Many hybrid inverters (route A or B) offer **EPS/backup** from the house battery anyway. That may cover backup without involving the van.

### 5.4 Not realistic
- Direct DC linking of van and house batteries: different voltages and chemistry, too complicated, no benefit.
- Vehicle-to-grid from the Sprinter: it is diesel. (The planned EV/PHEV is different: see 5.5.)

### 5.5 Replacing the Renault with a small EV or PHEV

This changes the plan more than anything else so far:

| Area | Effect |
|---|---|
| **Tariff (goal 2)** | Owning an EV unlocks EV tariffs (e.g. Octopus Intelligent Go / Go-type: ~6 h of cheap overnight power). The **house battery charges in the same window**, so the house runs on cheap power all day |
| **Emergency power (goal 1)** | A car with **V2L** (vehicle-to-load socket, ~2–3.6 kW) holds 40–60 kWh (EV) or 10–20 kWh (PHEV): fridge + freezer for **days to weeks**. Plug appliances straight into the car's V2L socket/adapter, never backfeed the house |
| **Solar** | Smart charger can soak up surplus (minimum ~1.4 kW single-phase); priority order needed: house battery → car → van |
| **Supply capacity** | 7 kW charger + battery charging + house load: main fuse is **100 A** ✅: worst case EV 32 A + battery ~10–15 A + cooker/shower/kettle still fits, but enable the charger's **load management** (CT on the incoming tails); DNO notification for the charger |
| **House battery** | Must **not discharge into the car** while it charges (set a hold/charge-only mode during car charging; CT/meter placement matters) |
| **Battery size** | Could stay at 10 kWh; V2L makes outage backup much stronger anyway |

**What to look for in the car**
- [ ] **V2L** at minimum (many small EVs have it: check the exact model/trim and the adapter is included)
- [ ] **V2H/V2G capable** (bidirectional) as a bonus for later; needs a special charger and installer, still niche in the UK
- [ ] Supported by **smart tariffs** (e.g. Intelligent Octopus) and by **Home Assistant** (car integration for battery %)
- [ ] EV: ~40–60 kWh is plenty for local use. PHEV: smaller battery, less backup, but no range worries

**Charger**
- [ ] 7 kW smart charger with **solar diversion** and a **local / Home Assistant integration** (e.g. myenergi zappi is known for both); confirm it works with the chosen tariff
- [ ] Mount on the **driveway side**, sharing the cable route with the van's outdoor hook-up socket (5.1)
- [ ] Earthing for outdoor EV charging (PME): the charger's built-in protection or an earth rod, as the installer decides

**Install order:** do the **EV charger and the battery in one visit** if possible (one DNO notification, one cable route, one set of load checks).

---

## 6. Home Assistant: one brain for house + van

| Option | How | Notes |
|---|---|---|
| **A. One HA at home** ⭐ | House Pi/mini-PC runs HA. Van ESP32 reports to it via home Wi-Fi when parked, and via **Tailscale** when away (van needs a small Tailscale node: van Pi or the 5G hub/router) | One dashboard. Van automations stop if the van loses signal, so keep frost/low-battery protection **on the ESP32 itself**. |
| B. HA in both, linked | Van keeps its own HA (camper plan); house HA pulls van entities with the *Remote Home Assistant* custom integration | Van works fully offline; house sees everything when connected. A bit more to maintain. |

💡 Start with **B** if the van Pi is already planned; otherwise **A**.

### Presence: "van is at home"
- Van ESP32 or Pi appears on the home Wi-Fi → `binary_sensor.van_at_home`
- Or GPS from the head unit / phone, or the hook-up contactor drawing current
- Give the van a known Wi-Fi network: add your home SSID to the van ESP32/Pi so it switches over automatically when parked.

### Integrations to add (house)
- Inverter: Victron (Modbus/MQTT), GivTCP, Solar Assistant, etc.
- Energy dashboard: grid import/export, solar, battery, van charging as an individual device
- **Octopus Energy** (or your supplier) for tariff prices
- **Tuya Local** for the Eightree plugs (section 7)
- Smart contactor for the van hook-up
- Weather/solar forecast (**Forecast.Solar** or **Solcast**) for "tomorrow will be sunny, don't grid-charge tonight"

---

## 7. Smart plugs (Eightree / Tuya)

| Step | Notes |
|---|---|
| Pair | Smart Life app, **2.4 GHz** Wi-Fi (temporary 2.4-only SSID if pairing fails) |
| Network | Put on a **guest / IoT** Wi-Fi network if the router supports it |
| Home Assistant | Get local keys (Tuya IoT developer account or `tinytuya`) → **Tuya Local** integration → works without internet |
| Lock down | Once local control works, optionally block the plugs' internet access at the router |
| Re-flash? | 5 GHz model likely Realtek (e.g. RTL8720CF) → needs opening + serial flashing. **Not worth it** for now; mains device. |

### Good uses with solar
- Measure appliance use (washing machine, dehumidifier, freezer) → feeds sizing in section 3
- Run flexible loads on solar surplus: dehumidifier, towel rail, small heater with a thermostat of its own, battery tool chargers
- **Not** for: high continuous loads near 13A, anything unsafe to switch on unattended, the van hook-up

---

## 8. Automation ideas

| Trigger | Action |
|---|---|
| Solar surplus > 1.5 kW for 10 min | Van contactor on; then Eightree flexible loads |
| House battery < 30% after 18:00 | Van contactor off; flexible loads off |
| Cheap tariff slot | Charge house battery to forecast target; charge van if trip tomorrow |
| Solar forecast high tomorrow | Don't grid-charge house battery overnight |
| Trip planned (calendar / toggle) | Van to 100%, Truma pre-heat (electric if D 6 E) 1 h before leaving |
| Van leaves home | Contactor off; notify van battery % |
| Van arrives home | Contactor on if conditions allow; notify |
| Power cut (grid lost) | Notify; confirm fridge/freezer/boiler on backup; shed non-essential loads; van contactor off |
| Storm / weather warning | Raise battery backup reserve (e.g. to 60–80%); charge to full on off-peak |
| Off-peak window starts | Charge battery to target (forecast-dependent); never below backup reserve |
| Battery reaches reserve during an outage | Notify; consider van as extra supply (5.3) |
| Frost (van parked) | Van frost protection, using hook-up power if available |

---

## 9. Network & security

- Both home and van are behind **CGNAT**: no port forwarding, which is good for security. Use **Tailscale** for remote access to both.
- Separate **IoT network** for plugs, inverter and van devices where the router allows it.
- Inverter/battery: disable remote vendor access you don't need; keep firmware updated; keep a local control path.
- Unique passwords + 2FA on Smart Life, inverter cloud, VRM, Octopus, Home Assistant.
- Keep the Smart Life diagnostic logs private (they include your account email).

---

## 10. Build order

1. **Measure**
   - [ ] Pair Eightree plugs (2.4 GHz), Tuya Local into HA; log appliance use
   - [ ] **Fridge + freezer on Eightree plugs for a week**; boiler wattage from rating plate (section 0.1)
   - [ ] Get smart-meter half-hourly data; fill in sizing table
2. **Van basics** (camper plan sections 4–6)
   - [ ] ESP32 Victron + Truma → HA; van presence on home Wi-Fi
3. **Hook-up point**
   - [ ] Electrician: outdoor 16A socket, own RCBO, smart contactor
   - [ ] HA: van charging on/off from a simple rule
4. **Solar + battery + backup (one install)**
   - [ ] Decide system: EcoFlow STREAM 5000 bundle (3.2) vs route A/B
   - [ ] 2–3 quotes; confirm local HA control, battery location, G98/G99, **grid-charge rate**
   - [ ] **Re-feed the existing fridge/freezer/CH circuit** from the backup/EPS output, installed at the same time (section 0.1)
   - [ ] Test: switch off the main supply → fridge, freezer and boiler keep running
5. **Tariff & smart energy**
   - [ ] Switch to an off-peak / battery tariff (section 0.2)
   - [ ] Set backup reserve; solar forecast; automation set (section 8)
6. **Optional extras**
   - [ ] Router / lighting on essential circuit; van as extra backup (5.3)

---

## 11. Open questions

- [ ] Roof orientation, shading, usable area
- [ ] Battery location (garage / outside wall?)
- [ ] Current annual and overnight kWh use; supplier and tariff; smart meter?
- [ ] Consumer unit age, spare ways, earthing type
- [ ] Route A (Victron ESS) or B (mainstream hybrid)?
- [ ] Van: battery kWh, charger/inverter model, hook-up inlet rating
- [ ] Truma: Combi D 6 or **D 6 E**?
- [ ] Distance from consumer unit to van parking spot
- [x] Backup power: **fridge, freezer, boiler/CH pump** (rest optional)
- [ ] Does the chosen system have hardwired backup/EPS, surge rating, solar charging during outage?
- [ ] Battery grid-charge rate (kW) for overnight tariff
- [ ] Boiler type and wattage; which tariffs am I eligible for?
- [ ] One HA (house) or two linked (house + van)?
- [x] Main fuse: **100 A**
- [ ] Which EV/PHEV? V2L?
