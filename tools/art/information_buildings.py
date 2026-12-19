"""Draw the Information Age's world sprites at native resolution (requires Pillow)."""

from pathlib import Path

from PIL import Image, ImageChops, ImageDraw


WORLD = Path(__file__).resolve().parents[2] / "game" / "assets" / "world"
OUTPUT = WORLD / "information"
PAGE_SIZE = (384, 80)
INK = "#2b2d42"
RECESS = "#373039"
ROOF = ("#253e4a", "#3b6771", "#76a6a4")
STONE = ("#9a735c", "#c5a17b", "#edd4a1")
WOOD = ("#654638", "#a46d48", "#d9a36a")
BRICK = ("#75444a", "#ab6758", "#db9470")
GLASS = ("#425965", "#648f9b", "#a8ced0")
BRASS = ("#935f3e", "#c68b51", "#f7ca78")
PAPER = ("#b58e65", "#e7c892", "#fff1cb")
CORAL = ("#863f43", "#bc5b4b", "#f1976e")
OLIVE = ("#52645a", "#808d67", "#b6c48f")


class Sprite:
    def __init__(self, width, height):
        self.art = Image.new("RGBA", (width, height))
        self.glow = Image.new("RGBA", (width, height))
        self.d = ImageDraw.Draw(self.art)
        self.g = ImageDraw.Draw(self.glow)

    def rect(self, x, y, w, h, color):
        self.d.rectangle((x, y, x + w - 1, y + h - 1), fill=color)

    def line(self, points, color, width=1):
        self.d.line(points, fill=color, width=width)

    def poly(self, points, color):
        self.d.polygon(points, fill=color)

    def dot(self, x, y, color):
        self.d.point((x, y), fill=color)

    def light(self, x, y, w, h, strength, color=(255, 202, 130)):
        self.g.rectangle((x, y, x + w - 1, y + h - 1), fill=(*color, strength))

    def finish(self):
        alpha = self.art.getchannel("A")
        halo = alpha.copy()
        for offset in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            shifted = Image.new("L", alpha.size)
            shifted.paste(alpha, offset)
            halo = ImageChops.lighter(halo, shifted)
        outline = Image.new("RGBA", self.art.size, INK)
        outline.putalpha(halo)
        outline.alpha_composite(self.art)
        self.glow.putalpha(ImageChops.multiply(self.glow.getchannel("A"), alpha))
        return outline, self.glow


def masonry(s, x, y, w, h, c=STONE):
    s.rect(x, y, w, h, c[1])
    s.rect(x, y, 2, h, c[2])
    s.rect(x + w - 2, y, 2, h, c[0])
    for row in range(y + 5, y + h - 2, 5):
        for col in range(x + 4 + ((row - y) // 5 % 2) * 4, x + w - 4, 9):
            s.rect(col, row, min(4, x + w - 2 - col), 1, c[0])
    s.rect(x, y + h - 2, w, 2, c[0])


def roof(s, x, y, w, h, left, right, c=ROOF):
    edge = []
    for dx in range(w):
        drop = max(0, h - dx * h // left, h - (w - 1 - dx) * h // right)
        edge.append(drop)
        shade = 0 if dx >= w - right else 1
        s.rect(x + dx, y + drop, 1, h - drop + 3, c[shade])
        s.dot(x + dx, y + drop, c[shade + 1])
    for row in range(3, h + 1, 3):
        for dx in range(2, w - 2):
            if edge[dx] < row and (dx + row * 2) % 9 < 6:
                s.dot(x + dx, y + row, c[0])
    s.rect(x, y + h + 1, w, 1, c[2])
    s.rect(x, y + h + 2, w, 1, c[0])


def arch(s, x, top, w, foot):
    heights = (6, 4, 3, 2, 1, 1)
    for i in range(w):
        edge = min(i, w - 1 - i)
        crown = top + (heights[edge] if edge < len(heights) else 0)
        s.rect(x + i, crown, 1, foot - crown + 1, STONE[2 if i < w // 2 else 1])
        if 2 <= i <= w - 3:
            s.rect(x + i, crown + 3, 1, foot - crown - 2, RECESS)
    s.rect(x + 2, foot - 1, w - 4, 2, WOOD[0])
    s.rect(x + 3, foot, w - 6, 1, STONE[1])


def beam(s, x, y, h, c=WOOD):
    s.rect(x, y, 3, h, c[0])
    s.rect(x, y, 1, h, c[2])
    s.rect(x + 1, y + 1, 1, h - 1, c[1])


def panes(s, x, y, count, h):
    for i in range(count):
        u = x + i * 4
        s.rect(u, y, 3, h, GLASS[0])
        s.rect(u, y, 3, min(h, 2), GLASS[2])
        s.rect(u + 1, y + 1, 1, h - 1, GLASS[1])
        s.light(u, y + 1, 2, h - 1, 66)


def lantern(s, x, y):
    s.rect(x, y, 3, 5, ROOF[0])
    s.rect(x + 1, y, 1, 1, BRASS[2])
    s.rect(x + 1, y + 1, 1, 3, PAPER[2])
    s.dot(x, y + 2, BRASS[1])
    s.light(x, y + 1, 3, 3, 130)


def book(s, x, y, w=19, h=10, accent=None):
    m = x + w // 2
    r = x + w - 1
    s.poly([(x, y + 1), (m - 1, y), (m, y + 1), (r, y), (r + 1, y + h - 1),
            (m, y + h), (x - 1, y + h - 1)], WOOD[0])
    s.poly([(x, y + 1), (m - 2, y + 1), (m - 1, y + 2), (m - 1, y + h - 2),
            (x + 1, y + h - 2)], PAPER[2])
    s.poly([(m + 1, y + 2), (r - 1, y + 1), (r, y + h - 2),
            (m + 1, y + h - 2)], PAPER[1])
    s.line([(m, y + 2), (m, y + h - 1)], PAPER[0])
    for dy in range(3, h - 2, 2):
        s.rect(x + 2, y + dy, w // 2 - 4, 1, PAPER[0])
        s.rect(m + 2, y + dy, w // 2 - 3, 1, PAPER[0])
    if accent:
        s.rect(r - 5, y + 3, 4, 3, accent[2])
        s.rect(r - 5, y + 5, 3, 1, accent[1])
    s.light(x + 1, y + 2, w - 2, h - 3, 43)


def drawer_grid(s, x, y, cols, rows, width=7):
    s.rect(x - 1, y - 1, cols * width + 1, rows * 4 + 2, WOOD[0])
    for i in range(cols):
        for j in range(rows):
            u, v = x + i * width, y + j * 4
            s.rect(u, v, width - 1, 3, WOOD[1])
            s.rect(u, v, width - 1, 1, WOOD[2])
            s.rect(u + 2, v + 1, width - 4, 1, BRASS[2])


def records_hall():
    s = Sprite(73, 54)
    masonry(s, 3, 29, 21, 23)
    masonry(s, 22, 21, 31, 31)
    masonry(s, 49, 32, 21, 20)
    roof(s, 2, 23, 23, 6, 9, 6)
    roof(s, 48, 25, 23, 7, 5, 9)
    roof(s, 18, 12, 37, 8, 8, 9)
    masonry(s, 26, 6, 22, 8, BRICK)
    panes(s, 29, 8, 4, 4)
    s.rect(26, 12, 22, 2, STONE[2])
    roof(s, 24, 1, 26, 5, 8, 8)
    panes(s, 8, 34, 3, 7)
    s.light(9, 36, 11, 4, 56)
    s.rect(7, 41, 13, 1, STONE[2])
    s.rect(24, 24, 26, 1, STONE[2])
    arch(s, 25, 29, 20, 50)
    for x, y in ((27, 34), (29, 32), (32, 30), (37, 30), (41, 32), (43, 34)):
        s.dot(x, y, STONE[0])
    s.rect(27, 38, 2, 11, STONE[0])
    s.rect(41, 38, 2, 11, STONE[0])
    s.rect(31, 37, 8, 1, WOOD[0])
    lantern(s, 22, 37)
    s.rect(47, 34, 22, 15, RECESS)
    panes(s, 49, 34, 4, 3)
    s.rect(46, 44, 24, 3, WOOD[0])
    s.rect(46, 44, 24, 1, WOOD[2])
    drawer_grid(s, 48, 47, 4, 1, 5)
    s.light(49, 48, 18, 2, 66)
    book(s, 49, 37, 18, 7, CORAL)
    s.light(50, 39, 15, 4, 83)
    lantern(s, 67, 37)
    s.rect(5, 51, 65, 1, STONE[1])
    s.rect(26, 50, 19, 1, STONE[2])
    s.rect(25, 51, 21, 1, STONE[2])
    return s.finish()


def comparison_shelter():
    s = Sprite(60, 33)
    for x in (4, 52):
        beam(s, x, 11, 17)
        s.rect(x - 1, 28, 5, 3, STONE[1])
        s.rect(x - 1, 28, 4, 1, STONE[2])
    s.line([(6, 18), (12, 12)], WOOD[1], 2)
    s.line([(53, 18), (47, 12)], WOOD[1], 2)
    roof(s, 2, 2, 55, 8, 16, 16)
    s.rect(24, 1, 11, 1, BRASS[1])
    s.rect(8, 26, 43, 3, WOOD[0])
    s.rect(8, 26, 43, 1, WOOD[2])
    for x in (11, 45):
        beam(s, x, 28, 3)
    book(s, 10, 16, 19, 9)
    book(s, 31, 16, 18, 9, CORAL)
    s.light(11, 17, 15, 6, 79)
    s.light(33, 17, 14, 6, 79)
    s.poly([(26, 25), (29, 20), (34, 21), (33, 26)], CORAL[1])
    s.line([(28, 23), (32, 23)], PAPER[2])
    s.light(28, 22, 5, 3, 97, (255, 116, 71))
    lantern(s, 28, 12)
    return s.finish()


def copy_pavilion():
    s = Sprite(54, 43)
    s.rect(15, 10, 25, 31, RECESS)
    s.poly([(12, 12), (24, 4), (29, 4), (42, 12)], BRICK[1])
    s.line([(11, 13), (24, 4), (29, 4), (43, 13)], ROOF[0], 3)
    s.line([(11, 12), (24, 3), (29, 3), (42, 12)], ROOF[2])
    panes(s, 25, 6, 1, 5)
    masonry(s, 13, 13, 5, 28, BRICK)
    masonry(s, 37, 13, 5, 28, BRICK)
    s.rect(12, 12, 31, 2, STONE[1])
    s.rect(13, 12, 29, 1, STONE[2])
    for x in (20, 33):
        beam(s, x, 18, 22, ROOF)
        s.rect(x, 19, 3, 1, BRASS[1])
    s.rect(19, 17, 18, 3, ROOF[0])
    s.rect(19, 17, 18, 1, ROOF[2])
    s.rect(26, 18, 3, 10, BRASS[0])
    for y in range(19, 27, 2):
        s.rect(26, y, 4, 1, BRASS[2])
    s.line([(27, 25), (31, 25), (43, 20)], RECESS, 4)
    s.line([(28, 24), (31, 24), (44, 19)], BRASS[2], 2)
    s.rect(43, 18, 4, 3, CORAL[2])
    s.light(36, 21, 8, 2, 61)
    s.rect(23, 27, 10, 3, ROOF[2])
    s.rect(22, 29, 12, 2, ROOF[1])
    s.rect(17, 34, 23, 3, WOOD[0])
    s.rect(17, 34, 23, 1, WOOD[2])
    s.rect(22, 31, 11, 3, PAPER[2])
    s.rect(25, 32, 6, 1, PAPER[0])
    s.light(22, 31, 11, 3, 90)
    s.rect(3, 34, 12, 3, WOOD[2])
    beam(s, 5, 37, 4)
    s.rect(4, 30, 10, 4, PAPER[1])
    s.rect(5, 30, 7, 1, PAPER[2])
    s.line([(4, 32), (12, 32)], PAPER[0])
    s.rect(40, 35, 10, 2, WOOD[1])
    beam(s, 46, 37, 4)
    s.poly([(41, 30), (47, 29), (51, 34), (45, 37)], PAPER[2])
    s.line([(44, 32), (48, 32)], PAPER[0])
    s.line([(45, 34), (49, 34)], PAPER[0])
    s.light(43, 31, 6, 4, 49)
    s.rect(12, 40, 31, 1, STONE[2])
    return s.finish()


def bookcase(s, x, y, w):
    s.rect(x, y, w, 18, WOOD[0])
    s.rect(x + 1, y + 1, w - 2, 16, RECESS)
    for j in range(3):
        for i in range(2, w - 1, 3):
            c = (BRICK, GLASS, OLIVE, BRASS, CORAL)[(i + j * 2) % 5]
            dy = (i + j) % 2
            s.rect(x + i, y + 1 + j * 5 + dy, 2, 4 - dy, c[1])
            s.dot(x + i, y + 1 + j * 5 + dy, c[2])
        s.rect(x + 1, y + 5 + j * 5, w - 2, 1, WOOD[2])
        s.light(x + 3, y + 3 + j * 5, w - 6, 2, 43)
    s.rect(x, y + 17, w, 1, WOOD[1])


def open_reading_room():
    s = Sprite(60, 41)
    for x in (3, 30):
        s.rect(x, 15, 26, 23, RECESS)
        s.poly([(x, 17), (x, 12), (x + 23, 3), (x + 24, 17)], GLASS[0])
        s.poly([(x + 2, 16), (x + 2, 12), (x + 22, 5), (x + 22, 16)], GLASS[1])
        for i in (4, 9, 14, 19):
            h = 2 + i // 2
            s.rect(x + i, 17 - h, 1, h, GLASS[2])
            s.light(x + i + 1, 17 - h, 3, h - 1, 48)
        s.line([(x - 1, 12), (x + 24, 2)], ROOF[0], 4)
        s.line([(x - 1, 11), (x + 24, 1)], ROOF[2], 2)
        s.rect(x + 23, 4, 2, 14, ROOF[0])
        bookcase(s, x + 3, 19, 20)
        s.rect(x + 1, 17, 25, 2, BRASS[0])
        s.rect(x + 2, 17, 23, 1, BRASS[2])
    for x in (2, 28, 55):
        masonry(s, x, 17, 3, 22, BRICK)
    for x in (10, 46):
        s.rect(x - 2, 35, 9, 2, WOOD[2])
        s.rect(x - 1, 37, 2, 2, WOOD[0])
        s.rect(x + 4, 37, 2, 2, WOOD[0])
        lantern(s, x + 1, 25)
    s.rect(18, 34, 23, 3, WOOD[0])
    s.rect(18, 34, 23, 1, WOOD[2])
    book(s, 22, 27, 16, 7)
    s.light(24, 29, 12, 4, 78)
    s.rect(21, 37, 17, 2, WOOD[1])
    s.rect(2, 38, 56, 1, STONE[2])
    return s.finish()


def folio(s, x, y, c=PAPER):
    s.poly([(x + 2, y), (x + 7, y), (x + 6, y + 4), (x, y + 4)], c[1])
    s.rect(x + 2, y, 6, 1, c[2])
    s.rect(x + 2, y + 2, 4, 1, PAPER[0])
    s.light(x + 2, y + 1, 4, 3, 87)


def reference_gallery():
    s = Sprite(60, 42)
    masonry(s, 5, 14, 50, 26)
    roof(s, 2, 3, 56, 10, 13, 13)
    s.rect(5, 16, 50, 1, STONE[2])
    s.rect(6, 17, 48, 1, BRASS[1])

    arch(s, 8, 20, 16, 38)
    s.rect(8, 27, 2, 11, STONE[2])
    s.rect(22, 27, 2, 11, STONE[0])
    s.rect(10, 38, 13, 1, STONE[2])
    s.rect(9, 39, 15, 1, STONE[1])

    arch(s, 27, 19, 25, 36)
    s.rect(29, 26, 21, 10, WOOD[0])
    s.rect(30, 26, 19, 3, WOOD[1])
    for x, stagger in ((30, 0), (36, 1), (42, 0)):
        folio(s, x, 24 - stagger)
        folio(s, x, 30 - stagger)
    s.rect(29, 29, 21, 1, WOOD[2])
    s.rect(27, 35, 25, 2, STONE[2])
    s.rect(28, 36, 23, 1, STONE[0])
    s.rect(25, 20, 1, 18, STONE[2])
    for x in (6, 24, 51):
        beam(s, x, 29, 8, BRICK)
        s.rect(x - 1, 37, 4, 2, STONE[1])
    lantern(s, 24, 25)
    s.light(30, 25, 19, 2, 79)
    s.light(30, 32, 19, 2, 81)
    s.rect(5, 39, 50, 1, STONE[0])
    s.rect(5, 39, 4, 1, STONE[2])
    return s.finish()


def counter_display(kind):
    s = Sprite(22, 10)
    s.rect(2, 7, 18, 2, WOOD[0])
    s.rect(2, 7, 18, 1, WOOD[2])
    if kind == "comparison_books":
        book(s, 3, 2, 8, 5)
        book(s, 12, 2, 8, 5)
        s.rect(10, 4, 3, 2, CORAL[2])
    elif kind == "room_books_index":
        drawer_grid(s, 4, 2, 2, 1, 7)
        s.rect(5, 1, 3, 2, PAPER[2])
        s.rect(12, 1, 5, 2, PAPER[2])
        s.rect(15, 1, 1, 1, CORAL[2])
    else:
        folio(s, 5, 3)
        folio(s, 11, 1)
        s.rect(16, 5, 2, 2, CORAL[1])
    return s.finish()[0]


def page(image, at):
    layer = Image.new("RGBA", PAGE_SIZE)
    layer.alpha_composite(image, at)
    return layer


def open_communications(name):
    with Image.open(WORLD / "communications" / f"{name}.png") as image:
        return image.convert("RGBA")


def build():
    OUTPUT.mkdir(parents=True, exist_ok=True)
    for name, draw, foot in (
        ("public_reading_room", open_reading_room, 67),
        ("comparison_shelter", comparison_shelter, 67),
        ("copy_pavilion", copy_pavilion, 67),
        ("building_trading_post", reference_gallery, 80),
    ):
        sprite, glow = draw()
        y = foot - sprite.getbbox()[3]
        page(sprite, (72, y)).save(OUTPUT / f"{name}.png")
        page(glow, (72, y)).save(OUTPUT / f"{name}_glow.png")

    hall, glow = records_hall()
    hall_at = (0, 67 - hall.getbbox()[3])
    backdrop = open_communications("static_back")
    backdrop.paste((0, 0, 0, 0), (0, 0, 100, 80))  # Keep the existing pine and its shadow.
    backdrop.alpha_composite(hall, hall_at)
    backdrop.save(OUTPUT / "static_back.png")
    page(glow, hall_at).save(OUTPUT / "static_back_glow.png")

    for name in ("comparison_books", "room_books_index", "visitor_copy"):
        page(counter_display(name), (2, 55)).save(OUTPUT / f"{name}.png")

    brazier = {
        (38, 57, 68): (42, 64, 76),
        (56, 96, 106): (71, 115, 123),
        (241, 200, 120): (232, 198, 157),
    }
    for frame in range(4):
        image = open_communications(f"fire_pit_{frame}")
        pixels = image.load()
        for y in range(63, 80):
            for x in range(64, 81):
                *rgb, alpha = pixels[x, y]
                pixels[x, y] = (*brazier.get(tuple(rgb), rgb), alpha)
        image.save(OUTPUT / f"fire_pit_{frame}.png")


if __name__ == "__main__":
    build()
