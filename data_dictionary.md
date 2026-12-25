# Data Dictionary

Source: NHTSA ODI "Complaints Received 2025–2026" file, cleaned and normalized. Blank cells mean the value was not reported in the source or was set to NULL during cleaning.

## COMPLAINT (one row per complaint)

| Column | Type | Description |
|---|---|---|
| ODINO | int (PK) | NHTSA complaint number |
| VEHICLE_ID | int (FK → VEHICLE) | Vehicle the complaint is about |
| RECEIVED_DATE | date | Date NHTSA received the complaint |
| FAIL_DATE | date | Date of the reported failure |
| CRASH | Y/N | A crash was reported |
| FIRE | Y/N | A fire was reported |
| INJURED | int | Number of people injured |
| DEATHS | int | Number of deaths |
| MEDICAL_ATTN | Y/N | Medical attention required |
| TOWED | Y/N | Vehicle was towed |
| POLICE_REPORT | Y/N | Police report was filed |
| MILES | int | Odometer reading (≥ 500,000 set to NULL) |
| VEH_SPEED | int | Vehicle speed in mph (> 200 set to NULL) |
| CITY | text | Consumer's city |
| STATE | char(2) | Consumer's state |
| STATE_OF_INCIDENT | char(2) | State where the incident happened |
| VIN | text(11) | Partial VIN, as published by NHTSA |
| CMPL_TYPE | text | Complaint source (IVOQ = consumer, EVOQ = electronic) |

## COMPLAINT_COMPONENT (bridge table)

| Column | Type | Description |
|---|---|---|
| CMPLID | int (PK) | NHTSA record ID |
| ODINO | int (FK → COMPLAINT) | Complaint |
| COMPONENT_ID | int (FK → COMPONENT) | Component listed on the complaint |

## COMPONENT

| Column | Type | Description |
|---|---|---|
| COMPONENT_ID | int (PK) | Component ID |
| COMPDESC | text | NHTSA component description (e.g., "AIR BAGS: AIR BAG/RESTRAINT CONTROL MODULE") |
| GROUP_ID | int (FK → COMPONENT_GROUP) | Consolidated group |

## COMPONENT_GROUP

| Column | Type | Description |
|---|---|---|
| GROUP_ID | int (PK) | Group ID |
| GROUP_NAME | text | One of 28 consolidated groups (e.g., FORWARD COLLISION AVOIDANCE, BRAKES) |

## VEHICLE

| Column | Type | Description |
|---|---|---|
| VEHICLE_ID | int (PK) | Vehicle ID |
| MFR_ID | int (FK → MANUFACTURER) | Manufacturer |
| MAKE | text | Make (spellings standardized) |
| MODEL | text | Model |
| MODEL_YEAR | int | Model year (blank = unknown) |

## MANUFACTURER

| Column | Type | Description |
|---|---|---|
| MFR_ID | int (PK) | Manufacturer ID |
| MFR_NAME | text | Manufacturer name |

## Definitions

- **Severe complaint:** CRASH = 'Y' or FIRE = 'Y' or INJURED > 0 or DEATHS > 0.
