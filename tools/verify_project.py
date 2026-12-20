#!/usr/bin/env python3
"""Ring30 project verification (pure Python 3 standard library).

Run from anywhere:
    python3 tools/verify_project.py

Checks
  1. Localization: all 5 ARB files exist, valid JSON, 100% key parity,
     100% placeholder parity, metadata declarations match usage, no empty text.
  2. Dart sources: balanced (), {}, [] and strings/comments; every relative or
     `package:ring30/...` import resolves to a real file.
  3. Identifiers: Ring30 / com.tyu262.ring30 consistent across Flutter config,
     Android Gradle + Kotlin + manifest, and iOS Xcode project + plist.
  4. Native channel contract: Dart channel name == Kotlin channel name ==
     Swift channel name; all MethodChannel methods handled natively.
  5. Platform files: AndroidManifest permissions, Info.plist keys/localizations,
     AudioHelper included in the Xcode project.
  6. Icons: master icon 1024x1024 opaque RGB, adaptive foreground RGBA with
     transparency, iOS AppIcon 1024 opaque, Android mipmaps present for every
     density, every AppIcon Contents.json file exists.
  7. Store package & CI files exist.

Exit code 0 when every check passes; 1 otherwise.
"""
from __future__ import annotations

import json
import os
import plistlib
import re
import struct
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FAILURES: list[str] = []
PASSES: list[str] = []


def ok(msg: str) -> None:
    PASSES.append(msg)


def fail(msg: str) -> None:
    FAILURES.append(msg)


def check(condition: bool, message: str) -> bool:
    if condition:
        ok(message)
        return True
    fail(message)
    return False


# ---------------------------------------------------------------------------
# 1. Localization (ARB)
# ---------------------------------------------------------------------------

ARB_FILES = {
    "en": "lib/l10n/app_en.arb",
    "ko": "lib/l10n/app_ko.arb",
    "ja": "lib/l10n/app_ja.arb",
    "zh": "lib/l10n/app_zh.arb",
    "zh_Hant": "lib/l10n/app_zh_Hant.arb",
}
PLACEHOLDER_RE = re.compile(r"(?<!\{)\{([A-Za-z_][A-Za-z0-9_]*)\}(?!\})")


def placeholders(value: str) -> set[str]:
    return set(PLACEHOLDER_RE.findall(value))


def check_localizations() -> None:
    bundles: dict[str, dict] = {}
    for locale, rel in ARB_FILES.items():
        path = os.path.join(ROOT, rel)
        if not os.path.isfile(path):
            fail(f"ARB missing: {rel}")
            continue
        try:
            with open(path, encoding="utf-8") as fh:
                data = json.load(fh)
        except Exception as exc:  # noqa: BLE001
            fail(f"ARB invalid JSON: {rel}: {exc}")
            continue
        bundles[locale] = data
        check(
            data.get("@@locale") in (locale, locale.replace("_", "-"), locale.split("_")[0]),
            f"ARB @@locale matches file ({rel} → {data.get('@@locale')!r})",
        )

    if len(bundles) != len(ARB_FILES):
        return
    ok(f"All {len(bundles)} ARB files exist and parse as JSON")

    def message_keys(bundle: dict) -> set[str]:
        return {k for k in bundle if not k.startswith("@")}

    template_keys = message_keys(bundles["en"])
    template_meta = {k[1:]: v for k, v in bundles["en"].items() if k.startswith("@") and not k.startswith("@@")}

    # Key parity
    parity = True
    for locale, bundle in bundles.items():
        keys = message_keys(bundle)
        missing = template_keys - keys
        extra = keys - template_keys
        if missing or extra:
            parity = False
            fail(f"ARB key mismatch [{locale}]: missing={sorted(missing)} extra={sorted(extra)}")
    if parity:
        ok(f"100% key parity across {len(bundles)} locales ({len(template_keys)} keys each)")

    # Every "@key" metadata references a real message in the template
    orphan_meta = sorted(set(template_meta) - template_keys)
    check(not orphan_meta, f"Template metadata keys all exist as messages (orphans: {orphan_meta})")

    # Placeholder parity
    ph_ok = True
    for key in sorted(template_keys):
        expected = placeholders(bundles["en"][key])
        declared = set((template_meta.get(key) or {}).get("placeholders", {}).keys())
        if expected != declared:
            ph_ok = False
            fail(f"Placeholder metadata mismatch [{key}]: used={sorted(expected)} declared={sorted(declared)}")
        for locale, bundle in bundles.items():
            if key not in bundle:
                continue
            found = placeholders(bundle[key])
            if found != expected:
                ph_ok = False
                fail(f"Placeholder mismatch [{locale}] {key}: expected {sorted(expected)} found {sorted(found)}")
    if ph_ok:
        ok("100% placeholder parity (used tokens == declared placeholders == tokens in all 5 locales)")

    # Non-empty strings + no unescaped stray braces
    empty = []
    stray = []
    for locale, bundle in bundles.items():
        for key in message_keys(bundle):
            value = bundle[key]
            if not isinstance(value, str) or not value.strip():
                empty.append(f"{locale}:{key}")
            # Remove declared placeholders then any leftover brace is suspicious.
            stripped = PLACEHOLDER_RE.sub("", value)
            if "{" in stripped or "}" in stripped:
                stray.append(f"{locale}:{key}")
    check(not empty, f"No empty translations (empty: {empty})")
    check(not stray, f"No stray unpaired braces in messages (found: {stray})")

    # Brand name consistency
    names = {locale: bundle.get("appName") for locale, bundle in bundles.items()}
    check(all(v == "Ring30" for v in names.values()), f"appName is 'Ring30' in every locale ({names})")

    # Distinct-language sanity (zh vs zh_Hant must actually differ)
    differing = sum(1 for k in template_keys if bundles["zh"][k] != bundles["zh_Hant"][k])
    check(differing >= len(template_keys) * 0.6, f"Simplified and Traditional Chinese differ on {differing}/{len(template_keys)} keys")


# ---------------------------------------------------------------------------
# 2. Dart source balance + imports
# ---------------------------------------------------------------------------


def scan_dart(source: str) -> tuple[dict[str, int], int, list[str]]:
    """Returns bracket counts in code, line count, and brace-balance errors."""
    counts = {"(": 0, ")": 0, "{": 0, "}": 0, "[": 0, "]": 0}
    errors: list[str] = []
    # stack frames: dict(kind='code'|'string', interp=bool, depth=int, quote=str, triple=bool, raw=bool)
    stack: list[dict] = [{"kind": "code", "interp": False, "depth": 0}]
    i = 0
    n = len(source)
    line = 1
    while i < n:
        c = source[i]
        if c == "\n":
            line += 1
        frame = stack[-1]
        if frame["kind"] == "code":
            nxt = source[i + 1] if i + 1 < n else ""
            if c == "/" and nxt == "/":
                j = source.find("\n", i)
                i = n if j == -1 else j
                continue
            if c == "/" and nxt == "*":
                depth = 1
                i += 2
                while i < n and depth > 0:
                    if source[i] == "\n":
                        line += 1
                    if source[i : i + 2] == "/*":
                        depth += 1
                        i += 2
                    elif source[i : i + 2] == "*/":
                        depth -= 1
                        i += 2
                    else:
                        i += 1
                continue
            if c in "'\"":
                triple = source[i : i + 3] == c * 3
                raw = i > 0 and source[i - 1] in "rR" and (i < 2 or not (source[i - 2].isalnum() or source[i - 2] == "_"))
                stack.append({"kind": "string", "quote": c, "triple": triple, "raw": raw, "interp": False, "depth": 0})
                i += 3 if triple else 1
                continue
            if c in "({[":
                if not frame["interp"]:
                    counts[c] += 1
                else:
                    frame["depth"] += 1
                i += 1
                continue
            if c in ")}]":
                if frame["interp"] and c == "}" and frame["depth"] == 0:
                    stack.pop()  # back to the string that opened ${
                    i += 1
                    continue
                if frame["interp"]:
                    frame["depth"] -= 1
                else:
                    counts[c] += 1
                i += 1
                continue
            i += 1
            continue

        # string frame
        quote = frame["quote"]
        if not frame["raw"] and c == "\\":
            if i + 1 < n and source[i + 1] == "\n":
                line += 1
            i += 2
            continue
        if c == "$" and i + 1 < n and source[i + 1] == "{":
            stack.append({"kind": "code", "interp": True, "depth": 0})
            i += 2
            continue
        if c == "$" and i + 1 < n and (source[i + 1].isalpha() or source[i + 1] == "_"):
            i += 2
            while i < n and (source[i].isalnum() or source[i] == "_"):
                i += 1
            continue
        if frame["triple"]:
            if source[i : i + 3] == quote * 3:
                stack.pop()
                i += 3
                continue
            i += 1
            continue
        if c == quote:
            stack.pop()
            i += 1
            continue
        if c == "\n":
            errors.append(f"unterminated string before line {line}")
            stack.pop()
            continue
        i += 1

    if len(stack) != 1:
        errors.append(f"{len(stack) - 1} unclosed string/comment frame(s) at EOF")
    return counts, line, errors


IMPORT_RE = re.compile(r"""^\s*(?:import|export)\s+(?:['"]([^'"]+)['"]|.*?['"]([^'"]+)['"])""")


def dart_files() -> list[str]:
    files: list[str] = []
    for base in ("lib", "test"):
        for dirpath, _dirnames, filenames in os.walk(os.path.join(ROOT, base)):
            for name in sorted(filenames):
                if name.endswith(".dart"):
                    files.append(os.path.join(dirpath, name))
    return files


def check_dart_sources() -> None:
    files = dart_files()
    check(len(files) >= 30, f"Found {len(files)} Dart source files (lib/ + test/)")
    balance_ok = True
    import_ok = True
    resolved = 0
    external: set[str] = set()
    for path in files:
        rel = os.path.relpath(path, ROOT)
        source = open(path, encoding="utf-8").read()
        counts, _lines, errors = scan_dart(source)
        for opener, closer in (("(", ")"), ("{", "}"), ("[", "]")):
            if counts[opener] != counts[closer]:
                balance_ok = False
                fail(f"Unbalanced {opener}{closer} in {rel}: {counts[opener]} vs {counts[closer]}")
        for error in errors:
            balance_ok = False
            fail(f"Dart scan error in {rel}: {error}")
        for raw_line in source.splitlines():
            m = IMPORT_RE.match(raw_line)
            if not m:
                continue
            target = m.group(1) or m.group(2)
            if target is None:
                continue
            if target.startswith("dart:"):
                resolved += 1
                continue
            if target.startswith("package:ring30/"):
                candidate = os.path.join(ROOT, "lib", target[len("package:ring30/") :])
            elif target.startswith("package:") or target.startswith("assets/"):
                external.add(target.split(":")[0] + ":" + target.split("/")[0])
                continue
            else:
                candidate = os.path.normpath(os.path.join(os.path.dirname(path), target))
            if os.path.isfile(candidate):
                resolved += 1
            else:
                import_ok = False
                fail(f"Unresolved import in {rel}: {target}")
    if balance_ok:
        ok(f"Balanced (), {{}}, [] in all {len(files)} Dart files")
    if import_ok:
        ok(f"All relative / package:ring30 / dart: imports resolve ({resolved} checked)")

    # Generated localizations present
    gen = os.path.join(ROOT, "lib/l10n/generated/app_localizations.dart")
    if check(os.path.isfile(gen), "Generated AppLocalizations exists (lib/l10n/generated/app_localizations.dart)"):
        text = open(gen, encoding="utf-8").read()
        check("Locale('en')" in text and "Locale('ja')" in text and "Locale('ko')" in text and "Locale('zh')" in text, "Generated file lists en/ja/ko/zh")
        check("scriptCode: 'Hant'" in text, "Generated file includes zh_Hant (scriptCode: 'Hant')")
        for method in ("String autoHighlightDone(", "String selectionRange(", "String settingsVersion(", "String libraryDeleteBody("):
            check(method in text, f"Generated AppLocalizations exposes {method[:-1]}")


# ---------------------------------------------------------------------------
# 3. Identifiers & channel contract
# ---------------------------------------------------------------------------


def read(rel: str) -> str:
    return open(os.path.join(ROOT, rel), encoding="utf-8").read()


def check_identifiers_and_channel() -> None:
    pubspec = read("pubspec.yaml")
    check(re.search(r"^name:\s*ring30\s*$", pubspec, re.M) is not None, "pubspec name is ring30")
    check("version: 1.0.0+1" in pubspec, "pubspec version 1.0.0+1")
    for dep in ("material_ui:", "flutter_localizations:", "shared_preferences:", "path_provider:", "file_picker:", "share_plus:", "audioplayers:", "flutter_launcher_icons:"):
        check(dep in pubspec, f"pubspec declares dependency {dep}")
    check("generate: true" in pubspec, "pubspec enables localization generation")

    gradle = read("android/app/build.gradle.kts")
    check('namespace = "com.tyu262.ring30"' in gradle, "Android namespace = com.tyu262.ring30")
    check('applicationId = "com.tyu262.ring30"' in gradle, "Android applicationId = com.tyu262.ring30")
    check(os.path.isfile(os.path.join(ROOT, "android/app/src/main/kotlin/com/tyu262/ring30/MainActivity.kt")), "MainActivity.kt is in the com.tyu262.ring30 package folder")
    check("package com.tyu262.ring30" in read("android/app/src/main/kotlin/com/tyu262/ring30/MainActivity.kt"), "MainActivity.kt package declaration")
    check("package com.tyu262.ring30" in read("android/app/src/main/kotlin/com/tyu262/ring30/AudioHelper.kt"), "AudioHelper.kt package declaration")

    pbx = read("ios/Runner.xcodeproj/project.pbxproj")
    bundle_ids = set(re.findall(r"PRODUCT_BUNDLE_IDENTIFIER = ([^;]+);", pbx))
    check(all(b.startswith("com.tyu262.ring30") for b in bundle_ids) and "com.tyu262.ring30" in bundle_ids, f"iOS PRODUCT_BUNDLE_IDENTIFIER values: {sorted(bundle_ids)}")
    check("{{" not in pbx, "Xcode project has no leftover template variables")
    for marker, label in (
        ("AppDelegate.swift in Sources", "AppDelegate.swift in Sources"),
        ("SceneDelegate.swift in Sources", "SceneDelegate.swift in Sources"),
        ("AudioHelper.swift in Sources", "AudioHelper.swift in Sources"),
        ("AudioHelper.swift */,", "AudioHelper.swift in Runner group"),
    ):
        check(pbx.count(marker) >= 1, f"Xcode project includes {label}")
    check(pbx.count("AudioHelper.swift") == 6, f"AudioHelper.swift referenced in pbxproj build file, file ref, group and sources phase ({pbx.count('AudioHelper.swift')} tokens)")
    check("7A30A0012F1A000100A1B2C3 /* AudioHelper.swift in Sources */ = {isa = PBXBuildFile; fileRef = 7A30A0022F1A000100A1B2C3 /* AudioHelper.swift */; };" in pbx, "AudioHelper.swift PBXBuildFile entry is well-formed")
    check("7A30A0022F1A000100A1B2C3 /* AudioHelper.swift */ = {isa = PBXFileReference;" in pbx, "AudioHelper.swift PBXFileReference entry is well-formed")
    check("\t\t\t\t7A30A0012F1A000100A1B2C3 /* AudioHelper.swift in Sources */," in pbx, "AudioHelper.swift is compiled in the Runner Sources phase")
    check("\t\t\t\t7A30A0022F1A000100A1B2C3 /* AudioHelper.swift */," in pbx, "AudioHelper.swift is listed in the Runner group")

    # Channel contract
    dart_channel = read("lib/services/audio_processor.dart")
    kotlin = read("android/app/src/main/kotlin/com/tyu262/ring30/MainActivity.kt")
    swift = read("ios/Runner/AudioHelper.swift")
    check(re.search(r"channelName\s*=\s*['\"]com\.tyu262\.ring30/audio['\"]", dart_channel) is not None, "Dart channel name is com.tyu262.ring30/audio")
    check('CHANNEL = "com.tyu262.ring30/audio"' in kotlin, "Kotlin channel name matches Dart")
    check('channelName = "com.tyu262.ring30/audio"' in swift, "Swift channel name matches Dart")
    for method in ('"analyze"', '"export"', '"setAsRingtone"', '"setAsNotification"', '"canWriteSettings"', '"openWriteSettings"'):
        check(method in kotlin, f"Kotlin handles {method}")
    check('"analyze"' in swift and '"export"' in swift, "Swift handles analyze + export")
    check(dart_channel.count("'analyze'") >= 1 and dart_channel.count("'export'") >= 1, "Dart AudioProcessor calls both analyze and export methods")
    setter = read("lib/services/ringtone_setter.dart")
    for method in ("'setAsRingtone'", "'setAsNotification'", "'canWriteSettings'", "'openWriteSettings'"):
        check(method in setter, f"Dart RingtoneSetter invokes {method}")
    # argument contract
    for key in ("'inputPath'", "'outputPath'", "'startMs'", "'endMs'", "'fadeInMs'", "'fadeOutMs'", "'volumeBoost'"):
        check(key in read("lib/models/audio_models.dart"), f"ExportRequest sends {key}")
    for key in ('"inputPath"', '"outputPath"', '"startMs"', '"endMs"', '"fadeInMs"', '"fadeOutMs"', '"volumeBoost"'):
        check(key in kotlin, f"Kotlin reads argument {key}")
    check('args["volumeBoost"]' in swift and 'args["fadeInMs"]' in swift and 'args["peakCount"]' in swift, "Swift reads the same channel arguments")


# ---------------------------------------------------------------------------
# 4. Platform files
# ---------------------------------------------------------------------------


def check_platform_files() -> None:
    manifest = read("android/app/src/main/AndroidManifest.xml")
    check("android.permission.WRITE_SETTINGS" in manifest, "AndroidManifest declares WRITE_SETTINGS")
    check("android.permission.INTERNET" not in manifest, "Release AndroidManifest has NO INTERNET permission")
    check('android:label="Ring30"' in manifest, "Android launcher label Ring30")
    check("READ_EXTERNAL_STORAGE" in manifest and 'maxSdkVersion="32"' in manifest, "Legacy READ_EXTERNAL_STORAGE limited to API ≤32")
    check("WRITE_EXTERNAL_STORAGE" in manifest and 'maxSdkVersion="28"' in manifest, "Legacy WRITE_EXTERNAL_STORAGE limited to API ≤28")
    debug_manifest = read("android/app/src/debug/AndroidManifest.xml")
    check("android.permission.INTERNET" in debug_manifest, "Debug manifest keeps INTERNET for hot reload")

    for rel in (
        "android/settings.gradle.kts",
        "android/build.gradle.kts",
        "android/gradle.properties",
        "android/gradle/wrapper/gradle-wrapper.properties",
        "android/app/src/main/res/values/styles.xml",
        "android/app/src/main/res/values-night/styles.xml",
        "android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml",
        "android/app/src/main/res/mipmap-anydpi-v33/ic_launcher.xml",
    ):
        check(os.path.isfile(os.path.join(ROOT, rel)), f"Exists: {rel}")
    check("monochrome" in read("android/app/src/main/res/mipmap-anydpi-v33/ic_launcher.xml"), "Adaptive icon (API 33+) declares monochrome layer")
    gradle_props = read("android/gradle.properties")
    check("android.useAndroidX=true" in gradle_props, "gradle.properties enables AndroidX")

    with open(os.path.join(ROOT, "ios/Runner/Info.plist"), "rb") as fh:
        plist = plistlib.load(fh)
    check(plist.get("CFBundleDisplayName") == "Ring30", "Info.plist CFBundleDisplayName = Ring30")
    check(plist.get("LSSupportsOpeningDocumentsInPlace") is True, "Info.plist LSSupportsOpeningDocumentsInPlace = true")
    check(plist.get("UIFileSharingEnabled") is True, "Info.plist UIFileSharingEnabled = true")
    check(plist.get("ITSAppUsesNonExemptEncryption") is False, "Info.plist ITSAppUsesNonExemptEncryption = false")
    locs = plist.get("CFBundleLocalizations", [])
    check(locs == ["en", "ko", "ja", "zh-Hans", "zh-Hant"], f"Info.plist CFBundleLocalizations covers 5 languages ({locs})")
    usage = plist.get("NSPhotoLibraryUsageDescription", {})
    check(isinstance(usage, dict) and sorted(usage.keys()) == ["en", "ja", "ko", "zh-Hans", "zh-Hant"], "NSPhotoLibraryUsageDescription localized in 5 languages")
    check(all(isinstance(v, str) and len(v) > 20 for v in usage.values()), "Every localized usage description is non-trivial")
    check("UIApplicationSceneManifest" in plist, "Info.plist keeps the UIScene manifest (Flutter 3.50 SceneDelegate)")
    for rel in (
        "ios/Runner/AppDelegate.swift",
        "ios/Runner/SceneDelegate.swift",
        "ios/Runner/AudioHelper.swift",
        "ios/Runner/Runner-Bridging-Header.h",
        "ios/Runner/Assets.xcassets/AppIcon.appiconset/Contents.json",
        "ios/Runner/Base.lproj/LaunchScreen.storyboard",
        "ios/Runner/Base.lproj/Main.storyboard",
        "ios/Runner.xcodeproj/project.pbxproj",
        "ios/Runner.xcodeproj/xcshareddata/xcschemes/Runner.xcscheme",
        "ios/Runner.xcworkspace/contents.xcworkspacedata",
        "ios/Flutter/Debug.xcconfig",
        "ios/Flutter/Release.xcconfig",
        "ios/Flutter/AppFrameworkInfo.plist",
    ):
        check(os.path.isfile(os.path.join(ROOT, rel)), f"Exists: {rel}")
    app_delegate = read("ios/Runner/AppDelegate.swift")
    check("AudioHelper()" in app_delegate and "audioHelper.register(with:" in app_delegate, "AppDelegate registers AudioHelper")
    check("GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)" in app_delegate, "AppDelegate registers generated plugins")
    swift = read("ios/Runner/AudioHelper.swift")
    for token in ("AVAssetReader", "AVAssetReaderTrackOutput", "AVAudioFile", "kAudioFormatMPEG4AAC", "AVAudioPCMBuffer"):
        check(token in swift, f"Swift AudioHelper uses {token}")


# ---------------------------------------------------------------------------
# 5. Icons
# ---------------------------------------------------------------------------


def png_info(path: str) -> tuple[int, int, int]:
    with open(path, "rb") as fh:
        sig = fh.read(8)
        if sig != b"\x89PNG\r\n\x1a\n":
            raise ValueError("not a PNG")
        _length = fh.read(4)
        chunk_type = fh.read(4)
        if chunk_type != b"IHDR":
            raise ValueError("missing IHDR")
        width, height, _bit, color_type = struct.unpack(">IIBB", fh.read(10))
        return width, height, color_type


def check_icons() -> None:
    master = os.path.join(ROOT, "assets/icon/ring30_icon.png")
    if not check(os.path.isfile(master), "Master icon exists: assets/icon/ring30_icon.png"):
        return
    w, h, ctype = png_info(master)
    check((w, h) == (1024, 1024), f"Master icon is 1024x1024 (got {w}x{h})")
    check(ctype == 2, f"Master icon is opaque RGB (PNG color type 2, got {ctype})")
    fg = os.path.join(ROOT, "assets/icon/ring30_icon_foreground.png")
    w, h, ctype = png_info(fg)
    check((w, h) == (1024, 1024) and ctype == 6, f"Adaptive foreground is 1024x1024 RGBA with transparency (got {w}x{h} type {ctype})")
    bg = os.path.join(ROOT, "assets/icon/ring30_icon_background.png")
    w, h, ctype = png_info(bg)
    check((w, h) == (1024, 1024) and ctype == 2, "Adaptive background is 1024x1024 opaque")
    mono = os.path.join(ROOT, "assets/icon/ring30_icon_monochrome.png")
    w, h, ctype = png_info(mono)
    check((w, h) == (1024, 1024) and ctype == 6, "Monochrome icon is 1024x1024 RGBA")

    # Android mipmaps
    res = os.path.join(ROOT, "android/app/src/main/res")
    densities = {"mdpi": (48, 108), "hdpi": (72, 162), "xhdpi": (96, 216), "xxhdpi": (144, 324), "xxxhdpi": (192, 432)}
    android_ok = True
    for dpi, (legacy, adaptive) in densities.items():
        checks = {
            f"mipmap-{dpi}/ic_launcher.png": (legacy, legacy, 2),
            f"mipmap-{dpi}/ic_launcher_foreground.png": (adaptive, adaptive, 6),
            f"mipmap-{dpi}/ic_launcher_background.png": (adaptive, adaptive, 2),
            f"mipmap-{dpi}/ic_launcher_monochrome.png": (adaptive, adaptive, 6),
        }
        for rel, expected in checks.items():
            path = os.path.join(res, rel)
            if not os.path.isfile(path):
                android_ok = False
                fail(f"Missing Android icon: {rel}")
                continue
            info = png_info(path)
            if info != expected:
                android_ok = False
                fail(f"Android icon {rel} expected {expected}, got {info}")
    if android_ok:
        ok("Android mipmaps present at 5 densities (legacy + adaptive foreground/background/monochrome)")

    # iOS AppIcon set
    appicon = os.path.join(ROOT, "ios/Runner/Assets.xcassets/AppIcon.appiconset")
    contents = json.load(open(os.path.join(appicon, "Contents.json"), encoding="utf-8"))
    ios_ok = True
    expected_sizes: dict[str, int] = {}
    for image in contents["images"]:
        filename = image.get("filename")
        if not filename:
            continue
        scale = float(image.get("scale", "1x").rstrip("x"))
        base = float(image["size"].split("x")[0])
        px = int(round(base * scale))
        expected_sizes[filename] = px
    for filename, px in expected_sizes.items():
        path = os.path.join(appicon, filename)
        if not os.path.isfile(path):
            ios_ok = False
            fail(f"Missing iOS icon file: {filename}")
            continue
        w, h, ctype = png_info(path)
        if (w, h) != (px, px) or ctype != 2:
            ios_ok = False
            fail(f"iOS icon {filename}: expected {px}x{px} opaque, got {w}x{h} type {ctype}")
    if ios_ok:
        ok(f"iOS AppIcon set complete ({len(expected_sizes)} files, all opaque, exact sizes)")

    launch = os.path.join(ROOT, "ios/Runner/Assets.xcassets/LaunchImage.imageset")
    for name in ("LaunchImage.png", "LaunchImage@2x.png", "LaunchImage@3x.png"):
        check(os.path.isfile(os.path.join(launch, name)), f"Launch image exists: {name}")


# ---------------------------------------------------------------------------
# 6. Docs, store package, CI
# ---------------------------------------------------------------------------


def check_docs() -> None:
    for rel in (
        "README.md",
        "store/listings.md",
        "ci/build-android.yml",
        "ci/build-ios.yml",
        "l10n.yaml",
        "analysis_options.yaml",
        ".gitignore",
        "tools/generate_icon.py",
        "tools/verify_project.py",
        "assets/icon/ring30_icon.png",
    ):
        check(os.path.isfile(os.path.join(ROOT, rel)), f"Exists: {rel}")

    listings = read("store/listings.md")
    for needle in ("Ring30 - 원탭 벨소리 메이커", "Ring30 - Ringtone Maker", "Ring30 - 着信音メーカー", "Ring30 - 铃声制作", "Ring30 - 鈴聲製作", "₩1,000", "$0.99", "¥150", "NT$30", "HK$8", "Data Not Collected"):
        check(needle in listings, f"Store listing contains: {needle}")

    # Store character limits (App Store name ≤30, subtitle ≤30, keywords ≤100)
    def field(pattern: str, limit: int, label: str) -> None:
        for m in re.finditer(pattern, listings):
            value = m.group(1).strip("` ")
            check(len(value) <= limit, f"{label} ≤ {limit} chars: {value!r} ({len(value)})")

    field(r"\*\*앱 이름 \([^)]*\)\*\*: `([^`]+)`", 30, "App name (ko)")
    field(r"\*\*App Name \([^)]*\)\*\*: `([^`]+)`", 30, "App name (en)")
    field(r"\*\*アプリ名 \([^)]*\)\*\*: `([^`]+)`", 30, "App name (ja)")
    field(r"\*\*App 名称 \([^)]*\)\*\*: `([^`]+)`", 30, "App name (zh-Hans)")
    field(r"\*\*App 名稱 \([^)]*\)\*\*: `([^`]+)`", 30, "App name (zh-Hant)")
    field(r"\*\*부제 \([^)]*\)\*\*: `([^`]+)`", 30, "Subtitle (ko)")
    field(r"\*\*Subtitle \([^)]*\)\*\*: `([^`]+)`", 30, "Subtitle (en)")
    field(r"\*\*サブタイトル \([^)]*\)\*\*: `([^`]+)`", 30, "Subtitle (ja)")
    field(r"\*\*副标题 \([^)]*\)\*\*: `([^`]+)`", 30, "Subtitle (zh-Hans)")
    field(r"\*\*副標題 \([^)]*\)\*\*: `([^`]+)`", 30, "Subtitle (zh-Hant)")

    # Keyword lines directly after the "키워드/Keywords/キーワード/关键词/關鍵字" labels
    for m in re.finditer(r"(?:키워드|Keywords|キーワード|关键词|關鍵字) \([^)]*\)\*\*:\s*\n\s*```\s*\n([^\n]+)\n\s*```", listings):
        value = m.group(1).strip()
        check(len(value) <= 100, f"Keywords ≤ 100 chars: {value!r} ({len(value)})")

    android_ci = read("ci/build-android.yml")
    check("flutter test" in android_ci and "flutter build apk --release" in android_ci and "flutter build appbundle --release" in android_ci, "Android CI runs tests and builds APK + AAB")
    ios_ci = read("ci/build-ios.yml")
    check("flutter test" in ios_ci and "flutter build ios --release --no-codesign" in ios_ci and "Ring30-unsigned.ipa" in ios_ci, "iOS CI runs tests and packages an unsigned IPA")

    readme = read("README.md")
    for needle in ("flutter pub get", "flutter gen-l10n", "flutter build apk", "flutter build appbundle", ".github/workflows", "GarageBand", "WRITE_SETTINGS"):
        check(needle in readme, f"README mentions: {needle}")


def main() -> int:
    check_localizations()
    check_dart_sources()
    check_identifiers_and_channel()
    check_platform_files()
    check_icons()
    check_docs()

    print("=" * 72)
    print(f"Ring30 verification: {len(PASSES)} passed, {len(FAILURES)} failed")
    print("=" * 72)
    if FAILURES:
        print("\nFAILURES:")
        for item in FAILURES:
            print("  ✗", item)
        return 1
    print("All checks passed.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
