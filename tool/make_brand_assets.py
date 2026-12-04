"""Builds the Selera logo assets from the source logo image.

    python tool/make_brand_assets.py <source_logo.png>

Source: the chosen AI-generated logo (maroon "S" with an orange flame above
"selera" and a small tagline, on a cream background). Outputs:

  assets/images/selera_mark.png   the "S" mark, transparent background
  assets/images/selera_logo.png   "S" mark + "selera" (tagline cropped off)
  assets/images/logo.png          square app icon: mark on a white tile
                                  (used by flutter_launcher_icons)
  web/favicon.png, web/icons/*    browser tab + install icons

Crop boxes are fractions of the source size, so any resolution works.
"""
import sys
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
MARK_BOX = (0.37, 0.15, 0.64, 0.574)   # the "S" with its flame
LOGO_BOX = (0.22, 0.15, 0.78, 0.760)   # "S" + "selera", no tagline


def remove_background(image: Image.Image, tolerance: int = 38) -> Image.Image:
    """Makes the flat cream background transparent, with soft edges."""
    image = image.convert("RGBA")
    bg = image.getpixel((2, 2))[:3]
    pixels = image.load()
    width, height = image.size
    for y in range(height):
        for x in range(width):
            r, g, b, _ = pixels[x, y]
            distance = max(abs(r - bg[0]), abs(g - bg[1]), abs(b - bg[2]))
            if distance <= tolerance:
                alpha = 0
            elif distance <= tolerance * 2:
                alpha = int(255 * (distance - tolerance) / tolerance)
            else:
                alpha = 255
            pixels[x, y] = (r, g, b, alpha)
    return image


def crop(image: Image.Image, box) -> Image.Image:
    w, h = image.size
    part = image.crop((int(box[0] * w), int(box[1] * h),
                       int(box[2] * w), int(box[3] * h)))
    # Trim to the visible artwork.
    bbox = part.getbbox()
    return part.crop(bbox) if bbox else part


def on_tile(mark: Image.Image, size: int, padding: float,
            background=(255, 255, 255, 255)) -> Image.Image:
    tile = Image.new("RGBA", (size, size), background)
    inner = int(size * (1 - 2 * padding))
    scaled = mark.copy()
    scaled.thumbnail((inner, inner), Image.LANCZOS)
    tile.alpha_composite(scaled, ((size - scaled.width) // 2,
                                  (size - scaled.height) // 2))
    return tile


def main(source: str) -> None:
    clean = remove_background(Image.open(source))
    mark = crop(clean, MARK_BOX)
    logo = crop(clean, LOGO_BOX)

    images = ROOT / "assets" / "images"
    mark_out = mark.copy()
    mark_out.thumbnail((512, 512), Image.LANCZOS)
    mark_out.save(images / "selera_mark.png", optimize=True)
    logo_out = logo.copy()
    logo_out.thumbnail((900, 900), Image.LANCZOS)
    logo_out.save(images / "selera_logo.png", optimize=True)
    on_tile(mark, 1024, 0.16).convert("RGB").save(images / "logo.png")

    web = ROOT / "web"
    on_tile(mark, 64, 0.08).save(web / "favicon.png")
    for size in (192, 512):
        on_tile(mark, size, 0.14).save(web / "icons" / f"Icon-{size}.png")
        # Maskable icons need extra safe-zone padding.
        on_tile(mark, size, 0.24).save(
            web / "icons" / f"Icon-maskable-{size}.png")
    print("mark", mark.size, "logo", logo.size)


if __name__ == "__main__":
    main(sys.argv[1])
