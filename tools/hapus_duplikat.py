import pathlib,re
p=pathlib.Path('lib/main.dart');s=p.read_text()
s=re.sub(r"profilItem\(context,Icons\.info,'Tentang Kitsune',''\),\n?","",s)
s=re.sub(r"profilItem\(context,Icons\.logout,'Keluar',''\),\n?","",s)
p.write_text(s)
p=pathlib.Path('lib/ikon_hidup.dart');s=p.read_text()
s=s.replace("'Pusat Host'=>'pusat_host','Bantuan'=>'bantuan','Verifikasi'=>'verifikasi',",
"'Pusat Host'=>'pusat_host','Bantuan'=>'bantuan','Verifikasi'=>'verifikasi','Kebijakan Host'=>'verifikasi',")
s=s.replace("_=>'level'}}.png'","_=>'tidak_ada'}}.png'")
p.write_text(s);print('duplikat dihapus')
