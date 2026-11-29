#!/usr/bin/env python3
"""Build a native-size town comparison and 3x building detail sheet from the LibreSprite drafts."""

import argparse
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[2]
WORLD = ROOT / "game" / "assets" / "world"
SIZE = (384, 80)
NIGHT = (0.42, 0.48, 0.74)  # DayNight.tint(0.0) with a fire
INK = "#f4e9d8"
SECONDARY = "#afbec4"
BACKGROUND = "#171f2a"
DARK = (42, 36, 51, 255)
BUILDINGS = {
    "workshop": ("Observatory", "Steam Workshop"),
    "smithy": ("Smithy", "Smithy redraw"),
    "granary": ("Granary", "Granary redraw"),
    "pattern_shop": ("Open space", "Pattern Shop"),
    "dispatch_shed": ("Open space", "Dispatch Shed"),
}
PRIOR = {
    "workshop": "enlightenment/static_back",
    "smithy": "bronze/building_smithy",
    "granary": "renaissance/building_granary",
}


def art(path):
    with Image.open(path) as image:
        return image.convert("RGBA")


def existing(key):
    return art(WORLD / f"{key}.png")


def previous_building(key):
    image = existing(PRIOR[key])
    return image.crop((0, 0, 104, 80)) if key == "workshop" else image


def load_drafts():
    limits = {"workshop": 100, "smithy": 60, "granary": 28, "pattern_shop": 60, "dispatch_shed": 60}
    feet = {"workshop": 66, "smithy": 79, "granary": 67, "pattern_shop": 66, "dispatch_shed": 66}
    entrances = {"workshop": (35, 62), "smithy": (182, 77),
                 "pattern_shop": (97, 63), "dispatch_shed": (93, 63)}
    eaves = {"smithy": (159, 211, 60), "granary": (221, 247, 42)}
    filenames = {"workshop": "static_back", "smithy": "building_smithy",
                 "granary": "building_granary"}
    drafts = {}
    for key in BUILDINGS:
        sprite = existing(f"industrial/{filenames.get(key, key)}")
        if key == "workshop":
            sprite.paste((0, 0, 0, 0), (150, 0, SIZE[0], SIZE[1]))
        x, y, right, bottom = sprite.getbbox() or (0, 0, 0, 0)
        alpha = sprite.getchannel("A").histogram()
        if (
            sprite.size != SIZE or not 0 < right - x <= limits[key]
            or bottom != feet[key] + 1 or not alpha[0] or not alpha[255] or any(alpha[1:255])
        ):
            raise ValueError(f"{key}: wrong canvas, lane width, baseline, or alpha: {sprite.getbbox()}")
        if key == "workshop" and (x < 0 or y < 12 or right > 73):
            raise ValueError("The signature building must stay inside its footprint and off the flank.")
        if key in entrances:
            door_x, threshold = entrances[key]
            column = [sprite.getpixel((door_x, row)) for row in range(threshold, y, -1)]
            opening = next((i for i, pixel in enumerate(column) if pixel != DARK), len(column))
            if opening < 14:
                raise ValueError(f"{key}: the entrance only has {opening} px of headroom.")
        if key in eaves:
            left, right, row = eaves[key]
            slate_edge = (52, 63, 82, 255)
            if any(sprite.getpixel((x, row)) != slate_edge for x in range(left, right)):
                raise ValueError(f"{key}: the lintel or trim interrupts the roof edge.")
        drafts[key] = sprite
    return drafts


def center(page, sprite, x, dy=0):
    left, top, right, bottom = sprite.getbbox()
    width = right - left
    page.alpha_composite(sprite.crop((left, top, right, bottom)), (x - width // 2, top + dy))


def villager(look="mira"):
    sheet = existing(f"enlightenment/villagers/work_coat/{look}")
    return sheet.crop((0, 0, 28, 30))


def backdrop(prefix):
    frame = Image.new("RGBA", SIZE)
    for layer in ("sky", "far_hills", "near_hills", "trees", "ground"):
        frame.alpha_composite(existing(f"cave/{prefix}{layer}"))
    return frame


def town(page, industrial, drafts):
    west = page == "west"
    prefix = "west_" if west else ""
    frame = backdrop(prefix)
    if west:
        frame.alpha_composite(existing("cave/west_static_back"))
        center(frame, existing("medieval/scriptorium"), 74)
        center(frame, existing("renaissance/map_house"), 106)
        center(frame, existing("enlightenment/instrument_shop"), 218)
        center(frame, existing("enlightenment/trial_house"), 346)
        if industrial:
            center(frame, drafts["pattern_shop"], 154)
            center(frame, drafts["dispatch_shed"], 282)
        people = ((184, "mira"), (267, "theo"), (347, "wren"))
    else:
        back = existing("enlightenment/static_back")
        if industrial:
            back.paste((0, 0, 0, 0), (0, 0, 104, 80))
            back.alpha_composite(drafts["workshop"])
        frame.alpha_composite(back)
        for key, x, lift in (("smithy", 154, -12), ("granary", 234, -1)):
            sprite = drafts[key] if industrial else previous_building(key)
            center(frame, sprite, x, lift)
        center(frame, existing("renaissance/building_hut"), 282, -4)
        if not industrial:
            for key in ("correction_sheets", "pattern_jig"):
                frame.alpha_composite(existing(f"enlightenment/{key}"))
        people = ((45, "mira"), (129, "theo"), (236, "wren"))
    frame.alpha_composite(existing(f"cave/{prefix}static_mid"))
    if not west:
        fire = "industrial" if industrial else "enlightenment"
        frame.alpha_composite(existing(f"{fire}/fire_pit_0"))
    for x, look in people:
        frame.alpha_composite(villager(look), (x - 14, 49))
    return frame


def text(draw, at, label, size, color=INK):
    draw.text(at, label, fill=color, font=ImageFont.load_default(size=size))


def overview(drafts):
    sheet = Image.new("RGB", (824, 548), BACKGROUND)
    draw = ImageDraw.Draw(sheet)
    text(draw, (20, 12), "Industrial Age | Town comparison", 23)
    text(draw, (20, 44), "384 x 80 at 1x  /  Same villagers and layout  /  Art mockups", 14, SECONDARY)
    columns = (20, 420)
    for x, age in zip(columns, ("ENLIGHTENMENT", "INDUSTRIAL")):
        text(draw, (x, 74), age, 15, "#f5c990")
    row = 101
    for is_night in (False, True):
        for page in ("camp", "west"):
            label = f"{page.title()} | {'Midnight' if is_night else 'Daylight'}"
            for x, industrial in zip(columns, (False, True)):
                text(draw, (x, row), label, 13, SECONDARY)
                frame = town(page, industrial, drafts).convert("RGB")
                if is_night:
                    frame = frame.point([round(i * k) for k in NIGHT for i in range(256)])
                sheet.paste(frame, (x, row + 20))
            row += 108
    return sheet


def details(drafts):
    sheet = Image.new("RGB", (797, 1314), BACKGROUND)
    draw = ImageDraw.Draw(sheet)
    text(draw, (20, 12), "Industrial Age | Building details", 23)
    text(draw, (20, 43), "3x nearest-neighbour detail  /  Same villager for scale", 14, SECONDARY)
    columns = (20, 414)
    for x, age in zip(columns, ("ENLIGHTENMENT", "INDUSTRIAL")):
        text(draw, (x, 70), age, 15, "#f5c990")
    for i, (key, names) in enumerate(BUILDINGS.items()):
        row = 95 + i * 243
        west = key in ("pattern_shop", "dispatch_shed")
        ground = backdrop("west_" if west else "").crop((58, 9, 179, 80))
        for x, name, is_new in zip(columns, names, (False, True)):
            tile = ground.copy()
            if is_new or key in PRIOR:
                sprite = drafts[key] if is_new else previous_building(key)
                center(tile, sprite, 53, 59 - sprite.getbbox()[3])
            tile.alpha_composite(villager(), (83, 39))
            text(draw, (x, row), name, 15)
            sheet.paste(tile.resize((363, 213), Image.Resampling.NEAREST).convert("RGB"), (x, row + 22))
    return sheet


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("out", type=Path, help="directory for the two review images")
    args = parser.parse_args()
    drafts = load_drafts()
    args.out.mkdir(parents=True, exist_ok=True)
    overview(drafts).save(args.out / "industrial-town-comparison.png")
    details(drafts).save(args.out / "industrial-building-details.png")


if __name__ == "__main__":
    main()
