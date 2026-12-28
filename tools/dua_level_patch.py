import pathlib,sys
p=pathlib.Path('lib/main.dart');s=p.read_text()
if 'ambilLevelUser' in s:
    print('Sudah pernah dipatch');sys.exit()
def ganti(s,a,b,label):
    c=s.count(a)
    if c!=1:
        print('GAGAL',label,'ketemu',c);sys.exit(1)
    return s.replace(a,b)
s=ganti(s,"try{final r=await supa('GET','saldo?id=eq.$id&select=level,exp');",
"try{final r=await supa('GET','profil_publik?id=eq.$id&select=level_host');",'ambil level host')
s=ganti(s,"final e=int.tryParse('${r[0]['exp']}')??0;final lv=levelDariExpKu(e);",
"final lv=int.tryParse('${r[0]['level_host']}')??1;",'parse level host')
s=ganti(s,"int kacangKu=1000;",
"final Map<int,int> cacheLevelUser={};Future<int> ambilLevelUser(int? id)async{if(id==null)return 1;if(cacheLevelUser.containsKey(id))return cacheLevelUser[id]!;try{final r=await supa('GET','profil_publik?id=eq.$id&select=level');if(r is List&&r.isNotEmpty){final lv=int.tryParse('${r[0]['level']}')??1;cacheLevelUser[id]=lv;return lv;}}catch(_){}return 1;}final Map<int,Map> cacheStatusLevelHost={};Future<Map?> ambilStatusLevelHost(int? id)async{if(id==null)return null;if(cacheStatusLevelHost.containsKey(id))return cacheStatusLevelHost[id];try{final r=await supa('POST','rpc/status_level_host',{'p_id':id});if(r is Map){cacheStatusLevelHost[id]=r;return r;}}catch(_){}return null;}int kacangKu=1000;",
'fungsi level user dan status host')
s=ganti(s,"select=id,nama,foto_profil,level');if(p is List&&mounted)",
"select=id,nama,foto_profil,level,level_host,is_host');if(p is List&&mounted)",'profil penonton dua level')
s=ganti(s,"profil_publik?id=eq.$id&select=id,nama,foto_profil,level'",
"profil_publik?id=eq.$id&select=id,nama,foto_profil,level,level_host,is_host'",'kartu profil dua level')
s=ganti(s,"final lv=(profilPenonton[id]?['level'] as num?)?.toInt()??1;",
"final lv=(profilPenonton[id]?['level'] as num?)?.toInt()??1;final lvHost=(profilPenonton[id]?['level_host'] as num?)?.toInt()??1;final isHost=profilPenonton[id]?['is_host']==true;",
'variabel dua level')
s=ganti(s,"Text('ID: $id   Lv.$lv',style:const TextStyle(color:Colors.black45,fontSize:13))",
"Text('ID: $id   Lv User $lv${isHost?'   HOST Lv.$lvHost':''}',style:const TextStyle(color:Colors.black45,fontSize:13,fontWeight:FontWeight.bold))",
'tampil dua level kartu')
s=ganti(s,"Wrap(spacing:6,children:[profilBadge('Lv.$levelKu',const Color(0xFF8B3DFF)),profilBadge('VIP ${vipLevel()}',const Color(0xFFFFC24B))])",
"Wrap(spacing:6,children:[profilBadge('Lv User $levelKu',const Color(0xFF8B3DFF)),if(peranHostKu)FutureBuilder<int>(future:ambilLevelHost(userIdKu),initialData:cacheLevelHost[userIdKu]??1,builder:(_,sn)=>profilBadge('HOST Lv.${sn.data??1}',const Color(0xFFFF2E7E))),profilBadge('VIP ${vipLevel()}',const Color(0xFFFFC24B))])",
'profil sendiri dua level')
s=ganti(s,"Row(children:[Chip(label:Text('Host',style:TextStyle(fontSize:11)),visualDensity:VisualDensity.compact),SizedBox(width:6),Chip(label:Text('Level $levelKu',style:TextStyle(fontSize:11)),visualDensity:VisualDensity.compact)])",
"Row(children:[Chip(label:Text('HOST Lv.$_phLevelHost',style:TextStyle(fontSize:11)),visualDensity:VisualDensity.compact),SizedBox(width:6),Chip(label:Text('Lv User $levelKu',style:TextStyle(fontSize:11)),visualDensity:VisualDensity.compact)])",
'pusat host dua chip')
badge_room="""Row(mainAxisSize:MainAxisSize.min,children:[FutureBuilder<Map?>(future:ambilStatusLevelHost(widget.host.ownerId),builder:(_,sn){final st=sn.data;final lv=(st?['level_host'] as num?)?.toInt()??1;final exp=(st?['exp_host'] as num?)?.toInt()??0;final awal=lv<=1?0:20000*lv*lv;final target=lv>=300?exp:20000*(lv+1)*(lv+1);final persen=lv>=300?100.0:((exp-awal)/(target-awal)*100).clamp(0.0,100.0);return Row(mainAxisSize:MainAxisSize.min,children:[Container(padding:const EdgeInsets.symmetric(horizontal:8,vertical:2),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF00C853),Color(0xFF00B248)]),borderRadius:BorderRadius.circular(6)),child:Row(mainAxisSize:MainAxisSize.min,children:[const Icon(Icons.trending_up,color:Colors.white,size:13),const SizedBox(width:3),Text('$lv',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:12))])),Container(padding:const EdgeInsets.symmetric(horizontal:10,vertical:2),decoration:BoxDecoration(color:Colors.black54,borderRadius:BorderRadius.circular(6)),child:Text('${persen.toStringAsFixed(2).replaceAll('.',',')}%',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:12)))]);}),const SizedBox(width:7),Container(padding:const EdgeInsets.symmetric(horizontal:8,vertical:2),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFFFFD76A),Color(0xFFFF7A18)]),borderRadius:BorderRadius.circular(10),border:Border.all(color:const Color(0xFFFFC24B))),child:FutureBuilder<int>(future:ambilLevelUser(widget.host.ownerId),initialData:cacheLevelUser[widget.host.ownerId]??1,builder:(_,sn)=>Text('Lv User ${sn.data??1}',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:12))))]),"""
s=ganti(s,"Container(padding:const EdgeInsets.symmetric(horizontal:8,vertical:2),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFFFFD76A),Color(0xFFFF7A18)]),borderRadius:BorderRadius.circular(10),border:Border.all(color:const Color(0xFFFFC24B))),child:FutureBuilder<int>(future:ambilLevelHost(widget.host.ownerId),initialData:cacheLevelHost[widget.host.ownerId]??1,builder:(_,sn)=>Text('Lv.${sn.data??1}',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:12)))),",
badge_room,'badge level host persen room')
p.write_text(s);print('OK dua level persen')
