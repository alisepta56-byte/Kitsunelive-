import pathlib
p=pathlib.Path('lib/main.dart')
s=p.read_text()
s=s.replace("duration:const Duration(milliseconds:800),",
 "duration:Duration(seconds:(giftAnim!.contains('Torii')"
 "||giftAnim!.contains('Kitsune Berlian'))?5:"
 "(giftAnim!.contains('Sakura')||giftAnim!.contains('Bulan'))?4:3),",1)
s=s.replace("curve:Curves.easeOut,builder:(c,v,_)=>Opacity(opacity:v,",
 "curve:Curves.linear,builder:(c,v,_)=>Opacity("
 "opacity:v<0.12?v/0.12:v>0.88?(1-v)/0.12:1,",1)
s=s.replace("child:Transform.scale(scale:0.82+0.18*v,",
 "child:Transform.translate(offset:Offset(0,-24*v),"
 "child:Transform.scale(scale:0.82+0.26*v,",1)
s=s.replace("'assets/images/gift_lentera.webp',fit:BoxFit.cover)))))),",
 "'assets/images/gift_lentera.webp',fit:BoxFit.cover))))))),",1)
p.write_text(s)
print('patch2 ok')
