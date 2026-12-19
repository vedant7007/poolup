BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "driver_profile" (
    "id" bigserial PRIMARY KEY,
    "riderId" bigint NOT NULL,
    "vehicleMake" text,
    "vehicleModel" text,
    "vehicleColour" text,
    "plateNumber" text,
    "licenceVerified" boolean NOT NULL DEFAULT false,
    "phoneVerified" boolean NOT NULL DEFAULT true,
    "ratingSum" double precision NOT NULL DEFAULT 0,
    "ratingCount" bigint NOT NULL DEFAULT 0,
    "safetyScore" bigint NOT NULL DEFAULT 90,
    "maxSpeedKmh" double precision NOT NULL DEFAULT 0,
    "overspeedEvents" bigint NOT NULL DEFAULT 0,
    "drivingNowUntil" timestamp without time zone
);

-- Indexes
CREATE UNIQUE INDEX "driver_profile_rider_idx" ON "driver_profile" USING btree ("riderId");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "emergency_contact" (
    "id" bigserial PRIMARY KEY,
    "riderId" bigint NOT NULL,
    "name" text NOT NULL,
    "phone" text NOT NULL,
    "relation" text
);

-- Indexes
CREATE INDEX "emergency_contact_rider_idx" ON "emergency_contact" USING btree ("riderId");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "live_request" (
    "id" bigserial PRIMARY KEY,
    "riderId" bigint NOT NULL,
    "fromLabel" text NOT NULL,
    "fromLat" double precision NOT NULL,
    "fromLng" double precision NOT NULL,
    "toLabel" text NOT NULL,
    "toLat" double precision NOT NULL,
    "toLng" double precision NOT NULL,
    "status" text NOT NULL,
    "createdAt" timestamp without time zone NOT NULL,
    "expiresAt" timestamp without time zone NOT NULL,
    "driverId" bigint,
    "driverPlanId" bigint,
    "acceptedAt" timestamp without time zone,
    "etaMinutes" bigint,
    "estShare" double precision NOT NULL DEFAULT 0,
    "shareToken" text
);

-- Indexes
CREATE INDEX "live_request_status_idx" ON "live_request" USING btree ("status");
CREATE INDEX "live_request_rider_idx" ON "live_request" USING btree ("riderId");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "sos_event" (
    "id" bigserial PRIMARY KEY,
    "tripKey" text NOT NULL,
    "riderId" bigint NOT NULL,
    "lat" double precision NOT NULL,
    "lng" double precision NOT NULL,
    "createdAt" timestamp without time zone NOT NULL,
    "resolved" boolean NOT NULL DEFAULT false
);

-- Indexes
CREATE INDEX "sos_event_trip_idx" ON "sos_event" USING btree ("tripKey");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "trip_safety" (
    "id" bigserial PRIMARY KEY,
    "tripKey" text NOT NULL,
    "driverId" bigint NOT NULL,
    "lastLat" double precision,
    "lastLng" double precision,
    "lastSpeedKmh" double precision NOT NULL DEFAULT 0,
    "lastAt" timestamp without time zone,
    "maxSpeedKmh" double precision NOT NULL DEFAULT 0,
    "overspeedSince" timestamp without time zone,
    "overspeedActive" boolean NOT NULL DEFAULT false,
    "overspeedEvents" bigint NOT NULL DEFAULT 0,
    "flagged" boolean NOT NULL DEFAULT false,
    "sosCount" bigint NOT NULL DEFAULT 0,
    "ended" boolean NOT NULL DEFAULT false
);

-- Indexes
CREATE UNIQUE INDEX "trip_safety_key_idx" ON "trip_safety" USING btree ("tripKey");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "trip_share" (
    "id" bigserial PRIMARY KEY,
    "token" text NOT NULL,
    "tripKey" text NOT NULL,
    "riderId" bigint NOT NULL,
    "createdAt" timestamp without time zone NOT NULL,
    "active" boolean NOT NULL DEFAULT true
);

-- Indexes
CREATE UNIQUE INDEX "trip_share_token_idx" ON "trip_share" USING btree ("token");


--
-- MIGRATION VERSION FOR poolup
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('poolup', '20261219125946679-live-safety', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261219125946679-live-safety', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20261016112037532', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112037532', "timestamp" = now();


COMMIT;
