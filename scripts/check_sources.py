import glob
import json
import sys

import yaml

with open("catalog/raw_tables.json", encoding="utf-8") as f:
    expected = {t["table"] for t in json.load(f)["tables"]}
declared = set()
for path in glob.glob("models/**/*.yml", recursive=True):
    with open(path, encoding="utf-8") as f:
        doc = yaml.safe_load(f) or {}
    for source in doc.get("sources") or []:
        declared |= {t["name"] for t in source.get("tables") or []}

unknown = declared - expected
missing = expected - declared
print("not in the manifest:", sorted(unknown))
print("without a source:", sorted(missing))
sys.exit(1 if unknown or (missing and "--allow-missing" not in sys.argv) else 0)
