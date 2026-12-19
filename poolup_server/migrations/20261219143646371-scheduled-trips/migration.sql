BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "trip_request" (
    "id" bigserial PRIMARY KEY,
    "requesterId" bigint NOT NULL,
    "requesterPlanId" bigint NOT NULL,
    "ownerId" bigint NOT NULL,
    "ownerPlanId" bigint NOT NULL,
    "status" text NOT NULL,
    "createdAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "trip_request_owner_plan_idx" ON "trip_request" USING btree ("ownerPlanId");
CREATE INDEX "trip_request_requester_plan_idx" ON "trip_request" USING btree ("requesterPlanId");


--
-- MIGRATION VERSION FOR poolup
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('poolup', '20261219143646371-scheduled-trips', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261219143646371-scheduled-trips', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20261016112037532', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112037532', "timestamp" = now();


COMMIT;
