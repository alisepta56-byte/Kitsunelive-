from pathlib import Path
p = Path('lib/main.dart')
s = p.read_text()
ganti = [
    ("height:44,width:(150+teks.replaceAll('[SUPER ADMIN] ','').length*6).clamp(195,300).toDouble(),padding:const EdgeInsets.fromLTRB(58,0,28,0)",
     "height:38,width:(135+teks.replaceAll('[SUPER ADMIN] ','').length*5.5).clamp(180,252).toDouble(),padding:const EdgeInsets.fromLTRB(48,0,22,0)"),
    ("final h=idx==9?42.0:32.0;const w=235.0;",
     "final h=idx==9?36.0:30.0;const w=205.0;"),
    ("Positioned(left:30,right:idx==9?62:26,top:0,bottom:0",
     "Positioned(left:24,right:idx==9?54:22,top:0,bottom:0"),
    ("Expanded(child:SizedBox(height:168,child:ListView.builder(reverse:true,itemCount:chatTampil.length",
     "Expanded(child:SizedBox(height:148,child:ListView.builder(reverse:true,itemCount:chatTampil.length"),
]
for lama, baru in ganti:
    if lama not in s:
        raise SystemExit('Tidak ketemu: ' + lama[:60])
    s = s.replace(lama, baru, 1)
p.write_text(s)
print('Bubble dikecilin OK')
