BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "assistant_message" (
    "id" bigserial PRIMARY KEY,
    "riderId" bigint NOT NULL,
    "channel" text NOT NULL,
    "role" text NOT NULL,
    "text" text NOT NULL,
    "createdAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "assistant_message_rider_idx" ON "assistant_message" USING btree ("riderId", "channel", "createdAt");


--
-- MIGRATION VERSION FOR poolup
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('poolup', '20261220010510527-assistant', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261220010510527-assistant', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20261016112037532', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112037532', "timestamp" = now();


COMMIT;
