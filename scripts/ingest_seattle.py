"""Load the 2023–2024 Seattle benchmarking sources into Energy Atlas."""
import json
import re
import shutil
from collections import Counter
from datetime import datetime, timezone
from pathlib import Path
from tempfile import TemporaryDirectory
from zipfile import ZipFile

import duckdb
import requests
from tqdm import tqdm

PROJECT = Path(__file__).resolve().parents[1]
DATABASE = PROJECT / "data" / "warehouse" / "database.duckdb"
YEAR_FILTER = "datayear in ('2023', '2024')"
SNAPSHOT_NAME = re.compile(r"\d{8}T\d{12}Z")
SOURCES = {
    "building_energy": (
        "teqw-tu6e",
        (
            "osebuildingid", "datayear", "buildingtype", "epapropertytype",
            "neighborhood", "yearbuilt", "numberoffloors", "propertygfatotal",
            "energystarscore", "siteeui_kbtu_sf", "siteeuiwn_kbtu_sf",
            "siteenergyuse_kbtu", "totalghgemissions", "ghgemissionsintensity",
            "compliancestatus", "complianceissue",
        ),
    ),
    "peer_benchmarks": (
        "sfav-5thy",
        ("datayear", "buildingtype", "buildings", "median_eui_wn"),
    ),
}


def query(session, dataset_id, **params):
    response = session.get(
        f"https://data.seattle.gov/resource/{dataset_id}.json",
        params={"$where": YEAR_FILTER, **params},
        timeout=(10, 60),
    )
    response.raise_for_status()
    return response.json()


def fetch_sources(snapshot_dir, progress):
    expected_counts = {}
    with requests.Session() as session:
        for table, (dataset_id, fields) in SOURCES.items():
            progress.set_postfix_str(f"Counting {table} in the API")
            counts = query(
                session, dataset_id,
                **{"$select": "datayear, count(*) as row_count", "$group": "datayear"},
            )
            expected = {row["datayear"]: int(row["row_count"]) for row in counts}
            if expected.keys() != {"2023", "2024"} or min(expected.values()) < 1:
                raise RuntimeError(f"{table}: unexpected API counts: {expected}")
            progress.update()
            progress.set_postfix_str(f"Downloading {table}")
            rows = query(
                session, dataset_id,
                **{"$select": ",".join(fields), "$limit": sum(expected.values()) + 1},
            )
            actual = Counter(row["datayear"] for row in rows)
            if actual != expected:
                raise RuntimeError(f"{table}: received {dict(actual)}, API reported {expected}")
            snapshot = snapshot_dir / f"{table}.json"
            pending = snapshot.with_suffix(".tmp")
            pending.write_text(
                json.dumps(rows, ensure_ascii=False) + "\n", encoding="utf-8",
            )
            pending.replace(snapshot)
            expected_counts[table] = expected
            progress.update()
    return expected_counts


def load_sources(snapshot_dir, expected_counts, progress):
    with duckdb.connect(str(DATABASE)) as connection:
        connection.execute("BEGIN TRANSACTION")
        try:
            connection.execute("CREATE SCHEMA IF NOT EXISTS raw")
            for table, (_, fields) in SOURCES.items():
                progress.set_postfix_str(f"Loading and verifying raw.{table}")
                connection.execute(
                    f"CREATE OR REPLACE TABLE raw.{table} AS "
                    "SELECT * FROM read_json(?, columns = ?)",
                    [str(snapshot_dir / f"{table}.json"), dict.fromkeys(fields, "VARCHAR")],
                )
                actual = dict(connection.execute(
                    f"SELECT datayear, count(*) FROM raw.{table} GROUP BY datayear"
                ).fetchall())
                if actual != expected_counts[table]:
                    raise RuntimeError(f"{table}: loaded {actual}, expected {expected_counts[table]}")
                progress.update()
            progress.set_postfix_str("Committing both raw tables")
            connection.execute("COMMIT")
        except BaseException:
            connection.execute("ROLLBACK")
            raise


def archive_older_snapshots(snapshot_root):
    """Compress all but the two newest complete ingestion snapshots."""
    snapshots = sorted(
        (
            folder for folder in snapshot_root.iterdir()
            if SNAPSHOT_NAME.fullmatch(folder.name)
            and folder.is_dir()
            and not folder.is_symlink()
            and all((folder / f"{table}.json").is_file() for table in SOURCES)
        ),
        reverse=True,
    )

    for snapshot in snapshots[2:]:
        archive = snapshot.with_suffix(".zip")
        with TemporaryDirectory(dir=snapshot_root) as temp_dir:
            pending = Path(shutil.make_archive(
                str(Path(temp_dir) / snapshot.name),
                "zip",
                root_dir=snapshot_root,
                base_dir=snapshot.name,
            ))
            with ZipFile(pending) as zipped:
                invalid_file = zipped.testzip()
                if invalid_file is not None:
                    raise RuntimeError(f"{snapshot.name}: failed ZIP check for {invalid_file}")
            pending.replace(archive)
        shutil.rmtree(snapshot)
        print(f"Compressed snapshot: {archive}")


def main():
    if not DATABASE.is_file():
        raise FileNotFoundError(f"Expected the dbt database at {DATABASE}")
    stamp = datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%S%fZ")
    snapshot_dir = PROJECT / "data" / "raw" / stamp
    snapshot_dir.mkdir(parents=True)
    with tqdm(total=3 * len(SOURCES) + 1, desc="Seattle ingestion", unit="step", disable=None) as progress:
        expected_counts = fetch_sources(snapshot_dir, progress)
        load_sources(snapshot_dir, expected_counts, progress)
        progress.update()
        progress.set_postfix_str("Complete")
    for table, counts in expected_counts.items():
        print(f"raw.{table}: {dict(sorted(counts.items()))}")
    print(f"Database: {DATABASE}\nSnapshots: {snapshot_dir}")
    archive_older_snapshots(snapshot_dir.parent)


if __name__ == "__main__":
    main()
