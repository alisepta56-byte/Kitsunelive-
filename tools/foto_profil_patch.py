import pathlib,sys
p=pathlib.Path('lib/main.dart')
s=p.read_text()
if 'profil_publik' in s:
    print('Sudah pernah dipatch');sys.exit()
def ganti(s,a,b,label):
    c=s.count(a)
    if c!=1:
        print('GAGAL',label,'ketemu',c);sys.exit(1)
    return s.replace(a,b)
s=ganti(s,"saldo?id=in.(${asing.join(',')})&select=id,nama,foto_profil","profil_publik?id=in.(${asing.join(',')})&select=id,nama,foto_profil",'orang asing')
s=ganti(s,"saldo?id=in.(${percakapan.keys.join(',')})&select=id,nama,foto_profil","profil_publik?id=in.(${percakapan.keys.join(',')})&select=id,nama,foto_profil",'daftar pesan')
s=ganti(s,
"""    if ((akun['foto_profil'] ?? '').toString().isNotEmpty) {
      fotoProfil.value = akun['foto_profil'].toString();
    }""",
"""    if ((akun['foto_profil'] ?? '').toString().isNotEmpty) {
      fotoProfil.value = akun['foto_profil'].toString();
    } else {
      final fotoLokal = prefs.getString('foto') ?? '';
      if (fotoLokal.isNotEmpty) {
        fotoProfil.value = fotoLokal;
        supa('PATCH', 'saldo?id=eq.$id', {'foto_profil': fotoLokal});
      }
    }""",
'sinkron foto lokal')
s=ganti(s,
"await supa('PATCH','saldo?id=eq.$userIdKu',{'foto_profil':url});await supa('PATCH','hosts?user_id=eq.$userIdKu',{'logo':url});",
"await supa('PATCH','saldo?id=eq.$userIdKu',{'foto_profil':url});",
'hapus patch hosts')
p.write_text(s)
print('OK foto profil')
