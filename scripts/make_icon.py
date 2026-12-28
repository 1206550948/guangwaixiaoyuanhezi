from __future__ import annotations

from pathlib import Path

from PIL import Image, ImageDraw


ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "GXUFLCampusBox" / "Assets.xcassets" / "AppIcon.appiconset" / "icon-1024.png"

# 极简图标：极光蓝底 + 纯白「合」（盒去皿留合）。
# 平顶人字 + 一横 + 圆角口，单色平面，无渐变、无阴影、无光效。
BLUE = (59, 98, 255)
WHITE = (255, 255, 255)

# 以 1024 为基准的几何坐标，渲染时按 SCALE 超采样后缩小，保证边缘干净。
ROOF = [(464, 170), (560, 170), (800, 440), (688, 440), (512, 268), (336, 440), (224, 440)]
BAR = (296, 492, 728, 576)
MOUTH_OUTER = (336, 632, 688, 856)
MOUTH_RADIUS = 22
MOUTH_INNER = (418, 714, 606, 774)


def main() -> None:
    size = 1024
    scale = 4
    canvas = Image.new("RGB", (size * scale, size * scale), BLUE)
    draw = ImageDraw.Draw(canvas)

    def s(value: float) -> float:
        return value * scale

    draw.polygon([(s(x), s(y)) for x, y in ROOF], fill=WHITE)
    draw.rectangle([s(BAR[0]), s(BAR[1]), s(BAR[2]) - 1, s(BAR[3]) - 1], fill=WHITE)

    outer = [s(v) for v in MOUTH_OUTER]
    draw.rounded_rectangle(
        [outer[0], outer[1], outer[2] - 1, outer[3] - 1],
        radius=s(MOUTH_RADIUS),
        fill=WHITE,
    )
    inner = [s(v) for v in MOUTH_INNER]
    draw.rectangle([inner[0], inner[1], inner[2] - 1, inner[3] - 1], fill=BLUE)

    icon = canvas.resize((size, size), Image.Resampling.LANCZOS)
    OUT.parent.mkdir(parents=True, exist_ok=True)
    icon.save(OUT, "PNG", optimize=True)
    print(f"wrote {OUT} ({icon.size[0]}x{icon.size[1]}, {icon.mode})")


if __name__ == "__main__":
    main()
