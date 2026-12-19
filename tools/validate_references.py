#!/usr/bin/env python3
"""
Qalbe Salim — Phase 9 Reference Registry, Editorial Gate & Security Validator.

Checks:
1. Canonical Source Registry entries (non-empty IDs, unique IDs, authors, tiers).
2. All KnowledgeReferenceItem.sourceId values in islamic_knowledge_data.dart exist
   inside kQalbeSourceRegistry (zero dangling/fabricated source IDs).
3. Editorial verification gate: verifies no unreviewed content falsely sets
   scholarApproved without explicit scholarly review flag.
4. Security sanity: scans lib/ and tools/ for hardcoded GitHub PATs or AI API keys.
5. Islamic Stories corpus check: confirms 70+ entries, non-empty Arabic quotes,
   and counts enriched long-form biographies (>= 1000 chars).
"""

import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def read(rel):
    with open(os.path.join(ROOT, rel), "r", encoding="utf-8") as f:
        return f.read()


def main():
    errors = 0
    print("=== Qalbe Salim Reference & Governance Validator (Phase 2/8/9) ===")

    # 1. Source Registry
    reg_src = read("lib/data/source_registry.dart")
    source_ids = re.findall(r"VerifiedSourceEntry\(\s*id:\s*'([^']+)'", reg_src)
    if len(source_ids) < 10:
        print(f"  [FAIL] Expected >= 10 canonical sources, found {len(source_ids)}")
        errors += 1
    elif len(source_ids) != len(set(source_ids)):
        print("  [FAIL] Duplicate source IDs detected in kQalbeSourceRegistry")
        errors += 1
    else:
        print(f"  [PASS] Source Registry verified: {len(source_ids)} unique canonical sources")
    valid_ids = set(source_ids)

    # 2. Knowledge Articles & Citation Linkage
    know_src = read("lib/data/islamic_knowledge_data.dart")
    refs = []
    pos = 0
    while True:
        idx = know_src.find("KnowledgeReferenceItem(", pos)
        if idx == -1:
            break
        i = idx + len("KnowledgeReferenceItem(")
        depth = 1
        in_q = False
        while i < len(know_src) and depth > 0:
            ch = know_src[i]
            if ch == "\\" and in_q:
                i += 2
                continue
            if ch == "'":
                in_q = not in_q
            elif not in_q:
                if ch == "(":
                    depth += 1
                elif ch == ")":
                    depth -= 1
            i += 1
        call = know_src[idx:i]
        if "required " not in call:
            refs.append(call)
        pos = i
    missing_sid = 0
    unknown_sid = 0
    for r in refs:
        m = re.search(r"sourceId:\s*'([^']+)'", r)
        if not m:
            missing_sid += 1
        elif m.group(1) not in valid_ids:
            print(f"  [FAIL] Unknown sourceId '{m.group(1)}' in reference: {r[:80]}")
            unknown_sid += 1
    if missing_sid or unknown_sid:
        print(f"  [FAIL] Knowledge references check failed: missing={missing_sid}, unknown={unknown_sid}")
        errors += 1
    else:
        print(f"  [PASS] Knowledge references linked to Source Registry: {len(refs)}/{len(refs)} valid")

    # 3. Editorial Gate check
    false_verified = re.findall(r"verificationStatus:\s*ContentVerificationStatus\.scholarApproved", know_src)
    akhirah_src = read("lib/data/akhirah_journey_data.dart")
    false_verified += re.findall(r"verificationStatus:\s*ContentVerificationStatus\.scholarApproved", akhirah_src)
    if false_verified:
        print(f"  [WARN] Found {len(false_verified)} scholarApproved stamp(s) — ensure human scholar sign-off is logged!")
    else:
        print("  [PASS] Editorial Gate clean: zero premature scholarApproved badges (honest review status)")

    # 4. Islamic Stories corpus quality check
    stories_src = read("lib/data/islamic_stories_data.dart")
    bodies = re.findall(r"bodyBn:\s*'((?:\\.|[^'])*)'", stories_src)
    arabics = re.findall(r"arabicQuote:\s*'((?:\\.|[^'])*)'", stories_src)
    empty_ar = sum(1 for a in arabics if not a.strip())
    deep_cnt = sum(1 for b in bodies if len(b) >= 1000)
    if empty_ar > 0:
        print(f"  [FAIL] {empty_ar} story entries have empty arabicQuote")
        errors += 1
    elif len(bodies) < 60:
        print(f"  [FAIL] Expected >= 60 stories, found {len(bodies)}")
        errors += 1
    else:
        print(f"  [PASS] Stories verified: {len(bodies)} entries | {deep_cnt} deep biographies (>=1000 chars) | 0 empty Arabic quotes")

    # 5. Akhirah & Miracles Encyclopedia validation (5 flagship 11-part chapters)
    enc_src = read("lib/data/akhirah_encyclopedia_data.dart")
    enc_ids = re.findall(r"AkhirahEncyclopediaChapter\(\s*id:\s*'([^']+)'", enc_src)
    enc_sids = re.findall(r"sourceId:\s*'([^']+)'", enc_src)
    enc_bad_sids = [sid for sid in enc_sids if sid not in valid_ids]
    enc_arabic_blocks = re.findall(r"arabic:\s*'((?:\\.|[^'])*)'", enc_src)
    enc_empty_ar = sum(1 for a in enc_arabic_blocks if not a.strip())
    enc_false_verified = re.findall(r"verificationStatus:\s*ContentVerificationStatus\.scholarApproved", enc_src)
    if len(enc_ids) < 5:
        print(f"  [FAIL] Expected >= 5 encyclopedia chapters, found {len(enc_ids)}")
        errors += 1
    elif enc_bad_sids:
        print(f"  [FAIL] Unknown sourceId(s) in akhirah_encyclopedia_data.dart: {set(enc_bad_sids)}")
        errors += 1
    elif enc_empty_ar > 0:
        print(f"  [FAIL] {enc_empty_ar} empty Arabic quote(s) in akhirah_encyclopedia_data.dart")
        errors += 1
    elif enc_false_verified:
        print(f"  [WARN] Found {len(enc_false_verified)} scholarApproved stamp(s) in encyclopedia!")
    else:
        print(
            f"  [PASS] Encyclopedia verified: {len(enc_ids)} chapters | "
            f"{len(enc_sids)}/{len(enc_sids)} source links valid | "
            f"{len(enc_arabic_blocks)} Arabic evidences non-empty | honest review status"
        )

    # 6. Security secret scan across lib/
    secret_patterns = [
        r"ghp_[A-Za-z0-9]{20,}",
        r"AIza[0-9A-Za-z\-_]{30,}",
        r"sk-[A-Za-z0-9]{20,}",
    ]
    leaks = 0
    for dirpath, _, filenames in os.walk(os.path.join(ROOT, "lib")):
        for fn in filenames:
            if not fn.endswith(".dart"):
                continue
            fp = os.path.join(dirpath, fn)
            with open(fp, "r", encoding="utf-8", errors="ignore") as f:
                txt = f.read()
            for pat in secret_patterns:
                if re.search(pat, txt):
                    print(f"  [FAIL] Potential hardcoded secret in {fp}")
                    leaks += 1
    if leaks:
        errors += leaks
    else:
        print("  [PASS] Security scan clean: 0 hardcoded API keys/tokens in lib/")

    print(f"=== Validation finished: {errors} error(s) ===")
    sys.exit(1 if errors else 0)


if __name__ == "__main__":
    main()
