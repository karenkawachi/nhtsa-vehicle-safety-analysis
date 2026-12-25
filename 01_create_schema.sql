-- =============================================================
-- NHTSA Vehicle Safety Complaint Analysis
-- 01_create_schema.sql  (Microsoft SQL Server / Azure SQL)
-- Normalized model built from the NHTSA ODI "Complaints Received
-- 2025-2026" flat file (one row per complaint-component record).
-- =============================================================

CREATE TABLE MANUFACTURER (
    MFR_ID        INT            NOT NULL PRIMARY KEY,
    MFR_NAME      NVARCHAR(100)  NOT NULL
);

CREATE TABLE VEHICLE (
    VEHICLE_ID    INT            NOT NULL PRIMARY KEY,
    MFR_ID        INT            NOT NULL REFERENCES MANUFACTURER (MFR_ID),
    MAKE          NVARCHAR(50)   NOT NULL,
    MODEL         NVARCHAR(100)  NOT NULL,
    MODEL_YEAR    SMALLINT       NULL          -- NULL = unknown (source value 9999)
);

CREATE TABLE COMPONENT_GROUP (
    GROUP_ID      INT            NOT NULL PRIMARY KEY,
    GROUP_NAME    NVARCHAR(50)   NOT NULL UNIQUE   -- 49 NHTSA groups consolidated into 28
);

CREATE TABLE COMPONENT (
    COMPONENT_ID  INT            NOT NULL PRIMARY KEY,
    COMPDESC      NVARCHAR(150)  NOT NULL,     -- NHTSA component description
    GROUP_ID      INT            NOT NULL REFERENCES COMPONENT_GROUP (GROUP_ID)
);

CREATE TABLE COMPLAINT (
    ODINO              INT           NOT NULL PRIMARY KEY,   -- NHTSA complaint number
    VEHICLE_ID         INT           NOT NULL REFERENCES VEHICLE (VEHICLE_ID),
    RECEIVED_DATE      DATE          NOT NULL,
    FAIL_DATE          DATE          NULL,
    CRASH              CHAR(1)       NOT NULL CHECK (CRASH  IN ('Y','N')),
    FIRE               CHAR(1)       NOT NULL CHECK (FIRE   IN ('Y','N')),
    INJURED            INT           NOT NULL DEFAULT 0,
    DEATHS             INT           NOT NULL DEFAULT 0,
    MEDICAL_ATTN       CHAR(1)       NULL,
    TOWED              CHAR(1)       NULL,
    POLICE_REPORT      CHAR(1)       NULL,
    MILES              INT           NULL,     -- values >= 500,000 set to NULL
    VEH_SPEED          INT           NULL,     -- values > 200 mph set to NULL
    CITY               NVARCHAR(60)  NULL,
    STATE              CHAR(2)       NULL,
    STATE_OF_INCIDENT  CHAR(2)       NULL,
    VIN                VARCHAR(11)   NULL,     -- partial VIN as published by NHTSA
    CMPL_TYPE          VARCHAR(4)    NULL      -- IVOQ = consumer, EVOQ = electronic
);

-- Bridge table: one complaint can list several components
CREATE TABLE COMPLAINT_COMPONENT (
    CMPLID        INT  NOT NULL PRIMARY KEY,   -- NHTSA record ID
    ODINO         INT  NOT NULL REFERENCES COMPLAINT (ODINO),
    COMPONENT_ID  INT  NOT NULL REFERENCES COMPONENT (COMPONENT_ID)
);

CREATE INDEX IX_COMPLAINT_VEHICLE ON COMPLAINT (VEHICLE_ID);
CREATE INDEX IX_CC_ODINO          ON COMPLAINT_COMPONENT (ODINO);
CREATE INDEX IX_CC_COMPONENT      ON COMPLAINT_COMPONENT (COMPONENT_ID);
