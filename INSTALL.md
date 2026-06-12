# SFS SmartFeed — Installation Guide

This guide covers deploying the SmartFeed edge software on a Raspberry Pi. Follow each section in order.

---

## 1. Prerequisites

- Raspberry Pi 4B running Raspberry Pi OS Bookworm (64-bit recommended)
- Internet connection during setup
- LoRa concentrator connected via USB-to-TTL adapter
- GSM modem connected (optional — required for SMS alerts)

---

## 2. Install Node.js and Node-RED

Use the official Node-RED installer script. This handles Node.js, Node-RED, and the systemd service in one step:

```bash
bash <(curl -sL https://raw.githubusercontent.com/node-red/linux-installers/master/deb/update-nodered)
```

When prompted, answer yes to install the Pi-specific nodes and to set up the systemd service.

Verify:
```bash
node-red-start
node-red --version
```

Run Node-RED once to initialise the user directory (`~/.node-red`), then stop it:
```bash
node-red-start
# Wait for: Server now running at http://127.0.0.1:1880/
node-red-stop
```

---

## 3. Install required Node-RED packages

Copy `package.json` from this repository into the Node-RED user directory, then install:

```bash
cp /path/to/sfs-smartfeed-edge/package.json ~/.node-red/
cd ~/.node-red
npm install
```

Replace `/path/to/sfs-smartfeed-edge` with wherever you cloned the repository. If package versions need updating in the future, edit `package.json` and re-run `npm install`.

---

## 4. Configure environment variables

```bash
cp .env.template ~/.node-red/.env
nano ~/.node-red/.env
```

Fill in every value. Required fields:
- `SFS_CLOUD_API_URL`, `SFS_CLOUD_API_USERNAME`, `SFS_CLOUD_API_PASSWORD`
- `SFS_IOT_HUB_HOST`, `SFS_IOT_DEVICE_ID`, `SFS_IOT_SAS_KEY`
- `SFS_DB_PATH` — must be a writable path; create the directory if needed
- `SFS_DATA_DIR` — directory for CSV data files
- `SFS_THRESHOLD_FILE` — full path for the thresholds JSON file
- `SFS_SERIAL_PORT` — see Section 6

```bash
chmod 600 ~/.node-red/.env
```

### Inject env vars into Node-RED service

**Raspberry Pi / systemd:**
```bash
sudo systemctl edit nodered
```
Add:
```ini
[Service]
EnvironmentFile=/home/inokron/.node-red/.env
```
```bash
sudo systemctl daemon-reload
```

---

## 5. Identify serial ports

Plug in the USB-to-TTL adapter for the LoRa concentrator:
```bash
ls /dev/serial/by-id/
```
Copy the full path (e.g. `usb-1a86_USB_Serial-if00-port0`) and set `SFS_SERIAL_PORT` in `.env`.

If using a GSM modem, plug it in and repeat — set `SFS_GSM_SERIAL_PORT`.

---

## 6. Create required directories

The SQLite node creates the database file automatically but will fail if the parent directory does not exist. Create all required directories before starting Node-RED:

```bash
# Create the database directory (must match SFS_DB_PATH in .env)
mkdir -p $(dirname $SFS_DB_PATH)

# Create the data directory (must match SFS_DATA_DIR in .env)
mkdir -p $SFS_DATA_DIR
```

If the env vars are not yet active in your shell, substitute the paths directly, e.g.:
```bash
mkdir -p ~/sensor_network
```

---

## 7. Initialise the database

```bash
sqlite3 $SFS_DB_PATH < /path/to/sfs-smartfeed-edge/schema.sql
```

Replace `/path/to/sfs-smartfeed-edge` with wherever you cloned the repository. This creates the `measurements` table and indexes. The command is safe to re-run — all statements use `IF NOT EXISTS`.

Verify:
```bash
sqlite3 $SFS_DB_PATH ".tables"
# should print: measurements
```

---

## 8. Import the flows

1. Start Node-RED: `node-red-start`
2. Open the editor: `http://localhost:1880`
3. Menu (☰) → Import → select `flows.json` from this repository
4. Click **Import**, then **Deploy**

---

## 9. Configure the SQLite database node

After import, the SQLite config node needs to be confirmed:

1. Open any sqlite node in the editor (e.g. "Store to DB" in Data ingestion)
2. Click the pencil icon next to the database field
3. Confirm the path shows `$(SFS_DB_PATH)` — if it shows a literal path, replace it
4. Click **Update** → **Done** → **Deploy**

Node-RED will create the database file automatically on first write.

---

## 10. Configure the Azure IoT Hub node

The Azure IoT Device node stores its credentials separately from the env system:

1. Open the `azureiotdevice` node in Data Forwarding
2. Enter the IoT Hub hostname, device ID, and SAS key manually
3. Click **Done** → **Deploy**

---

## 11. Set up logrotate

Create `/etc/logrotate.d/inokron`:
```
/home/inokron/raw_data.csv {
    weekly
    rotate 4
    compress
    missingok
    notifempty
    copytruncate
}
```

---

## 12. Enable Node-RED on boot

```bash
sudo systemctl enable nodered
sudo systemctl start nodered
```

---

## 13. Verify the installation

Open the dashboard at `http://<device-ip>:1880/dashboard` and check:
- **Barn Monitor** page loads without errors
- **Sensor Configuration** page shows the sensor table
- **Alert Configuration** page loads

In the Node-RED editor, check:
- No red error indicators on nodes
- Debug panel shows flush cycle messages every 5 minutes once serial data is flowing

---

## 14. SMS alerts (when GSM modem is available)

Once the modem is physically connected and `SFS_GSM_SERIAL_PORT` is set:

1. Open the `serial request` node in Alert Transport and assign the GSM serial port config
2. Enable the queue processor inject node (currently disabled)
3. Deploy

Test by triggering the "Test alert transport" inject node in Alert Detection.
