#!/usr/bin/env python3
"""
Script to generate app icons for Retro Game Creator
"""

from PIL import Image, ImageDraw, ImageFilter
import os

def create_pixel_art_icon(size):
    """Create a pixel art style app icon"""
    # Create image with gradient background
    img = Image.new('RGB', (size, size))
    draw = ImageDraw.Draw(img)

    # Draw gradient background
    for y in range(size):
        ratio = y / size
        r = int(51 * (1 - ratio) + 26 * ratio)
        g = int(77 * (1 - ratio) + 38 * ratio)
        b = int(128 * (1 - ratio) + 77 * ratio)
        draw.line([(0, y), (size, y)], fill=(r, g, b))

    # Calculate pixel size for 8x8 grid
    pixel_size = size // 8

    # Pixel art pattern (game controller/sprite icon)
    pattern = [
        [0, 0, 1, 1, 1, 1, 0, 0],
        [0, 1, 2, 2, 2, 2, 1, 0],
        [1, 2, 3, 2, 2, 3, 2, 1],
        [1, 2, 2, 2, 2, 2, 2, 1],
        [1, 2, 4, 2, 2, 4, 2, 1],
        [1, 2, 2, 2, 2, 2, 2, 1],
        [0, 1, 2, 2, 2, 2, 1, 0],
        [0, 0, 1, 1, 1, 1, 0, 0]
    ]

    # Color palette
    colors = [
        None,  # Transparent
        (77, 77, 77),      # Dark gray
        (230, 77, 77),     # Red
        (77, 230, 230),    # Cyan
        (230, 230, 77)     # Yellow
    ]

    # Draw pixels
    for row in range(8):
        for col in range(8):
            color_idx = pattern[row][col]
            if color_idx > 0:
                x = col * pixel_size
                y = row * pixel_size
                color = colors[color_idx]
                draw.rectangle([x, y, x + pixel_size - 1, y + pixel_size - 1], fill=color)

                # Add subtle border for pixel effect
                border_color = (0, 0, 0, 76)
                draw.rectangle([x, y, x + pixel_size - 1, y + pixel_size - 1], outline=border_color, width=max(1, size // 512))

    # Add subtle shine effect
    shine = Image.new('RGBA', (size, size), (255, 255, 255, 0))
    shine_draw = ImageDraw.Draw(shine)
    for y in range(size // 2):
        alpha = int(76 * (1 - y / (size // 2)))
        shine_draw.line([(0, y), (size, y)], fill=(255, 255, 255, alpha))

    img = img.convert('RGBA')
    img = Image.alpha_composite(img, shine)

    return img

def generate_all_icons():
    """Generate all required app icon sizes"""
    # Icon sizes for iOS app
    sizes = [
        # iPhone Notification
        ("AppIcon-20@2x", 40),
        ("AppIcon-20@3x", 60),

        # iPhone Settings
        ("AppIcon-29@2x", 58),
        ("AppIcon-29@3x", 87),

        # iPhone Spotlight
        ("AppIcon-40@2x", 80),
        ("AppIcon-40@3x", 120),

        # iPhone App
        ("AppIcon-60@2x", 120),
        ("AppIcon-60@3x", 180),

        # iPad Notification
        ("AppIcon-20@1x", 20),
        ("AppIcon-20@2x-ipad", 40),

        # iPad Settings
        ("AppIcon-29@1x", 29),
        ("AppIcon-29@2x-ipad", 58),

        # iPad Spotlight
        ("AppIcon-40@1x", 40),
        ("AppIcon-40@2x-ipad", 80),

        # iPad App
        ("AppIcon-76@1x", 76),
        ("AppIcon-76@2x", 152),
        ("AppIcon-83.5@2x", 167),

        # App Store
        ("AppIcon-1024@1x", 1024),
    ]

    output_dir = "Retro Game Creator/Assets.xcassets/AppIcon.appiconset"

    print("🎨 Generating app icons...")

    for name, size in sizes:
        icon = create_pixel_art_icon(size)
        filename = f"{name}.png"
        filepath = os.path.join(output_dir, filename)
        icon.save(filepath, "PNG")
        print(f"✅ Generated: {filename} ({size}x{size})")

    print(f"\n🎉 Successfully generated {len(sizes)} app icons!")
    print(f"📁 Icons saved to: {output_dir}")

def update_contents_json():
    """Update Contents.json for AppIcon"""
    contents_json = """{
  "images" : [
    {
      "filename" : "AppIcon-20@2x.png",
      "idiom" : "iphone",
      "scale" : "2x",
      "size" : "20x20"
    },
    {
      "filename" : "AppIcon-20@3x.png",
      "idiom" : "iphone",
      "scale" : "3x",
      "size" : "20x20"
    },
    {
      "filename" : "AppIcon-29@2x.png",
      "idiom" : "iphone",
      "scale" : "2x",
      "size" : "29x29"
    },
    {
      "filename" : "AppIcon-29@3x.png",
      "idiom" : "iphone",
      "scale" : "3x",
      "size" : "29x29"
    },
    {
      "filename" : "AppIcon-40@2x.png",
      "idiom" : "iphone",
      "scale" : "2x",
      "size" : "40x40"
    },
    {
      "filename" : "AppIcon-40@3x.png",
      "idiom" : "iphone",
      "scale" : "3x",
      "size" : "40x40"
    },
    {
      "filename" : "AppIcon-60@2x.png",
      "idiom" : "iphone",
      "scale" : "2x",
      "size" : "60x60"
    },
    {
      "filename" : "AppIcon-60@3x.png",
      "idiom" : "iphone",
      "scale" : "3x",
      "size" : "60x60"
    },
    {
      "filename" : "AppIcon-20@1x.png",
      "idiom" : "ipad",
      "scale" : "1x",
      "size" : "20x20"
    },
    {
      "filename" : "AppIcon-20@2x-ipad.png",
      "idiom" : "ipad",
      "scale" : "2x",
      "size" : "20x20"
    },
    {
      "filename" : "AppIcon-29@1x.png",
      "idiom" : "ipad",
      "scale" : "1x",
      "size" : "29x29"
    },
    {
      "filename" : "AppIcon-29@2x-ipad.png",
      "idiom" : "ipad",
      "scale" : "2x",
      "size" : "29x29"
    },
    {
      "filename" : "AppIcon-40@1x.png",
      "idiom" : "ipad",
      "scale" : "1x",
      "size" : "40x40"
    },
    {
      "filename" : "AppIcon-40@2x-ipad.png",
      "idiom" : "ipad",
      "scale" : "2x",
      "size" : "40x40"
    },
    {
      "filename" : "AppIcon-76@1x.png",
      "idiom" : "ipad",
      "scale" : "1x",
      "size" : "76x76"
    },
    {
      "filename" : "AppIcon-76@2x.png",
      "idiom" : "ipad",
      "scale" : "2x",
      "size" : "76x76"
    },
    {
      "filename" : "AppIcon-83.5@2x.png",
      "idiom" : "ipad",
      "scale" : "2x",
      "size" : "83.5x83.5"
    },
    {
      "filename" : "AppIcon-1024@1x.png",
      "idiom" : "ios-marketing",
      "scale" : "1x",
      "size" : "1024x1024"
    }
  ],
  "info" : {
    "author" : "xcode",
    "version" : 1
  }
}"""

    output_path = "Retro Game Creator/Assets.xcassets/AppIcon.appiconset/Contents.json"
    with open(output_path, 'w') as f:
        f.write(contents_json)
    print(f"📝 Updated Contents.json")

if __name__ == "__main__":
    try:
        generate_all_icons()
        update_contents_json()
        print("\n✨ All done! Your app icons are ready.")
    except Exception as e:
        print(f"❌ Error: {e}")
        import traceback
        traceback.print_exc()
