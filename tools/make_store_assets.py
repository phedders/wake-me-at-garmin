#!/usr/bin/env python3
"""Generate Connect IQ store assets (icon, on-device icon, hero image)."""

from __future__ import annotations

from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
ASSETS = ROOT / "store" / "assets"
SCREENSHOTS = ROOT / "store" / "screenshots"
NAVY = (11, 42, 74, 255)
WHITE = (255, 255, 255, 255)
RED = (230, 40, 40, 255)
MUTED = (201, 214, 232, 255)
DIM = (127, 147, 173, 255)


def bell(img: Image.Image, size: int, padding: int) -> None:
    """Draw the alarm bell on a square canvas."""
    d = ImageDraw.Draw(img)
    s = size - padding * 2
    x0 = padding
    y0 = padding

    def px(v: float) -> float:
        return x0 + s * v / 64.0

    def py(v: float) -> float:
        return y0 + s * v / 64.0

    # Dome.
    d.pieslice(
        [px(17), py(11), px(47), py(45)],
        180,
        360,
        fill=WHITE,
    )
    # Body.
    d.rectangle([px(17), py(28), px(47), py(42)], fill=WHITE)
    # Flared base.
    d.polygon(
        [(px(10), py(45)), (px(54), py(45)), (px(46), py(38)), (px(18), py(38))],
        fill=WHITE,
    )
    # Clapper.
    d.ellipse([px(27), py(46), px(37), py(56)], fill=WHITE)
    # Notification dot.
    d.ellipse([px(44), py(6), px(58), py(20)], fill=RED)


def make_icon(size: int, path: Path) -> None:
    img = Image.new("RGBA", (size, size), NAVY)
    bell(img, size, max(10, int(size * 0.06)))
    img.convert("RGB").save(path, "PNG", optimize=True)
    print(f"wrote {path.relative_to(ROOT)} ({size}x{size})")


def find_font(bold: bool, size: int) -> ImageFont.FreeTypeFont:
    names = ["DejaVuSans-Bold.ttf" if bold else "DejaVuSans.ttf"]
    for name in names:
        for base in ("/usr/share/fonts/truetype/dejavu", "/usr/share/fonts/TTF"):
            path = Path(base) / name
            if path.exists():
                return ImageFont.truetype(str(path), size)
    return ImageFont.load_default()


def find_screenshot() -> Path | None:
    for device in ("venu445mm", "vivoactive4"):
        folder = SCREENSHOTS / device
        if not folder.exists():
            continue
        for path in sorted(folder.glob("*")):
            if path.suffix.lower() in {".png", ".jpg", ".jpeg"}:
                return path
    return None


def circular(img: Image.Image, diameter: int) -> Image.Image:
    img = img.convert("RGBA").resize((diameter, diameter), Image.LANCZOS)
    mask = Image.new("L", (diameter, diameter), 0)
    ImageDraw.Draw(mask).ellipse((0, 0, diameter - 1, diameter - 1), fill=255)
    out = Image.new("RGBA", (diameter, diameter), (0, 0, 0, 0))
    out.paste(img, (0, 0), mask)
    return out


def make_hero(path: Path) -> None:
    img = Image.new("RGB", (1440, 720), NAVY)
    d = ImageDraw.Draw(img)

    # Subtle accent band.
    d.rectangle([0, 640, 1440, 720], fill=(8, 33, 59))

    icon_size = 128
    icon = Image.new("RGBA", (icon_size, icon_size), NAVY)
    bell(icon, icon_size, 8)
    img.paste(icon.convert("RGB"), (96, 96))

    title_font = find_font(True, 96)
    subtitle_font = find_font(False, 40)
    small_font = find_font(False, 24)

    d.text((250, 112), "Wake Me At", font=title_font, fill=WHITE)
    d.text(
        (252, 242),
        "Wake up before your stop.",
        font=subtitle_font,
        fill=MUTED,
    )
    d.text(
        (252, 312),
        "UK rail proximity alarm  ·  Venu 4  ·  Vivoactive 4",
        font=small_font,
        fill=DIM,
    )
    d.text(
        (96, 656),
        "Adaptive GPS  ·  Vibrate / sound  ·  Works offline",
        font=small_font,
        fill=MUTED,
    )

    screenshot = find_screenshot()
    if screenshot is not None:
        diameter = 420
        watch = circular(Image.open(screenshot), diameter)
        x = 948
        y = 150
        d.ellipse([x - 10, y - 10, x + diameter + 10, y + diameter + 10],
                  outline=(40, 72, 108), width=6)
        img.paste(watch.convert("RGB"), (x, y), watch)
    else:
        # Placeholder watch dial.
        x = 948
        y = 150
        d.ellipse([x, y, x + 420, y + 420], fill=(6, 26, 48), outline=(40, 72, 108), width=6)
        icon2 = Image.new("RGBA", (220, 220), (0, 0, 0, 0))
        bell(icon2, 220, 20)
        img.paste(icon2.convert("RGB"), (x + 100, y + 100), icon2)

    img.save(path, "PNG", optimize=True)
    print(f"wrote {path.relative_to(ROOT)} (1440x720)")


def main() -> int:
    ASSETS.mkdir(parents=True, exist_ok=True)
    make_icon(500, ASSETS / "icon-500.png")
    make_icon(128, ASSETS / "icon-128.png")

    # On-device store icon for memory-in-pixel displays (64 colours).
    mip = Image.open(ASSETS / "icon-128.png").convert("RGB")
    mip.convert("P", palette=Image.ADAPTIVE, colors=64).save(
        ASSETS / "icon-128-mip.png", "PNG", optimize=True
    )
    print("wrote store/assets/icon-128-mip.png (64 colours)")

    make_hero(ASSETS / "hero-1440x720.png")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
