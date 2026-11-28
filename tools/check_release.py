#!/usr/bin/env python3
"""Pre-flight check before uploading a build to the Connect IQ store."""

from __future__ import annotations

import re
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
ERRORS: list[str] = []
WARNINGS: list[str] = []


def error(message: str) -> None:
    ERRORS.append(message)


def warn(message: str) -> None:
    WARNINGS.append(message)


def read(path: Path) -> str:
    return path.read_text(encoding="utf-8")


def main() -> int:
    version = read(ROOT / "VERSION").strip()
    if not re.fullmatch(r"\d+\.\d+\.\d+", version):
        error(f"VERSION is not semver: {version!r}")

    makefile = read(ROOT / "Makefile")
    match = re.search(r"^DEVICES \?= (.+)$", makefile, re.MULTILINE)
    make_devices = match.group(1).split() if match else []
    match = re.search(r"^PROJECT \?= (.+)$", makefile, re.MULTILINE)
    project = match.group(1).strip() if match else "wake-me-at"

    manifest_path = ROOT / "manifest.xml"
    tree = ET.parse(manifest_path)
    ns = {"iq": "http://www.garmin.com/xml/connectiq"}
    app = tree.getroot().find("iq:application", ns)
    if app is None:
        error("manifest.xml has no application element")
        app = ET.Element("application")

    app_id = app.get("id", "")
    if not re.fullmatch(r"[0-9A-Fa-f]{32}", app_id):
        error(f"application id is not a 32-character UUID: {app_id!r}")
    if len(set(app_id.upper())) == 1:
        error("application id looks like a placeholder")

    min_api = app.get("minApiLevel", "")
    if not min_api:
        error("manifest.xml has no minApiLevel")
    else:
        try:
            if tuple(int(part) for part in min_api.split(".")) < (3, 2, 0):
                warn(f"minApiLevel is {min_api}; the app is tested at 3.2.0+")
        except ValueError:
            error(f"minApiLevel is not a version: {min_api!r}")

    products = [
        product.get("id")
        for product in tree.getroot().findall("iq:application/iq:products/iq:product", ns)
    ]
    if not products:
        error("manifest.xml has no products")
    for device in make_devices:
        if device not in products:
            error(f"Makefile device {device} is missing from manifest.xml")
    for device in products:
        if device not in make_devices:
            warn(f"manifest product {device} is not in Makefile DEVICES")

    permissions = [
        permission.get("id")
        for permission in tree.getroot().findall(
            "iq:application/iq:permissions/iq:uses-permission", ns
        )
    ]
    if "Positioning" not in permissions:
        error("Positioning permission is missing from manifest.xml")
    for permission in permissions:
        if permission != "Positioning":
            warn(f"unexpected permission: {permission}")

    package = ROOT / "dist" / f"{project}-{version}.iq"
    if not package.exists():
        error(f"missing package: {package.relative_to(ROOT)}")
    elif package.stat().st_size < 50_000:
        error(f"package is suspiciously small: {package.stat().st_size} bytes")

    required_store_files = [
        "listing.md",
        "privacy-policy.md",
        "checklist.md",
        "assets/icon-500.png",
        "assets/hero-1440x720.png",
    ]
    for name in required_store_files:
        path = ROOT / "store" / name
        if not path.exists():
            error(f"missing store file: store/{name}")

    screenshot_total = 0
    for device in products:
        screenshots = [
            path
            for path in (ROOT / "store" / "screenshots" / device).glob("*")
            if path.suffix.lower() in {".png", ".jpg", ".jpeg"}
        ]
        screenshot_total += len(screenshots)
        if not screenshots:
            error(f"store/screenshots/{device} has no PNG/JPG screenshots")
    if screenshot_total < 2:
        error(f"store/screenshots needs at least 2 images (found {screenshot_total})")

    for name in ("listing.md", "privacy-policy.md"):
        path = ROOT / "store" / name
        if path.exists() and "TODO" in read(path):
            warn(f"store/{name} still contains TODO placeholders")

    print(f"App:      {app.get('name', '?')}")
    print(f"ID:       {app_id}")
    print(f"Version:  {version}")
    print(f"Products: {', '.join(products)}")
    print(f"Package:  {package.relative_to(ROOT)}"
          f" ({package.stat().st_size if package.exists() else 0} bytes)")
    print()

    for message in WARNINGS:
        print(f"WARNING: {message}")
    for message in ERRORS:
        print(f"ERROR:   {message}")

    if ERRORS:
        print(f"\n{len(ERRORS)} error(s), {len(WARNINGS)} warning(s)")
        return 1

    print(f"Ready to upload ({len(WARNINGS)} warning(s))")
    return 0


if __name__ == "__main__":
    sys.exit(main())
