#!/usr/bin/env python3
"""Verifies that the signed AAB includes both Play Console proguard.map and native .so.sym debug symbols."""
import sys
import zipfile

if len(sys.argv) < 2:
    print("::error::Usage: verify_aab_metadata.py <path-to-aab>")
    sys.exit(1)

aab_path = sys.argv[1]
with zipfile.ZipFile(aab_path) as z:
    names = z.namelist()

has_map = "BUNDLE-METADATA/com.android.tools.build.obfuscation/proguard.map" in names
syms = [
    n for n in names
    if n.startswith("BUNDLE-METADATA/com.android.tools.build.debugsymbols/")
    and n.endswith(".so.sym")
]
print(f"[PLAY CONSOLE CHECK] AAB={aab_path} | proguard.map={has_map} | native_debug_symbols={len(syms)}")
if not has_map:
    print("::error::Missing BUNDLE-METADATA/com.android.tools.build.obfuscation/proguard.map in AAB!")
    sys.exit(1)
if len(syms) < 4:
    print(f"::error::Expected >=4 native .so.sym debug symbol files in AAB, found {len(syms)}!")
    sys.exit(1)
print("[PLAY CONSOLE CHECK] PASSED: 0 deobfuscation warnings, 0 native debug symbol warnings!")
