"""Fail if any identifying value from the raw export appears in the built site.

Checks timestamps, seeds, response ids, timings and all free-text answers of the
LimeSurvey export against every text file in _site/.

Usage: python3 -I check_site.py [../results/results-survey512176.csv] [_site]
"""

import csv
import sys
from pathlib import Path

RAW = Path(sys.argv[1] if len(sys.argv) > 1 else "../results/results-survey512176.csv")
SITE = Path(sys.argv[2] if len(sys.argv) > 2 else "_site")
TEXT_SUFFIXES = {".html", ".js", ".json", ".css", ".xml", ".txt", ".csv", ".md", ".svg"}
VERBATIM = ["submitdate", "startdate", "datestamp", "seed", "STG01[other]", "KIZ[other]", "WUNSCH"]
MIN_LEN = 6  # shorter free-text fragments match ordinary words


def sensitive_values(raw: Path) -> set[str]:
    with raw.open(encoding="utf-8-sig", newline="") as f:
        rows = list(csv.DictReader(f, delimiter=";"))
    values = set()
    for row in rows:
        for col, val in row.items():
            val = (val or "").strip()
            if not val:
                continue
            if col in VERBATIM or col.endswith("Time") or col == "interviewtime":
                if len(val) >= MIN_LEN:
                    values.add(val)
                    # free text may be rendered with different whitespace
                    values.update(line.strip() for line in val.splitlines() if len(line.strip()) >= MIN_LEN)
    return values


def main() -> int:
    values = sensitive_values(RAW)
    hits = []
    for path in SITE.rglob("*"):
        if path.is_file() and path.suffix in TEXT_SUFFIXES:
            text = path.read_text(encoding="utf-8", errors="ignore")
            hits += [(path, v) for v in values if v in text]
    raw_copies = [p for p in SITE.rglob("*.csv")]
    for path, v in hits:
        print(f"LEAK {path}: {v[:40]!r}")
    for p in raw_copies:
        print(f"CSV in site: {p}")
    print(f"checked {len(values)} values against {SITE}: {'FAIL' if hits or raw_copies else 'ok'}")
    return 1 if hits or raw_copies else 0


if __name__ == "__main__":
    sys.exit(main())
