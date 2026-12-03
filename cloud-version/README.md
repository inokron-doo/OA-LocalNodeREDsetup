# SFS SmartFeed — Cloud version (forwarder)

`flows.json` in this folder is the on-farm software of the **cloud version** of the SFS: a small device
(Raspberry Pi Zero W) that reads the concentrator, computes the 5-minute values and sends each one to the
cloud as soon as it is ready. Alarms, forecasts and the dashboard run in the cloud
([OA-Cloud-Deploy](https://github.com/inokron-doo/OA-Cloud-Deploy)).

The main `flows.json` one folder up is the **mixed version** for a Raspberry Pi 4 with a GSM modem.

## Cloud version against mixed version

| | Cloud version (this folder) | Mixed version (`../flows.json`) |
|---|---|---|
| Device | Raspberry Pi Zero W | Raspberry Pi 4 + USB GSM modem |
| Serial input, parsing, 5-min averaging, feed level, THI | yes | yes |
| Sending to Azure IoT Hub | each value right away, one message per value | 30-min batches |
| Local store (SQLite), re-sending after an outage | no: values measured while offline are lost | yes |
| Local dashboard | no | yes |
| Alarms | in the cloud (application, e-mail) | on the device (SMS, also offline) and in the cloud |
| Feed-out forecast | in the cloud | on the device and in the cloud |
| Sensor mapping | `sensor_lookup.json` file | dashboard page |

Sensors, concentrator and cloud are the same for both, so a farm can switch by exchanging the device.

## Install on a Raspberry Pi Zero W

1. Install Node.js and Node-RED with the official installer, as in [`../INSTALL.md`](../INSTALL.md) section 2.
2. In the Node-RED user directory (`~/.node-red`) install the two nodes this flow uses:
   ```bash
   npm install node-red-node-serialport@2.0.3 node-red-contrib-azure-iot-device@0.2.6
   ```
   (Same versions as in `../package.json`.)
3. Set the environment variables (same names as the mixed version, see `../INSTALL.md` section 4):

   | Variable | Meaning |
   |---|---|
   | `SFS_SERIAL_PORT` | serial port of the concentrator, e.g. `/dev/ttyUSB0` |
   | `SFS_IOT_HUB_HOST` | Azure IoT Hub host name |
   | `SFS_IOT_DEVICE_ID` | device ID in the IoT Hub |
   | `SFS_IOT_SAS_KEY` | device key |
   | `SFS_DATA_DIR` | folder with `sensor_lookup.json` |

4. Create `$SFS_DATA_DIR/sensor_lookup.json`, one entry per sensor ID:
   ```json
   {
     "1": { "barn_id": "barn_0", "feeding_location_id": "feeding_0",
            "distance_sensor_full_mm": 1800, "distance_sensor_empty_mm": 2200, "enabled": true },
     "9": { "barn_id": "barn_0", "enabled": true }
   }
   ```
   A sensor without `feeding_location_id` is a climate sensor.
5. Import `flows.json` in the Node-RED editor and deploy. The flow loads the mapping at start; after
   editing the file, restart Node-RED.

## Message format

Each message carries one reading in the same body format as the mixed version's batches
(`deviceId`, `batchId`, `generatedAt`, `measurementCount: 1`, `readings: [ … ]`), so the cloud ingest
(`OA-Cloud-Backend/scripts/iot_ingest.py`) needs no change.

## Tested

Bench test on a development machine with simulated concentrator lines (incl. a negative temperature)
and a capture in place of the IoT Hub; the flush interval was shortened for the test. Result: one
message per 5-min value, all messages accepted by the cloud ingest parser. Node-RED memory on the
development machine: about 150 MB for this flow against about 360 MB for the mixed flow. Not yet run on
a Pi Zero W connected to a farm.

## Signal processing

As in the mixed version, the distance-to-feed-level transform and the buffer averaging are open stub
implementations (linear mapping, simple mean). See `../README.md`.
