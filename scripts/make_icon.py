from __future__ import annotations

import math
import os
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont


ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "GXUFLCampusBox" / "Assets.xcassets" / "AppIcon.appiconset" / "icon-1024.png"


def _pick_font() -> str:
    """优先读取环境变量 APP_ICON_FONT，其次在常见系统路径中挑第一个存在的字体。"""
    override = os.environ.get("APP_ICON_FONT")
    if override:
        return override
    for path in (
        r"C:\Windows\Fonts\msyhbd.ttc",
        "/System/Library/Fonts/PingFang.ttc",
        "/usr/share/fonts/opentype/noto/NotoSansCJK-Bold.ttc",
    ):
        if Path(path).exists():
            return path
    return r"C:\Windows\Fonts\msyhbd.ttc"


FONT_BOLD = _pick_font()


def lerp(a: float, b: float, t: float) -> float:
    return a + (b - a) * t


def lerp_color(a: tuple[int, ...], b: tuple[int, ...], t: float) -> tuple[int, ...]:
    return tuple(int(round(lerp(a[i], b[i], t))) for i in range(len(a)))


def main() -> None:
    size = 1024
    # Aurora field: deep indigo → electric blue → lagoon mint.
    image = Image.new("RGB", (size, size), "#17205A")
    pixels = image.load()
    for y in range(size):
        for x in range(size):
            t = max(0.0, min(1.0, (x * 0.56 + y * 0.44) / size))
            if t < 0.52:
                color = lerp_color((19, 29, 92), (64, 86, 255), t / 0.52)
            else:
                color = lerp_color((64, 86, 255), (67, 199, 192), (t - 0.52) / 0.48)
            pixels[x, y] = color

    base = image.convert("RGBA")

    def glow(cx: int, cy: int, radius: int, color: tuple[int, int, int], alpha: int) -> None:
        layer = Image.new("RGBA", (size, size), (0, 0, 0, 0))
        draw = ImageDraw.Draw(layer)
        draw.ellipse(
            (cx - radius, cy - radius, cx + radius, cy + radius),
            fill=(color[0], color[1], color[2], alpha),
        )
        layer = layer.filter(ImageFilter.GaussianBlur(radius // 2))
        base.alpha_composite(layer)

    glow(830, 180, 290, (255, 143, 202), 150)
    glow(170, 810, 330, (95, 242, 211), 135)
    glow(790, 800, 250, (255, 205, 110), 74)

    # Soft drop shadow under the glass tile.
    shadow = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    shadow_draw = ImageDraw.Draw(shadow)
    shadow_draw.rounded_rectangle((222, 262, 802, 842), radius=165, fill=(5, 10, 44, 150))
    shadow = shadow.filter(ImageFilter.GaussianBlur(42))
    base.alpha_composite(shadow)

    # Frosted liquid glass tile.
    tile = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    tile_draw = ImageDraw.Draw(tile)
    tile_draw.rounded_rectangle((206, 224, 818, 836), radius=170, fill=(255, 255, 255, 62))

    mask = Image.new("L", (size, size), 0)
    ImageDraw.Draw(mask).rounded_rectangle((206, 224, 818, 836), radius=170, fill=255)

    # Refraction highlight sweeping across the top-left of the tile.
    highlight = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    hd = ImageDraw.Draw(highlight)
    hd.ellipse((90, 70, 760, 590), fill=(255, 255, 255, 76))
    highlight = highlight.filter(ImageFilter.GaussianBlur(48))
    highlight.putalpha(Image.composite(highlight.getchannel("A"), Image.new("L", (size, size), 0), mask))
    tile.alpha_composite(highlight)

    # Cold edge reflection along the bottom-right.
    sheen = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    sd = ImageDraw.Draw(sheen)
    sd.ellipse((470, 590, 920, 980), fill=(120, 255, 234, 48))
    sheen = sheen.filter(ImageFilter.GaussianBlur(52))
    sheen.putalpha(Image.composite(sheen.getchannel("A"), Image.new("L", (size, size), 0), mask))
    tile.alpha_composite(sheen)

    tile_draw = ImageDraw.Draw(tile)
    # Bright top-left rim and darker bottom rim give the glass thickness.
    tile_draw.rounded_rectangle((206, 224, 818, 836), radius=170, outline=(255, 255, 255, 190), width=8)
    arc = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    ad = ImageDraw.Draw(arc)
    ad.arc((216, 234, 808, 826), start=196, end=318, fill=(255, 255, 255, 235), width=11)
    ad.arc((216, 234, 808, 826), start=26, end=142, fill=(6, 20, 78, 96), width=9)
    arc = arc.filter(ImageFilter.GaussianBlur(1.2))
    tile.alpha_composite(arc)

    base.alpha_composite(tile)

    # Glyph with a gentle drop shadow.
    font = ImageFont.truetype(FONT_BOLD, 430)
    glyph = "盒"
    text_layer = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    td = ImageDraw.Draw(text_layer)
    bbox = td.textbbox((0, 0), glyph, font=font)
    tw = bbox[2] - bbox[0]
    th = bbox[3] - bbox[1]
    tx = (size - tw) // 2 - bbox[0]
    ty = (size - th) // 2 - bbox[1] + 4
    td.text((tx, ty + 16), glyph, font=font, fill=(6, 16, 66, 120))
    shadow_text = text_layer.filter(ImageFilter.GaussianBlur(15))
    base.alpha_composite(shadow_text)

    text_layer = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    td = ImageDraw.Draw(text_layer)
    td.text((tx, ty), glyph, font=font, fill=(255, 255, 255, 250))
    base.alpha_composite(text_layer)

    # A tiny glass bead to echo the Liquid Glass material.
    bead = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    bd = ImageDraw.Draw(bead)
    bd.ellipse((688, 150, 872, 334), fill=(255, 255, 255, 52), outline=(255, 255, 255, 190), width=7)
    bd.ellipse((718, 170, 802, 230), fill=(255, 255, 255, 135))
    bead = bead.filter(ImageFilter.GaussianBlur(1))
    base.alpha_composite(bead)

    # Slight inner vignette keeps the rounded-square app icon from feeling flat.
    vignette = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    vd = ImageDraw.Draw(vignette)
    vd.ellipse((-340, -360, size + 340, size + 360), outline=(2, 6, 34, 55), width=130)
    vignette = vignette.filter(ImageFilter.GaussianBlur(70))
    base.alpha_composite(vignette)

    OUT.parent.mkdir(parents=True, exist_ok=True)
    base.convert("RGB").save(OUT, "PNG", optimize=True)
    print(OUT)


if __name__ == "__main__":
    main()
