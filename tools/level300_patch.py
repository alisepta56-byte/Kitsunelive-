import pathlib, re
p=pathlib.Path('lib/main.dart'); s=p.read_text()
if "dart:math" not in s:
    s=s.replace("import 'dart:convert';","import 'dart:convert';\nimport 'dart:math';",1)
    print('ok import math')
helper="""
int totalExpLevel(int lv){
  if(lv<=1)return 0;
  if(lv<=10)return (122*pow(lv,2.69)).round();
  return (59753*pow(lv/10,2.85)).round();
}
String assetLevel(int lv)=>lv>=250?'assets/images/level_hitam_emas.png'
  :lv>=200?'assets/images/level_merah.png'
  :lv>=100?'assets/images/level_biru.png'
  :lv>=50?'assets/images/level_emas.png'
  :lv>=10?'assets/images/level_perak.png'
  :'assets/images/level_perunggu.png';
String namaTierLevel(int lv)=>lv>=300?'Hitam Emas Legendaris'
  :lv>=280?'Hitam Ungu':lv>=250?'Ungu Gelap':lv>=200?'Merah Api'
  :lv>=150?'Merah Muda Kristal':lv>=100?'Biru Kristal':lv>=50?'Emas'
  :lv>=10?'Perak':'Perunggu';
int ekorLevel(int lv)=>lv>=300?9:lv>=280?8:lv>=250?7:lv>=200?6
  :lv>=150?5:lv>=100?4:lv>=50?3:lv>=10?2:1;
Color warnaLevel(int lv)=>HSLColor.fromAHSL(1,(lv*1.2)%360,0.78,0.56).toColor();

"""
if 'totalExpLevel' not in s:
    i=s.find('Widget levelPage()')
    if i<0: raise SystemExit('levelPage tidak ketemu')
    s=s[:i]+helper+s[i:]
    print('ok rumus EXP dan badge level')

# warna beda tiap level
s2=re.sub(r"final c=lv>=300\?.*?\[0xFF3B0764[^\]]*\](?:\:[^\;]*)?;",
          "final c=[0xFF12071F,warnaLevel(lv).value,warnaLevel(lv).value];",s,count=1)
print('ok warna per level' if s2!=s else 'warna lama tidak ketemu'); s=s2

# nama tier dan ekor
s2=re.sub(r"final t=lv>=300\?.*?final e=lv>=300\?.*?;",
          "final t=namaTierLevel(lv);final e=ekorLevel(lv);",s,count=1)
print('ok tier dan ekor' if s2!=s else 'tier lama tidak ketemu'); s=s2

# logo kitsune dari asset, bukan emoji
lama="child:const Center(child:Text('🦊',style:TextStyle(fontSize:32)))"
baru="child:ClipOval(child:Image.asset(assetLevel(lv),fit:BoxFit.cover))"
if lama in s:
    s=s.replace(lama,baru,1); print('ok logo kitsune badge')
else:
    print('emoji rubah tidak ketemu')

# angka EXP sesuai rumus baru
lama="Text('${formatRupiah(lv*lv*1000)} XP'"
baru="Text('${formatRupiah(totalExpLevel(lv))} EXP'"
if lama in s:
    s=s.replace(lama,baru,1); print('ok angka EXP di halaman level')
else:
    print('angka XP lama tidak ketemu')
p.write_text(s)
print('selesai')
