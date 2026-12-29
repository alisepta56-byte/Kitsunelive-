import pathlib
p = pathlib.Path('lib/main.dart')
s = p.read_text()

# 1) posisi pill bot: agak naik dan mepet kanan, biar tidak nutup badge HOST
lama = "Positioned(top:46,right:10,child:GestureDetector("
baru = "Positioned(top:40,right:8,child:GestureDetector("
if lama in s:
    s = s.replace(lama, baru, 1); print('ok posisi bot digeser')
else:
    print('posisi bot tidak ketemu')

# 2) foto rubah dikecilin: radius 13 jadi 9
lama = "child:CircleAvatar(radius:13,backgroundColor:Colors.purple,"
baru = "child:CircleAvatar(radius:9,backgroundColor:Colors.purple,"
if lama in s:
    s = s.replace(lama, baru, 1); print('ok foto rubah dikecilin')
else:
    print('foto rubah tidak ketemu')

# 3) angka di pill bot dikecilin
lama = ("Text('${botPenonton+jmlPenonton}',\n"
        "        style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:13))")
baru = ("Text('${botPenonton+jmlPenonton}',\n"
        "        style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:11))")
if lama in s:
    s = s.replace(lama, baru, 1); print('ok angka bot dikecilin')
else:
    print('angka bot tidak ketemu')

# 4) ikon mata disinkronkan: ikut bot + penonton asli, sama kayak pill di atasnya
lama = "Text('$jmlPenonton',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold,fontSize:13))"
baru = "Text('${botPenonton+jmlPenonton}',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold,fontSize:13))"
if lama in s:
    s = s.replace(lama, baru, 1); print('ok ikon mata sinkron')
else:
    print('ikon mata tidak ketemu')

p.write_text(s)
print('selesai')
