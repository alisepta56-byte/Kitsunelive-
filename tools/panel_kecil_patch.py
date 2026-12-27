import pathlib
p = pathlib.Path('lib/main.dart'); s = p.read_text()
ganti = [
 ("SizedBox(height:340,child:GridView.count(", "SizedBox(height:235,child:GridView.count("),
 ("padding:const EdgeInsets.symmetric(vertical:11),", "padding:const EdgeInsets.symmetric(vertical:8),"),
]
for a,b in ganti:
    print(a[:40], s.count(a))
    s = s.replace(a,b,1)
p.write_text(s)
