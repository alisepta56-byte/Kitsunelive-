from pathlib import Path

p = Path('lib/main.dart')
s = p.read_text()

lama1 = "Widget profilBadge(String t,Color c)=>Container(padding:const EdgeInsets.symmetric(horizontal:8,vertical:3),decoration:BoxDecoration(color:c.withOpacity(0.25),borderRadius:BorderRadius.circular(8),border:Border.all(color:c)),child:Text(t,style:TextStyle(color:c,fontWeight:FontWeight.bold,fontSize:12)));"
baru1 = "Widget profilBadge(String t,Color c,[String? ikon])=>Container(padding:const EdgeInsets.symmetric(horizontal:8,vertical:3),decoration:BoxDecoration(color:c.withOpacity(0.25),borderRadius:BorderRadius.circular(8),border:Border.all(color:c)),child:Row(mainAxisSize:MainAxisSize.min,children:[if(ikon!=null)...[IkonGambar(ikon,ukuran:16,cadangan:Icons.star,warna:c),const SizedBox(width:4)],Text(t,style:TextStyle(color:c,fontWeight:FontWeight.bold,fontSize:12))]));"
if baru1 in s:
    print('profilBadge sudah ada logonya, lewati')
elif lama1 in s:
    s = s.replace(lama1, baru1, 1)
    print('OK profilBadge ditambah logo')
else:
    raise SystemExit('profilBadge tidak ketemu')

lama2 = """const SizedBox(height:6),
Wrap(spacing:6,children:[profilBadge('Lv User $levelKu',const Color(0xFF8B3DFF)),if(peranHostKu||userIdKu==6666)FutureBuilder<int>(future:ambilLevelHost(userIdKu),initialData:cacheLevelHost[userIdKu]??1,builder:(_,sn)=>profilBadge('HOST Lv.${sn.data??1}',const Color(0xFFFF2E7E))),profilBadge('VIP ${vipLevel()}',const Color(0xFFFFC24B))]),
])),
OutlinedButton(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>EditProfilPage())),style:OutlinedButton.styleFrom(foregroundColor:Colors.white),child:const Text('Edit Profil')),
])])))]),"""
baru2 = """])),
OutlinedButton(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>EditProfilPage())),style:OutlinedButton.styleFrom(foregroundColor:Colors.white),child:const Text('Edit Profil')),
]),
const SizedBox(height:8),
Align(alignment:Alignment.centerLeft,child:FittedBox(fit:BoxFit.scaleDown,alignment:Alignment.centerLeft,child:Row(children:[profilBadge('Lv User $levelKu',const Color(0xFF8B3DFF),'assets/images/ikon_level.png'),const SizedBox(width:8),if(peranHostKu||userIdKu==6666)...[FutureBuilder<int>(future:ambilLevelHost(userIdKu),initialData:cacheLevelHost[userIdKu]??1,builder:(_,sn)=>profilBadge('HOST Lv.${sn.data??1}',const Color(0xFFFF2E7E),'assets/images/ikon_pusat_host.png')),const SizedBox(width:8)],profilBadge('VIP ${vipLevel()}',const Color(0xFFFFC24B),'assets/images/ikon_vip.png')]))),
])))]),"""
if baru2 in s:
    print('badge sebaris sudah kepasang, lewati')
elif lama2 in s:
    s = s.replace(lama2, baru2, 1)
    print('OK badge sebaris plus logo')
else:
    raise SystemExit('Blok badge profil tidak ketemu')

p.write_text(s)
print('SELESAI')
