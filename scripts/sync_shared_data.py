#!/usr/bin/env python3
"""Validate shared JSON assets and generate/verify preview/data.js."""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SEED_PATH = ROOT / "shared" / "seed-data.json"
FIXTURES_PATH = ROOT / "shared" / "contract-fixtures.json"
PREVIEW_DATA_PATH = ROOT / "preview" / "data.js"

UUID_RE = re.compile(r"^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$")
HEX_RE = re.compile(r"^[0-9A-Fa-f]{6}$")
ISO_UTC_RE = re.compile(r"^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}Z$")


def assert_uuid(value: str, label: str) -> None:
    if not isinstance(value, str) or not UUID_RE.match(value):
        raise AssertionError(f"Invalid UUID for {label}: {value!r}")


def assert_hex(value: str, label: str) -> None:
    if not isinstance(value, str) or not HEX_RE.match(value):
        raise AssertionError(f"Invalid 6-digit hex color for {label}: {value!r}")


def assert_iso_utc(value: str, label: str) -> None:
    if not isinstance(value, str) or not ISO_UTC_RE.match(value):
        raise AssertionError(f"Invalid strict ISO-8601 UTC timestamp (no ms) for {label}: {value!r}")


def validate_seed(seed: dict) -> None:
    if seed.get("schemaVersion") != 2:
        raise AssertionError(f"Expected schemaVersion 2, got {seed.get('schemaVersion')!r}")

    preset_ids = set()
    for p in seed["yarnPresets"]:
        assert_uuid(p["id"], f"yarnPreset {p['name']}")
        if p["id"] in preset_ids:
            raise AssertionError(f"Duplicate yarnPreset id: {p['id']}")
        preset_ids.add(p["id"])
        for cw in p["colorways"]:
            assert_uuid(cw["id"], f"colorway {cw['name']}")
            assert_hex(cw["hex"], f"colorway {cw['name']}")

    project_ids = set()
    for proj in seed["projects"]:
        assert_uuid(proj["id"], f"project {proj['title']}")
        if proj["id"] in project_ids:
            raise AssertionError(f"Duplicate project id: {proj['id']}")
        project_ids.add(proj["id"])
        assert_hex(proj["accentHex"], f"project {proj['title']}")
        assert_iso_utc(proj["createdAt"], f"project {proj['title']}.createdAt")
        assert_iso_utc(proj["updatedAt"], f"project {proj['title']}.updatedAt")

        for mat in proj["materials"]:
            assert_uuid(mat["id"], f"material {mat['name']}")
            if mat.get("yarnPresetID") is not None and mat["yarnPresetID"] not in preset_ids:
                raise AssertionError(f"Unresolved yarnPresetID {mat['yarnPresetID']} in {proj['title']}")
            if mat.get("colorwayHex") is not None:
                assert_hex(mat["colorwayHex"], f"material {mat['name']}")

        for step in proj["steps"]:
            assert_uuid(step["id"], f"step {step['sectionTitle']}")

        for lc in proj["counter"]["linkedCounters"]:
            assert_uuid(lc["id"], f"linkedCounter {lc['name']}")
            assert_hex(lc["tintHex"], f"linkedCounter {lc['name']}")

        for rem in proj["counter"]["rowReminders"]:
            assert_uuid(rem["id"], f"rowReminder {rem['title']}")

        chart = proj.get("stitchChart")
        if chart is not None:
            if chart["mode"] not in ("flat", "inTheRound"):
                raise AssertionError(f"Invalid chart mode in {proj['title']}: {chart['mode']}")
            legend_codes = set()
            for item in chart["legend"]:
                assert_hex(item["hex"], f"chart legend {item['code']}")
                legend_codes.add(item["code"])
            rows = chart["rows"]
            if not rows:
                raise AssertionError(f"Empty stitchChart rows in {proj['title']}")
            col_count = len(rows[0])
            if col_count == 0:
                raise AssertionError(f"Empty stitchChart columns in {proj['title']}")
            for r_idx, row in enumerate(rows):
                if len(row) != col_count:
                    raise AssertionError(f"Inconsistent chart width in {proj['title']} row {r_idx}")
                for code in row:
                    if code not in legend_codes:
                        raise AssertionError(f"Unknown chart symbol {code!r} in {proj['title']}")

    for s in seed["stashYarns"]:
        assert_uuid(s["id"], f"stash {s['name']}")
        assert_hex(s["colorwayHex"], f"stash {s['name']}")
        if s.get("yarnPresetID") is not None and s["yarnPresetID"] not in preset_ids:
            raise AssertionError(f"Unresolved stash yarnPresetID {s['yarnPresetID']}")

    for n in seed["needles"]:
        assert_uuid(n["id"], f"needle {n['sizeUS']}")

    for item in seed["shoppingList"]:
        assert_uuid(item["id"], f"shopping {item['name']}")
        if item.get("colorwayHex") is not None:
            assert_hex(item["colorwayHex"], f"shopping {item['name']}")

    for g in seed["guides"]:
        assert_uuid(g["id"], f"guide {g['title']}")
        assert_hex(g["accentHex"], f"guide {g['title']}")
        for step in g["steps"]:
            assert_uuid(step["id"], f"guide step {step['title']}")

    for sp in seed["stitchPatterns"]:
        assert_uuid(sp["id"], f"stitchPattern {sp['name']}")
        assert_hex(sp["accentHex"], f"stitchPattern {sp['name']}")

    for abbr in seed["abbreviations"]:
        assert_uuid(abbr["id"], f"abbreviation {abbr['code']}")


def validate_fixtures(fixtures: dict) -> None:
    required_keys = [
        "gaugeCases",
        "yardageCases",
        "substitutionCases",
        "needleCases",
        "counterAdvanceCases",
        "chartRowCases",
    ]
    for key in required_keys:
        if key not in fixtures or not fixtures[key]:
            raise AssertionError(f"Missing or empty fixture group: {key}")


def render_preview_data_js(seed: dict) -> str:
    payload = json.dumps(seed, ensure_ascii=False, separators=(",", ":"))
    return (
        "// Auto-generated from shared/seed-data.json — do not edit directly.\n"
        "// Run: python3 scripts/sync_shared_data.py\n"
        f"window.KNITCRAFT_SEED = {payload};\n"
    )


def main() -> None:
    verify_only = "--verify" in sys.argv
    seed = json.loads(SEED_PATH.read_text(encoding="utf-8"))
    fixtures = json.loads(FIXTURES_PATH.read_text(encoding="utf-8"))

    validate_seed(seed)
    validate_fixtures(fixtures)

    expected_js = render_preview_data_js(seed)
    if verify_only:
        if not PREVIEW_DATA_PATH.is_file():
            raise AssertionError(f"Missing generated file: {PREVIEW_DATA_PATH}")
        actual_js = PREVIEW_DATA_PATH.read_text(encoding="utf-8")
        if actual_js != expected_js:
            raise AssertionError(
                "preview/data.js is out of sync with shared/seed-data.json. "
                "Run: python3 scripts/sync_shared_data.py"
            )
        print(
            f"VERIFIED shared data: {len(seed['projects'])} projects, "
            f"{len(seed['yarnPresets'])} yarn presets, {len(seed['guides'])} guides, "
            f"{len(seed['abbreviations'])} abbreviations, preview/data.js in sync."
        )
    else:
        PREVIEW_DATA_PATH.parent.mkdir(parents=True, exist_ok=True)
        PREVIEW_DATA_PATH.write_text(expected_js, encoding="utf-8")
        print(f"GENERATED {PREVIEW_DATA_PATH.relative_to(ROOT)} ({len(expected_js)} bytes)")


if __name__ == "__main__":
    main()
