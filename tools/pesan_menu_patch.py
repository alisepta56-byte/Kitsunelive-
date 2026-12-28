import pathlib, re
p = pathlib.Path('lib/main.dart')
s = p.read_text()

baru = r'''
Future<bool> _konfirmasiHapus(BuildContext c,String teks)async{
  final r=await showDialog<bool>(context:c,builder:(_)=>AlertDialog(
    title:const Text('Hapus pesan?',style:TextStyle(fontWeight:FontWeight.w900)),
    content:Text(teks),
    actions:[
      TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Batal')),
      ElevatedButton(style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFFFF2E7E)),onPressed:()=>Navigator.pop(c,true),child:const Text('Hapus',style:TextStyle(color:Colors.white))),
    ]));
  return r==true;
}
Future<void> _tulisStatusNotif(List<int> ids,bool dibaca,bool dihapus)async{
  if(ids.isEmpty)return;
  await supa('DELETE','notif_status?user_id=eq.$userIdKu&notif_id=in.(${ids.join(',')})');
  await supa('POST','notif_status',[for(final id in ids){'user_id':userIdKu,'notif_id':id,'dibaca':dibaca,'dihapus':dihapus}]);
}
Future<void> _sembunyiChat(List<int> lawan)async{
  if(lawan.isEmpty)return;
  await supa('DELETE','chat_sembunyi?user_id=eq.$userIdKu&lawan_id=in.(${lawan.join(',')})');
  await supa('POST','chat_sembunyi',[for(final id in lawan){'user_id':userIdKu,'lawan_id':id,'sembunyi_sampai':DateTime.now().toUtc().toIso8601String()}]);
}
List<PopupMenuEntry<String>> _isiMenuPesan()=>[
  const PopupMenuItem(value:'baca',child:Row(children:[Icon(Icons.done_all,color:Color(0xFFFF2E7E)),SizedBox(width:10),Text('Baca semuanya')])),
  const PopupMenuItem(value:'pilih',child:Row(children:[Icon(Icons.check_box_outlined,color:Color(0xFFFF2E7E)),SizedBox(width:10),Text('Pilih pesan')])),
  const PopupMenuItem(value:'hapus',child:Row(children:[Icon(Icons.delete_outline,color:Colors.red),SizedBox(width:10),Text('Hapus semua pesan',style:TextStyle(color:Colors.red))])),
];
Widget _tombolMenuPesan()=>Builder(builder:(ctx)=>PopupMenuButton<String>(
  icon:const Icon(Icons.menu,color:Color(0xFF1A1A2E)),
  shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16)),
  itemBuilder:(_)=>_isiMenuPesan(),
  onSelected:(v)async{
    if(v=='pilih'){Navigator.push(ctx,MaterialPageRoute(builder:(_)=>halamanPilihPesan()));return;}
    if(v=='hapus'){
      final ok=await _konfirmasiHapus(ctx,'Semua notifikasi sistem dan semua chat akan dihapus dari akun kamu. Akun lain tidak terpengaruh.');
      if(!ok)return;
    }
    final hasil=await Future.wait([
      supa('GET','notif_sistem?or=(user_id.is.null,user_id.eq.$userIdKu)&select=id&limit=200'),
      supa('GET','pesan_pribadi?or=(dari_id.eq.$userIdKu,ke_id.eq.$userIdKu)&select=dari_id,ke_id&limit=500'),
    ]);
    final idsNotif=<int>[if(hasil[0] is List)for(final e in hasil[0] as List)if(e['id'] is num)(e['id'] as num).toInt()];
    final lawan=<int>{};
    if(hasil[1] is List)for(final e in hasil[1] as List){final d=(e['dari_id'] as num?)?.toInt()??0;final k=(e['ke_id'] as num?)?.toInt()??0;lawan.add(d==userIdKu?k:d);}
    if(v=='baca'){
      await supa('PATCH','pesan_pribadi?ke_id=eq.$userIdKu&dibaca=eq.false',{'dibaca':true});
      await _tulisStatusNotif(idsNotif,true,false);
      if(ctx.mounted)ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(content:Text('Semua pesan sudah dibaca.')));
    }else{
      await _tulisStatusNotif(idsNotif,true,true);
      await _sembunyiChat(lawan.toList());
      if(ctx.mounted)ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(content:Text('Semua pesan dihapus dari akun kamu.')));
    }
  },
));
Widget halamanPilihPesan(){
  List items=[];bool muatAwal=false;final terpilih=<String>{};
  return StatefulBuilder(builder:(context,setS){
    Future<void> muat()async{
      final hasil=await Future.wait([
        supa('GET','notif_sistem?or=(user_id.is.null,user_id.eq.$userIdKu)&order=created_at.desc&limit=100'),
        supa('GET','notif_status?user_id=eq.$userIdKu&dihapus=eq.true&select=notif_id'),
        supa('GET','pesan_pribadi?or=(dari_id.eq.$userIdKu,ke_id.eq.$userIdKu)&order=created_at.desc&limit=300'),
      ]);
      final hapusNotif=<int>{if(hasil[1] is List)for(final e in hasil[1] as List)if(e['notif_id'] is num)(e['notif_id'] as num).toInt()};
      final daftar=[];
      if(hasil[0] is List)for(final e in hasil[0] as List){
        final id=(e['id'] as num?)?.toInt()??0;
        if(hapusNotif.contains(id))continue;
        daftar.add({'kunci':'n$id','jenis':'notif','id':id,'judul':'${e['judul']??'Notifikasi Sistem'}','isi':'${e['isi']??''}','created_at':e['created_at']});
      }
      final sudah=<int>{};
      if(hasil[2] is List)for(final e in hasil[2] as List){
        final d=(e['dari_id'] as num?)?.toInt()??0;final k=(e['ke_id'] as num?)?.toInt()??0;
        final lawan=d==userIdKu?k:d;
        if(sudah.contains(lawan))continue;
        sudah.add(lawan);
        daftar.add({'kunci':'c$lawan','jenis':'chat','id':lawan,'judul':'Chat ID $lawan','isi':'${e['isi']??''}','created_at':e['created_at']});
      }
      if(context.mounted)setS(()=>items=daftar);
    }
    if(!muatAwal){muatAwal=true;muat();}
    return Scaffold(backgroundColor:const Color(0xFFFFF7FA),
      appBar:AppBar(backgroundColor:const Color(0xFFFFF7FA),elevation:0,iconTheme:const IconThemeData(color:Color(0xFF1A1A2E)),title:const Text('Pilih Pesan',style:TextStyle(color:Color(0xFF1A1A2E),fontWeight:FontWeight.w900))),
      body:items.isEmpty?const Center(child:Text('Tidak ada pesan.')):ListView(padding:const EdgeInsets.all(12),children:[
        for(final e in items)Card(color:Colors.white,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16)),child:ListTile(
          onTap:()=>setS(()=>terpilih.contains(e['kunci'])?terpilih.remove(e['kunci']):terpilih.add(e['kunci'])),
          leading:Row(mainAxisSize:MainAxisSize.min,children:[
            Checkbox(value:terpilih.contains(e['kunci']),activeColor:const Color(0xFFFF2E7E),onChanged:(_)=>setS(()=>terpilih.contains(e['kunci'])?terpilih.remove(e['kunci']):terpilih.add(e['kunci']))),
            CircleAvatar(backgroundColor:e['jenis']=='notif'?const Color(0xFF7B1FA2):const Color(0xFF29B6F6),child:Icon(e['jenis']=='notif'?Icons.notifications:Icons.person,color:Colors.white)),
          ]),
          title:Text('${e['judul']}',style:const TextStyle(fontWeight:FontWeight.w900)),
          subtitle:Text('${e['isi']}',maxLines:1,overflow:TextOverflow.ellipsis),
          trailing:Text(_jamPesan(e['created_at']),style:const TextStyle(color:Colors.black45,fontSize:12)),
        )),
      ]),
      bottomNavigationBar:Container(color:Colors.white,padding:const EdgeInsets.fromLTRB(16,10,16,16),child:Row(children:[
        Expanded(child:OutlinedButton(onPressed:()=>Navigator.pop(context),child:const Text('Batal'))),
        const SizedBox(width:12),
        Expanded(child:ElevatedButton(
          style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFFFF2E7E)),
          onPressed:terpilih.isEmpty?null:()async{
            final idsNotif=<int>[];final lawan=<int>[];
            for(final e in items)if(terpilih.contains(e['kunci'])){
              if(e['jenis']=='notif')idsNotif.add(e['id'] as int);else lawan.add(e['id'] as int);
            }
            await _tulisStatusNotif(idsNotif,true,true);
            await _sembunyiChat(lawan);
            if(context.mounted)Navigator.pop(context);
          },
          child:Text('Hapus (${terpilih.length})',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900)))),
      ])),
    );
  });
}
Widget halamanSistemPesan(List rows){
  final daftar=List.from(rows);bool modePilih=false;final terpilih=<int>{};
  return StatefulBuilder(builder:(context,setS){
    List<int> semuaId()=>daftar.map((e)=>(e['id'] as num?)?.toInt()).whereType<int>().toList();
    return Scaffold(backgroundColor:const Color(0xFFFFF7FA),
      appBar:AppBar(backgroundColor:const Color(0xFFFFF7FA),elevation:0,iconTheme:const IconThemeData(color:Color(0xFF1A1A2E)),
        title:Text(modePilih?'Pilih Pesan':'Notifikasi Sistem',style:const TextStyle(color:Color(0xFF1A1A2E),fontWeight:FontWeight.w900)),
        actions:[PopupMenuButton<String>(
          icon:const Icon(Icons.menu,color:Color(0xFF1A1A2E)),
          shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16)),
          itemBuilder:(_)=>_isiMenuPesan(),
          onSelected:(v)async{
            if(v=='pilih'){setS(()=>modePilih=true);return;}
            if(v=='baca'){
              await _tulisStatusNotif(semuaId(),true,false);
              setS((){for(final e in daftar)e['_dibaca']=true;});
              return;
            }
            final ok=await _konfirmasiHapus(context,'Semua notifikasi sistem akan dihapus dari akun kamu.');
            if(!ok)return;
            await _tulisStatusNotif(semuaId(),true,true);
            setS((){daftar.clear();modePilih=false;terpilih.clear();});
          },
        )]),
      body:daftar.isEmpty?const Center(child:Text('Belum ada notifikasi sistem.')):ListView(padding:const EdgeInsets.all(12),children:[
        for(final e in daftar)Card(color:Colors.white,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16)),child:ListTile(
          onTap:modePilih?()=>setS((){final id=(e['id'] as num?)?.toInt()??0;terpilih.contains(id)?terpilih.remove(id):terpilih.add(id);}):null,
          leading:Row(mainAxisSize:MainAxisSize.min,children:[
            if(modePilih)Checkbox(value:terpilih.contains((e['id'] as num?)?.toInt()??0),activeColor:const Color(0xFFFF2E7E),onChanged:(_)=>setS((){final id=(e['id'] as num?)?.toInt()??0;terpilih.contains(id)?terpilih.remove(id):terpilih.add(id);})),
            const CircleAvatar(backgroundColor:Color(0xFF7B1FA2),child:Icon(Icons.notifications,color:Colors.white)),
          ]),
          title:Text('${e['judul']??'Pemberitahuan'}',style:const TextStyle(fontWeight:FontWeight.w900)),
          subtitle:Text('${e['isi']??''}'),
          trailing:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
            Text(_jamPesan(e['created_at']),style:const TextStyle(color:Colors.black45,fontSize:12)),
            if(e['_dibaca']!=true)Container(margin:const EdgeInsets.only(top:4),width:9,height:9,decoration:const BoxDecoration(color:Color(0xFFFF2E7E),shape:BoxShape.circle)),
          ]),
        )),
      ]),
      bottomNavigationBar:modePilih?Container(color:Colors.white,padding:const EdgeInsets.fromLTRB(16,10,16,16),child:Row(children:[
        Expanded(child:OutlinedButton(onPressed:()=>setS((){modePilih=false;terpilih.clear();}),child:const Text('Batal'))),
        const SizedBox(width:12),
        Expanded(child:ElevatedButton(
          style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFFFF2E7E)),
          onPressed:terpilih.isEmpty?null:()async{
            await _tulisStatusNotif(terpilih.toList(),true,true);
            setS((){daftar.removeWhere((e)=>terpilih.contains((e['id'] as num?)?.toInt()??0));modePilih=false;terpilih.clear();});
          },
          child:Text('Hapus (${terpilih.length})',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900)))),
      ])):null,
    );
  });
}
'''

# 1. ganti halamanSistemPesan lama + tambah fungsi baru
s2, n = re.subn(r"Widget halamanSistemPesan\(List rows\)=>.*?;\n(?=Widget halamanChatPribadi)", baru.strip() + "\n", s, count=1, flags=re.S)
assert n == 1, "halamanSistemPesan tidak ketemu"
s = s2

# 2. garis 3 di kanan atas halaman Pesan, setelah ikon pensil
lama = "child:const Text('Chat'))]));}))]),"
assert s.count(lama) == 1, "tombol pensil tidak ketemu"
s = s.replace(lama, "child:const Text('Chat'))]));})),_tombolMenuPesan()],")

# 3. ambil status baca/hapus + chat sembunyi
lama = "supa('GET','follow_user?pengikut=eq.$userIdKu&select=diikuti')])"
assert s.count(lama) == 1, "future pesan tidak ketemu"
s = s.replace(lama, "supa('GET','follow_user?pengikut=eq.$userIdKu&select=diikuti'),supa('GET','notif_status?user_id=eq.$userIdKu'),supa('GET','chat_sembunyi?user_id=eq.$userIdKu')])")

# 4. saring notif yang sudah dihapus, tandai yang sudah dibaca, buang duplikat
lama = "final sistem=[...(semua[1] is List?semua[1] as List:[]),...(semua[0] is List?semua[0] as List:[])];"
assert s.count(lama) == 1, "daftar sistem tidak ketemu"
s = s.replace(lama, """final statusNotif=<int,Map>{if(semua[4] is List)for(final e in semua[4] as List)if(e['notif_id'] is num)(e['notif_id'] as num).toInt():e};
final sistem=[];final kunciSistem=<String>{};
for(final e in [...(semua[1] is List?semua[1] as List:[]),...(semua[0] is List?semua[0] as List:[])]){
  final kunci='${e['judul']}|${e['isi']}|${e['created_at']}';
  if(kunciSistem.contains(kunci))continue;
  kunciSistem.add(kunci);
  final idN=(e['id'] as num?)?.toInt();
  final st=idN==null?null:statusNotif[idN];
  if(st!=null&&st['dihapus']==true)continue;
  e['_dibaca']=st!=null&&st['dibaca']==true;
  sistem.add(e);
}
final sembunyiMap=<int,DateTime>{if(semua[5] is List)for(final e in semua[5] as List)if(e['lawan_id'] is num&&(DateTime.tryParse('${e['sembunyi_sampai']}')!=null))(e['lawan_id'] as num).toInt():DateTime.parse('${e['sembunyi_sampai']}')};""")

# 5. chat yang sudah dihapus tidak muncul lagi, kecuali ada pesan baru
lama = "final lawan=dari==userIdKu?ke:dari;percakapan.putIfAbsent(lawan,()=>e);"
assert s.count(lama) == 1, "loop chat tidak ketemu"
s = s.replace(lama, "final lawan=dari==userIdKu?ke:dari;final _sb=sembunyiMap[lawan];if(_sb!=null){final _ct=DateTime.tryParse('${e['created_at']}');if(_ct!=null&&!_ct.isAfter(_sb))continue;}percakapan.putIfAbsent(lawan,()=>e);")

# 6. badge notif = yang belum dibaca saja
lama = "_badgePesan(sistem.length)"
assert s.count(lama) == 1, "badge sistem tidak ketemu"
s = s.replace(lama, "_badgePesan(sistem.where((e)=>e['_dibaca']!=true).length)")

p.write_text(s)
print("PATCH OK")
