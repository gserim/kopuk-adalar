"""Steam mağaza görselleri: test_gorsel.gd'nin çizdiği arka planlara oyunun kendi harfleriyle başlık yazar.
Kullanım: python3 araclar/steam_gorsel.py <arka planların klasörü> yayin/gorsel   (Pillow ister)
Harfler burada çizgilerle tanımlıdır; hiçbir yazı tipi dosyası kullanılmaz."""
import math, random, sys
from PIL import Image, ImageChops, ImageDraw, ImageFilter

# her harf: genişlik ve çizgiler (0..1 kutusunda; y aşağı). Yaylar nokta listesine çevrilir.
def yay(mx, my, rx, ry, a0, a1, n=18):
    return [(mx + rx * math.cos(math.radians(a0 + (a1 - a0) * i / n)), my + ry * math.sin(math.radians(a0 + (a1 - a0) * i / n))) for i in range(n + 1)]

HARF = {
    'K': (0.70, [[(0.0, 0.0), (0.0, 1.0)], [(0.62, 0.0), (0.06, 0.52)], [(0.2, 0.44), (0.68, 1.0)]]),
    'O': (0.84, [yay(0.42, 0.5, 0.42, 0.5, 0, 360, 40)]),
    'P': (0.66, [[(0.0, 0.0), (0.0, 1.0)], [(0.0, 0.0), (0.32, 0.0)] + yay(0.34, 0.29, 0.32, 0.29, -90, 90) + [(0.0, 0.58)]]),
    'U': (0.76, [[(0.0, 0.0), (0.0, 0.62)] + yay(0.38, 0.62, 0.38, 0.38, 180, 0) + [(0.76, 0.0)]]),
    'A': (0.84, [[(0.0, 1.0), (0.42, 0.0), (0.84, 1.0)], [(0.17, 0.68), (0.67, 0.68)]]),
    'D': (0.76, [[(0.0, 0.0), (0.0, 1.0), (0.26, 1.0)] + yay(0.28, 0.5, 0.48, 0.5, 90, -90) + [(0.0, 0.0)]]),
    'L': (0.56, [[(0.0, 0.0), (0.0, 1.0), (0.56, 1.0)]]),
    'R': (0.70, [[(0.0, 0.0), (0.0, 1.0)], [(0.0, 0.0), (0.32, 0.0)] + yay(0.34, 0.28, 0.32, 0.28, -90, 90) + [(0.0, 0.56)], [(0.3, 0.56), (0.68, 1.0)]]),
}
KAL = 0.30  # çizgi kalınlığı (harf boyuna göre)
ARA = 0.17

def maske(boyut, cizgiler, kal):
    m = Image.new('L', boyut, 0)
    d = ImageDraw.Draw(m)
    for c in cizgiler:
        d.line(c, fill=255, width=int(kal), joint='curve')
        for x, y in c:
            d.ellipse([x - kal / 2, y - kal / 2, x + kal / 2, y + kal / 2], fill=255)
    return m

def kelime(yazi, boy, ust, alt, yan, tohum):
    """Bir kelimeyi saydam zeminde çizer: koyu kontur, kaya gibi alta uzayan kalınlık, renk geçişi, üstte kar parlağı, çatlaklar."""
    r = random.Random(tohum)
    s = 3  # keskinlik için büyük çizilip küçültülür
    b = boy * s
    kal = KAL * b
    gen = sum(HARF[h][0] * b + kal + ARA * b * 0.6 for h in yazi)
    pay = int(b * 0.42)
    W, H = int(gen + pay * 2), int(b + kal + pay * 2)
    cizgi = []
    x = pay + kal / 2
    for i, h in enumerate(yazi):
        w, l = HARF[h]
        dy = [0.0, 0.055, -0.03, 0.06, 0.0, 0.045][i % 6] * b  # harfler kopuk adalar gibi inip çıkar
        aci = math.radians([-3, 2.5, -2, 3, -2.5, 2][i % 6])
        mx, my = x + w * b / 2, pay + kal / 2 + b / 2
        cl = []
        for c in l:
            n = []
            for px, py in c:
                X, Y = x + px * b - mx, pay + kal / 2 + py * b - my
                n.append((mx + X * math.cos(aci) - Y * math.sin(aci), my + dy + X * math.sin(aci) + Y * math.cos(aci)))
            cl.append(n)
        cizgi += cl
        x += w * b + kal + ARA * b * 0.6
    on = maske((W, H), cizgi, kal)
    # çatlaklar: harfleri boydan boya ince ve kırık çizgiyle ayırır
    cat = Image.new('L', (W, H), 0)
    d = ImageDraw.Draw(cat)
    for u in (0.27, 0.73):
        cx = W * u
        n = []
        y = 0
        while y < H:
            n.append((cx + r.uniform(-0.09, 0.09) * b + (y - H / 2) * 0.25, y))
            y += b * r.uniform(0.1, 0.17)
        d.line(n, fill=255, width=int(b * 0.035))
    on = ImageChops.subtract(on, cat)
    dip = int(b * 0.13)
    govde = Image.new('L', (W, H), 0)
    for i in range(0, dip, 2):
        govde = ImageChops.lighter(govde, ImageChops.offset(on, 0, i))
    kon = maske((W, H), cizgi, kal + b * 0.15)
    for i in range(0, dip + int(b * 0.02), 3):
        kon = ImageChops.lighter(kon, ImageChops.offset(kon, 0, 3) if i else kon)
    im = Image.new('RGBA', (W, H), (0, 0, 0, 0))
    im.paste(Image.new('RGBA', (W, H), (20, 22, 52, 255)), (0, 0), kon)
    im.paste(Image.new('RGBA', (W, H), yan + (255,)), (0, 0), govde)
    gec = Image.new('RGBA', (1, H))
    for y in range(H):
        u = min(1.0, max(0.0, (y - pay) / (b + kal)))
        gec.putpixel((0, y), tuple(int(ust[k] + (alt[k] - ust[k]) * u) for k in range(3)) + (255,))
    im.paste(gec.resize((W, H)), (0, 0), on)
    par = ImageChops.subtract(on, ImageChops.offset(on, 0, int(b * 0.05)))  # üst kenarda ince ışık
    im.paste(Image.new('RGBA', (W, H), (255, 255, 255, 255)), (0, 0), par.point(lambda v: int(v * 0.75)))
    return im.resize((W // s, H // s), Image.LANCZOS)

def baslik(gen, tek=False):
    a = kelime('KOPUK', 200, (255, 240, 200), (255, 158, 66), (150, 74, 48), 4)
    b = kelime('ADALAR', 200, (232, 251, 255), (92, 190, 240), (44, 92, 150), 9)
    if tek:  # yan yana
        W = a.width + b.width - 110
        im = Image.new('RGBA', (W, max(a.height, b.height)), (0, 0, 0, 0))
        im.alpha_composite(a, (0, 0)); im.alpha_composite(b, (a.width - 110, 0))
    else:
        W = max(a.width, b.width)
        im = Image.new('RGBA', (W, a.height + b.height - 128), (0, 0, 0, 0))
        im.alpha_composite(b, ((W - b.width) // 2, a.height - 128)); im.alpha_composite(a, ((W - a.width) // 2, 0))
    im = im.crop(im.getbbox())
    return im.resize((gen, round(im.height * gen / im.width)), Image.LANCZOS)

def gradyan(im, yon, guc):
    """Başlığın durduğu yanı hafifçe koyultur."""
    W, H = im.size
    m = Image.new('L', (W, 1) if yon == 'sol' else (1, H))
    n = W if yon == 'sol' else H
    for i in range(n):
        v = int(255 * guc * max(0.0, 1.0 - i / (n * 0.62)) ** 1.2)
        m.putpixel((i, 0) if yon == 'sol' else (0, i), v)
    im.paste(Image.new('RGB', im.size, (14, 14, 46)), (0, 0), m.resize(im.size))

def yerlestir(arka, boy, gen, x, y, yon, guc, tek=False, orta=False):
    im = Image.open(arka).convert('RGB')
    W, H = boy
    o = max(W / im.width, H / im.height)
    im = im.resize((round(im.width * o), round(im.height * o)), Image.LANCZOS)
    im = im.crop(((im.width - W) // 2, (im.height - H) // 2, (im.width - W) // 2 + W, (im.height - H) // 2 + H))
    if yon: gradyan(im, yon, guc)
    b = baslik(round(W * gen), tek)
    px = round(W * x) - (b.width // 2 if orta else 0)
    py = round(H * y) - b.height // 2
    g = Image.new('RGBA', im.size, (0, 0, 0, 0))
    g.paste((8, 8, 30, 150), (px, py + max(2, H // 90)), b.getchannel('A'))
    im = Image.alpha_composite(im.convert('RGBA'), g.filter(ImageFilter.GaussianBlur(H / 70)))
    im.alpha_composite(b, (px, py))
    return im.convert('RGB')

def main():
    k, c = sys.argv[1], sys.argv[2]
    yaz = lambda ad, im: (im.save(f'{c}/{ad}.png', optimize=True), print(ad, im.size))
    yaz('baslik_920x430', yerlestir(f'{k}/arka_yatay.png', (920, 430), 0.50, 0.035, 0.46, 'sol', 0.72))
    yaz('baslik_460x215', yerlestir(f'{k}/arka_yatay.png', (460, 215), 0.52, 0.03, 0.46, 'sol', 0.72))
    yaz('kucuk_462x174', yerlestir(f'{k}/arka_kucuk.png', (462, 174), 0.62, 0.02, 0.47, 'sol', 0.6))
    yaz('ana_1232x706', yerlestir(f'{k}/arka_ana.png', (1232, 706), 0.47, 0.04, 0.36, 'sol', 0.66))
    yaz('dikey_748x896', yerlestir(f'{k}/arka_dikey.png', (748, 896), 0.86, 0.5, 0.23, 'ust', 0.5, orta=True))
    yaz('kitaplik_600x900', yerlestir(f'{k}/arka_kitaplik.png', (600, 900), 0.88, 0.5, 0.2, 'ust', 0.5, orta=True))
    im = Image.open(f'{k}/arka_genis.png').convert('RGB')
    im.save(f'{c}/kitaplik_genis_3840x1240.jpg', quality=92); print('kitaplik_genis', im.size)
    lo = baslik(1280)
    if lo.height > 720: lo = lo.resize((round(lo.width * 720 / lo.height), 720), Image.LANCZOS)
    yaz('kitaplik_logo_saydam', lo)

if __name__ == '__main__':
    main()
