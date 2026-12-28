import pathlib,sys
p=pathlib.Path('lib/main.dart');s=p.read_text()
if "st=='lunas'" in s:
    print('Sudah pernah dipatch');sys.exit()
a="orderBerhasil=st=='disetujui'||st=='sukses'||st=='berhasil';"
b="orderBerhasil=st=='lunas'||st=='disetujui'||st=='sukses'||st=='berhasil';"
c=s.count(a)
if c!=1:
    print('GAGAL ketemu',c);sys.exit(1)
p.write_text(s.replace(a,b))
print('OK status lunas dibaca berhasil')
