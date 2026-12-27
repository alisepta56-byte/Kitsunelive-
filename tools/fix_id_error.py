import pathlib
p=pathlib.Path('lib/main.dart');s=p.read_text()
lama="debugPrint('muatId: akun belum berhasil dibuat atau ditemukan');"
baru="""debugPrint('muatId: akun belum berhasil dibuat atau ditemukan');
    final err=(await SharedPreferences.getInstance()).getString('kitsune_supabase_error');
    if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(duration:const Duration(seconds:15),content:Text('Gagal buat akun: ${err??'tidak ada error'}')));"""
assert lama in s
s=s.replace(lama,baru,1)
p.write_text(s);print('error akun dimunculkan')
