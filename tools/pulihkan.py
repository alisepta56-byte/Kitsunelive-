import pathlib, subprocess
lama = subprocess.check_output(['git','show','d08fda9:lib/main.dart']).decode()
p = pathlib.Path('lib/main.dart'); s = p.read_text()
awal = lama.find('class EditProfilPage')
akhir = lama.find('class DaftarHostPage')
assert awal > 0 and akhir > awal
potongan = lama[awal:akhir]
if 'class EditProfilPage' not in s:
    s = s.replace('class DaftarHostPage', potongan + 'class DaftarHostPage', 1)
    p.write_text(s)
print('dipulihkan', len(potongan), 'karakter')
