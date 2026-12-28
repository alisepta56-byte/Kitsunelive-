import pathlib,re,sys
p=pathlib.Path('lib/main.dart')
s=p.read_text()
if 'halamanOrangAsing' in s:
    print('Sudah pernah dipatch');sys.exit()
def ganti(s,a,b,label):
    n=s.count(a)
    if n!=1:
        print('GAGAL',label,'ketemu',n);sys.exit(1)
    return s.replace(a,b)
FUNGSI=r'''Timer? _pesanTimer;BuildContext? _pesanCtx;
Widget halamanOrangAsing(){
 bool muatAwal=false;Timer? tmr;
 return StatefulBuilder(builder:(context,setS){
  if(!muatAwal){muatAwal=true;tmr=Timer.periodic(const Duration(seconds:3),(_){if(!context.mounted){tmr?.cancel();return;}setS((){});});}
  return Scaffold(backgroundColor:const Color(0xFFFFF7FA),appBar:AppBar(backgroundColor:const Color(0xFFFFF7FA),elevation:0,iconTheme:const IconThemeData(color:Color(0xFF1A1A2E)),title:const Text('Pesan dari Orang Asing',style:TextStyle(color:Color(0xFF1A1A2E),fontWeight:FontWeight.w900))),
  body:FutureBuilder(future:Future.wait([supa('GET','pesan_pribadi?or=(dari_id.eq.$userIdKu,ke_id.eq.$userIdKu)&order=created_at.desc&limit=300'),supa('GET','follow_user?pengikut=eq.$userIdKu&select=diikuti'),supa('GET','chat_sembunyi?user_id=eq.$userIdKu')]),builder:(c,snap){
   if(!snap.hasData)return const Center(child:CircularProgressIndicator(color:Color(0xFFFF2E7E)));
   final semua=snap.data as List;
   final sembunyiMap=<int,DateTime>{if(semua[2] is List)for(final e in semua[2] as List)if(e['lawan_id'] is num&&(DateTime.tryParse('${e['sembunyi_sampai']}')!=null))(e['lawan_id'] as num).toInt():DateTime.parse('${e['sembunyi_sampai']}')};
   final dm=semua[0] is List?semua[0] as List:[];
   final diikuti=<int>{for(final e in (semua[1] is List?semua[1] as List:[]))if(e['diikuti'] is num)(e['diikuti'] as num).toInt()};
   final percakapan=<int,Map>{};final belum=<int,int>{};
   for(final e in dm){final dari=(e['dari_id'] as num?)?.toInt()??0;final ke=(e['ke_id'] as num?)?.toInt()??0;final lawan=dari==userIdKu?ke:dari;final _sb=sembunyiMap[lawan];if(_sb!=null){final _ct=DateTime.tryParse('${e['created_at']}');if(_ct!=null&&!_ct.isAfter(_sb))continue;}percakapan.putIfAbsent(lawan,()=>e);if(ke==userIdKu&&e['dibaca']!=true)belum[lawan]=(belum[lawan]??0)+1;}
   final asing=percakapan.keys.where((id)=>!diikuti.contains(id)).toList();
   return FutureBuilder(future:asing.isEmpty?Future.value([]):supa('GET','saldo?id=in.(${asing.join(',')})&select=id,nama,foto_profil'),builder:(c2,snap2){
    final namaMap=<int,Map>{};if(snap2.data is List)for(final e in snap2.data as List)if(e['id'] is num)namaMap[(e['id'] as num).toInt()]=e;
    String namaDari(int id){final n='${namaMap[id]?['nama']??''}'.trim();return n.isEmpty?'ID $id':n;}
    Widget barisChat(int id){final e=percakapan[id]!;final foto='${namaMap[id]?['foto_profil']??''}';return Card(color:Colors.white,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16)),child:ListTile(onTap:()async{await Navigator.push(c,MaterialPageRoute(builder:(_)=>halamanChatPribadi(id,namaDari(id))));if(c.mounted)setS((){});},leading:CircleAvatar(backgroundColor:const Color(0xFFFF5C8A),backgroundImage:foto.startsWith('http')?NetworkImage(foto):null,child:foto.startsWith('http')?null:const Icon(Icons.person,color:Colors.white)),title:Text(namaDari(id),style:const TextStyle(color:Color(0xFF1A1A2E),fontWeight:FontWeight.w900)),subtitle:Text('${(e['dari_id'] as num?)?.toInt()==userIdKu?'Kamu: ':''}${e['isi']}',style:const TextStyle(color:Colors.black54),maxLines:1,overflow:TextOverflow.ellipsis),trailing:Column(mainAxisAlignment:MainAxisAlignment.center,children:[Text(_jamPesan(e['created_at']),style:const TextStyle(color:Colors.black45,fontSize:12)),_badgePesan(belum[id]??0)])));}
    if(asing.isEmpty)return const Center(child:Text('Belum ada pesan dari orang asing.'));
    return ListView(padding:const EdgeInsets.all(12),children:[for(final id in asing)barisChat(id)]);
   });
  }));
 });
}
'''
s=ganti(s,'select=id,nama,foto,foto_profil','select=id,nama,foto_profil','query saldo')
s=ganti(s,"String namaDari(int id)=>'${namaMap[id]?['nama']??'ID $id'}';","String namaDari(int id){final n='${namaMap[id]?['nama']??''}'.trim();return n.isEmpty?'ID $id':n;}","namaDari")
s=ganti(s,"final foto='${namaMap[id]?['foto']??namaMap[id]?['foto_profil']??''}';","final foto='${namaMap[id]?['foto_profil']??''}';","foto")
s=ganti(s,"supa('PATCH','saldo?id=eq.$userIdKu',{'nama':namaProfil.value,'bio':bioProfil});","await supa('PATCH','saldo?id=eq.$userIdKu',{'nama':namaProfil.value,'bio':bioProfil});","simpan profil")
s=ganti(s,"final nama=(r is List&&r.isNotEmpty)?'${r.first['nama']??'ID $id'}':'ID $id';","final nama=(r is List&&r.isNotEmpty&&'${r.first['nama']??''}'.trim().isNotEmpty)?'${r.first['nama']}'.trim():'ID $id';","dialog chat")
s=ganti(s,"onTap:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>halamanChatPribadi(id,namaDari(id))))","onTap:()async{await Navigator.push(c,MaterialPageRoute(builder:(_)=>halamanChatPribadi(id,namaDari(id))));if(c.mounted)setP((){});}","baris chat")
s=ganti(s,"onTap:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>halamanSistemPesan(sistem)))","onTap:()async{await Navigator.push(c,MaterialPageRoute(builder:(_)=>halamanSistemPesan(sistem)));if(c.mounted)setP((){});}","sistem")
pola=r"onTap:\(\)=>Navigator\.push\(c,MaterialPageRoute\(builder:\(_\)=>Scaffold\(.*?for\(final id in asing\)barisChat\(id\)\]\)\)\)\)"
s,n=re.subn(pola,"onTap:()async{await Navigator.push(c,MaterialPageRoute(builder:(_)=>halamanOrangAsing()));if(c.mounted)setP((){});}",s,count=1,flags=re.S)
if n!=1:
    print('GAGAL orang asing ketemu',n);sys.exit(1)
s=ganti(s,"body:FutureBuilder(future:Future.wait([supa('POST','rpc/ambil_pesan_sistem',{}),","body:StatefulBuilder(builder:(ctxP,setP){if(_pesanCtx!=ctxP){_pesanCtx=ctxP;_pesanTimer?.cancel();_pesanTimer=Timer.periodic(const Duration(seconds:3),(_){if(!ctxP.mounted){_pesanTimer?.cancel();_pesanCtx=null;return;}setP((){});});}return FutureBuilder(future:Future.wait([supa('POST','rpc/ambil_pesan_sistem',{}),","timer pesan")
awal=s.index('Widget pesanPage()')
akhir=s.index('Future<Map<String,dynamic>> infoPerangkatReward()',awal)
bagian=s[awal:akhir]
if not bagian.rstrip().endswith('}));'):
    print('GAGAL ekor pesanPage',repr(bagian.rstrip()[-30:]));sys.exit(1)
s=s[:awal]+' });}));'.join(bagian.rsplit('}));',1))+s[akhir:]
s=ganti(s,'Widget pesanPage()=>Scaffold',FUNGSI+'Widget pesanPage()=>Scaffold','sisip fungsi')
p.write_text(s)
print('OK pesan realtime')
