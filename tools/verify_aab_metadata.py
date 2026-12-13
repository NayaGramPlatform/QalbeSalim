#!/usr/bin/env python3
"""Verifies Play Console proguard.map, native .so.sym debug symbols, AND permanent Qalbe Salim SHA-1 certificate."""
import subprocess
import sys
import zipfile

EXPECTED_SHA1 = "8A:00:85:1E:ED:80:8D:CE:F3:A5:76:5F:35:88:A2:62:7D:9D:34:65"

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

# Cryptographic SHA-1 check against permanent Qalbe Salim Play Store upload key
out = subprocess.check_output(["keytool", "-printcert", "-jarfile", aab_path], text=True, stderr=subprocess.STDOUT)
if EXPECTED_SHA1 not in out:
    print(f"::error::Certificate SHA-1 mismatch! Expected {EXPECTED_SHA1} in:\n{out}")
    sys.exit(1)

print(f"[PLAY CONSOLE CHECK] PASSED: proguard.map + {len(syms)} symbols + permanent SHA-1 ({EXPECTED_SHA1}) verified!")
