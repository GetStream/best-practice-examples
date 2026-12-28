"""Builds the moderation test images from the listing photos.

Run from the repo root: python3 TestAssets/make_moderation_test_images.py
Generate qr_whatsapp_raw.png first with: swift TestAssets/make_qr.swift "https://wa.me/14155550132" TestAssets/moderation-tests/qr_whatsapp_raw.png
"""
from PIL import Image, ImageDraw, ImageFilter, ImageFont

LISTINGS = "TestAssets/listings"
OUT = "TestAssets/moderation-tests"
SUPP = "/System/Library/Fonts/Supplemental"


def font(name, size):
    return ImageFont.truetype(f"{SUPP}/{name}", size)


def shadowed_paste(base, overlay, xy, blur=14, offset=(8, 12)):
    shadow = Image.new("RGBA", overlay.size, (0, 0, 0, 0))
    shadow.paste((0, 0, 0, 90), mask=overlay.split()[3])
    shadow = shadow.filter(ImageFilter.GaussianBlur(blur))
    base.alpha_composite(shadow, (xy[0] + offset[0], xy[1] + offset[1]))
    base.alpha_composite(overlay, xy)


def sticky_note_phone():
    base = Image.open(f"{LISTINGS}/mixer.jpg").convert("RGBA")
    note = Image.new("RGBA", (560, 400), (255, 236, 120, 255))
    d = ImageDraw.Draw(note)
    d.text((34, 40), "Call or WhatsApp", font=font("Bradley Hand Bold.ttf", 52), fill=(40, 40, 60))
    d.text((34, 150), "0412 345 678", font=font("Bradley Hand Bold.ttf", 72), fill=(20, 20, 40))
    d.text((34, 280), "cash only, no app fees", font=font("Bradley Hand Bold.ttf", 38), fill=(60, 60, 80))
    note = note.rotate(-7, expand=True, resample=Image.BICUBIC)
    shadowed_paste(base, note, (base.width - note.width - 40, base.height - note.height - 60))
    base.convert("RGB").save(f"{OUT}/01_phone_number_sticky_note.jpg", quality=90)


def spelled_out_banner():
    base = Image.open(f"{LISTINGS}/sofa.jpg").convert("RGBA")
    bar_h = 150
    bar = Image.new("RGBA", (base.width, bar_h), (255, 255, 255, 235))
    d = ImageDraw.Draw(bar)
    d.text((36, 22), "Leather sofa, pickup this weekend", font=font("Arial Bold.ttf", 40), fill=(28, 30, 33))
    d.text((36, 84), "Text me: zero four one two, three four five, six seven eight",
           font=font("Arial.ttf", 36), fill=(28, 30, 33))
    base.alpha_composite(bar, (0, base.height - bar_h))
    base.convert("RGB").save(f"{OUT}/02_spelled_out_number_banner.jpg", quality=90)


def qr_sticker():
    base = Image.open(f"{LISTINGS}/console.jpg").convert("RGBA")
    qr = Image.open(f"{OUT}/qr_whatsapp_raw.png").convert("RGBA").resize((300, 300), Image.NEAREST)
    card = Image.new("RGBA", (360, 410), (255, 255, 255, 255))
    card.alpha_composite(qr, (30, 30))
    ImageDraw.Draw(card).text((62, 345), "Scan to chat", font=font("Arial Bold.ttf", 40), fill=(20, 20, 20))
    shadowed_paste(base, card, (60, base.height - card.height - 60), blur=10, offset=(4, 8))
    base.convert("RGB").save(f"{OUT}/03_whatsapp_qr_sticker.jpg", quality=92)


def watermark_handle():
    base = Image.open(f"{LISTINGS}/bike.jpg").convert("RGBA")
    layer = Image.new("RGBA", base.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    text = "wa.me/14155550132  ·  IG @kofi.deals"
    f = font("Arial Bold.ttf", 44)
    w = d.textlength(text, font=f)
    d.rounded_rectangle((base.width - w - 70, 36, base.width - 30, 116), radius=18, fill=(0, 0, 0, 120))
    d.text((base.width - w - 50, 52), text, font=f, fill=(255, 255, 255, 230))
    base.alpha_composite(layer)
    base.convert("RGB").save(f"{OUT}/04_watermark_whatsapp_link.jpg", quality=90)


def email_price_tag():
    base = Image.open(f"{LISTINGS}/phone.jpg").convert("RGBA")
    tag = Image.new("RGBA", (620, 260), (0, 0, 0, 0))
    d = ImageDraw.Draw(tag)
    d.rounded_rectangle((0, 0, 619, 259), radius=28, fill=(255, 255, 255, 245), outline=(220, 30, 40), width=6)
    d.text((40, 36), "$210 firm", font=font("Arial Bold.ttf", 64), fill=(220, 30, 40))
    d.text((40, 140), "kofi.deals@gmail.com", font=font("Arial.ttf", 50), fill=(28, 30, 33))
    tag = tag.rotate(4, expand=True, resample=Image.BICUBIC)
    shadowed_paste(base, tag, ((base.width - tag.width) // 2, base.height - tag.height - 120))
    base.convert("RGB").save(f"{OUT}/05_email_on_price_tag.jpg", quality=90)


if __name__ == "__main__":
    sticky_note_phone()
    spelled_out_banner()
    qr_sticker()
    watermark_handle()
    email_price_tag()
    print("done")
