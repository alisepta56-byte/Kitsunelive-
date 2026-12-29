import pathlib
p = pathlib.Path('lib/main.dart')
s = p.read_text()

lama = "${peranAdminKu?' [SUPER ADMIN]':peranHostKu?' [HOST]':''}"
baru = "${sayaAdmin?' [SUPER ADMIN]':(statusHostKu=='disetujui')?' [HOST]':''}"

if lama in s:
    s = s.replace(lama, baru)
    print('ok badge chat room diperbaiki')
else:
    print('teks badge tidak ketemu, jangan push')

p.write_text(s)
print('selesai')
