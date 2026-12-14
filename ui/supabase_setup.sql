-- Run once in the Supabase SQL editor. Safe to re-run.
-- DS18B20 temperature string readings for the dashboard's Temp Profile view; columns mirror sensor_data.db.
-- Like measurements and weather, packet_id is unique: every base station uploads what it hears and
-- receiver.py upserts on packet_id, so a packet heard by several receivers is stored once.
create table if not exists public.temp_string (
    id bigint generated always as identity primary key,
    timestamp timestamptz not null,
    node_id bigint not null,
    seq integer,
    simulated boolean not null default false,
    probes integer,
    valid integer,
    latitude double precision,
    longitude double precision,
    packet_id bigint,
    received_at timestamptz,
    rx_snr real,
    rx_rssi integer,
    hops integer,
    relay_node bigint,
    gateway_id bigint,
    t1 real, t2 real, t3 real, t4 real, t5 real, t6 real, t7 real,
    t8 real, t9 real, t10 real, t11 real, t12 real, t13 real, t14 real
);

create unique index if not exists temp_string_packet on public.temp_string (packet_id);
create index if not exists temp_string_timestamp on public.temp_string (timestamp desc);

-- The dashboard reads with the publishable key; only the receiver's secret key can write.
alter table public.temp_string enable row level security;
drop policy if exists "dashboard reads temp_string" on public.temp_string;
create policy "dashboard reads temp_string" on public.temp_string for select to anon, authenticated using (true);

--SONDE QUERY

CREATE TABLE IF NOT EXISTS public.measurements (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    timestamp TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    node_id BIGINT NOT NULL,
    seq INTEGER,
    simulated BOOLEAN NOT NULL DEFAULT FALSE,

    water_temp DOUBLE PRECISION,
    ph DOUBLE PRECISION,
    conductivity DOUBLE PRECISION,
    dissolved_oxygen DOUBLE PRECISION,
    turbidity DOUBLE PRECISION,
    orp DOUBLE PRECISION,
    chlorophyll DOUBLE PRECISION,
    bga DOUBLE PRECISION,

    latitude DOUBLE PRECISION,
    longitude DOUBLE PRECISION,
    sonde_status INTEGER,
    error TEXT,

    packet_id BIGINT,
    received_at TIMESTAMPTZ,
    rx_snr REAL,
    rx_rssi INTEGER,
    hops INTEGER,
    relay_node BIGINT,
    gateway_id BIGINT
);

CREATE UNIQUE INDEX IF NOT EXISTS measurements_packet
ON public.measurements (packet_id);

CREATE INDEX IF NOT EXISTS measurements_timestamp_idx
ON public.measurements (timestamp DESC);

CREATE INDEX IF NOT EXISTS measurements_node_idx
ON public.measurements (node_id);

ALTER TABLE public.measurements ENABLE ROW LEVEL SECURITY;

GRANT SELECT ON public.measurements TO anon, authenticated;

DROP POLICY IF EXISTS "dashboard reads measurements"
ON public.measurements;

CREATE POLICY "dashboard reads measurements"
ON public.measurements
FOR SELECT TO anon, authenticated
USING (true);

WEATHER STATION QUERY

CREATE TABLE IF NOT EXISTS public.weather (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    timestamp TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    node_id BIGINT NOT NULL,
    seq INTEGER,
    simulated BOOLEAN NOT NULL DEFAULT FALSE,

    wind_speed DOUBLE PRECISION,
    wind_dir DOUBLE PRECISION,
    air_temp DOUBLE PRECISION,
    humidity DOUBLE PRECISION,
    pressure DOUBLE PRECISION,
    lux DOUBLE PRECISION,
    rain DOUBLE PRECISION,

    latitude DOUBLE PRECISION,
    longitude DOUBLE PRECISION,

    packet_id BIGINT,
    received_at TIMESTAMPTZ,
    rx_snr REAL,
    rx_rssi INTEGER,
    hops INTEGER,
    relay_node BIGINT,
    gateway_id BIGINT
);

CREATE UNIQUE INDEX IF NOT EXISTS weather_packet
ON public.weather (packet_id);

CREATE INDEX IF NOT EXISTS weather_timestamp
ON public.weather (timestamp DESC);

CREATE INDEX IF NOT EXISTS weather_node
ON public.weather (node_id);

ALTER TABLE public.weather ENABLE ROW LEVEL SECURITY;

GRANT SELECT ON public.weather TO anon, authenticated;

DROP POLICY IF EXISTS "dashboard reads weather"
ON public.weather;

CREATE POLICY "dashboard reads weather"
ON public.weather
FOR SELECT TO anon, authenticated
USING (true);
