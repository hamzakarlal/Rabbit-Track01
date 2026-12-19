"""Generate the Rabbit Track web app icons. Requires Pillow."""
from pathlib import Path
from PIL import Image, ImageDraw

WEB = Path(__file__).resolve().parents[1] / 'web'


def icon(size):
    scale = 4
    n = size * scale
    image = Image.new('RGBA', (n, n), '#173a2c')
    draw = ImageDraw.Draw(image)
    # A centered paw stays inside the maskable icon safe area.
    color = '#dce8d5'
    for x, y, rx, ry in [(0.29, 0.42, .056, .082), (.42, .30, .06, .085),
                         (.58, .30, .06, .085), (.71, .42, .056, .082)]:
        draw.ellipse(((x-rx)*n, (y-ry)*n, (x+rx)*n, (y+ry)*n), fill=color)
    points = [(0.50, .46), (.56, .47), (.62, .54), (.70, .64),
              (.70, .70), (.65, .74), (.57, .72), (.50, .70),
              (.43, .72), (.35, .74), (.30, .70), (.30, .64), (.38, .54), (.44, .47)]
    smooth = []
    for i, p1 in enumerate(points):
        p0, p2, p3 = points[i-1], points[(i+1) % len(points)], points[(i+2) % len(points)]
        for step in range(12):
            t = step / 12
            smooth.append(tuple(int(n * .5 * (2*p1[k] + (-p0[k]+p2[k])*t +
                (2*p0[k]-5*p1[k]+4*p2[k]-p3[k])*t*t +
                (-p0[k]+3*p1[k]-3*p2[k]+p3[k])*t*t*t)) for k in (0, 1)))
    draw.polygon(smooth, fill=color)
    return image.resize((size, size), Image.Resampling.LANCZOS)


if __name__ == '__main__':
    (WEB / 'icons').mkdir(parents=True, exist_ok=True)
    icon(32).save(WEB / 'favicon.png')
    for size in (192, 512):
        image = icon(size)
        image.save(WEB / 'icons' / f'Icon-{size}.png')
        image.save(WEB / 'icons' / f'Icon-maskable-{size}.png')
