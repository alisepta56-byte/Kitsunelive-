import pathlib
p=pathlib.Path('lib/main.dart');s=p.read_text()
s=s.replace("ListTile(leading:const Icon(Icons.groups,color:Color(0xFFFF2E7E)),",
"if(!(agencyKu!=null&&agencyKu!['status']=='aktif'))ListTile(leading:const Icon(Icons.groups,color:Color(0xFFFF2E7E)),",1)
p.write_text(s);print('kelola agency dibuang dari profil')
