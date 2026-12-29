import pathlib, re
p = pathlib.Path('lib/main.dart')
s = p.read_text()
if "import 'package:flutter/services.dart';" not in s:
    anchor = "import 'package:flutter/material.dart';"
    if anchor in s:
        s = s.replace(anchor, anchor + "\nimport 'package:flutter/services.dart';", 1)
        print('import services ditambah buat salin ID')
baru = r'''Future<void> kartuProfil(int id)async{
if(!profilPenonton.containsKey(id)){final p=await supa('GET','profil_publik?id=eq.$id&select=id,nama,foto_profil,level,level_host,is_host');if(p is List&&p.isNotEmpty&&mounted)setState(()=>profilPenonton[id]=p.first);}
if(!mounted)return;
final nama=namaPenonton(id);
final lv=(profilPenonton[id]?['level'] as num?)?.toInt()??1;
final lvHost=(profilPenonton[id]?['level_host'] as num?)?.toInt()??1;
final isHost=profilPenonton[id]?['is_host']==true;
final fPenggemar=await supa('GET','follow_user?diikuti=eq.$id&select=pengikut');
var penggemar=fPenggemar is List?fPenggemar.length:0;
final fIkut=await supa('GET','follow_user?pengikut=eq.$userIdKu&diikuti=eq.$id&select=diikuti');
var diikutiSaya=fIkut is List&&fIkut.isNotEmpty;
if(!mounted)return;
showModalBottomSheet(context:context,backgroundColor:Colors.transparent,builder:(c)=>StatefulBuilder(builder:(c,setSheet){
Future<void> ubahIkut()async{
if(id==userIdKu)return;
if(diikutiSaya){await supa('DELETE','follow_user?pengikut=eq.$userIdKu&diikuti=eq.$id');diikutiSaya=false;if(penggemar>0)penggemar--;}
else{await supa('POST','follow_user',{'pengikut':userIdKu,'diikuti':id});diikutiSaya=true;penggemar++;}
if(c.mounted)setSheet((){});
}
Future<void> salinId()async{
await Clipboard.setData(ClipboardData(text:'$id'));
if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('ID tersalin')));
}
void menuLain(){
showModalBottomSheet(context:c,builder:(d)=>SafeArea(child:Column(mainAxisSize:MainAxisSize.min,children:[
ListTile(leading:const Icon(Icons.copy),title:const Text('Salin ID'),onTap:(){Navigator.pop(d);salinId();}),
if(id!=userIdKu)ListTile(leading:Icon(diikutiSaya?Icons.person_remove:Icons.person_add),title:Text(diikutiSaya?'Berhenti Mengikuti':'Ikuti'),onTap:(){Navigator.pop(d);ubahIkut();}),
])));
}
Widget lingkaran(IconData ikon,VoidCallback? aksi)=>Material(color:const Color(0xFFF1F1F4),shape:const CircleBorder(),child:InkWell(customBorder:const CircleBorder(),onTap:aksi,child:SizedBox(width:52,height:52,child:Icon(ikon,color:aksi==null?Colors.black26:Colors.black87,size:24))));
Widget pil(String teks,Color warna,IconData ikon)=>Container(padding:const EdgeInsets.symmetric(horizontal:10,vertical:4),decoration:BoxDecoration(color:warna,borderRadius:BorderRadius.circular(20)),child:Row(mainAxisSize:MainAxisSize.min,children:[Icon(ikon,size:13,color:Colors.white),const SizedBox(width:4),Text(teks,style:const TextStyle(color:Colors.white,fontSize:12,fontWeight:FontWeight.w900))]));
return Container(
decoration:const BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[Color(0xFFFFE3F0),Color(0xFFFFFFFF)]),borderRadius:BorderRadius.vertical(top:Radius.circular(28))),
padding:const EdgeInsets.fromLTRB(20,18,20,24),
child:Column(mainAxisSize:MainAxisSize.min,children:[
Center(child:Container(padding:const EdgeInsets.all(4),decoration:BoxDecoration(shape:BoxShape.circle,color:Colors.white,border:Border.all(color:const Color(0xFFFFC24B),width:3)),child:avatarAsli(id,42))),
const SizedBox(height:10),
Text(nama,textAlign:TextAlign.center,maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(color:Color(0xFF1A1A2E),fontSize:22,fontWeight:FontWeight.w900)),
Row(mainAxisAlignment:MainAxisAlignment.center,children:[
Text('ID: $id',style:const TextStyle(color:Colors.black45,fontSize:13,fontWeight:FontWeight.bold)),
IconButton(icon:const Icon(Icons.copy,size:16,color:Colors.black45),padding:const EdgeInsets.all(4),constraints:const BoxConstraints(),onPressed:salinId),
]),
const SizedBox(height:6),
Wrap(alignment:WrapAlignment.center,spacing:8,children:[
pil('Lv User $lv',const Color(0xFFFF2E7E),Icons.star),
if(isHost)pil('HOST Lv.$lvHost',const Color(0xFF5C8AFF),Icons.bolt),
if(isHost)pil('HOST',const Color(0xFF22B573),Icons.verified),
]),
const SizedBox(height:16),
Container(width:double.infinity,padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(16)),child:Row(children:[
Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
const Text('Fans',style:TextStyle(color:Color(0xFF1A1A2E),fontSize:16,fontWeight:FontWeight.w900)),
Text('Klub Penggemar • $penggemar',style:const TextStyle(color:Colors.black45,fontSize:13)),
])),
Material(color:const Color(0xFFFFE3F0),shape:const CircleBorder(),child:InkWell(customBorder:const CircleBorder(),onTap:id==userIdKu?null:()=>ubahIkut(),child:SizedBox(width:44,height:44,child:Icon(diikutiSaya?Icons.favorite:Icons.favorite_border,color:const Color(0xFFFF2E7E))))),
])),
const SizedBox(height:18),
Row(children:[
lingkaran(diikutiSaya?Icons.person_remove:Icons.person_add,id==userIdKu?null:()=>ubahIkut()),
const SizedBox(width:10),
lingkaran(Icons.chat_bubble,id==userIdKu?null:(){Navigator.pop(c);Navigator.push(context,MaterialPageRoute(builder:(_)=>halamanChatRoom(id,nama)));}),
const SizedBox(width:10),
lingkaran(Icons.more_horiz,menuLain),
const SizedBox(width:12),
Expanded(child:SizedBox(height:52,child:OutlinedButton(
style:OutlinedButton.styleFrom(side:const BorderSide(color:Color(0xFF7C3AED),width:1.5),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(26))),
onPressed:(){Navigator.pop(c);panelGift();},
child:const Row(mainAxisAlignment:MainAxisAlignment.center,children:[Icon(Icons.card_giftcard,color:Color(0xFF7C3AED)),SizedBox(width:8),Text('Kirim Hadiah',style:TextStyle(color:Color(0xFF7C3AED),fontSize:16,fontWeight:FontWeight.w900))]),
))),
]),
]));
}));
}
'''
pola = re.compile(r'Future<void> kartuProfil\(int id\)async\{.*?(?=\n\s*@override void dispose\(\))', re.S)
mm = pola.search(s)
if not mm or 'avatarAsli(id,36)' not in mm.group(0) or 'Kirim Hadiah' not in mm.group(0):
    print('GA KETEMU sheet profil lama, patch dibatalkan')
    raise SystemExit
s = pola.sub(lambda _: baru, s, count=1)
p.write_text(s)
print('BERES, sheet profil user asli sudah seperti contoh')
print('kartuProfil:', s.count('kartuProfil'), '| Clipboard:', s.count('Clipboard'))
