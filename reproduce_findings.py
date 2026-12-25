"""
Reproduce the main findings from the cleaned CSV tables in ../data.

Loads the six normalized tables into an in-memory SQLite database and runs
the same logic as sql/02_analysis_queries.sql.

Usage:
    pip install pandas
    python python/reproduce_findings.py
"""
from pathlib import Path
import sqlite3
import pandas as pd

DATA = Path(__file__).resolve().parent.parent / "data"
TABLES = ["MANUFACTURER", "VEHICLE", "COMPONENT_GROUP", "COMPONENT",
          "COMPLAINT", "COMPLAINT_COMPONENT"]
SEVERE = "(c.CRASH = 'Y' OR c.FIRE = 'Y' OR c.INJURED > 0 OR c.DEATHS > 0)"


def main() -> None:
    con = sqlite3.connect(":memory:")
    for t in TABLES:
        pd.read_csv(DATA / f"{t}.csv", low_memory=False).to_sql(t, con, index=False)
    q = lambda sql: pd.read_sql(sql, con)

    print("\n1) Complaints received Jan-Oct, by year")
    yoy = q("""SELECT substr(RECEIVED_DATE,1,4) AS yr, COUNT(*) AS complaints
               FROM COMPLAINT WHERE CAST(substr(RECEIVED_DATE,6,2) AS INT) <= 10
               GROUP BY yr ORDER BY yr""")
    print(yoy.to_string(index=False))
    print(f"Change: {yoy.complaints.iloc[1] / yoy.complaints.iloc[0] - 1:+.1%}")

    print("\n2) Severe-complaint rate by make (200+ complaints), top 5")
    print(q(f"""SELECT v.MAKE, COUNT(*) AS complaints,
                ROUND(100.0 * SUM(CASE WHEN {SEVERE} THEN 1 ELSE 0 END) / COUNT(*), 1) AS severe_rate_pct
                FROM COMPLAINT c JOIN VEHICLE v USING (VEHICLE_ID)
                GROUP BY v.MAKE HAVING COUNT(*) >= 200
                ORDER BY severe_rate_pct DESC LIMIT 5""").to_string(index=False))

    print("\n3) Priority list: severe complaints by make x model year x component group")
    print(q(f"""SELECT v.MAKE, CAST(v.MODEL_YEAR AS INT) AS MODEL_YEAR, g.GROUP_NAME,
                COUNT(DISTINCT c.ODINO) AS severe_complaints
                FROM COMPLAINT c JOIN VEHICLE v USING (VEHICLE_ID)
                JOIN COMPLAINT_COMPONENT cc USING (ODINO)
                JOIN COMPONENT p USING (COMPONENT_ID)
                JOIN COMPONENT_GROUP g USING (GROUP_ID)
                WHERE {SEVERE}
                GROUP BY 1, 2, 3 ORDER BY severe_complaints DESC LIMIT 10""").to_string(index=False))

    print("\n4) Forward collision avoidance (FCA) share of complaints: California vs. national")
    print(q("""WITH fca AS (
                 SELECT DISTINCT cc.ODINO FROM COMPLAINT_COMPONENT cc
                 JOIN COMPONENT p USING (COMPONENT_ID) JOIN COMPONENT_GROUP g USING (GROUP_ID)
                 WHERE g.GROUP_NAME = 'FORWARD COLLISION AVOIDANCE')
               SELECT ROUND(100.0 * COUNT(f.ODINO) / COUNT(*), 1) AS national_pct,
                      ROUND(100.0 * SUM(CASE WHEN c.STATE = 'CA' AND f.ODINO IS NOT NULL THEN 1 ELSE 0 END)
                            / SUM(CASE WHEN c.STATE = 'CA' THEN 1 ELSE 0 END), 1) AS california_pct
               FROM COMPLAINT c LEFT JOIN fca f USING (ODINO)""").to_string(index=False))


if __name__ == "__main__":
    main()
