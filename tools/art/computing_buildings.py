"""Draw the Computing Age's world sprites at native resolution (requires Pillow)."""

from PIL import Image

from information_buildings import (
    BRASS, GLASS, INK, PAPER, RECESS, STONE, WOOD, WORLD, Sprite, arch,
    beam, drawer_grid, lantern, masonry, page, panes, roof,
)

OUTPUT = WORLD / "computing"
SLATE = ("#344354", "#547584", "#86aeb2")
COPPER = ("#864c42", "#be7654", "#ecad72")


def counting_hall():
    s = Sprite(73, 55)
    masonry(s, 4, 9, 39, 45)
    masonry(s, 41, 30, 29, 24, COPPER)
    roof(s, 39, 19, 33, 9, 5, 13, SLATE)
    roof(s, 2, 1, 43, 7, 16, 8, SLATE)
    s.rect(8, 9, 31, 2, COPPER[1])

    # A glass display in the tower exposes three mechanical counting drums.
    s.rect(7, 12, 33, 20, WOOD[0])
    s.rect(8, 13, 31, 17, SLATE[0])
    s.rect(8, 13, 31, 2, GLASS[2])
    s.rect(8, 28, 31, 2, GLASS[1])
    for index, x in enumerate((10, 20, 30)):
        s.rect(x, 16, 7, 11, BRASS[0])
        s.rect(x + 1, 16, 5, 11, BRASS[1])
        s.rect(x + 1, 18, 5, 6, BRASS[2])
        for mark in range(index + 1):
            s.rect(x + 1 + mark * 2, 20, 1, 3, WOOD[0])
        s.light(x + 1, 17, 5, 7, 108)
    s.rect(8, 30, 31, 2, STONE[2])
    s.light(9, 13, 29, 2, 65, (149, 219, 226))

    s.rect(3, 34, 25, 17, RECESS)
    s.rect(45, 34, 24, 17, RECESS)
    arch(s, 25, 32, 21, 52)
    for x in (2, 67):
        beam(s, x, 34, 19, COPPER)
    for x in (5, 46):
        s.rect(x, 47, 19, 3, WOOD[0])
        s.rect(x, 47, 19, 1, WOOD[2])
        lantern(s, x + 3, 33)
    s.rect(3, 52, 67, 2, STONE[0])
    s.rect(24, 52, 23, 1, STONE[2])
    return s.finish()


def card(s, x, y, tag=COPPER[1]):
    s.rect(x, y, 5, 6, PAPER[1])
    s.rect(x, y, 5, 1, PAPER[2])
    s.rect(x + 1, y + 2, 3, 1, tag)
    s.dot(x + 2, y + 4, WOOD[0])


def bench_tool(kind, alternate):
    s = Sprite(22, 13)
    # The moving highlights, card and hand stay inside the stable backdrop.
    s.rect(1, 1, 20, 10, RECESS)
    s.rect(1, 10, 20, 2, WOOD[0])
    s.rect(1, 10, 20, 1, WOOD[2])
    if kind == "sorting_rack":
        for x, y, tag in ((3, 4, SLATE[2]), (8, 2, COPPER[1]), (13, 5, SLATE[2])):
            card(s, x, y, tag)
        s.rect(2, 8, 16, 2, COPPER[0])
        for x in (3, 8, 13):
            s.rect(x, 8, 1, 2, COPPER[2])
        hand_x = 10 if alternate else 16
        s.line([(20, 2), (hand_x + 2, 3)], SLATE[2], 2)
        s.rect(hand_x, 3, 3, 2, STONE[2])
    elif kind == "tabulator":
        s.rect(3, 3, 12, 7, SLATE[1])
        s.rect(3, 3, 12, 1, SLATE[2])
        s.rect(5, 5, 6, 3, INK)
        s.rect(6, 6, 2, 1, BRASS[2])
        s.dot(9, 6 if alternate else 7, BRASS[2])
        s.rect(2, 1, 7, 2, PAPER[1])
        s.rect(10, 9, 4, 1, PAPER[2])
        y = 4 if alternate else 8
        s.line([(14, 6), (17, 6), (17, y), (19, y)], COPPER[2])
        s.dot(20, y, STONE[2])
    else:
        card(s, 3, 3, SLATE[2])
        card(s, 9, 4)
        s.rect(15, 2, 5, 7, PAPER[2])
        s.rect(16, 4, 3, 1, SLATE[0])
        s.rect(16, 7, 3, 1, SLATE[0])
        s.dot(19, 7 if alternate else 4, COPPER[1])
        s.line([(2, 2), (8 if alternate else 4, 5)], SLATE[2], 2)
    return s.finish()[0]


def sample_stack_shelter():
    s = Sprite(58, 34)
    for x in (4, 50):
        beam(s, x, 12, 20)
    roof(s, 2, 3, 54, 8, 16, 13, COPPER)
    s.rect(8, 17, 42, 12, SLATE[0])
    drawer_grid(s, 12, 19, 4, 2, 8)
    for x, y in ((13, 14), (22, 12), (31, 13), (40, 15)):
        card(s, x, y)
        s.light(x, y, 5, 5, 68)
    s.rect(9, 18, 40, 1, COPPER[2])
    s.rect(6, 30, 47, 2, STONE[0])
    lantern(s, 42, 13)
    return s.finish()


def second_bench_room():
    s = Sprite(61, 40)
    masonry(s, 4, 18, 53, 20)
    masonry(s, 38, 7, 17, 18, SLATE)
    roof(s, 36, 2, 21, 5, 9, 6, SLATE)
    roof(s, 2, 11, 39, 6, 12, 8, SLATE)
    arch(s, 6, 19, 16, 37)
    panes(s, 43, 10, 2, 7)
    s.rect(24, 22, 30, 12, RECESS)
    for x in (26, 42):
        s.rect(x, 23, 10, 8, COPPER[0])
        s.rect(x + 1, 24, 8, 5, PAPER[2])
        s.rect(x + 2, 25, 5, 1, SLATE[1])
        s.rect(x + 2, 27, 3, 1, SLATE[1])
        s.light(x + 1, 24, 8, 5, 76)
    s.rect(23, 32, 32, 2, WOOD[2])
    lantern(s, 37, 21)
    return s.finish()


def check_workshop():
    s = Sprite(60, 39)
    masonry(s, 15, 12, 30, 25, SLATE)
    roof(s, 12, 3, 36, 6, 8, 8, SLATE)
    for x in (13, 44):
        beam(s, x, 13, 24, COPPER)

    # The twin racks feed directly into one open comparison frame.
    for x, direction in ((3, 1), (56, -1)):
        def point(u, y):
            return (x + u * direction, y)

        s.poly([point(0, 18), point(13, 14), point(13, 18), point(0, 22)], SLATE[1])
        s.line([point(0, 18), point(13, 14)], SLATE[2])
        s.line([point(2, 22), point(2, 34)], WOOD[0], 3)
        s.poly([point(0, 23), point(14, 27), point(14, 32), point(0, 28)], COPPER[0])
        s.line([point(0, 23), point(14, 27)], WOOD[2], 2)
        for i in range(2):
            u, y = point(2 + i * 6, 19 + i * 2)
            s.rect(u - 2, y, 5, 5, PAPER[1])
            s.rect(u - 2, y, 5, 1, PAPER[2])
            s.rect(u - 1, y + 2, 3, 1, SLATE[1] if direction == 1 else COPPER[1])
            s.light(u - 2, y, 5, 3, 76)
        s.rect(min(x - direction, x + 3 * direction), 34, 5, 3, STONE[0])

    s.rect(17, 13, 26, 20, INK)
    s.rect(18, 14, 24, 17, WOOD[0])
    s.rect(19, 15, 10, 14, PAPER[2])
    s.rect(31, 15, 10, 14, PAPER[2])
    for x in (20, 32):
        s.rect(x, 16, 8, 2, SLATE[1])
        s.rect(x, 20, 6, 1, WOOD[0])
        s.rect(x, 26, 5, 1, WOOD[0])
        s.light(x - 1, 15, 10, 14, 92)
    s.line([(21, 23), (38, 23)], COPPER[1])
    s.rect(34, 22, 4, 3, COPPER[0])
    s.rect(17, 30, 26, 2, WOOD[2])
    s.rect(13, 35, 34, 2, STONE[2])
    return s.finish()


def packet_depot():
    s = Sprite(60, 31)
    masonry(s, 4, 13, 40, 16, COPPER)
    roof(s, 2, 5, 45, 6, 6, 12, SLATE)
    arch(s, 5, 10, 16, 28)
    s.rect(23, 14, 18, 9, RECESS)
    s.poly([(24, 17), (38, 17), (58, 25), (58, 28), (44, 28), (24, 21)], WOOD[0])
    s.line([(24, 17), (38, 17), (58, 25)], WOOD[2])
    for x, y in ((30, 15), (46, 21)):
        s.rect(x, y, 7, 5, BRASS[1])
        s.rect(x, y, 7, 1, PAPER[2])
        s.rect(x + 4, y, 1, 5, SLATE[1])
    return s.finish()


def build():
    OUTPUT.mkdir(parents=True, exist_ok=True)
    for outfit in ("bench_jacket", "checker_apron"):
        (OUTPUT / "villagers" / outfit).mkdir(parents=True, exist_ok=True)
    for name, draw in (
        ("sample_stack_shelter", sample_stack_shelter),
        ("second_bench_room", second_bench_room),
        ("trial_house", check_workshop),
        ("dispatch_shed", packet_depot),
    ):
        art, light = draw()
        at = (72, 67 - art.getbbox()[3])
        page(art, at).save(OUTPUT / f"{name}.png")
        if name != "dispatch_shed":
            page(light, at).save(OUTPUT / f"{name}_glow.png")

    hall, light = counting_hall()
    at = (0, 67 - hall.getbbox()[3])
    with Image.open(WORLD / "information" / "static_back.png") as source:
        backdrop = source.convert("RGBA")
    backdrop.paste((0, 0, 0, 0), (0, 0, 100, 80))
    backdrop.alpha_composite(hall, at)
    backdrop.save(OUTPUT / "static_back.png")
    page(light, at).save(OUTPUT / "static_back_glow.png")

    for name, x in (("sorting_rack", 4), ("tabulator", 4), ("bench_check", 46)):
        for alternate, suffix in ((False, ""), (True, "_1")):
            page(bench_tool(name, alternate), (x, 49)).save(OUTPUT / f"{name}{suffix}.png")

    brazier = {(42, 64, 76): (52, 67, 84), (71, 115, 123): (84, 117, 132)}
    for frame in range(4):
        name = f"fire_pit_{frame}.png"
        with Image.open(WORLD / "information" / name) as source:
            image = source.convert("RGBA")
        pixels = image.load()
        for y in range(63, 80):
            for x in range(64, 81):
                r, g, b, alpha = pixels[x, y]
                pixels[x, y] = (*brazier.get((r, g, b), (r, g, b)), alpha)
        image.save(OUTPUT / name)


if __name__ == "__main__":
    build()
