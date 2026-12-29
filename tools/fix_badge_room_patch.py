import pathlib
p = pathlib.Path('lib/main.dart')
s = p.read_text()

lama = "badgePeran(admin:widget.host.ownerId==6666,host:true)"
baru = ("Container(padding:const EdgeInsets.symmetric(horizontal:6,vertical:2),"
        "decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF7B1FA2),Color(0xFFB5179E)]),"
        "borderRadius:BorderRadius.circular(999),border:Border.all(color:Color(0xFFFFC24B),width:1)),"
        "child:Text(widget.host.ownerId==6666?'SUPER ADMIN':'HOST',"
        "style:const TextStyle(color:Colors.white,fontSize:9,fontWeight:FontWeight.w900)))")

if lama in s:
    s = s.replace(lama, baru)
    print('ok badge di room diperbaiki')
else:
    print('teks badgePeran di room tidak ketemu, jangan push')

# cek masih ada badgePeran lain di dalam LiveRoom atau tidak
i = s.find('class LiveRoom')
j = s.find('badgePeran(', i)
print('badgePeran lain di room:', 'ada' if j != -1 else 'tidak ada')

p.write_text(s)
print('selesai')
