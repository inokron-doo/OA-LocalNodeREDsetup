# SFS SmartFeed — Edge Processing Software

Edge software for the SmartFeed Feed Monitoring Platform, developed by [Inokron d.o.o.](https://inokron.com) as part of the [OpenAgri](https://openagri.eu) project (SIP 13 grant).

The platform monitors feed levels in livestock troughs using laser time-of-flight (ToF) distance sensors and delivers analytics, alerts, and feed consumption data to a cloud dashboard.

---

## Overview

The edge device (Raspberry Pi 4B) runs Node-RED and handles:

- **Data ingestion** — parsing and validation of serial sensor data from the LoRa concentrator
- **Signal processing** — buffering, outlier rejection, and feed level transformation
- **Local storage** — SQLite database with 30-day retention and CSV archival
- **Cloud forwarding** — batch upload to Azure IoT Hub with offline resilience
- **Local dashboard** — real-time feed level and climate monitoring via browser
- **Alert detection** — THI-based heat stress and low feed level alerts
- **Alert transport** — SMS delivery via GSM modem

```
Sensor nodes (LoRa)
      │
LoRa concentrator (serial)
      │
Raspberry Pi 4B — Node-RED
      ├── SQLite (local storage)
      ├── Dashboard (local browser)
      ├── Azure IoT Hub (cloud sync)
      └── GSM modem (SMS alerts)
```

---

## Flows

| Flow | Responsibility |
|---|---|
| Data Ingestion | Serial parsing, out-of-bounds filtering, buffering, storage |
| UI | Local dashboard — current status, history charts, sensor configuration |
| Data Forwarding | Azure IoT Hub upload, data archival and retention |
| Alert Detection | THI heat stress and low feed level evaluation |
| Alert Transport | SMS delivery via GSM modem, dashboard alert log |

---

## Cloud version

The folder [`cloud-version/`](cloud-version/README.md) holds the on-farm software of the cloud version of the SFS: a forwarder for a Raspberry Pi Zero W that sends each 5-minute value straight to the cloud, with no local store, dashboard or SMS. Sensors, concentrator and cloud are shared with the mixed version described above.

---

## Signal processing

This repository contains stub implementations of the buffer averaging and feed level transform nodes. The stubs are functionally correct (simple mean, linear mapping) and produce valid output — replace them with your own outlier-rejection and volume-curve algorithms as needed.

The stub interfaces are documented in the function node comments.

---

## Requirements

- Node.js 18 or 20
- Node-RED 3.x
- Raspberry Pi 4B (production) or any Linux machine (development)

See [INSTALL.md](INSTALL.md) for full setup instructions.

---

## Configuration

All deployment-specific configuration is managed through environment variables. Copy `.env.template` to `.env` and fill in your values. See [INSTALL.md](INSTALL.md) for details.

---

## Hardware

| Component | Description |
|---|---|
| Raspberry Pi 4B | Edge processing device |
| LoRa concentrator node | Receives sensor packets, outputs ASCII serial |
| CH340 USB-to-TTL adapter | Serial bridge to concentrator |
| DFRobot laser ToF distance sensors | SEN0524 / SEN0647 / SEN0648 |
| Huawei E8372 GSM dongle | SMS alert delivery |

---

## License

GPL-3.0 — see [LICENSE](LICENSE). Derivative works must be released under the same licence with source code made available.

---

## OpenAgri

This work was carried out under the OpenAgri project, funded by the European Union. Grant agreement SIP 13.
