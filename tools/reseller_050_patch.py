import pathlib, re
p = pathlib.Path('lib/main.dart')
baris = p.read_text().split('\n')
ganti = [
    ('362000', '230000'), ('362.000', '230.000'),
    ('180000', '110000'), ('180.000', '110.000'),
    ('71500', '42000'), ('71.500', '42.000'),
    ('35000', '20500'), ('35.000', '20.500'),
    ('17500', '10000'), ('17.500', '10.000'),
]
kunci = ('reseller', 'agent', 'agen', 'paket', 'harga', 'topup', 'top up', 'diamond')
berubah = 0
for i, b in enumerate(baris):
    rendah = b.lower()
    if any(k in rendah for k in kunci):
        asli = b
        for lama, baru in ganti:
            b = b.replace(lama, baru)
        if b != asli:
            baris[i] = b
            berubah += 1
            print('diubah:', b.strip()[:120])
p.write_text('\n'.join(baris))
print('total baris diubah:', berubah)
if berubah == 0:
    print('tidak ada baris reseller/paket dengan harga lama, mungkin sudah baru atau harganya dari server')
