#!/usr/bin/env python3

"""
Personal Space Weather Station
Data Collector
"""

import json
import time
from pathlib import Path
from datetime import datetime, timezone

import requests

# =============================================================================
# Configuration
# =============================================================================

UPDATE_INTERVAL = 60  # seconds

DATA_DIR = Path("data")
DATA_DIR.mkdir(exist_ok=True)

URLS = {
    "GOES_XRAY":
        "https://services.swpc.noaa.gov/json/goes/primary/xrays-6-hour.json",

    "SOLAR_WIND_PLASMA":
        "https://services.swpc.noaa.gov/json/rtsw/rtsw_wind_1m.json",

    "SOLAR_WIND_MAG":
        "https://services.swpc.noaa.gov/json/rtsw/rtsw_mag_1m.json",

    "KP_INDEX":
        "https://services.swpc.noaa.gov/products/noaa-planetary-k-index.json",

    "SUNSPOTS":
        "https://services.swpc.noaa.gov/json/solar-cycle/observed-solar-cycle-indices.json",
}

# Stores the latest timestamp seen for each source
last_seen = {}


# =============================================================================
# Functions
# =============================================================================

def download(url):
    """Download JSON from NOAA."""

    response = requests.get(url, timeout=30)
    response.raise_for_status()
    return response.json()


def get_time(record):
    """Return the timestamp from a NOAA record."""

    for key in (
        "time_tag",
        "time-tag",
        "time",
        "timestamp",
        "timeStamp",
        "max_time",
        "begin_time",
    ):
        if key in record:
            return record[key]

    return None


def save_record(source, record):
    """Append one observation to its own JSONL file."""

    filename = DATA_DIR / f"{source.lower()}.jsonl"

    output = {
        "downloaded_at": datetime.now(timezone.utc).isoformat(),
        "data": record
    }

    with open(filename, "a") as f:
        json.dump(output, f)
        f.write("\n")


def collect(source, url):
    """Collect one dataset."""

    try:

        print(f"Downloading {source}...")

        data = download(url)

        # Convert single JSON object into a list
        if not isinstance(data, list):
            data = [data]

        new_records = 0

        latest = last_seen.get(source)

        for record in data:

            t = get_time(record)

            # Skip records without a timestamp
            if t is None:
                continue

            if latest is None or t > latest:

                save_record(source, record)

                last_seen[source] = t
                latest = t

                new_records += 1

        print(f"✓ {source}: {new_records} new record(s)")

    except Exception as e:

        print(f"✗ {source}: {e}")


# =============================================================================
# Main
# =============================================================================

print("=" * 50)
print("Personal Space Weather Station")
print("Collector Started")
print("=" * 50)

while True:

    print()
    print(datetime.now())

    for source, url in URLS.items():
        collect(source, url)

    print(f"\nSleeping {UPDATE_INTERVAL} seconds...\n")

    time.sleep(UPDATE_INTERVAL)
