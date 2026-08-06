import json
import sqlite3

conn = sqlite3.connect("spaceweather.db")
cur = conn.cursor()

with open("data/sunspots.jsonl", "r") as f:
    for line in f:
        obj = json.loads(line)
        d = obj["data"]

        cur.execute("""
        INSERT OR REPLACE INTO sunspots
        (time, ssn, smoothed_ssn, observed_swpc_ssn,
         smoothed_swpc_ssn, f107, smoothed_f107)
        VALUES (?, ?, ?, ?, ?, ?, ?)
        """, (
            d["time-tag"] + "-01",
            d["ssn"],
            d["smoothed_ssn"],
            d["observed_swpc_ssn"],
            d["smoothed_swpc_ssn"],
            d["f10.7"],
            d["smoothed_f10.7"]
        ))

conn.commit()

count = cur.execute("SELECT COUNT(*) FROM sunspots").fetchone()[0]
print(f"Imported {count} records.")

conn.close()
