import pathlib, re
p = pathlib.Path('lib/main.dart'); s = p.read_text()

# buang partikel kotak-kotak
s = s.replace("if(luckyBanner!=null)const Positioned.fill(child:IgnorePointer(child:_Kitsunebi())),", "", 1)
# buang bola api di banner
s = re.sub(r"Positioned\(left: -6.*?\]\)\);", "]);", s, count=1, flags=re.S)
# banner lebih kecil, tidak full layar
s = s.replace("Positioned(top:210,left:8,right:16,child:_BannerRubah",
              "Positioned(top:210,left:8,right:125,child:_BannerRubah", 1)
s = s.replace("CircleAvatar(radius:20,backgroundColor:Colors.purple,backgroundImage",
              "CircleAvatar(radius:15,backgroundColor:Colors.purple,backgroundImage", 1)
s = s.replace("const Text('WIN',style:TextStyle(color:Colors.red,fontWeight:FontWeight.w900,fontSize:18))",
              "const Text('WIN',style:TextStyle(color:Colors.red,fontWeight:FontWeight.w900,fontSize:13))", 1)
s = s.replace("fontWeight:FontWeight.w900,fontSize:24,fontStyle:FontStyle.italic",
              "fontWeight:FontWeight.w900,fontSize:17,fontStyle:FontStyle.italic", 1)
# rubah di atas banner lebih kecil
s = s.replace("top: -38 - 6 * t", "top: -25 - 4 * t", 1)
s = s.replace("height: 62, fit: BoxFit.contain", "height: 38, fit: BoxFit.contain", 1)

p.write_text(s)
print('banner dikecilkan, partikel dibuang')
