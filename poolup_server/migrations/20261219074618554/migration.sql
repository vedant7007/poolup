BEGIN;

--
-- ACTION ALTER TABLE
--
ALTER TABLE "rider" ADD COLUMN "verifiedOnly" boolean NOT NULL DEFAULT false;

--
-- MIGRATION VERSION FOR poolup
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('poolup', '20261219074618554', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261219074618554', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20261016112037532', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112037532', "timestamp" = now();


COMMIT;
