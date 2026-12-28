"""生成 Android 启动图标与通知小图标。

图形与 iOS 的极简「合」图标（scripts/make_icon.py）同源：
极光蓝 #3B62FF 底 + 纯白几何「合」（平顶人字屋顶 + 一横 + 圆角口）。
"""
from __future__ import annotations

from pathlib import Path

from PIL import Image, ImageDraw

ANDROID = Path(__file__).resolve().parent.parent
RES = ANDROID / "res"

BLUE = (59, 98, 255)
WHITE = (255, 255, 255)

# 以 1024 为基准的几何坐标（与 iOS 图标一致）。
ROOF = [(464, 170), (560, 170), (800, 440), (688, 440), (512, 268), (336, 440), (224, 440)]
BAR = (296, 492, 728, 576)
MOUTH_OUTER = (336, 632, 688, 856)
MOUTH_RADIUS = 22
MOUTH_INNER = (418, 714, 606, 774)

LEGACY_SIZES = {
    "mdpi": 48,
    "hdpi": 72,
    "xhdpi": 96,
    "xxhdpi": 144,
    "xxxhdpi": 192,
}


def draw_glyph(size: int, scale_factor: float, offset_x: float, offset_y: float) -> Image.Image:
    """在 RGBA 画布上画白色「合」字标；scale_factor 把 1024 坐标系映射到目标画布。"""
    super_sample = 4
    canvas_size = size * super_sample
    canvas = Image.new("RGBA", (canvas_size, canvas_size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(canvas)
    k = scale_factor * super_sample
    ox = offset_x * super_sample
    oy = offset_y * super_sample

    def p(x: float, y: float) -> tuple[float, float]:
        return (ox + x * k, oy + y * k)

    draw.polygon([p(x, y) for x, y in ROOF], fill=WHITE + (255,))
    draw.rectangle([p(BAR[0], BAR[1]), p(BAR[2] - 1, BAR[3] - 1)], fill=WHITE + (255,))
    draw.rounded_rectangle(
        [p(MOUTH_OUTER[0], MOUTH_OUTER[1]), p(MOUTH_OUTER[2] - 1, MOUTH_OUTER[3] - 1)],
        radius=MOUTH_RADIUS * k,
        fill=WHITE + (255,),
    )
    # 「口」中间挖空，透出底色。
    draw.rectangle([p(MOUTH_INNER[0], MOUTH_INNER[1]), p(MOUTH_INNER[2] - 1, MOUTH_INNER[3] - 1)], fill=(0, 0, 0, 0))
    return canvas.resize((size, size), Image.Resampling.LANCZOS)


def solid_icon(size: int, rounded: bool = False) -> Image.Image:
    """蓝底白标的旧式（API < 26）启动图标。"""
    ss = 4
    big = size * ss
    canvas = Image.new("RGBA", (big, big), BLUE + (255,))
    glyph = draw_glyph(big, 1.0, 0, 0)
    # 挖空处填回蓝色，而不是透明。
    base = Image.new("RGBA", (big, big), BLUE + (255,))
    mask = glyph.split()[3]
    base.paste(Image.new("RGBA", (big, big), WHITE + (255,)), (0, 0), mask)
    if rounded:
        radius = int(big * 0.22)
        mask = Image.new("L", (big, big), 0)
        ImageDraw.Draw(mask).rounded_rectangle([0, 0, big - 1, big - 1], radius=radius, fill=255)
        base.putalpha(mask)
    return base.resize((size, size), Image.Resampling.LANCZOS)


def adaptive_foreground(size: int = 432) -> Image.Image:
    """自适应图标前景：108dp 画布，白色「合」落在中间 66dp 安全区。"""
    # 1024 坐标系下字标占 x 224..800（宽 576）、y 170..856（高 686）。
    # 目标：高度约占画布 54%，视觉与 iOS 图标留白接近。
    target_height = size * 0.54
    k = target_height / 686.0
    glyph_w = 576 * k
    glyph_h = 686 * k
    ox = (size - glyph_w) / 2 - 224 * k
    oy = (size - glyph_h) / 2 - 170 * k
    return draw_glyph(size, k, ox, oy)


def notification_icon(size: int = 48) -> Image.Image:
    """通知栏小图标：纯白字标 + 透明背景（系统会着色）。"""
    target_height = size * 0.86
    k = target_height / 686.0
    glyph_w = 576 * k
    glyph_h = 686 * k
    ox = (size - glyph_w) / 2 - 224 * k
    oy = (size - glyph_h) / 2 - 170 * k
    return draw_glyph(size, k, ox, oy)


def main() -> None:
    for density, size in LEGACY_SIZES.items():
        folder = RES / f"mipmap-{density}"
        folder.mkdir(parents=True, exist_ok=True)
        solid_icon(size, rounded=False).save(folder / "ic_launcher.png", "PNG", optimize=True)
        solid_icon(size, rounded=True).save(folder / "ic_launcher_round.png", "PNG", optimize=True)
        print(f"wrote {folder}/ic_launcher.png ({size}px)")

    drawable = RES / "drawable"
    drawable.mkdir(parents=True, exist_ok=True)
    foreground = adaptive_foreground(432)
    foreground.save(drawable / "ic_launcher_foreground.png", "PNG", optimize=True)
    print("wrote drawable/ic_launcher_foreground.png (432px)")
    notification_icon(48).save(drawable / "ic_stat_notify.png", "PNG", optimize=True)
    print("wrote drawable/ic_stat_notify.png (48px)")


if __name__ == "__main__":
    main()
