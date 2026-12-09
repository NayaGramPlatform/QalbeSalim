#!/usr/bin/env python3
"""Configures Android Gradle release signingConfigs from android/key.properties."""
import pathlib
import re

kts = pathlib.Path("android/app/build.gradle.kts")
if kts.exists():
    txt = kts.read_text(encoding="utf-8")
    if "keystoreProperties" not in txt:
        header = (
            "import java.util.Properties\n"
            "import java.io.FileInputStream\n\n"
            "val keystoreProperties = Properties()\n"
            'val keystorePropertiesFile = rootProject.file("key.properties")\n'
            "if (keystorePropertiesFile.exists()) {\n"
            "    keystoreProperties.load(FileInputStream(keystorePropertiesFile))\n"
            "}\n\n"
        )
        txt = header + txt

    signing_block = (
        "    signingConfigs {\n"
        '        create("release") {\n'
        '            keyAlias = keystoreProperties.getProperty("keyAlias")\n'
        '            keyPassword = keystoreProperties.getProperty("keyPassword")\n'
        '            storeFile = file(keystoreProperties.getProperty("storeFile"))\n'
        '            storePassword = keystoreProperties.getProperty("storePassword")\n'
        "        }\n"
        "    }\n"
        "    buildTypes {\n"
        "        release {\n"
        '            signingConfig = signingConfigs.getByName("release")\n'
        "            isMinifyEnabled = false\n"
        "            isShrinkResources = false\n"
        "        }\n"
        "    }"
    )
    pattern = r'buildTypes\s*\{[\s\S]*?signingConfig\s*=\s*signingConfigs\.getByName\("debug"\)[\s\S]*?\}\s*\}'
    updated, count = re.subn(pattern, signing_block, txt, count=1)
    if count == 0:
        raise RuntimeError("Could not locate debug signingConfig block in build.gradle.kts")
    kts.write_text(updated, encoding="utf-8")
    print("  [PASS] Configured release signingConfig in android/app/build.gradle.kts")
else:
    raise RuntimeError("android/app/build.gradle.kts not found")
