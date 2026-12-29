import pathlib
p = pathlib.Path('lib/main.dart'); s = p.read_text()
def ganti(lama, baru, nama):
    global s
    assert s.count(lama) == 1, nama + ' ketemu ' + str(s.count(lama))
    s = s.replace(lama, baru)

ganti("await supa('DELETE','notif_status?user_id=eq.$userIdKu&notif_id=in.(${ids.join(',')})');",
      "await supa('DELETE','notif_status?user_id=eq.$userIdKu&sumber=eq.notif&notif_id=in.(${ids.join(',')})');", 'hapus status')
ganti("{'user_id':userIdKu,'notif_id':id,'dibaca':dibaca,'dihapus':dihapus}",
      "{'user_id':userIdKu,'sumber':'notif','notif_id':id,'dibaca':dibaca,'dihapus':dihapus}", 'simpan status')

ganti("Future<void> _sembunyiChat",
"""Future<void> _tulisStatusItems(List daftar,bool dibaca,bool dihapus)async{
  for(final sumber in ['notif','sistem']){
    final ids=<int>[for(final e in daftar)if((e['_sumber']??'notif')==sumber&&(e['id'] as num?)!=null)(e['id'] as num).toInt()];
    if(ids.isEmpty)continue;
    await supa('DELETE','notif_status?user_id=eq.$userIdKu&sumber=eq.$sumber&notif_id=in.(${ids.join(',')})');
    await supa('POST','notif_status',[for(final id in ids){'user_id':userIdKu,'sumber':sumber,'notif_id':id,'dibaca':dibaca,'dihapus':dihapus}]);
  }
}
Future<void> _sembunyiChat""", 'helper status')

ganti("notif_status?user_id=eq.$userIdKu&dihapus=eq.true",
      "notif_status?user_id=eq.$userIdKu&sumber=eq.notif&dihapus=eq.true", 'pilih pesan')

ganti("final statusNotif=<int,Map>{if(semua[4] is List)for(final e in semua[4] as List)if(e['notif_id'] is num)(e['notif_id'] as num).toInt():e};",
      "final statusNotif=<String,Map>{if(semua[4] is List)for(final e in semua[4] as List)if(e['notif_id'] is num)'${e['sumber']??'notif'}:${(e['notif_id'] as num).toInt()}':e};", 'peta status')
ganti("for(final e in [...(semua[1] is List?semua[1] as List:[]),...(semua[0] is List?semua[0] as List:[])]){",
      "for(final pasangan in [[semua[1],'notif'],[semua[0],'sistem']])for(final e in (pasangan[0] is List?pasangan[0] as List:[])){e['_sumber']=pasangan[1];", 'loop sistem')
ganti("final kunci='${e['judul']}|${e['isi']}|${e['created_at']}';",
      "final kunci='${e['_sumber']}|${e['id']}|${e['judul']}|${e['isi']}|${e['created_at']}';", 'kunci sistem')
ganti("final st=idN==null?null:statusNotif[idN];",
      "final st=idN==null?null:statusNotif['${e['_sumber']}:$idN'];", 'cek status')

ganti("final terpilih=<int>{};", "final terpilih=<String>{};", 'terpilih sistem')
ganti("await _tulisStatusNotif(semuaId(),true,false);",
      "await _tulisStatusItems(daftar,true,false);", 'baca semua sistem')
ganti("await _tulisStatusNotif(semuaId(),true,true);",
      "await _tulisStatusItems(daftar,true,true);", 'hapus semua sistem')
ganti("onTap:modePilih?()=>setS((){final id=(e['id'] as num?)?.toInt()??0;terpilih.contains(id)?terpilih.remove(id):terpilih.add(id);}):null,",
      "onTap:modePilih?()=>setS((){final k='${e['_sumber']??'notif'}:${(e['id'] as num?)?.toInt()??0}';terpilih.contains(k)?terpilih.remove(k):terpilih.add(k);}):null,", 'tap pilih')

ganti("Checkbox(value:terpilih.contains((e['id'] as num?)?.toInt()??0),activeColor:const Color(0xFFFF2E7E),onChanged:(_)=>setS((){final id=(e['id'] as num?)?.toInt()??0;terpilih.contains(id)?terpilih.remove(id):terpilih.add(id);}))",
      "Checkbox(value:terpilih.contains('${e['_sumber']??'notif'}:${(e['id'] as num?)?.toInt()??0}'),activeColor:const Color(0xFFFF2E7E),onChanged:(_)=>setS((){final k='${e['_sumber']??'notif'}:${(e['id'] as num?)?.toInt()??0}';terpilih.contains(k)?terpilih.remove(k):terpilih.add(k);}))", 'centang sistem')
ganti("await _tulisStatusNotif(terpilih.toList(),true,true);",
      "await _tulisStatusItems(daftar.where((e)=>terpilih.contains('${e['_sumber']??'notif'}:${(e['id'] as num?)?.toInt()??0}')).toList(),true,true);", 'hapus terpilih')
ganti("daftar.removeWhere((e)=>terpilih.contains((e['id'] as num?)?.toInt()??0));",
      "daftar.removeWhere((e)=>terpilih.contains('${e['_sumber']??'notif'}:${(e['id'] as num?)?.toInt()??0}'));", 'buang terpilih')

ganti("for(final e in daftar)Card(color:Colors.white,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16)),child:ListTile(",
      "for(final e in daftar)Card(color:e['_dibaca']==true?Colors.white:const Color(0xFFF1E6FF),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16),side:const BorderSide(color:Color(0xFF7B1FA2),width:1.5)),child:ListTile(", 'kartu sistem')
ganti("title:Text('${e['judul']??'Pemberitahuan'}',style:const TextStyle(fontWeight:FontWeight.w900)),",
      "title:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Container(padding:const EdgeInsets.symmetric(horizontal:7,vertical:2),decoration:BoxDecoration(color:const Color(0xFF7B1FA2),borderRadius:BorderRadius.circular(6)),child:const Text('SISTEM',style:TextStyle(color:Colors.white,fontSize:10,fontWeight:FontWeight.w900,letterSpacing:1))),const SizedBox(height:5),Text('${e['judul']??''}'.trim().isEmpty?'Notifikasi Sistem':'${e['judul']}',style:const TextStyle(color:Color(0xFF1A1A2E),fontSize:16,fontWeight:FontWeight.w900))]),", 'judul sistem')
ganti("subtitle:Text('${e['isi']??''}'),",
      "subtitle:Text('${e['isi']??''}'.trim().isEmpty?'-':'${e['isi']}',style:const TextStyle(color:Color(0xFF333344),fontSize:14,height:1.35)),", 'isi sistem')

p.write_text(s)
print('PATCH OK')
