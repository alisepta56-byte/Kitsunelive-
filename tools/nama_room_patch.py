import pathlib
p=pathlib.Path('lib/main.dart');s=p.read_text()
a="bukaRoom(Host('Host$userIdKu',0,judul,cover:cover,ownerId:userIdKu),true)"
b="bukaRoom(Host(namaProfil.value.isNotEmpty?namaProfil.value:'Host$userIdKu',0,judul,cover:cover,ownerId:userIdKu,namaTampil:namaProfil.value),true)"
assert s.count(a)==1,s.count(a)
p.write_text(s.replace(a,b));print('NAMA ROOM OK')
