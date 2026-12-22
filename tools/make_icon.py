from PIL import Image, ImageDraw
from pathlib import Path

OUT = Path("Gaimingba/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png")
OUT.parent.mkdir(parents=True, exist_ok=True)

BASE = 512
S = 2
W = 1024 * S
bg = Image.new("RGB", (BASE, BASE))
px = bg.load()
c0 = (58, 75, 63)
c1 = (23, 33, 28)
cx, cy = BASE * 0.70, BASE * 0.18
for y in range(BASE):
    for x in range(BASE):
        d = ((x - cx) ** 2 + (y - cy) ** 2) ** 0.5 / (BASE * 1.05)
        t = min(max(d, 0.0), 1.0)
        px[x, y] = (
            int(c0[0] * (1 - t) + c1[0] * t),
            int(c0[1] * (1 - t) + c1[1] * t),
            int(c0[2] * (1 - t) + c1[2] * t),
        )
img = bg.resize((W, W), Image.BICUBIC).convert("RGBA")
dr = ImageDraw.Draw(img)


def P(x, y):
    return (x * 1024 * S / 24, y * 1024 * S / 24)


def curve(p0, p1, p2, p3, n=64):
    pts = []
    for i in range(n + 1):
        t = i / n
        x = (1 - t) ** 3 * p0[0] + 3 * (1 - t) ** 2 * t * p1[0] + 3 * (1 - t) * t * t * p2[0] + t ** 3 * p3[0]
        y = (1 - t) ** 3 * p0[1] + 3 * (1 - t) ** 2 * t * p1[1] + 3 * (1 - t) * t * t * p2[1] + t ** 3 * p3[1]
        pts.append(P(x, y))
    return pts


def stroke(points, width, color):
    w = int(width * 1024 * S / 24)
    r = w / 2
    for i in range(len(points) - 1):
        dr.line([points[i], points[i + 1]], fill=color, width=w)
    for x, y in points:
        dr.ellipse((x - r, y - r, x + r, y + r), fill=color)


ring_w = int(0.62 * 1024 * S / 24)
dr.ellipse((P(2.6, 2.6), P(20.8, 20.8)), outline=(214, 174, 106, 150), width=ring_w)

white = (248, 242, 230, 255)
stroke(curve((11.1, 5.7), (10.0, 7.3), (8.8, 8.6), (7.4, 9.5)), 1.18, white)
pts = [P(9.6, 7.0), P(13.8, 7.0)] + curve((13.8, 7.0), (13.4, 8.9), (11.8, 10.4), (8.4, 11.2))
stroke(pts, 1.18, white)
stroke([P(11.3, 8.1), P(12.6, 9.1)], 1.18, white)
x0, y0 = P(9.1, 13.4)
x1, y1 = P(14.7, 17.1)
dr.rounded_rectangle((x0, y0, x1, y1), radius=int(0.45 * 1024 * S / 24), outline=white, width=int(1.18 * 1024 * S / 24))

sx0, sy0 = P(16.2, 3.9)
sx1, sy1 = P(19.7, 7.4)
dr.rounded_rectangle((sx0, sy0, sx1, sy1), radius=int(0.7 * 1024 * S / 24), fill=(196, 78, 53, 255))
dr.ellipse(
    (
        sx0 + int(0.75 * 1024 * S / 24),
        sy0 + int(0.75 * 1024 * S / 24),
        sx0 + int(1.1 * 1024 * S / 24),
        sy0 + int(1.1 * 1024 * S / 24),
    ),
    fill=(240, 210, 170, 120),
)
sp = [
    (18.4, 13.4), (18.75, 14.6), (19.95, 14.95), (18.75, 15.3),
    (18.4, 16.5), (18.05, 15.3), (16.85, 14.95), (18.05, 14.6),
]
dr.polygon([P(x, y) for x, y in sp], fill=(214, 174, 106, 255))

img = img.resize((1024, 1024), Image.LANCZOS).convert("RGB")
img.save(OUT, optimize=True)
print("wrote", OUT, OUT.stat().st_size)
