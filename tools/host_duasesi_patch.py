import pathlib
p=pathlib.Path('lib/main.dart'); s=p.read_text()
lama="Text('Jam 19.00-00.00 WIB, maks 2 jam per hari'"
baru=r"Text('Pagi 09.00-18.00: 50/25/10 diamond\nMalam 18.00-00.00: 100/50/20 diamond\nMaks 2 jam per sesi'"
if lama in s:
    s=s.replace(lama,baru,1); print('ok tulisan dua sesi')
else:
    print('tulisan jam tidak ketemu')
# angka di kartu rank itu rate malam, kasih label
lama2="const Text('Makin tinggi rank, makin besar penghasilanmu!'"
baru2="const Text('Rate malam di bawah ini, pagi separuhnya. Makin tinggi rank, makin besar penghasilanmu!'"
if lama2 in s:
    s=s.replace(lama2,baru2,1); print('ok keterangan rate')
p.write_text(s)
print('selesai')
