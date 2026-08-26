# Tripper-Like Navigation System — Software Spec

## What We're Building

A Royal Enfield Tripper-inspired turn-by-turn navigation system split across three software layers:

1. **Phone app** — fetches route from Google Maps, parses turn instructions, streams them over BLE
2. **ESP32 firmware** — receives BLE packets, renders navigation UI on a small OLED/TFT display
3. **Companion display UI** — mirrors exactly what's on the hardware display, rendered in the phone app in real time

---

## Layer 1 — ESP32 Firmware

**Language:** Arduino C (or MicroPython — TBD)  
**Hardware target:** XIAO ESP32C3 + 1.3" OLED or 1.8" TFT (SPI)

### Responsibilities
- Run a BLE GATT server exposing one writable characteristic
- On packet received: parse the instruction and update the display
- Render on display:
  - Large turn arrow (left / right / straight / u-turn)
  - Distance to next turn (e.g. "350 m" or "1.2 km")
  - Street name (truncated if needed)
  - Current speed (e.g. "45 km/h") and current time in a smaller font

### BLE Packet Format
Simple pipe-delimited string:

```
<direction>|<distance>|<street_name>|<speed>|<time>
```

Example: `L|350m|MG Road|45|14:30` or `R|1.2km|Anna Salai|60|14:35`

Direction codes: `L` = left, `R` = right, `S` = straight, `U` = U-turn, `A` = arrive, `O1`, `O2` etc. = Roundabout exits

---

## Layer 2 — Phone App

**Framework:**  Flutter
**Platform:** Android

### Responsibilities
- Connect to ESP32 over BLE (scan, pair, maintain connection)
- Accept a destination from the user, with support for quick "Favorite" destinations
- Call **Google Maps Directions API** to get turn-by-turn route
- Track current GPS position (including background location tracking) and determine the active step
- Handle off-route detection and automatic re-routing
- On step change/distance update: send BLE packet to ESP32
- Show a **companion display** in the app UI (see Layer 3)
- Dev Tool: Mock Location Simulator to test route parsing without moving

### Google Maps Integration
- API used: **Directions API** (REST)
- Free tier: $200/month credit (~40,000 requests/month) — sufficient for personal use
- Parse `legs[].steps[]` from the response
- Extract: `html_instructions`, `distance.text`, `maneuver` field for direction
- Map `maneuver` values to direction codes (e.g. `turn-left` → `L`)

### BLE Client
- Library: `flutter_blue_plus` (Flutter)
- Scan for device named `TRIPPER_NAV` (ESP32 advertises this name)
- Connect and write to the navigation characteristic UUID on step change and speed/time updates
- Handle reconnection on disconnect
- Heartbeat mechanism: Send a small packet periodically to ensure connection is alive

---

## Layer 3 — Companion Display (in-app mirror)

**What it is:** A UI component inside the phone app that renders exactly what the hardware OLED/TFT is showing — same turn arrow, same distance, same street name.

### Why
- Useful when the hardware isn't connected yet (development/testing)
- Acts as a preview so the rider can glance at the phone if needed
- Makes it easy to demo the project without physical hardware

### Design
- Mimics the OLED aesthetic: dark background, large white turn arrow icon, bold distance text, smaller street name below
- Updates in sync with every BLE packet sent (including speed and time)
- Should look like a small physical display panel — rounded border, dark bg, monospace or bold sans font, with an AMOLED true-black mode option
- Size: roughly 200×200px card, centered or docked at top of the navigation screen

---

## Build Order (Software Phases)

### Phase 1 — ESP32 display rendering
- Hardcode a fake instruction (`L|350m|MG Road`)
- Render turn arrow + distance + street on OLED
- No BLE yet — just validate display output

### Phase 2 — BLE on ESP32
- Add GATT server with one writable characteristic
- Test with **nRF Connect** app (manually send packets)
- Confirm display updates on packet write

### Phase 3 — Phone app BLE client
- Build minimal RN/Flutter app
- Scan, connect, send hardcoded packets
- Confirm full pipe: phone → ESP32 → display
- Build companion display component (mirrors sent packet)

### Phase 4 — Google Maps integration
- Add destination input + Directions API call
- Parse steps and maneuver codes
- Feed live instructions into BLE sender + companion display
- Add GPS tracking to advance steps automatically

---

## Open Decisions

| Decision | Options | Status |
|---|---|---|
| Phone framework | React Native / Flutter | TBD |
| ESP32 language | Arduino C / MicroPython | TBD |
| Maps fallback | Google Maps / Mapbox | Google Maps preferred |
| Display type | 1.3" OLED / 1.8" TFT | TBD (hardware pending) |

---

## Out of Scope (for now)

- Custom PCB design (hardware phase, later)
- Offline maps
- iOS support
- Multi-waypoint routing