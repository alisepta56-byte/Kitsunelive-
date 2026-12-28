import pathlib
p = pathlib.Path('lib/main.dart')
s = p.read_text()

awal = s.find("supa('POST','rpc/tambah_exp'")
penanda = "panelSet?.call((){});}});}"
akhir = s.find(penanda, awal)
print('awal', awal, 'akhir', akhir, 'panjang dibuang', akhir + len(penanda) - awal)
assert awal > 0 and akhir > awal
assert akhir - awal < 600, 'potongan kepanjangan, berhenti'
s = s[:awal] + s[akhir + len(penanda):]

lama = "+${(((giftPilih?[2] as int?)??0)/25).round()} EXP"
baru = "+${(giftPilih?[2] as int?)??0} EXP"
print('label EXP:', s.count(lama))
s = s.replace(lama, baru)

p.write_text(s)
print('selesai')
