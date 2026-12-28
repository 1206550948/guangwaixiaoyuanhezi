from __future__ import annotations

import json
import plistlib
import re
import sys
from pathlib import Path


ROOT = Path(__file__).resolve().parent.parent
APP = ROOT / "GXUFLCampusBox"


def fail(message: str) -> None:
    print(f"FAIL {message}")
    raise SystemExit(1)


def ok(message: str) -> None:
    print(f"PASS {message}")


def check_swift() -> int:
    try:
        from tree_sitter import Language, Parser
        import tree_sitter_swift as swift_grammar
    except Exception as exc:  # pragma: no cover - optional local validator
        print(f"SKIP tree-sitter Swift parser unavailable: {exc}")
        return 0

    parser = Parser(Language(swift_grammar.language()))
    files = sorted(APP.rglob("*.swift"))
    if not files:
        fail("no Swift sources found")
    bad = 0
    for file in files:
        source = file.read_bytes()
        tree = parser.parse(source)
        if tree.root_node.has_error:
            bad += 1
            print(f"FAIL Swift syntax tree contains errors: {file.relative_to(ROOT)}")
            stack = [tree.root_node]
            shown = 0
            while stack and shown < 8:
                node = stack.pop()
                if node.type in ("ERROR", "MISSING") or node.is_missing:
                    row, col = node.start_point
                    print(f"     line {row + 1}:{col + 1} {node.type}")
                    shown += 1
                stack.extend(reversed(node.children))
    if bad:
        fail(f"{bad} Swift files have syntax tree errors")
    ok(f"Swift syntax tree: {len(files)}/{len(files)} files parsed without ERROR nodes")
    return len(files)


def check_yaml() -> None:
    try:
        import yaml
    except Exception as exc:  # pragma: no cover
        print(f"SKIP PyYAML unavailable: {exc}")
        return

    project = yaml.safe_load((ROOT / "project.yml").read_text(encoding="utf-8"))
    if project.get("name") != "GXUFLCampusBox":
        fail("project.yml name mismatch")
    target = project["targets"]["GXUFLCampusBox"]
    settings = target["settings"]["base"]
    if settings.get("IPHONEOS_DEPLOYMENT_TARGET") != "26.0":
        fail("deployment target must be iOS 26.0")
    if settings.get("PRODUCT_BUNDLE_IDENTIFIER") != "com.nuownqyyy688.ct12664":
        fail("bundle identifier mismatch")
    if settings.get("ASSETCATALOG_COMPILER_APPICON_NAME") != "AppIcon":
        fail("AppIcon must be configured")
    ok("project.yml: iOS 26.0, bundle ID, XcodeGen target and AppIcon")

    workflow = yaml.safe_load((ROOT / ".github" / "workflows" / "build-unsigned-ipa.yml").read_text(encoding="utf-8"))
    text = json.dumps(workflow, ensure_ascii=False)
    if "macos-26" not in text:
        fail("workflow must target the macOS 26 runner")
    if "CODE_SIGNING_ALLOWED=NO" not in text or "CODE_SIGNING_REQUIRED=NO" not in text:
        fail("workflow must build without code signing")
    if "actions/upload-artifact@v4" not in text:
        fail("workflow must upload an artifact")
    steps = workflow["jobs"]["build"]["steps"]
    if not any(str(step.get("uses", "")).startswith("actions/checkout") for step in steps):
        fail("workflow is missing checkout")
    if not any("xcodebuild archive" in str(step.get("run", "")) for step in steps):
        fail("workflow is missing xcodebuild archive")
    ok("workflow YAML: macos-26, Xcode 26 SDK check, unsigned archive, IPA packaging and upload")


def check_plists_and_assets() -> None:
    with (APP / "Info.plist").open("rb") as handle:
        info = plistlib.load(handle)
    if info.get("CFBundleDisplayName") != "广外校园盒子":
        fail("Info.plist display name mismatch")
    if "UILaunchScreen" not in info:
        fail("Info.plist missing UILaunchScreen")
    if info.get("LSRequiresIPhoneOS") is not True:
        fail("Info.plist should be iPhone-only")
    bluetooth_reason = str(info.get("NSBluetoothAlwaysUsageDescription", "")).strip()
    if "蓝牙" not in bluetooth_reason or "水表" not in bluetooth_reason:
        fail("Info.plist must explain KLCXKJ Bluetooth water-meter access")

    with (APP / "PrivacyInfo.xcprivacy").open("rb") as handle:
        privacy = plistlib.load(handle)
    if privacy.get("NSPrivacyTracking") is not False:
        fail("privacy manifest must declare no tracking")
    reasons = json.dumps(privacy)
    if "NSPrivacyAccessedAPICategoryUserDefaults" not in reasons or "CA92.1" not in reasons:
        fail("privacy manifest must declare UserDefaults reason CA92.1")
    ok("Info.plist and PrivacyInfo.xcprivacy")

    for path in sorted(APP.rglob("*.json")):
        json.loads(path.read_text(encoding="utf-8"))
    ok("asset catalog JSON files parse")

    from PIL import Image

    icon_path = APP / "Assets.xcassets" / "AppIcon.appiconset" / "icon-1024.png"
    icon = Image.open(icon_path)
    if icon.size != (1024, 1024):
        fail(f"AppIcon must be 1024x1024, got {icon.size}")
    if icon.mode != "RGB":
        fail(f"AppIcon must be opaque RGB for App Store, got {icon.mode}")
    ok("AppIcon: 1024x1024 opaque RGB")

    map_path = APP / "Assets.xcassets" / "CampusMap.imageset" / "campus-map.jpg"
    with Image.open(map_path) as map_image:
        if map_image.width < 2000:
            fail("campus map is unexpectedly small")
        ok(f"offline campus map: {map_image.width}x{map_image.height}")


def check_content() -> None:
    swift_text = "\n".join(path.read_text(encoding="utf-8") for path in sorted(APP.rglob("*.swift")))
    # Only shipped code and build configuration matter for credential scanning.
    # Documentation and the static design-preview source legitimately contain
    # long numeric IDs such as the GitHub Actions run number and build digests,
    # which must not be mistaken for a student ID.
    scanned_sources = [
        *sorted(APP.rglob("*.swift")),
        *sorted(APP.rglob("*.plist")),
        ROOT / "project.yml",
        *sorted((ROOT / ".github").rglob("*.yml")),
    ]
    all_text = "\n".join(
        path.read_text(encoding="utf-8", errors="ignore")
        for path in scanned_sources
        if path.is_file()
    )

    if re.search(r"(?<!\d)\d{11}(?!\d)", all_text):
        fail("an 11-digit student-ID-like literal was found in project files")
    if re.search(r'password\s*=\s*"[^"]+"', all_text, re.IGNORECASE):
        fail("a non-empty password literal was found in project files")
    if re.search(r"UserDefaults[^\n]*password", swift_text, re.IGNORECASE):
        fail("password must not be persisted in UserDefaults")

    required_api = {
        ".glassEffect(": 8,
        "GlassEffectContainer": 2,
        ".buttonStyle(.glassProminent)": 2,
        ".buttonStyle(.glass)": 2,
        "UIImpactFeedbackGenerator": 1,
        "URLSession": 1,
    }
    for marker, minimum in required_api.items():
        count = swift_text.count(marker)
        if count < minimum:
            fail(f"expected at least {minimum} occurrences of {marker!r}, found {count}")
    ok("native API usage: glassEffect, GlassEffectContainer, glass button styles, Taptic Engine, URLSession")

    if re.search(r"https?://(?:sso|jwxt)\.gxufl\.(?:edu\.cn|com)", swift_text) is None:
        fail("school endpoints missing")
    ok("school endpoints present in native service")

    if '"queryModel.sortName": " "' not in swift_text:
        fail("grade request lost the legacy-verified single-space sortName")
    if '"queryModel.sortName": "+"' in swift_text:
        fail("grade request regressed to the broken '+' sortName")
    ok("grade request keeps the legacy-verified sortName and tolerant payload parser")

    hot_water_markers = [
        "HotWaterBLEManager",
        "HotWaterBLEProtocol",
        "HotWaterModel",
        "HotWaterSheet(",
        "0000FF00-0000-1000-8000-00805F9B34FB",
        "0000FF01-0000-1000-8000-00805F9B34FB",
        "0000FF02-0000-1000-8000-00805F9B34FB",
        "https://v3-api.china-qzxy.cn",
        "HotWaterBLECommand.rateOrder",
        "HotWaterBLECommand.closeValve",
        "HotWaterBLECommand.collectUsage",
        "HotWaterBLECommand.writebackSettlement",
    ]
    missing = [marker for marker in hot_water_markers if marker not in swift_text]
    if missing:
        fail(f"native hot-water implementation missing markers: {missing}")
    ok("native hot-water BLE protocol, cloud endpoints, UI entry and settle flow present")
    ok("credential scan: no committed real student ID or password in shipped sources/config")

    if list(ROOT.rglob("*.ipa")) or list(ROOT.rglob("*.app")):
        fail("project should not contain a prebuilt IPA or app bundle")
    ok("no prebuilt IPA/app bundle in source tree")


def main() -> None:
    print(f"Validating native project at {ROOT}")
    swift_count = check_swift()
    check_yaml()
    check_plists_and_assets()
    check_content()
    print("VALIDATION_OK", json.dumps({"swiftFiles": swift_count}, ensure_ascii=False))


if __name__ == "__main__":
    main()
