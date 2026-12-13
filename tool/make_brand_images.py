#!/usr/bin/env python3
"""Draws the app icon and the launch images from the mark of the site (public/favicon.svg of the web repo).

    python3 tool/make_brand_images.py

Then: dart run flutter_launcher_icons && dart run flutter_native_splash:create
"""
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

OUT = Path(__file__).resolve().parent.parent / 'assets' / 'brand'
YELLOW = (0xED, 0xC5, 0x44, 255)
INK = (0x26, 0x2B, 0x25, 255)
PAPER = (0xF6, 0xF5, 0xF0, 255)
CLEAR = (0, 0, 0, 0)
# The letter T of the mark in its 48 by 48 box.
LETTER = [(11, 12), (37, 12), (37, 19), (27, 19), (27, 37), (20, 37), (20, 19), (11, 19)]
SCALE = 4


def letter(draw, left, top, side):
    unit = side / 48
    draw.polygon([(left + x * unit, top + y * unit) for x, y in LETTER], fill=INK)


def mark(side):
    """The rounded yellow square with the letter, as on the site."""
    big = side * SCALE
    image = Image.new('RGBA', (big, big), CLEAR)
    draw = ImageDraw.Draw(image)
    draw.rounded_rectangle([0, 0, big - 1, big - 1], radius=big / 4, fill=YELLOW)
    letter(draw, 0, 0, big)
    return image.resize((side, side), Image.LANCZOS)


def canvas(side, background, mark_side=None, letter_side=None):
    image = Image.new('RGBA', (side, side), background)
    if mark_side:
        image.alpha_composite(mark(mark_side), ((side - mark_side) // 2, (side - mark_side) // 2))
    if letter_side:
        big = Image.new('RGBA', (side * SCALE, side * SCALE), CLEAR)
        letter(ImageDraw.Draw(big), (side - letter_side) * SCALE / 2, (side - letter_side) * SCALE / 2, letter_side * SCALE)
        image.alpha_composite(big.resize((side, side), Image.LANCZOS))
    return image


def launch_image():
    """The mark with the name under it, for the launch screen of iPhone and of Android before 12."""
    width, height, mark_side = 720, 600, 288
    image = Image.new('RGBA', (width, height), CLEAR)
    image.alpha_composite(mark(mark_side), ((width - mark_side) // 2, 60))
    font = ImageFont.truetype('/System/Library/Fonts/HelveticaNeue.ttc', 84, index=1)
    draw = ImageDraw.Draw(image)
    box = draw.textbbox((0, 0), 'Tonlog', font=font)
    draw.text(((width - (box[2] - box[0])) / 2 - box[0], 60 + mark_side + 48 - box[1]), 'Tonlog', font=font, fill=INK)
    return image


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    # The stores and iOS take a full square without transparency and round it themselves.
    canvas(1024, YELLOW, letter_side=1024).convert('RGB').save(OUT / 'icon.png')
    # Android cuts its own shape out of a background and a foreground; the letter stays inside the safe circle.
    canvas(1024, CLEAR, letter_side=800).save(OUT / 'icon_foreground.png')
    # Android 12 shows only an icon inside a circle on the launch screen.
    canvas(1152, CLEAR, mark_side=500).save(OUT / 'launch_android12.png')
    launch_image().save(OUT / 'launch.png')
    print('Written to', OUT)


if __name__ == '__main__':
    main()
