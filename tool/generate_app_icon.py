#!/usr/bin/env python3
"""Genera l'icona di FinCouple: due anelli intrecciati su fondo Matcha Sage.

I due anelli (crema e oro) sono "Mio" e "Tuo": si intrecciano davvero, uno
passa sopra l'altro in alto e sotto in basso, come la gestione condivisa
"Nostro". Nessun testo, così l'icona resta leggibile anche a 29 px.

Uso (serve solo Pillow):

    python3 tool/generate_app_icon.py
    dart run flutter_launcher_icons

File prodotti in assets/icon/ (tutti 1024×1024):
  app_icon.png             icona completa e opaca (iOS, Android legacy)
  app_icon_background.png  sfondo delle Adaptive Icons Android
  app_icon_foreground.png  anelli su trasparente, dentro la safe zone (66 dp su 108 dp)
  app_icon_monochrome.png  anelli bianchi su trasparente (icone a tema Material You)

Il disegno avviene a 4096 px e viene ridotto con filtro Lanczos: bordi
morbidi senza seghettature.
"""
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter

SIZE = 1024
SUPERSAMPLING = 4
CANVAS = SIZE * SUPERSAMPLING
OUT_DIR = Path(__file__).resolve().parent.parent / 'assets' / 'icon'

# Palette Matcha Sage (lib/core/theme/pastel_palette.dart): fondo salvia,
# anelli nei toni crema (secondaryContainer) e oro (secondary).
BACKGROUND_TOP_LEFT = '#7DA880'
BACKGROUND_BOTTOM_RIGHT = '#3F6849'
CREAM_TOP, CREAM_BOTTOM = '#FFFBEF', '#EFE3C1'
GOLD_TOP, GOLD_BOTTOM = '#EDD397', '#C8A25B'
SHADOW = (24, 48, 31)

# Geometria degli anelli in pixel della tela 1024 per l'Adaptive Icon:
# semilarghezza del simbolo = DISTANCE + RADIUS + STROKE / 2 = 226 px,
# ben dentro il raggio della safe zone Android (66/108 × 512 ≈ 313 px).
RADIUS = 124      # raggio della linea mediana di ogni anello
STROKE = 50       # spessore dell'anello
DISTANCE = 77     # metà della distanza tra i centri
GAP = 10          # stacco che fa "passare sotto" l'anello all'incrocio
# Sull'icona iOS (e legacy) non c'è il ritaglio delle Adaptive Icons: il
# simbolo viene ingrandito per occupare circa il 62% della larghezza.
FULL_ICON_SCALE = 1.40


def _rgb(hex_color):
    value = hex_color.lstrip('#')
    return tuple(int(value[i:i + 2], 16) for i in (0, 2, 4))


def _ramp(mask, start, end):
    """Colora una maschera di gradiente (0 → start, 255 → end)."""
    a, b = _rgb(start), _rgb(end)
    channels = [
        mask.point([round(a[c] + (b[c] - a[c]) * i / 255) for i in range(256)])
        for c in range(3)
    ]
    return Image.merge('RGB', channels)


def _vertical_ramp():
    return Image.linear_gradient('L').resize((CANVAS, CANVAS), Image.BICUBIC)


def _diagonal_ramp():
    vertical = _vertical_ramp()
    horizontal = vertical.transpose(Image.Transpose.ROTATE_90)
    # (x + y) / 2: 0 in alto a sinistra, 255 in basso a destra.
    return ImageChops.add(vertical, horizontal, scale=2.0)


def _annulus(cx, cy, radius, width):
    mask = Image.new('L', (CANVAS, CANVAS), 0)
    outer = radius + width / 2
    ImageDraw.Draw(mask).ellipse(
        (cx - outer, cy - outer, cx + outer, cy + outer),
        outline=255,
        width=round(width),
    )
    return mask


def _disc(cx, cy, radius):
    mask = Image.new('L', (CANVAS, CANVAS), 0)
    ImageDraw.Draw(mask).ellipse(
        (cx - radius, cy - radius, cx + radius, cy + radius),
        fill=255,
    )
    return mask


def ring_masks(scale):
    """Maschere dei due anelli intrecciati alla scala indicata.

    In alto l'anello di sinistra passa sopra quello di destra, in basso il
    contrario: all'incrocio l'anello che sta sotto viene interrotto da uno
    stacco sottile, leggibile anche in versione monocromatica.
    """
    unit = scale * SUPERSAMPLING
    radius, stroke = RADIUS * unit, STROKE * unit
    distance, gap = DISTANCE * unit, GAP * unit
    cx = cy = CANVAS / 2
    left_x, right_x = cx - distance, cx + distance
    half_chord = (radius ** 2 - distance ** 2) ** 0.5
    top, bottom = (cx, cy - half_chord), (cx, cy + half_chord)

    left = _annulus(left_x, cy, radius, stroke)
    right = _annulus(right_x, cy, radius, stroke)
    left_halo = _annulus(left_x, cy, radius, stroke + 2 * gap)
    right_halo = _annulus(right_x, cy, radius, stroke + 2 * gap)
    crossing = stroke * 1.35
    right = ImageChops.subtract(
        right, ImageChops.multiply(left_halo, _disc(*top, crossing)),
    )
    left = ImageChops.subtract(
        left, ImageChops.multiply(right_halo, _disc(*bottom, crossing)),
    )
    return left, right


def _background():
    image = _ramp(_diagonal_ramp(), BACKGROUND_TOP_LEFT, BACKGROUND_BOTTOM_RIGHT)
    # Riflesso morbido in alto a sinistra.
    glow = _disc(CANVAS * 0.22, CANVAS * 0.18, CANVAS * 0.42).filter(
        ImageFilter.GaussianBlur(CANVAS * 0.12),
    )
    white = Image.new('RGB', (CANVAS, CANVAS), (255, 255, 255))
    return Image.composite(white, image, glow.point(lambda v: v * 0.16))


def _rings_layer(scale, shadow=True):
    """Anelli colorati (con ombra morbida) su fondo trasparente."""
    left, right = ring_masks(scale)
    layer = Image.new('RGBA', (CANVAS, CANVAS), (0, 0, 0, 0))
    if shadow:
        unit = scale * SUPERSAMPLING
        both = ImageChops.lighter(left, right)
        offset = both.transform(
            both.size,
            Image.Transform.AFFINE,
            (1, 0, 0, 0, 1, -STROKE * 0.16 * unit),
        )
        blurred = offset.filter(ImageFilter.GaussianBlur(STROKE * 0.32 * unit))
        shade = Image.new('RGBA', (CANVAS, CANVAS), (*SHADOW, 0))
        shade.putalpha(blurred.point(lambda v: v * 0.34))
        layer.alpha_composite(shade)
    vertical = _vertical_ramp()
    for mask, start, end in ((right, GOLD_TOP, GOLD_BOTTOM), (left, CREAM_TOP, CREAM_BOTTOM)):
        ring = _ramp(vertical, start, end).convert('RGBA')
        ring.putalpha(mask)
        layer.alpha_composite(ring)
    return layer


def _downsample(image):
    return image.resize((SIZE, SIZE), Image.LANCZOS)


def main():
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    background = _background()

    full = background.convert('RGBA')
    full.alpha_composite(_rings_layer(FULL_ICON_SCALE))
    # iOS vuole un'icona senza canale alfa.
    _downsample(full).convert('RGB').save(OUT_DIR / 'app_icon.png', optimize=True)

    _downsample(background).save(OUT_DIR / 'app_icon_background.png', optimize=True)
    _downsample(_rings_layer(1.0)).save(OUT_DIR / 'app_icon_foreground.png', optimize=True)

    left, right = ring_masks(1.0)
    monochrome = Image.new('RGBA', (CANVAS, CANVAS), (255, 255, 255, 0))
    monochrome.putalpha(ImageChops.lighter(left, right))
    _downsample(monochrome).save(OUT_DIR / 'app_icon_monochrome.png', optimize=True)

    for name in ('app_icon', 'app_icon_background', 'app_icon_foreground', 'app_icon_monochrome'):
        print(f'assets/icon/{name}.png')


if __name__ == '__main__':
    main()
