import pathlib
p = pathlib.Path('lib/main.dart')
s = p.read_text()
awal = s.find("String gambarGift(String n){")
penanda = "return 'assets/gift/'+n.split(' ')[0].toLowerCase().replaceAll('kitsune','istana')+'.png';}"
akhir = s.find(penanda, awal)
print('awal', awal, 'akhir', akhir, 'panjang', akhir + len(penanda) - awal)
assert awal > 0 and akhir > awal
fungsi = s[awal:akhir + len(penanda)]
s = s[:awal] + s[akhir + len(penanda):]
tujuan = s.find("Widget bubbleChat(String e){")
print('tujuan', tujuan)
s = s[:tujuan] + fungsi + "\n" + s[tujuan:]
p.write_text(s)
print('selesai')
