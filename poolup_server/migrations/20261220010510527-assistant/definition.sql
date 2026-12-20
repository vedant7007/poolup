BEGIN;

--
-- Class AssistantMessage as table assistant_message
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
-- Class Badge as table badge
--
CREATE TABLE "badge" (
    "id" bigserial PRIMARY KEY,
    "code" text NOT NULL,
    "title" text NOT NULL,
    "description" text NOT NULL,
    "icon" text NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "badge_code_idx" ON "badge" USING btree ("code");

--
-- Class CommutePlan as table commute_plan
--
CREATE TABLE "commute_plan" (
    "id" bigserial PRIMARY KEY,
    "riderId" bigint NOT NULL,
    "role" text NOT NULL,
    "type" text NOT NULL,
    "vehicle" text NOT NULL,
    "seats" bigint NOT NULL DEFAULT 1,
    "pickupLabel" text NOT NULL,
    "pickupLat" double precision NOT NULL,
    "pickupLng" double precision NOT NULL,
    "dropLabel" text NOT NULL,
    "dropLat" double precision NOT NULL,
    "dropLng" double precision NOT NULL,
    "departMinutes" bigint NOT NULL,
    "flexMinutes" bigint NOT NULL DEFAULT 30,
    "days" json NOT NULL,
    "oneTimeDate" timestamp without time zone,
    "distanceKm" double precision NOT NULL DEFAULT 0,
    "active" boolean NOT NULL DEFAULT true
);

-- Indexes
CREATE INDEX "plan_rider_idx" ON "commute_plan" USING btree ("riderId");

--
-- Class Crew as table crew
--
CREATE TABLE "crew" (
    "id" bigserial PRIMARY KEY,
    "name" text NOT NULL,
    "driverId" bigint NOT NULL,
    "planId" bigint NOT NULL,
    "memberIds" json NOT NULL,
    "streak" bigint NOT NULL DEFAULT 0,
    "bestStreak" bigint NOT NULL DEFAULT 0,
    "lastCompletedDate" timestamp without time zone,
    "active" boolean NOT NULL DEFAULT true
);

--
-- Class Dispute as table dispute
--
CREATE TABLE "dispute" (
    "id" bigserial PRIMARY KEY,
    "splitId" bigint NOT NULL,
    "raisedById" bigint NOT NULL,
    "reason" text NOT NULL,
    "note" text,
    "status" text NOT NULL,
    "resolution" text,
    "createdAt" timestamp without time zone NOT NULL
);

--
-- Class DriverProfile as table driver_profile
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
-- Class EmergencyContact as table emergency_contact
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
-- Class JoinRequest as table join_request
--
CREATE TABLE "join_request" (
    "id" bigserial PRIMARY KEY,
    "crewId" bigint NOT NULL,
    "riderId" bigint NOT NULL,
    "planId" bigint NOT NULL,
    "status" text NOT NULL,
    "createdAt" timestamp without time zone NOT NULL
);

--
-- Class LiveRequest as table live_request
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
-- Class Org as table org
--
CREATE TABLE "org" (
    "id" bigserial PRIMARY KEY,
    "name" text NOT NULL,
    "type" text NOT NULL,
    "emailDomain" text NOT NULL,
    "area" text NOT NULL
);

--
-- Class PointsEntry as table points_entry
--
CREATE TABLE "points_entry" (
    "id" bigserial PRIMARY KEY,
    "riderId" bigint NOT NULL,
    "delta" bigint NOT NULL,
    "reason" text NOT NULL,
    "createdAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "points_rider_idx" ON "points_entry" USING btree ("riderId");

--
-- Class Quest as table quest
--
CREATE TABLE "quest" (
    "id" bigserial PRIMARY KEY,
    "code" text NOT NULL,
    "title" text NOT NULL,
    "target" bigint NOT NULL,
    "rewardPoints" bigint NOT NULL
);

--
-- Class Redemption as table redemption
--
CREATE TABLE "redemption" (
    "id" bigserial PRIMARY KEY,
    "riderId" bigint NOT NULL,
    "rewardId" bigint NOT NULL,
    "code" text NOT NULL,
    "createdAt" timestamp without time zone NOT NULL
);

--
-- Class Reward as table reward
--
CREATE TABLE "reward" (
    "id" bigserial PRIMARY KEY,
    "title" text NOT NULL,
    "partner" text NOT NULL,
    "cost" bigint NOT NULL,
    "icon" text NOT NULL,
    "stock" bigint NOT NULL
);

--
-- Class Ride as table ride
--
CREATE TABLE "ride" (
    "id" bigserial PRIMARY KEY,
    "crewId" bigint NOT NULL,
    "date" timestamp without time zone NOT NULL,
    "status" text NOT NULL,
    "pin" text NOT NULL,
    "distanceKm" double precision NOT NULL,
    "tollCost" double precision NOT NULL DEFAULT 0,
    "detourKm" double precision NOT NULL DEFAULT 0,
    "petrolPrice" double precision NOT NULL DEFAULT 115.69,
    "totalCost" double precision NOT NULL DEFAULT 0,
    "perHead" double precision NOT NULL DEFAULT 0,
    "completedAt" timestamp without time zone
);

-- Indexes
CREATE UNIQUE INDEX "ride_crew_date_idx" ON "ride" USING btree ("crewId", "date");

--
-- Class RideMember as table ride_member
--
CREATE TABLE "ride_member" (
    "id" bigserial PRIMARY KEY,
    "rideId" bigint NOT NULL,
    "riderId" bigint NOT NULL,
    "status" text NOT NULL,
    "checkedInAt" timestamp without time zone,
    "confirmedVia" text
);

-- Indexes
CREATE UNIQUE INDEX "ride_member_idx" ON "ride_member" USING btree ("rideId", "riderId");

--
-- Class Rider as table rider
--
CREATE TABLE "rider" (
    "id" bigserial PRIMARY KEY,
    "name" text NOT NULL,
    "phone" text NOT NULL,
    "gender" text,
    "orgId" bigint,
    "orgVerified" boolean NOT NULL DEFAULT false,
    "vehicle" text NOT NULL,
    "mileageKmpl" double precision,
    "upiVpa" text,
    "homeLabel" text,
    "homeLat" double precision,
    "homeLng" double precision,
    "workLabel" text,
    "workLat" double precision,
    "workLng" double precision,
    "womenOnly" boolean NOT NULL DEFAULT false,
    "verifiedOnly" boolean NOT NULL DEFAULT false,
    "points" bigint NOT NULL DEFAULT 0,
    "lifetimePoints" bigint NOT NULL DEFAULT 0,
    "reliability" bigint NOT NULL DEFAULT 80,
    "currentStreak" bigint NOT NULL DEFAULT 0,
    "bestStreak" bigint NOT NULL DEFAULT 0,
    "lastRideDate" timestamp without time zone,
    "streakFreezes" bigint NOT NULL DEFAULT 0,
    "moneySaved" double precision NOT NULL DEFAULT 0,
    "co2SavedKg" double precision NOT NULL DEFAULT 0,
    "kmPooled" double precision NOT NULL DEFAULT 0,
    "ridesCompleted" bigint NOT NULL DEFAULT 0,
    "referralCode" text NOT NULL,
    "referredById" bigint,
    "isAmbassador" boolean NOT NULL DEFAULT false,
    "createdAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "rider_phone_idx" ON "rider" USING btree ("phone");
CREATE UNIQUE INDEX "rider_referral_idx" ON "rider" USING btree ("referralCode");

--
-- Class RiderBadge as table rider_badge
--
CREATE TABLE "rider_badge" (
    "id" bigserial PRIMARY KEY,
    "riderId" bigint NOT NULL,
    "badgeCode" text NOT NULL,
    "earnedAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "rider_badge_idx" ON "rider_badge" USING btree ("riderId", "badgeCode");

--
-- Class SosEvent as table sos_event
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
-- Class Split as table split
--
CREATE TABLE "split" (
    "id" bigserial PRIMARY KEY,
    "rideId" bigint NOT NULL,
    "payerId" bigint NOT NULL,
    "payeeId" bigint NOT NULL,
    "amount" double precision NOT NULL,
    "status" text NOT NULL,
    "upiLink" text NOT NULL,
    "paidAt" timestamp without time zone
);

--
-- Class TripRequest as table trip_request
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
-- Class TripSafety as table trip_safety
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
-- Class TripShare as table trip_share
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
-- Class CloudStorageEntry as table serverpod_cloud_storage
--
CREATE TABLE "serverpod_cloud_storage" (
    "id" bigserial PRIMARY KEY,
    "storageId" text NOT NULL,
    "path" text NOT NULL,
    "addedTime" timestamp without time zone NOT NULL,
    "expiration" timestamp without time zone,
    "byteData" bytea NOT NULL,
    "verified" boolean NOT NULL,
    "contentType" text,
    "cacheControl" text,
    "contentDisposition" text,
    "contentEncoding" text,
    "customMetadata" text
);

-- Indexes
CREATE UNIQUE INDEX "serverpod_cloud_storage_path_idx" ON "serverpod_cloud_storage" USING btree ("storageId", "path");
CREATE INDEX "serverpod_cloud_storage_expiration" ON "serverpod_cloud_storage" USING btree ("expiration");

--
-- Class CloudStorageDirectDownloadEntry as table serverpod_cloud_storage_direct_download
--
CREATE TABLE "serverpod_cloud_storage_direct_download" (
    "id" bigserial PRIMARY KEY,
    "storageId" text NOT NULL,
    "path" text NOT NULL,
    "expiration" timestamp without time zone NOT NULL,
    "authKey" text NOT NULL,
    "downloadFileName" text,
    "contentType" text
);

-- Indexes
CREATE UNIQUE INDEX "serverpod_cloud_storage_direct_download_auth_key" ON "serverpod_cloud_storage_direct_download" USING btree ("authKey");
CREATE INDEX "serverpod_cloud_storage_direct_download_expiration" ON "serverpod_cloud_storage_direct_download" USING btree ("expiration");

--
-- Class CloudStorageDirectUploadEntry as table serverpod_cloud_storage_direct_upload
--
CREATE TABLE "serverpod_cloud_storage_direct_upload" (
    "id" bigserial PRIMARY KEY,
    "storageId" text NOT NULL,
    "path" text NOT NULL,
    "expiration" timestamp without time zone NOT NULL,
    "authKey" text NOT NULL,
    "maxFileSize" bigint NOT NULL DEFAULT 10485760,
    "contentLength" bigint,
    "preventOverwrite" boolean NOT NULL DEFAULT false,
    "contentType" text,
    "cacheControl" text,
    "contentDisposition" text,
    "contentEncoding" text,
    "customMetadata" text
);

-- Indexes
CREATE UNIQUE INDEX "serverpod_cloud_storage_direct_upload_storage_path" ON "serverpod_cloud_storage_direct_upload" USING btree ("storageId", "path");

--
-- Class FutureCallEntry as table serverpod_future_call
--
CREATE TABLE "serverpod_future_call" (
    "id" bigserial PRIMARY KEY,
    "name" text NOT NULL,
    "time" timestamp without time zone NOT NULL,
    "serializedObject" text,
    "serverId" text NOT NULL,
    "identifier" text,
    "scheduling" json,
    "serializedRetryPolicy" text,
    "failedAttempts" bigint NOT NULL DEFAULT 0
);

-- Indexes
CREATE INDEX "serverpod_future_call_time_idx" ON "serverpod_future_call" USING btree ("time");
CREATE INDEX "serverpod_future_call_serverId_idx" ON "serverpod_future_call" USING btree ("serverId");
CREATE INDEX "serverpod_future_call_identifier_idx" ON "serverpod_future_call" USING btree ("identifier");

--
-- Class FutureCallClaimEntry as table serverpod_future_call_claim
--
CREATE TABLE "serverpod_future_call_claim" (
    "id" bigserial PRIMARY KEY,
    "futureCallId" bigint,
    "lastHeartbeatTime" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "future_call_unique_idx" ON "serverpod_future_call_claim" USING btree ("futureCallId");

--
-- Class ServerHealthConnectionInfo as table serverpod_health_connection_info
--
CREATE TABLE "serverpod_health_connection_info" (
    "id" bigserial PRIMARY KEY,
    "serverId" text NOT NULL,
    "timestamp" timestamp without time zone NOT NULL,
    "active" bigint NOT NULL,
    "closing" bigint NOT NULL,
    "idle" bigint NOT NULL,
    "granularity" bigint NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "serverpod_health_connection_info_timestamp_idx" ON "serverpod_health_connection_info" USING btree ("timestamp", "serverId", "granularity");

--
-- Class ServerHealthMetric as table serverpod_health_metric
--
CREATE TABLE "serverpod_health_metric" (
    "id" bigserial PRIMARY KEY,
    "name" text NOT NULL,
    "serverId" text NOT NULL,
    "timestamp" timestamp without time zone NOT NULL,
    "isHealthy" boolean NOT NULL,
    "value" double precision NOT NULL,
    "granularity" bigint NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "serverpod_health_metric_timestamp_idx" ON "serverpod_health_metric" USING btree ("timestamp", "serverId", "name", "granularity");

--
-- Class LogEntry as table serverpod_log
--
CREATE TABLE "serverpod_log" (
    "id" bigserial PRIMARY KEY,
    "sessionLogId" bigint NOT NULL,
    "messageId" bigint,
    "reference" text,
    "serverId" text NOT NULL,
    "time" timestamp without time zone NOT NULL,
    "logLevel" bigint NOT NULL,
    "message" text NOT NULL,
    "error" text,
    "stackTrace" text,
    "order" bigint NOT NULL
);

-- Indexes
CREATE INDEX "serverpod_log_sessionLogId_idx" ON "serverpod_log" USING btree ("sessionLogId", "order");

--
-- Class MessageLogEntry as table serverpod_message_log
--
CREATE TABLE "serverpod_message_log" (
    "id" bigserial PRIMARY KEY,
    "sessionLogId" bigint NOT NULL,
    "serverId" text NOT NULL,
    "messageId" bigint NOT NULL,
    "endpoint" text NOT NULL,
    "messageName" text NOT NULL,
    "duration" double precision NOT NULL,
    "error" text,
    "stackTrace" text,
    "slow" boolean NOT NULL,
    "order" bigint NOT NULL
);

-- Indexes
CREATE INDEX "serverpod_message_log_sessionLogId_idx" ON "serverpod_message_log" USING btree ("sessionLogId", "order");

--
-- Class MethodInfo as table serverpod_method
--
CREATE TABLE "serverpod_method" (
    "id" bigserial PRIMARY KEY,
    "endpoint" text NOT NULL,
    "method" text NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "serverpod_method_endpoint_method_idx" ON "serverpod_method" USING btree ("endpoint", "method");

--
-- Class DatabaseMigrationVersion as table serverpod_migrations
--
CREATE TABLE "serverpod_migrations" (
    "id" bigserial PRIMARY KEY,
    "module" text NOT NULL,
    "version" text NOT NULL,
    "timestamp" timestamp without time zone
);

-- Indexes
CREATE UNIQUE INDEX "serverpod_migrations_ids" ON "serverpod_migrations" USING btree ("module");

--
-- Class QueryLogEntry as table serverpod_query_log
--
CREATE TABLE "serverpod_query_log" (
    "id" bigserial PRIMARY KEY,
    "serverId" text NOT NULL,
    "sessionLogId" bigint NOT NULL,
    "messageId" bigint,
    "query" text NOT NULL,
    "duration" double precision NOT NULL,
    "numRows" bigint,
    "error" text,
    "stackTrace" text,
    "slow" boolean NOT NULL,
    "order" bigint NOT NULL
);

-- Indexes
CREATE INDEX "serverpod_query_log_sessionLogId_idx" ON "serverpod_query_log" USING btree ("sessionLogId", "order");

--
-- Class ReadWriteTestEntry as table serverpod_readwrite_test
--
CREATE TABLE "serverpod_readwrite_test" (
    "id" bigserial PRIMARY KEY,
    "number" bigint NOT NULL
);

--
-- Class RuntimeSettings as table serverpod_runtime_settings
--
CREATE TABLE "serverpod_runtime_settings" (
    "id" bigserial PRIMARY KEY,
    "logSettings" json NOT NULL,
    "logSettingsOverrides" json NOT NULL,
    "logServiceCalls" boolean NOT NULL,
    "logMalformedCalls" boolean NOT NULL
);

--
-- Class SessionLogEntry as table serverpod_session_log
--
CREATE TABLE "serverpod_session_log" (
    "id" bigserial PRIMARY KEY,
    "serverId" text NOT NULL,
    "time" timestamp without time zone NOT NULL,
    "module" text,
    "endpoint" text,
    "method" text,
    "duration" double precision,
    "numQueries" bigint,
    "slow" boolean,
    "error" text,
    "stackTrace" text,
    "authenticatedUserId" bigint,
    "userId" text,
    "isOpen" boolean,
    "touched" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "serverpod_session_log_serverid_idx" ON "serverpod_session_log" USING btree ("serverId");
CREATE INDEX "serverpod_session_log_time_idx" ON "serverpod_session_log" USING btree ("time");
CREATE INDEX "serverpod_session_log_touched_idx" ON "serverpod_session_log" USING btree ("touched");
CREATE INDEX "serverpod_session_log_isopen_idx" ON "serverpod_session_log" USING btree ("isOpen");

--
-- Foreign relations for "serverpod_future_call_claim" table
--
ALTER TABLE ONLY "serverpod_future_call_claim"
    ADD CONSTRAINT "serverpod_future_call_claim_fk_0"
    FOREIGN KEY("futureCallId")
    REFERENCES "serverpod_future_call"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- Foreign relations for "serverpod_log" table
--
ALTER TABLE ONLY "serverpod_log"
    ADD CONSTRAINT "serverpod_log_fk_0"
    FOREIGN KEY("sessionLogId")
    REFERENCES "serverpod_session_log"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- Foreign relations for "serverpod_message_log" table
--
ALTER TABLE ONLY "serverpod_message_log"
    ADD CONSTRAINT "serverpod_message_log_fk_0"
    FOREIGN KEY("sessionLogId")
    REFERENCES "serverpod_session_log"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- Foreign relations for "serverpod_query_log" table
--
ALTER TABLE ONLY "serverpod_query_log"
    ADD CONSTRAINT "serverpod_query_log_fk_0"
    FOREIGN KEY("sessionLogId")
    REFERENCES "serverpod_session_log"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;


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
