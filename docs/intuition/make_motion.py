"""Run python make_motion.py with Pillow installed. Vary the slow state in Section 3."""
from math import cos, isclose, pi
from functools import lru_cache
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

SIZE = (840, 420)
S = 2
NAVY, TEXT, MUTED = "#0B192B", "#F8F3E7", "#A9BDCF"
TEAL, GOLD, CORAL = "#48DACA", "#FFC85C", "#FF8176"
GRID, PANEL = "#304760", "#162C44"


@lru_cache(None)
def font(size, bold=False):
    for name in (("segoeuib.ttf", "DejaVuSans-Bold.ttf") if bold else
                 ("segoeui.ttf", "DejaVuSans.ttf")):
        try:
            return ImageFont.truetype(name, S * size)
        except OSError:
            pass
    return ImageFont.load_default(size=S * size)


def point(x, y):
    return round(S * x), round(S * y)


def label(d, xy, text, size=17, color=TEXT, anchor="lm", bold=False):
    d.text(point(*xy), text, font=font(size, bold), fill=color, anchor=anchor)


def line(d, xy, color=GRID, width=1):
    d.line([point(*p) for p in xy], fill=color, width=round(width * S), joint="curve")


def disk(d, xy, radius, color, outline=None, width=1):
    x, y = xy
    d.ellipse([point(x - radius, y - radius), point(x + radius, y + radius)],
              fill=color, outline=outline, width=round(S * width))


def canvas():
    im = Image.new("RGB", point(*SIZE), NAVY)
    d = ImageDraw.Draw(im)
    line(d, [(32, 68), (808, 68)])
    return im, d


# A fixed palette keeps stationary artwork stable across frames.
@lru_cache(None)
def palette():
    colors = []
    for fg in (TEXT, MUTED, TEAL, GOLD, CORAL, GRID, PANEL):
        for bg in (NAVY, PANEL):
            front, back = bytes.fromhex(fg[1:]), bytes.fromhex(bg[1:])
            for k in range(17):
                colors.extend(round((a * k + b * (16 - k)) / 16)
                              for a, b in zip(front, back))
    p = Image.new("P", (1, 1))
    p.putpalette(colors)
    return p


def indexed(im):
    return im.resize(SIZE, Image.Resampling.LANCZOS).quantize(
        palette=palette(), dither=Image.Dither.NONE)


def save(frames, duration):
    frames[0].save(Path(__file__).with_name("motion.gif"), save_all=True,
                   append_images=frames[1:], duration=duration, loop=0,
                   optimize=True, disposal=1)


FRAMES = 96
MASS = 1 / 20
WINDOW = 10_000


def chart(visits, duration):
    return 80 + 41 * visits, 333 - 0.41 * duration


def draw(frame):
    # The inward stationary flows to h3 are 3 epsilon / 4 and epsilon / 4.
    # Outgoing flows have the same total. Dividing by mass gives exit rate.
    phase = (1 - cos(2 * pi * frame / FRAMES)) / 2
    epsilon = 10 ** (-3 - phase)
    visits = epsilon * WINDOW
    stay = MASS / epsilon
    assert 0 < epsilon <= 1 / 1000
    assert isclose(visits * stay, 500)
    im, d = canvas()
    label(d, (32, 34), "The rare, long visit", 27, bold=True)
    label(d, (807, 35), "Hidden state 3", 19, GOLD, "rm", True)
    label(d, (80, 95), "Mean duration per visit", 18, TEXT, "lm", True)
    for y in range(0, 501, 100):
        line(d, [chart(0, y), chart(10, y)])
        label(d, (68, chart(0, y)[1]), str(y), 16, MUTED, "rm")
    for x in range(11):
        line(d, [chart(x, 0), chart(x, 500)])
        label(d, (chart(x, 0)[0], 350), str(x), 16, MUTED, "mm")
    label(d, (285, 385), "Mean visits per 10,000 time units", 18, TEXT, "mm", True)
    x, y = chart(visits, stay)
    d.rectangle([point(80, y), point(x, 333)], fill="#155468", outline=TEAL, width=2*S)
    curve = [chart(i / 20, 10000 / i) for i in range(20, 201)]
    line(d, curve, MUTED, 2)
    disk(d, (x, y), 8, GOLD, NAVY, 2)
    # A fixed point on the reciprocal curve labels the area.
    label(d, (489, 146), "Equal areas", 18, TEAL, "rm", True)
    line(d, [(383, 160), (350, 160), chart(3, 500/3)], MUTED)
    line(d, [(526, 93), (526, 390)])
    for caption, val, row in [("Mean visits", visits, 108), ("Mean duration", stay, 154)]:
        label(d, (553, row), caption, 17)
        label(d, (806, row), f"{val:.2f}", 23, GOLD, "rm", True)
    line(d, [(554, 190), (807, 190)])
    label(d, (680, 218), "Share of time", 19, TEXT, "mm", True)
    disk(d, (680, 302), 59, None, GRID, 12)
    d.arc([point(621, 243), point(739, 361)], -90, -90 + 360 * MASS, TEAL, width=12*S)
    label(d, (680, 301), f"{MASS:.0%}", 33, TEAL, "mm", True)
    label(d, (680, 386), "500 of 10,000 time units", 17, MUTED, "mm")
    return indexed(im)


if __name__ == "__main__":
    save([draw(i) for i in range(FRAMES)], [800 if i % 48 == 0 else 75 for i in range(FRAMES)])
