-- SFS SmartFeed — SQLite schema
-- Run once on a fresh installation to initialise the database.
-- Usage: sqlite3 $SFS_DB_PATH < schema.sql

CREATE TABLE IF NOT EXISTS measurements (
    id                  INTEGER PRIMARY KEY AUTOINCREMENT,
    reading_type        TEXT,
    barn_id             TEXT,
    timestamp           TEXT,
    synced_to_cloud     INTEGER DEFAULT 0,

    -- Feed level fields
    value               REAL,
    unit                TEXT,
    sample_count        INTEGER,
    feeding_location_id TEXT,

    -- Climate fields
    temperature         REAL,
    temp_unit           TEXT,
    temp_sample_count   INTEGER,
    humidity            REAL,
    hum_unit            TEXT,
    hum_sample_count    INTEGER,
    thi                 REAL,

    created_at          DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_measurements_barn_type_ts
    ON measurements (barn_id, reading_type, timestamp);

CREATE INDEX IF NOT EXISTS idx_measurements_synced
    ON measurements (synced_to_cloud);
