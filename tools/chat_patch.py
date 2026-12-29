import pathlib
p = pathlib.Path('lib/main.dart')
s = p.read_text()
ganti = [
    ("const w=185.0;", "const w=235.0;"),
    ("Positioned(left:36,right:idx==9?86:26,", "Positioned(left:30,right:idx==9?62:26,"),
    ("SizedBox(height:132,child:ListView.builder(reverse:true,itemCount:chatTampil.length",
     "SizedBox(height:168,child:ListView.builder(reverse:true,itemCount:chatTampil.length"),
]
for lama, baru in ganti:
    if lama not in s:
        raise SystemExit('tidak ketemu: ' + lama)
    s = s.replace(lama, baru, 1)
    print('ok', baru[:50])
p.write_text(s)
print('chat diperbaiki')
