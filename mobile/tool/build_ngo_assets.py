#!/usr/bin/env python3
"""Build offline NGO form contract + lookup JSON from docs/sample-flow."""
from __future__ import annotations

import csv
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
DOCS = ROOT / "docs" / "sample-flow"
OUT = ROOT / "mobile" / "assets" / "mock" / "ngo"


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    contract = json.loads(
        (DOCS / "contract" / "NGO_F00_GeneralForm.start.json").read_text()
    )
    form = {
        "contractVersion": "NGO_F00_GeneralForm@1/start/v1",
        "flags": {
            "internationalNGO": False,
            "appNationalCode": "0012345679",
            "ApplicantTask": True,
            "backEnabled": False,
            "showReport": False,
        },
        "tabs": contract["tabs"],
        "fields": contract["fields"],
        "actions": contract["actions"],
        "values": {},
    }
    (OUT / "form_contract.json").write_text(
        json.dumps(form, ensure_ascii=False, indent=2) + "\n"
    )

    groups = list(csv.DictReader((DOCS / "01-publiccategorygroup.csv").open()))
    gid_to_code = {g["ID"]: g["CODE"] for g in groups}
    cats = list(csv.DictReader((DOCS / "02-publiccategory.csv").open()))
    id_to_cat = {c["ID"]: c for c in cats}
    public = []
    for c in cats:
        parent = id_to_cat.get(c["PARENTID"] or "")
        public.append(
            {
                "group": gid_to_code[c["CATEGORYGROUPID"]],
                "code": c["CODE"],
                "title": c["TITLE"],
                "parentGroup": gid_to_code.get(parent["CATEGORYGROUPID"])
                if parent
                else None,
                "parentCode": parent["CODE"] if parent else None,
                "active": True,
                "ordering": int(c["ORDERING"] or 0)
                if (c.get("ORDERING") or "").isdigit()
                else 0,
            }
        )

    type_map = {
        "18438": "DIVISION02",
        "18439": "DIVISION03",
        "18440": "DIVISION04",
        "18441": "DIVISION05",
    }
    geo_rows: list[dict[str, str]] = []
    for name in (
        "03-moi_geopos-01.csv",
        "04-moi_geopos02.csv",
        "05-moi_geopos03.csv",
        "06-moi_geopos04.csv",
    ):
        geo_rows.extend(csv.DictReader((DOCS / name).open()))
    id_to_geo = {r["ID"]: r for r in geo_rows}
    geo = []
    for r in geo_rows:
        parent = id_to_geo.get(r["GOEP_PARENT"] or "")
        geo.append(
            {
                "code": r["GOEP_CODE"],
                "name": r["GOEP_NAME"],
                "geoType": type_map.get(r["GOEP_PC_GEOTP"], r["GOEP_PC_GEOTP"]),
                "parentCode": parent["GOEP_CODE"] if parent else None,
                "active": True,
                "ordering": int(r["GOEP_ORDERING"] or 0)
                if (r.get("GOEP_ORDERING") or "").isdigit()
                else 0,
            }
        )

    (OUT / "lookups.json").write_text(
        json.dumps(
            {"publicCategories": public, "geoPos": geo},
            ensure_ascii=False,
            indent=2,
        )
        + "\n"
    )
    print(f"Wrote {OUT}: {len(public)} categories, {len(geo)} geo rows")


if __name__ == "__main__":
    main()
