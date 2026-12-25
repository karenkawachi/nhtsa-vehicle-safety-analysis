# Vehicle Safety Complaint Analysis (NHTSA, 2025–2026)

**Which vehicle safety issues should regulators investigate first?**
An end-to-end analytics project: cleaning 215,686 raw federal complaint records, designing a normalized SQL database, and building a Tableau story that turns the data into investigation priorities.

**Interactive dashboard:** [Tableau Public – Karen Kawachi](https://public.tableau.com/app/profile/karen.kawachi)

**Tools:** SQL (Azure SQL / Microsoft SQL Server) · Tableau (LOD expressions, parameters, maps, story) · Python (pandas) · Excel · Microsoft Forms + Power Automate · DBeaver

---

## Business problem

Every month, U.S. drivers send thousands of complaints to the National Highway Traffic Safety Administration (NHTSA) about problems with their vehicles. Each complaint could be an early warning of a safety defect, but investigators can't look into all of them.

This project takes the role of a data analyst supporting a **Vehicle Safety Committee** and answers one question:

> Which vehicle safety issues, by manufacturer, component, model year, and region, should the committee prioritize, and what action should it take?

## Key findings

| # | Question | Finding |
|---|----------|---------|
| 1 | Is complaint volume changing? | Complaints received in Jan–Oct 2026 were **5.5% higher** than in Jan–Oct 2025. |
| 2 | Which makes combine volume and severity? | Among makes with 200+ complaints, **Tesla has the highest severe-complaint rate (18.0%)**, compared with a median of about 6%. |
| 3 | What drives severe complaints? | **Forward collision avoidance (FCA)** dominates recent model years. The top item is Tesla MY2026 FCA (58 severe complaints), followed by Hyundai MY2025 FCA (46). |
| 4 | Is FCA a single-maker problem? | No. Severe FCA complaints rise with newer model years (MY2022–2025) across manufacturers, not just the top five. |
| 5 | Does it vary by region? | FCA makes up **8.5% of complaints in California vs. 6.2% nationally**, and the gap remains after excluding Tesla. |

*A "severe" complaint involves a crash, fire, injury, or death.*

## Recommendations

1. **Open a cross-manufacturer investigation into forward collision avoidance (MY2022–2026).** The increase is industry-wide, so a single-maker investigation would miss most of the problem.
2. **Start with Tesla MY2026 FCA.** It ranks #1 on the priority list, and Tesla FCA also appears for MY2023 and MY2024, which suggests a persistent issue rather than a one-year defect.
3. **Find out why FCA is over-represented in California.** Compare the same models across states to separate vehicle mix from environmental factors.
4. **Improve the data.** Add structured fields to the complaint form (whether driver-assistance was engaged, lighting and weather, road type) so future complaints can explain *why* failures happen, not just *what* failed.

## Data model

The NHTSA flat file has one row per complaint-component record, with 51 columns. I normalized it into six tables. A seventh table, `COMPLAINT_REVIEW`, stores reviewer decisions submitted through a Microsoft Forms + Power Automate workflow.

```mermaid
erDiagram
    MANUFACTURER ||--o{ VEHICLE : makes
    VEHICLE ||--o{ COMPLAINT : "is reported in"
    COMPLAINT ||--|{ COMPLAINT_COMPONENT : lists
    COMPONENT ||--o{ COMPLAINT_COMPONENT : "appears in"
    COMPONENT_GROUP ||--o{ COMPONENT : groups

    MANUFACTURER { int MFR_ID PK
                   string MFR_NAME }
    VEHICLE { int VEHICLE_ID PK
              int MFR_ID FK
              string MAKE
              string MODEL
              int MODEL_YEAR }
    COMPLAINT { int ODINO PK
                int VEHICLE_ID FK
                date RECEIVED_DATE
                char CRASH
                char FIRE
                int INJURED
                int DEATHS
                string STATE }
    COMPLAINT_COMPONENT { int CMPLID PK
                          int ODINO FK
                          int COMPONENT_ID FK }
    COMPONENT { int COMPONENT_ID PK
                string COMPDESC
                int GROUP_ID FK }
    COMPONENT_GROUP { int GROUP_ID PK
                      string GROUP_NAME }
```

| Table | Rows | Description |
|-------|-----:|-------------|
| MANUFACTURER | 204 | Manufacturer entities |
| VEHICLE | 7,453 | Make, model, and model year |
| COMPONENT_GROUP | 28 | Consolidated component groups (from 49) |
| COMPONENT | 504 | NHTSA component descriptions |
| COMPLAINT | 143,740 | One row per complaint |
| COMPLAINT_COMPONENT | 212,594 | Bridge table: components listed on each complaint |

Full column definitions are in [docs/data_dictionary.md](docs/data_dictionary.md).

## Data cleaning

- Kept **vehicle complaints only** and removed 3,092 rows for tires, child seats, and equipment.
- Kept **23 relevant columns**. Dropped dealer contact fields, a duplicate date column, and flags that were 99.98% "N".
- Set implausible values to NULL: model year 9999, mileage ≥ 500,000, and speed > 200 mph.
- Consolidated **49 NHTSA component groups into 28**.
- Standardized make spellings (e.g., MERCEDES-BENZ).
- Split the flat file into normalized tables, and verified that complaint-level fields were identical on every row of the same complaint.

## Tableau story (7 pages)

1. **Trend:** line chart with trend line and date filter
2. **Growth by make:** diverging bar chart with a minimum-complaints parameter
3. **Volume vs. severity:** scatter plot (log scale) with median reference lines
4. **Component × model year:** highlight table (heat map)
5. **Industry-wide check:** line chart comparing top FCA makes with all others (Tableau Sets)
6. **Regional pattern:** filled map using LOD expressions for state vs. national share
7. **Recommendations:** priority list and actions for the committee

## Repository structure

```
├── data/                       Cleaned, normalized tables (CSV)
├── docs/data_dictionary.md     Column definitions
├── sql/01_create_schema.sql    Table definitions (SQL Server / Azure SQL)
├── sql/02_analysis_queries.sql Queries behind the key findings
└── python/reproduce_findings.py  Re-runs the key findings locally with SQLite
```

## How to reproduce

```bash
pip install pandas
python python/reproduce_findings.py
```

To rebuild the database in SQL Server or Azure SQL, run `sql/01_create_schema.sql`, load the CSVs in `data/` (parent tables first), then run `sql/02_analysis_queries.sql`.

## Limitations

- **Complaints are self-reported and unverified.** A complaint is an allegation, not a confirmed defect, and consumers may choose the wrong component.
- **No exposure data.** Complaint counts are not adjusted for how many vehicles of each model are on the road, so shares and rates are used where possible.
- **Recent model years are still accumulating complaints,** and November 2026 is a partial month.

## Data source

National Highway Traffic Safety Administration, Office of Defects Investigation – public complaints database, "Complaints Received 2025–2026" file (U.S. Department of Transportation). Public-domain U.S. government data.

---

*Created by Karen Kawachi as a graduate project for the M.S. in Business Analytics, University of Washington Tacoma (Autumn 2026).*
