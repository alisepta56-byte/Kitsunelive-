import pathlib
p = pathlib.Path('lib/main.dart'); s = p.read_text()

if 'sayaHost' not in s:
    s = s.replace("bool sayaAdmin=false;",
      "bool sayaAdmin=false;bool sayaHost=false;String statusHostKu='';", 1)

sisip = """  final authIdHost = Supabase.instance.client.auth.currentUser?.id;
  if (authIdHost != null) {
    final vh = await supa('GET',
        'verifikasi_host?auth_id=eq.$authIdHost&select=status&order=created_at.desc&limit=1');
    if (mounted) {
      setState(() {
        statusHostKu = (vh is List && vh.isNotEmpty)
            ? (vh[0]['status'] ?? '').toString() : '';
        sayaHost = sayaAdmin || statusHostKu == 'disetujui';
      });
    }
  }

"""
if 'authIdHost' not in s:
    tanda = "  final penggemar = await supa("
    assert tanda in s
    s = s.replace(tanda, sisip + tanda, 1)

s = s.replace("profilItem(context,Icons.mic,'Pusat Host','Lihat Statistik'),",
  "if(sayaHost)profilItem(context,Icons.mic,'Pusat Host','Lihat Statistik'),"
  "if(!sayaHost)profilItem(context,Icons.verified_user,'Verifikasi',statusHostKu=='menunggu'?'Menunggu persetujuan':'Daftar jadi Host'),", 1)
s = s.replace("profilItem(context,Icons.verified_user,'Verifikasi',''),\n", "", 1)

lama2 = "onTap:(i){if(i==2){Navigator.push(context,MaterialPageRoute(builder:(_)=>PersiapanPage("
baru2 = "onTap:(i){if(i==2&&!sayaHost){Navigator.push(context,MaterialPageRoute(builder:(_)=>const DaftarHostPage()));}else if(i==2){Navigator.push(context,MaterialPageRoute(builder:(_)=>PersiapanPage("
assert lama2 in s, 'tombol live tidak ketemu'
s = s.replace(lama2, baru2, 1)

p.write_text(s)
print('pembeda host user terpasang')
