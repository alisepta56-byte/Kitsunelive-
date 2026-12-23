import pathlib
p=pathlib.Path('lib/main.dart')
s=p.read_text()
b="['✦','Kitsune Lentera',30000,'Vibe',2],"
b+="['✦','Kitsune Bola Api',30000,'Vibe',2],"
b+="['✦','Kitsune Sakura',50000,'Vibe',2],"
b+="['✦','Kitsune Bulan',50000,'Vibe',2],"
b+="['✦','Kitsune Torii',100000,'Vibe',2],"
b+="['✦','Kitsune Berlian',100000,'Vibe',2],"
a="['🎂','Kue',2000,'Event',0]];"
if 'Kitsune Sakura' not in s:
 s=s.replace(a,a[:-2]+","+b+"];",1)
lama="Duration(seconds:2),(){if(mounted&&giftAnim==nama)"
baru="Duration(seconds:(nama.contains('Torii')"
baru+="||nama.contains('Kitsune Berlian'))?5:"
baru+="(nama.contains('Sakura')"
baru+="||nama.contains('Bulan'))?4:3)"
baru+=",(){if(mounted&&giftAnim==nama)"
s=s.replace(lama,baru,1)
anc="if(giftAnim!=null&&luckyBanner==null)"
anc+="Positioned(left:16,bottom:180,"
o="if(giftAnim!=null&&giftAnim!.contains('Kitsune '))"
o+="Positioned.fill(child:IgnorePointer(child:"
o+="TweenAnimationBuilder<double>(tween:Tween(begin:0,end:1),"
o+="duration:const Duration(milliseconds:800),"
o+="curve:Curves.easeOut,builder:(c,v,_)=>Opacity(opacity:v,"
o+="child:Transform.scale(scale:0.82+0.18*v,child:Image.asset("
o+="giftAnim!.contains('Sakura')?'assets/images/gift_sakura.webp':"
o+="giftAnim!.contains('Torii')?'assets/images/gift_torii.webp':"
o+="giftAnim!.contains('Bola Api')?'assets/images/gift_bola_api.webp':"
o+="giftAnim!.contains('Bulan')?'assets/images/gift_bulan.webp':"
o+="giftAnim!.contains('Berlian')?'assets/images/gift_berlian.webp':"
o+="'assets/images/gift_lentera.webp',fit:BoxFit.cover)))))),"
o+="if(giftAnim!=null&&giftAnim!.contains('Kitsune '))"
o+="const Positioned.fill(child:IgnorePointer(child:SakuraJatuh())),"
o+="if(giftAnim!=null&&(giftAnim!.contains('Torii')"
o+="||giftAnim!.contains('Kitsune Berlian')))"
o+="const Positioned.fill(child:IgnorePointer(child:SakuraJatuh())),"
if 'gift_sakura.webp' not in s:
 s=s.replace(anc,o+anc,1)
p.write_text(s)
print('patch gift ok')
