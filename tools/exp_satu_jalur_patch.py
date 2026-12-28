import pathlib, re
p = pathlib.Path('lib/main.dart')
s = p.read_text()

# 1. Matikan panggilan tambah_exp, EXP server sekarang dari trigger gift_log
s2, n = re.subn(r"supa\('POST','rpc/tambah_exp'.*?\}\}\);\}", "", s, count=1, flags=re.S)
print('rpc tambah_exp dibuang:', n)
s = s2

# 2. Label +EXP harga penuh, bukan dibagi 25
lama = "+${(((giftPilih?[2] as int?)??0)/25).round()} EXP"
baru = "+${(giftPilih?[2] as int?)??0} EXP"
print('label EXP:', s.count(lama))
s = s.replace(lama, baru)

p.write_text(s)
print('selesai')
