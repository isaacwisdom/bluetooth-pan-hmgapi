"""Render the Bluetooth PAN glyph with HMG-API's stock launcher palette."""

from pathlib import Path

from PIL import Image, ImageChops, ImageColor, ImageDraw


SIZE = 99
SCALE = 8
ROOT = Path(__file__).resolve().parents[1] / "bluetooth-pan"


def glyph():
    mask = Image.new("L", (SIZE * SCALE, SIZE * SCALE))
    draw = ImageDraw.Draw(mask)

    def box(*coords):
        return tuple(round(value * SCALE) for value in coords)

    def stroke(points, width, fill=255):
        scaled = [box(*point) for point in points]
        draw.line(scaled, width=round(width * SCALE), fill=fill, joint="curve")
        for x, y in points:
            r = width / 2
            draw.ellipse(box(x - r, y - r, x + r, y + r), fill=fill)

    draw.ellipse(box(19, 19, 80, 80), outline=255, width=5 * SCALE)
    for left, right in ((28, 71), (38, 61)):
        draw.ellipse(box(left, 20, right, 79), outline=255, width=3 * SCALE)
    draw.arc(box(19, 23, 80, 40), 18, 162, fill=255, width=3 * SCALE)
    draw.arc(box(19, 59, 80, 76), 198, 342, fill=255, width=3 * SCALE)
    stroke([(22, 49.5), (77, 49.5)], 4)

    # Clear the grid immediately behind the rune so both shapes read at a glance.
    rune = [(40, 40), (58, 57.5), (49.5, 65), (49.5, 34), (58, 41.5), (40, 59)]
    stroke(rune, 11, fill=0)
    stroke(rune, 5.5)
    circle = Image.new("L", mask.size)
    ImageDraw.Draw(circle).ellipse(box(19, 19, 80, 80), fill=255)
    return ImageChops.multiply(mask, circle).resize((SIZE, SIZE), Image.Resampling.LANCZOS)


def gradient(mask, corners):
    colors = [ImageColor.getrgb(color) for color in corners]
    tile = Image.new("RGB", mask.size)
    pixels = tile.load()
    for y in range(SIZE):
        v = min(1, max(0, (y - 19) / 61))
        for x in range(SIZE):
            u = min(1, max(0, (x - 19) / 61))
            weights = ((1 - u) * (1 - v), u * (1 - v), (1 - u) * v, u * v)
            pixels[x, y] = tuple(round(sum(w * c[i] for w, c in zip(weights, colors)))
                                 for i in range(3))
    tile.putalpha(mask)
    return tile


def main():
    mask = glyph()
    out = ROOT / "icons"
    out.mkdir(exist_ok=True)
    day = gradient(mask, ("#23e4c5", "#32b6ba", "#758cd7", "#8763cc"))
    day.save(out / "icon.png")
    gradient(mask, ("#2ab8aa", "#2d9aa3", "#4c61b4", "#4d3fae")).save(out / "icon_night.png")
    for suffix, opacity in (("", 0.2), ("_night", 0.4)):
        tile = Image.new("RGB", mask.size, "#62797f")
        tile.putalpha(mask.point(lambda value: round(value * opacity)))
        tile.save(out / f"icon_disabled{suffix}.png")

    day.save(ROOT / "app/res/drawable-nodpi/icon.png")


if __name__ == "__main__":
    main()
