#!/usr/bin/env python3
"""
Configures android/app/build.gradle.kts release signingConfigs, R8 minification
(so proguard.map is bundled for 0 Play Console warnings), resource shrinking,
and NDK SYMBOL_TABLE debug symbols using Gradle project properties (-P) or
environment variables:
  - RELEASE_STORE_FILE
  - RELEASE_KEY_ALIAS
  - RELEASE_STORE_PASSWORD
  - RELEASE_KEY_PASSWORD
"""
import pathlib
import re

kts = pathlib.Path("android/app/build.gradle.kts")
if not kts.exists():
    raise RuntimeError("android/app/build.gradle.kts not found")

txt = kts.read_text(encoding="utf-8")

signing_block = '''    val releaseStoreFilePath = (project.findProperty("RELEASE_STORE_FILE") as String?)
        ?: System.getenv("RELEASE_STORE_FILE")
    val releaseKeyAlias = (project.findProperty("RELEASE_KEY_ALIAS") as String?)
        ?: System.getenv("RELEASE_KEY_ALIAS")
    val releaseStorePassword = (project.findProperty("RELEASE_STORE_PASSWORD") as String?)
        ?: System.getenv("RELEASE_STORE_PASSWORD")
    val releaseKeyPassword = (project.findProperty("RELEASE_KEY_PASSWORD") as String?)
        ?: System.getenv("RELEASE_KEY_PASSWORD")
    val hasReleaseKeystore = !releaseStoreFilePath.isNullOrBlank() && file(releaseStoreFilePath).exists()

    signingConfigs {
        if (hasReleaseKeystore) {
            create("release") {
                storeFile = file(releaseStoreFilePath!!)
                storePassword = releaseStorePassword ?: ""
                keyAlias = releaseKeyAlias ?: ""
                keyPassword = releaseKeyPassword ?: (releaseStorePassword ?: "")
            }
        }
    }

    buildTypes {
        release {
            if (hasReleaseKeystore) {
                signingConfig = signingConfigs.getByName("release")
            }
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
            ndk {
                debugSymbolLevel = "SYMBOL_TABLE"
            }
        }
    }'''

pattern = r'buildTypes\s*\{[\s\S]*?signingConfig\s*=\s*signingConfigs\.getByName\("debug"\)[\s\S]*?\}\s*\}'
updated, count = re.subn(pattern, signing_block, txt, count=1)
if count == 0:
    raise RuntimeError("Could not locate debug signingConfig block in android/app/build.gradle.kts")

kts.write_text(updated, encoding="utf-8")
print("  [PASS] Configured release signingConfig + R8 proguard.map + SYMBOL_TABLE in android/app/build.gradle.kts")
