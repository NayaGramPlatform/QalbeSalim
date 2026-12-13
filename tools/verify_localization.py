#!/usr/bin/env python3
"""Automated Localization, Zero-Leftover & Asset Verification for Qalbe Salim."""
import json
import pathlib
import re
import sys
import xml.etree.ElementTree as ET

ROOT = pathlib.Path(__file__).resolve().parent.parent
BENGALI_RE = re.compile(r"[\u0980-\u09FF]")


def main() -> int:
    trans_path = ROOT / "assets/i18n/translations.json"
    if not trans_path.exists():
        raise RuntimeError(f"Missing translation dictionary: {trans_path}")

    data = json.loads(trans_path.read_text(encoding="utf-8"))
    languages = data.get("languages", [])
    strings = data.get("strings", {})

    if len(languages) < 25:
        raise RuntimeError(f"Expected >= 25 languages, found {len(languages)}")

    base_keys = set(strings.get("en", {}).keys())
    if len(base_keys) < 100:
        raise RuntimeError(f"Expected >= 100 UI keys in en, found {len(base_keys)}")

    rtl_expected = {"ar", "ur", "fa"}
    missing_total = 0
    leaks_total = 0

    for meta in languages:
        code = meta["code"]
        if code in rtl_expected and not meta.get("rtl"):
            raise RuntimeError(f"Language {code} must have rtl=true")
        lang_map = strings.get(code)
        if not isinstance(lang_map, dict):
            raise RuntimeError(f"Missing strings dictionary for language: {code}")

        missing = [k for k in base_keys if not str(lang_map.get(k, "")).strip()]
        if missing:
            missing_total += len(missing)
            print(f"  [FAIL] {code} missing {len(missing)} keys: {missing[:5]}", file=sys.stderr)

        if code not in ("bn_BD", "bn_IN"):
            leaks = [k for k, v in lang_map.items() if BENGALI_RE.search(str(v))]
            if leaks:
                leaks_total += len(leaks)
                print(f"  [FAIL] {code} has {len(leaks)} Bengali leak(s): {leaks[:5]}", file=sys.stderr)

    if missing_total > 0 or leaks_total > 0:
        raise RuntimeError(f"Localization audit failed (missing={missing_total}, leaks={leaks_total})")

    # Verify Android 13+ Per-App Locale XML and Monochrome Notification Icon Vector XML
    for xml_rel in (
        "android/app/src/main/res/xml/locales_config.xml",
        "android/app/src/main/res/drawable/ic_stat_qalbe_salim.xml",
    ):
        xml_path = ROOT / xml_rel
        if not xml_path.exists():
            raise RuntimeError(f"Missing required Android XML resource: {xml_rel}")
        ET.parse(xml_path)

    print(
        f"  [PASS] Localization QA Verified: {len(languages)} languages x {len(base_keys)} keys "
        f"= {len(languages) * len(base_keys)} strings | 0 missing | 0 Bengali leaks | RTL & XML valid"
    )
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main())
    except Exception as exc:
        print(f"  [FAIL] {exc}", file=sys.stderr)
        sys.exit(1)
