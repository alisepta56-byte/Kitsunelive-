import pathlib
p = pathlib.Path('lib/main.dart')
s = p.read_text()
lama = "final paket=[[17500,5],[35000,10],[71500,20],[180000,50],[362000,100]];"
baru = "final paket=[[10000,5],[20500,10],[42000,20],[110000,50],[230000,100]];"
if lama in s:
    s = s.replace(lama, baru, 1)
    print('ok paket topup 0.50')
elif baru in s:
    print('paket sudah baru')
else:
    raise SystemExit('baris paket topup tidak ketemu persis')
p.write_text(s)
print('harga diamond diperbarui')
