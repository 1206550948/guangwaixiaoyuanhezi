#!/usr/bin/env python3
"""构建并签名「广外校园盒子」Android APK（纯 javac + d8，不依赖 Gradle）。

用法（任意目录）：
    python android/build_apk.py
    ANDROID_HOME=/path/to/sdk JAVA_HOME=/path/to/jdk17 python3 android/build_apk.py

依赖：
    - Android SDK：build-tools（含 aapt2 / d8 / zipalign / apksigner）与任一 platforms/android-XX
    - JDK 8+（javac / jar / keytool；javac 需支持 -source 8 -target 8）

输出：
    dist/GXUFLCampusBox-android-v<versionName>.apk
"""
from __future__ import annotations

import hashlib
import os
import re
import shutil
import subprocess
import sys
import tempfile
import zipfile
from pathlib import Path

HERE = Path(os.path.abspath(__file__)).parent
ROOT = HERE.parent

KEYSTORE = HERE / "gxufl-campus-box-release.keystore"
KEY_ALIAS = "gxufl-campus-box"
KEY_PASS = "gxufl-campus-2026"

IS_WINDOWS = os.name == "nt"


def find_sdk() -> Path:
    candidates = []
    for name in ("ANDROID_HOME", "ANDROID_SDK_ROOT"):
        value = os.environ.get(name)
        if value:
            candidates.append(Path(value))
    candidates.append(Path.home() / "AppData" / "Local" / "Android" / "Sdk")
    candidates.append(Path.home() / "Android" / "Sdk")
    for path in candidates:
        if (path / "platforms").is_dir() and (path / "build-tools").is_dir():
            return path
    raise SystemExit("找不到 Android SDK：请设置 ANDROID_HOME（需要 platforms 与 build-tools）")


def find_jdk_bin() -> Path:
    java_home = os.environ.get("JAVA_HOME")
    if java_home:
        bin_dir = Path(java_home) / "bin"
        if (bin_dir / exe("javac")).is_file():
            return bin_dir
    javac = shutil.which("javac")
    if javac:
        return Path(javac).resolve().parent
    raise SystemExit("找不到 JDK：请设置 JAVA_HOME 或把 javac 加入 PATH")


def exe(name: str) -> str:
    return name + (".exe" if IS_WINDOWS else "")


def tool(build_tools: Path, name: str) -> Path:
    for suffix in (".exe", ".bat", ""):
        candidate = build_tools / (name + suffix)
        if candidate.is_file():
            return candidate
    raise SystemExit(f"build-tools 缺少 {name}: {build_tools}")


def run(args, env=None, echo=True) -> None:
    if echo:
        printable = " ".join(str(a) for a in args)
        print(">", printable[:400])
    subprocess.run([str(a) for a in args], check=True, env=env)


def newest_dir(parent: Path, pattern: str) -> Path:
    dirs = sorted([p for p in parent.glob(pattern) if p.is_dir()],
                  key=lambda p: [int(x) if x.isdigit() else x for x in re.split(r"(\d+)", p.name)])
    if not dirs:
        raise SystemExit(f"{parent} 下没有匹配 {pattern} 的目录")
    return dirs[-1]


def main() -> None:
    sdk = find_sdk()
    jdk_bin = find_jdk_bin()
    build_tools = newest_dir(sdk / "build-tools", "*")
    platform = newest_dir(sdk / "platforms", "android-*")
    android_jar = platform / "android.jar"
    if not android_jar.is_file():
        raise SystemExit(f"找不到 android.jar: {android_jar}")

    # 所有构建动作都在 android 目录下的 .android-build 完成（该目录已加入 .gitignore）。
    work = HERE
    build_dir = HERE / ".android-build"
    if any(ord(ch) > 127 for ch in str(HERE)):
        raise SystemExit("aapt2 不支持含中文的路径：请把仓库放到纯英文路径，或为 android 目录创建 ASCII 联接后再运行。")

    manifest = (work / "AndroidManifest.xml").read_text(encoding="utf-8")
    version_name = re.search(r'android:versionName="([^"]+)"', manifest).group(1)
    version_code = re.search(r'android:versionCode="(\d+)"', manifest).group(1)
    print(f"SDK={sdk}\nbuild-tools={build_tools.name}\nplatform={platform.name}\nversion={version_name} ({version_code})")

    build = build_dir
    if build.exists():
        shutil.rmtree(build)
    for name in ("gen", "classes", "dex"):
        (build / name).mkdir(parents=True, exist_ok=True)

    env = os.environ.copy()
    if os.environ.get("JAVA_HOME"):
        env["JAVA_HOME"] = os.environ["JAVA_HOME"]
    else:
        env["JAVA_HOME"] = str(jdk_bin.parent)

    aapt2 = tool(build_tools, "aapt2")
    d8 = tool(build_tools, "d8")
    zipalign = tool(build_tools, "zipalign")
    apksigner = tool(build_tools, "apksigner")

    # 1) 编译资源
    res_zip = build / "res.zip"
    run([aapt2, "compile", "--dir", work / "res", "-o", res_zip])

    # 2) 链接资源 + 生成 R.java + 打入 assets
    base_apk = build / "base-unaligned.apk"
    run([
        aapt2, "link",
        "-o", base_apk,
        "-I", android_jar,
        "--manifest", work / "AndroidManifest.xml",
        "-A", work / "assets",
        "--java", build / "gen",
        "--min-sdk-version", "21",
        "--target-sdk-version", "34",
        "--version-code", version_code,
        "--version-name", version_name,
        "--auto-add-overlay",
        res_zip,
    ])

    # 3) 编译 Java：核心层（纯 Java）+ Android 层 + R.java
    sources = sorted((work / "src").rglob("*.java")) + sorted((build / "gen").rglob("*.java"))
    source_list = build / "sources.txt"
    source_list.write_text("\n".join(f'"{p.as_posix()}"' for p in sources), encoding="utf-8")
    run([
        jdk_bin / exe("javac"), "-encoding", "UTF-8",
        "-source", "8", "-target", "8", "-Xlint:-options", "-nowarn",
        "-classpath", android_jar,
        "-d", build / "classes",
        f"@{source_list}",
    ], env)

    run([jdk_bin / exe("jar"), "cf", build / "classes.jar", "-C", build / "classes", "."], env, echo=False)

    # 4) 转 DEX（min-api 21，支持 Android 5.0+）
    run([
        d8, "--release", "--min-api", "21", "--lib", android_jar,
        "--output", build / "dex", build / "classes.jar",
    ], env)
    dex_file = build / "dex" / "classes.dex"
    if not dex_file.is_file():
        raise SystemExit("d8 没有生成 classes.dex")

    # 5) 合并 dex 与资源包
    with zipfile.ZipFile(base_apk, "r") as zin, zipfile.ZipFile(
        build / "with-dex-unaligned.apk", "w", compression=zipfile.ZIP_DEFLATED, compresslevel=9
    ) as zout:
        for info in zin.infolist():
            new_info = zipfile.ZipInfo(info.filename, date_time=info.date_time)
            new_info.compress_type = zipfile.ZIP_DEFLATED
            new_info.external_attr = info.external_attr
            zout.writestr(new_info, zin.read(info.filename))
        zout.write(dex_file, "classes.dex", compress_type=zipfile.ZIP_DEFLATED)

    # 6) 对齐 + 签名
    aligned = build / "with-dex-aligned.apk"
    run([zipalign, "-p", "-f", "4", build / "with-dex-unaligned.apk", aligned])
    run([zipalign, "-c", "4", aligned])

    keystore = work / KEYSTORE.name
    if not keystore.exists():
        run([
            jdk_bin / exe("keytool"), "-genkeypair", "-noprompt",
            "-keystore", keystore, "-storetype", "PKCS12", "-alias", KEY_ALIAS,
            "-keyalg", "RSA", "-keysize", "2048", "-validity", "10000",
            "-storepass", KEY_PASS, "-keypass", KEY_PASS,
            "-dname", "CN=GXUFL Campus Box, OU=Unofficial, O=keyzzz, L=Nanning, ST=Guangxi, C=CN",
        ], env)
    signed = build / "signed.apk"
    run([
        apksigner, "sign",
        "--ks", keystore, "--ks-key-alias", KEY_ALIAS,
        "--ks-pass", f"pass:{KEY_PASS}", "--key-pass", f"pass:{KEY_PASS}",
        "--out", signed, aligned,
    ], env)
    run([apksigner, "verify", "--verbose", "--print-certs", signed], env)

    out_dir = ROOT / "dist"
    out_dir.mkdir(parents=True, exist_ok=True)
    output = out_dir / f"GXUFLCampusBox-android-v{version_name}.apk"
    shutil.copyfile(signed, output)
    data = output.read_bytes()
    print(f"Built: {output}")
    print(f"Size: {len(data)} bytes")
    print(f"SHA-256: {hashlib.sha256(data).hexdigest()}")


if __name__ == "__main__":
    main()
