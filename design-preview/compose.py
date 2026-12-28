from __future__ import annotations

import os
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont


HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
SRC = ROOT / "设计稿"


def pick_font(candidates: list[str], env: str) -> str:
    """优先读取环境变量，其次在常见系统路径中挑第一个存在的字体。"""
    override = os.environ.get(env)
    if override:
        return override
    for path in candidates:
        if Path(path).exists():
            return path
    return candidates[0]


FONT_REGULAR = pick_font(
    [
        r"C:\Windows\Fonts\msyh.ttc",
        "/System/Library/Fonts/PingFang.ttc",
        "/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc",
    ],
    "DESIGN_FONT",
)
FONT_BOLD = pick_font(
    [
        r"C:\Windows\Fonts\msyhbd.ttc",
        "/System/Library/Fonts/PingFang.ttc",
        "/usr/share/fonts/opentype/noto/NotoSansCJK-Bold.ttc",
    ],
    "DESIGN_FONT_BOLD",
)


def font(path: str, size: int) -> ImageFont.FreeTypeFont:
    return ImageFont.truetype(path, size=size)


SCREENS = [
    ("01", "首页", "极光 · 课程主卡与天气 / 备忘双卡", "01-首页-设计稿.png"),
    ("02", "课表", "单日聚焦 · 周切换与课程详情", "02-课表-设计稿.png"),
    ("03", "学习", "成绩摘要 · 备忘录 · 单词练习", "03-学习-设计稿.png"),
    ("04", "成绩", "学期筛选 · 加权平均 · 课程列表", "04-成绩-设计稿.png"),
    ("05", "校园", "离线地图 · 身份码 · 今日空档", "05-校园-设计稿.png"),
    ("06", "设置", "四套配色 · 模式与触感 / 通知", "06-设置-设计稿.png"),
    ("07", "深色首页", "深色模式下的液态玻璃层次", "07-深色首页-设计稿.png"),
]


def rounded_mask(size: tuple[int, int], radius: int) -> Image.Image:
    mask = Image.new("L", size, 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, size[0] - 1, size[1] - 1), radius=radius, fill=255)
    return mask


def make_board() -> Path:
    width = 2200
    margin = 70
    gap_x = 34
    gap_y = 48
    header_h = 176
    footer_h = 72
    cols = 4
    card_w = (width - margin * 2 - gap_x * (cols - 1)) // cols
    card_h = round(card_w * 852 / 393)
    caption_h = 68
    rows = 2
    height = header_h + rows * (card_h + caption_h) + (rows - 1) * gap_y + footer_h + 28

    board = Image.new("RGB", (width, height), "#070C1C")
    # Deep navy field with restrained aurora glows.
    small = Image.new("RGB", (width // 8, height // 8), "#070C1C")
    sd = ImageDraw.Draw(small)
    for cx, cy, radius, color in [
        (width // 8 * 0.92, 60, 200, (39, 66, 180)),
        (width // 8 * 0.02, height // 8 * 0.62, 190, (10, 92, 96)),
        (width // 8 * 0.90, height // 8 * 0.92, 190, (100, 42, 108)),
    ]:
        sd.ellipse((cx - radius, cy - radius, cx + radius, cy + radius), fill=color)
    small = small.filter(ImageFilter.GaussianBlur(44)).resize((width, height), Image.Resampling.BICUBIC)
    board = Image.blend(board, small, 0.58)

    draw = ImageDraw.Draw(board, "RGBA")
    accent = (125, 155, 255)

    # Header.
    draw.text((margin, 46), "GXUFL CAMPUS BOX  /  NATIVE iOS 26", font=font(FONT_BOLD, 20), fill=(148, 170, 255, 235))
    draw.text((margin, 82), "原生液态玻璃 · 设计稿", font=font(FONT_BOLD, 48), fill=(247, 249, 255, 255))
    right_text = "SwiftUI  ·  Liquid Glass  ·  iPhone"
    rf = font(FONT_REGULAR, 22)
    bbox = draw.textbbox((0, 0), right_text, font=rf)
    draw.text((width - margin - (bbox[2] - bbox[0]), 110), right_text, font=rf, fill=(186, 200, 240, 210))

    for index, (number, title, subtitle, filename) in enumerate(SCREENS):
        row = index // cols
        col = index % cols
        x = margin + col * (card_w + gap_x)
        y = header_h + row * (card_h + caption_h + gap_y)

        source = Image.open(SRC / filename).convert("RGB").resize((card_w, card_h), Image.Resampling.LANCZOS)

        # Soft shadow + hairline rim.
        shadow = Image.new("RGBA", (card_w + 100, card_h + 100), (0, 0, 0, 0))
        ImageDraw.Draw(shadow).rounded_rectangle((50, 54, card_w + 50, card_h + 54), radius=40, fill=(0, 0, 0, 180))
        shadow = shadow.filter(ImageFilter.GaussianBlur(26))
        board.paste(shadow, (x - 50, y - 30), shadow)

        mask = rounded_mask((card_w, card_h), 40)
        board.paste(source, (x, y), mask)

        rim = Image.new("RGBA", (card_w, card_h), (0, 0, 0, 0))
        rd = ImageDraw.Draw(rim)
        rd.rounded_rectangle((0, 0, card_w - 1, card_h - 1), radius=40, outline=(255, 255, 255, 80), width=2)
        board.alpha_composite(rim.convert("RGBA"), (x, y)) if board.mode == "RGBA" else board.paste(rim, (x, y), rim)

        cap_y = y + card_h + 16
        draw.ellipse((x, cap_y + 2, x + 40, cap_y + 42), fill=(accent[0], accent[1], accent[2], 46))
        num_font = font(FONT_BOLD, 19)
        nb = draw.textbbox((0, 0), number, font=num_font)
        draw.text((x + 20 - (nb[2] - nb[0]) / 2, cap_y + 9), number, font=num_font, fill=(196, 210, 255, 255))
        draw.text((x + 52, cap_y), title, font=font(FONT_BOLD, 25), fill=(246, 248, 255, 255))
        title_width = draw.textbbox((0, 0), title, font=font(FONT_BOLD, 25))[2]
        draw.text((x + 52 + title_width + 16, cap_y + 5), subtitle, font=font(FONT_REGULAR, 17), fill=(170, 184, 222, 220))

    footer = "静态设计稿 · 不是真机截图；实际 Liquid Glass 折射与动效以 iOS 26 真机为准 · 示例成绩、姓名和课程均为虚构数据"
    ff = font(FONT_REGULAR, 19)
    fb = draw.textbbox((0, 0), footer, font=ff)
    draw.text(((width - (fb[2] - fb[0])) / 2, height - footer_h + 4), footer, font=ff, fill=(153, 168, 207, 205))

    out = SRC / "设计稿总览.png"
    board.convert("RGB").save(out, "PNG", optimize=True)
    return out


if __name__ == "__main__":
    print(make_board())
