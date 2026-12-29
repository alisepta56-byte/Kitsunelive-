import pathlib
p = pathlib.Path('lib/main.dart')
s = p.read_text()
awal = s
s = s.replace(
    'onPressed:cover==null?pilihCover:()async{',
    'onPressed:cover==null?pilihCover:unggah?null:()async{'
    'if(coverUrl==null){ScaffoldMessenger.of(context).showSnackBar('
    'const SnackBar(content:Text(\'Cover belum tersimpan di server, pilih ulang covernya\')));return;}'
)
s = s.replace('widget.onMulai(coverUrl??cover!,', 'widget.onMulai(coverUrl!,')
s = s.replace('Foto cover tersimpan di server ✅', 'Foto cover tersimpan di server')
s = s.replace('Logo tersimpan di server ✅', 'Logo tersimpan di server')
if s == awal:
    print('GA ADA yang berubah, pola tombol ga ketemu')
else:
    p.write_text(s)
    print('BERES, tombol Mulai Live kekunci selama unggah cover')
print('sisa coverUrl??cover:', s.count('coverUrl??cover'))
