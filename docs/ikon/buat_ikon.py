"""Membuat ikon aplikasi dari satu definisi bentuk (kanvas 108, ukuran ikon adaptif Android).

Jalankan dari mana saja: python docs/ikon/buat_ikon.py   (butuh Pillow)
"""
from pathlib import Path
from PIL import Image, ImageDraw

AKAR = Path(__file__).resolve().parents[2]
LATAR, TINTA, INDIGO = '#F4F6FC', '#101828', '#2F4BD8'
W = 11  # tebal garis

# ('garis', x1, y1, x2, y2, warna) | ('cincin', cx, cy, r, warna) | ('titik', cx, cy, r, warna)
KONSEP = {
    # "b" dari angka 1 (garis) dan 0 (cincin).
    'satu_nol': [('garis', 40.5, 32, 40.5, 62, TINTA), ('cincin', 54, 62, 13.5, INDIGO)],
    # Tanda bagi: ilmu bertambah saat dibagi.
    'bagi': [('titik', 54, 35, 6.5, TINTA), ('garis', 36, 54, 72, 54, INDIGO), ('titik', 54, 73, 6.5, TINTA)],
    # Sudut siku (dasar yang tegak) dan satu titik: murid.
    'siku': [('garis', 37, 33, 37, 73, TINTA), ('garis', 37, 73, 75, 73, TINTA), ('titik', 61, 48, 9, INDIGO)],
}
PILIHAN = 'satu_nol'


def gambar(bentuk, sisi, latar=LATAR, sudut=0.0, potong=0.0):
    """potong: bagian tepi kanvas 108 yang dibuang (ikon biasa memakai 18)."""
    s = sisi * 4
    skala = s / (108 - 2 * potong)
    p = lambda v: (v - potong) * skala
    im = Image.new('RGBA', (s, s), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    if latar:
        d.rounded_rectangle([0, 0, s - 1, s - 1], radius=s * sudut, fill=latar)

    def bulat(x, y, r, warna):
        d.ellipse([p(x - r), p(y - r), p(x + r), p(y + r)], fill=warna)

    for b in bentuk:
        if b[0] == 'garis':
            _, x1, y1, x2, y2, c = b
            d.line([p(x1), p(y1), p(x2), p(y2)], fill=c, width=round(W * skala))
            bulat(x1, y1, W / 2, c)
            bulat(x2, y2, W / 2, c)
        elif b[0] == 'cincin':
            _, x, y, r, c = b
            R = r + W / 2
            d.ellipse([p(x - R), p(y - R), p(x + R), p(y + R)], outline=c, width=round(W * skala))
        else:
            bulat(*b[1:4], b[4])
    return im.resize((sisi, sisi), Image.LANCZOS)


def vektor(bentuk, warna=None, skala=1.0, geser=0.0):
    keluar = []
    for b in bentuk:
        c = warna or b[-1]
        if b[0] == 'garis':
            _, x1, y1, x2, y2, _ = b
            keluar.append(f'<path android:strokeColor="{c}" android:strokeWidth="{W}" android:strokeLineCap="round" android:pathData="M{x1},{y1}L{x2},{y2}" />')
        else:
            x, y, r = b[1:4]
            data = f'M{x},{y - r}a{r},{r} 0 1,1 0,{2 * r}a{r},{r} 0 1,1 0,{-2 * r}z'
            atribut = (f'android:strokeColor="{c}" android:strokeWidth="{W}"' if b[0] == 'cincin'
                       else f'android:fillColor="{c}"')
            keluar.append(f'<path {atribut} android:pathData="{data}" />')
    isi = '\n        '.join(keluar)
    return f'    <group android:scaleX="{skala}" android:scaleY="{skala}" android:translateX="{geser}" android:translateY="{geser}">\n        {isi}\n    </group>\n'


def xml_vektor(sisi_dp, pandang, isi):
    return (f'<?xml version="1.0" encoding="utf-8"?>\n<vector xmlns:android="http://schemas.android.com/apk/res/android"\n'
            f'    android:width="{sisi_dp}dp" android:height="{sisi_dp}dp"\n'
            f'    android:viewportWidth="{pandang}" android:viewportHeight="{pandang}">\n{isi}</vector>\n')


def pasang(nama):
    bentuk = KONSEP[nama]
    res = AKAR / 'app/android/app/src/main/res'
    (res / 'mipmap-anydpi-v26').mkdir(exist_ok=True)
    (res / 'drawable/ic_launcher_foreground.xml').write_text(xml_vektor(108, 108, vektor(bentuk)), 'utf-8')
    (res / 'drawable/ic_launcher_monochrome.xml').write_text(xml_vektor(108, 108, vektor(bentuk, '#000000')), 'utf-8')
    (res / 'mipmap-anydpi-v26/ic_launcher.xml').write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
        '    <background android:drawable="@color/ikon_latar" />\n'
        '    <foreground android:drawable="@drawable/ic_launcher_foreground" />\n'
        '    <monochrome android:drawable="@drawable/ic_launcher_monochrome" />\n</adaptive-icon>\n', 'utf-8')
    (res / 'values/colors.xml').write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n<resources>\n    <color name="splash">#2F4BD8</color>\n'
        f'    <color name="ikon_latar">{LATAR}</color>\n</resources>\n', 'utf-8')
    for folder, sisi in [('mdpi', 48), ('hdpi', 72), ('xhdpi', 96), ('xxhdpi', 144), ('xxxhdpi', 192)]:
        gambar(bentuk, sisi, sudut=0.22, potong=18).save(res / f'mipmap-{folder}/ic_launcher.png')
    web = AKAR / 'app/web'
    gambar(bentuk, 32, sudut=0.22, potong=20).save(web / 'favicon.png')
    for sisi in (192, 512):
        gambar(bentuk, sisi, sudut=0.22, potong=18).save(web / f'icons/Icon-{sisi}.png')
        gambar(bentuk, sisi, potong=8).save(web / f'icons/Icon-maskable-{sisi}.png')


def lembar(ke):
    from PIL import ImageFont
    huruf = ImageFont.truetype(str(AKAR / 'app/assets/fonts/Figtree-SemiBold.ttf'), 30)
    kecil = ImageFont.truetype(str(AKAR / 'app/assets/fonts/Figtree-Medium.ttf'), 22)
    judul = {'satu_nol': ('A. Satu dan Nol (saran)', 'huruf b dari angka 1 dan 0'),
             'bagi': ('B. Bagi', 'ilmu bertambah saat dibagi'),
             'siku': ('C. Siku', 'dasar yang tegak, satu murid')}
    k = Image.new('RGB', (1400, 730), '#C9D0DE')
    d = ImageDraw.Draw(k)
    for i, (nama, bentuk) in enumerate(KONSEP.items()):
        x = 50 + i * 450
        d.text((x, 36), judul[nama][0], font=huruf, fill=TINTA)
        d.text((x, 78), judul[nama][1], font=kecil, fill='#3B4455')
        for im, pos in [(gambar(bentuk, 400, sudut=0.22, potong=18), (x, 130)),
                        (gambar(bentuk, 150, sudut=0.5, potong=18), (x, 560 - 10)),
                        (gambar(bentuk, 96, sudut=0.22, potong=18), (x + 180, 580)),
                        (gambar(bentuk, 48, sudut=0.22, potong=18), (x + 306, 604))]:
            k.paste(im, pos, im)
    k.save(ke)


if __name__ == '__main__':
    import sys
    pasang(PILIHAN)
    if len(sys.argv) > 1:
        lembar(sys.argv[1])
    print('terpasang:', PILIHAN)
