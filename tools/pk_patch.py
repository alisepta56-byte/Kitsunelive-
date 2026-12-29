import pathlib
p=pathlib.Path('lib/main.dart');s=p.read_text()
metode=r'''
int? pkMatchId;int? pkLawanId;String pkMode='';int pkSkorSaya=0;int pkSkorLawan=0;
int pkGiftAwal=0;DateTime? pkMulai;Timer? pkTimer;Timer? pkPoll;
lk.Room? pkRoom;lk.VideoTrack? pkTrack;lk.EventsListener<lk.RoomEvent>? pkListener;
bool pkUndanganTampil=false;

int get pkHostId=>widget.isHost?userIdKu:(widget.host.ownerId??0);

void mulaiPantauanPK(){
  pkPoll?.cancel();
  pkPoll=Timer.periodic(const Duration(seconds:4),(_){cekStatusPK();if(widget.isHost)cekUndanganPK();});
  cekStatusPK();
}

Future<void> cekStatusPK()async{
  if(pkHostId==0)return;
  final r=await supa('POST','rpc/status_pk',{'p_host':pkHostId});
  if(!mounted||r is! Map)return;
  if(r['status']=='berjalan'){
    final mid=(r['match_id'] as num).toInt();
    final lawan=(r['lawan'] as num).toInt();
    if(pkMatchId!=mid){mulaiPK(mid,lawan,'${r['mode']}');}
    final a=(r['host_a'] as num).toInt();
    if(mounted)setState((){
      pkSkorLawan=((a==pkHostId?r['skor_b']:r['skor_a']) as num?)?.toInt()??0;
    });
  }else if(pkMatchId!=null){
    akhiriPK('PK selesai');
  }
}

Future<void> cekUndanganPK()async{
  if(pkUndanganTampil||pkMatchId!=null)return;
  final r=await supa('GET','pk_undangan?ke_host=eq.$userIdKu&status=eq.menunggu&order=dibuat_pada.desc&limit=1');
  if(!mounted||r is! List||r.isEmpty)return;
  pkUndanganTampil=true;
  final u=r.first;
  showDialog(context:context,barrierDismissible:false,builder:(c)=>AlertDialog(
    title:const Text('Undangan PK'),
    content:Text('${u['nama_pengundang']??'Host'} mengajak kamu PK 5 menit. Terima?'),
    actions:[
      TextButton(onPressed:()async{Navigator.pop(c);pkUndanganTampil=false;
        await supa('POST','rpc/jawab_pk',{'p_undangan':u['id'],'p_terima':false});},
        child:const Text('Tolak')),
      ElevatedButton(onPressed:()async{Navigator.pop(c);pkUndanganTampil=false;
        await supa('POST','rpc/jawab_pk',{'p_undangan':u['id'],'p_terima':true});
        cekStatusPK();},
        child:const Text('Terima')),
    ]));
}

Future<void> mulaiPK(int matchId,int lawan,String mode)async{
  pkMatchId=matchId;pkLawanId=lawan;pkMode=mode;
  pkSkorSaya=0;pkSkorLawan=0;pkGiftAwal=giftMasuk;pkMulai=DateTime.now();
  if(mounted)setState((){});
  try{
    final c=HttpClient();
    final req=await c.getUrl(Uri.parse('https://live.kitsunelive.my.id/token?room=kitsune-Host$lawan&identity=${userIdKu}pk&name=${Uri.encodeComponent(namaProfil.value)}&host=0'));
    final resp=await req.close();
    final txt=await resp.transform(utf8.decoder).join();
    final data=jsonDecode(txt);
    final token=data['token']?.toString()??'';
    final url=data['url']?.toString()??data['wsUrl']?.toString()??'';
    if(token.isNotEmpty&&url.isNotEmpty){
      final room=lk.Room();pkRoom=room;
      pkListener=room.createListener()
        ..on<lk.TrackSubscribedEvent>((e){if(e.track is lk.VideoTrack&&mounted)setState(()=>pkTrack=e.track as lk.VideoTrack);});
      await room.connect(url,token);
    }
  }catch(_){}
  pkTimer?.cancel();
  int detik=0;
  pkTimer=Timer.periodic(const Duration(seconds:1),(_)async{
    if(!mounted||pkMatchId==null)return;
    detik++;
    final skor=giftMasuk-pkGiftAwal;
    if(skor!=pkSkorSaya)setState(()=>pkSkorSaya=skor<0?0:skor);
    if(detik%5==0&&widget.isHost){
      await supa('POST','rpc/update_skor_pk',{'p_match':pkMatchId,'p_host':userIdKu,'p_skor':pkSkorSaya});
    }
    if(pkMulai!=null&&DateTime.now().difference(pkMulai!).inSeconds>=300){
      if(widget.isHost){
        final r=await supa('POST','rpc/selesai_pk',{'p_match':pkMatchId});
        if(r is Map&&mounted){
          final menang=(r['pemenang'] as num?)?.toInt()??0;
          akhiriPK(menang==0?'PK seri':(menang==userIdKu?'Kamu menang PK':'Kamu kalah PK'));
          return;
        }
      }
      akhiriPK('PK selesai');
    }
  });
}

void akhiriPK(String pesan){
  pkTimer?.cancel();pkListener?.dispose();pkRoom?.disconnect();
  pkRoom=null;pkTrack=null;pkMatchId=null;pkLawanId=null;pkMulai=null;
  if(mounted){setState(()=>{});
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(pesan)));}
}

Future<void> cariPKAcak()async{
  final r=await supa('POST','rpc/cari_pk_acak',{'p_host':userIdKu,'p_nama':namaProfil.value});
  if(!mounted)return;
  if(r is Map&&r['status']=='dapat'){cekStatusPK();}
  else{
    showDialog(context:context,builder:(c)=>AlertDialog(
      title:const Text('Mencari Lawan PK'),
      content:const Text('Menunggu host lain yang juga mencari PK acak. Kamu tetap bisa live seperti biasa.'),
      actions:[
        TextButton(onPressed:()async{Navigator.pop(c);
          await supa('POST','rpc/batal_antri_pk',{'p_host':userIdKu});},
          child:const Text('Batalkan')),
        ElevatedButton(onPressed:()=>Navigator.pop(c),child:const Text('Tunggu')),
      ]));
  }
}

Future<void> menuPKTeman()async{
  final r=await supa('GET','hosts?select=nama,nama_tampil,owner_id&is_live=eq.true&owner_id=neq.$userIdKu&order=created_at.desc&limit=30');
  if(!mounted)return;
  final daftar=(r is List)?r:[];
  showModalBottomSheet(context:context,builder:(c)=>Container(
    padding:const EdgeInsets.all(16),
    child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:[
      const Text('Undang PK Teman',style:TextStyle(fontSize:17,fontWeight:FontWeight.bold)),
      const SizedBox(height:8),
      if(daftar.isEmpty)const Text('Belum ada host lain yang sedang live.'),
      for(final h in daftar)
        ListTile(
          leading:const CircleAvatar(child:Icon(Icons.person)),
          title:Text('${h['nama_tampil']??h['nama']??'Host'}'),
          subtitle:Text('ID ${h['owner_id']}'),
          trailing:ElevatedButton(onPressed:()async{
            Navigator.pop(c);
            final hasil=await supa('POST','rpc/undang_pk',{'p_dari':userIdKu,'p_ke':h['owner_id'],'p_nama':namaProfil.value});
            if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content:Text(hasil is Map&&hasil['ok']==true?'Undangan PK terkirim':'${hasil is Map?hasil['pesan']:'Undangan gagal'}')));
          },child:const Text('Undang')),
        ),
    ])));
}

void menuPK(){
  if(pkMatchId!=null){
    showDialog(context:context,builder:(c)=>AlertDialog(
      title:const Text('PK Sedang Berjalan'),
      content:Text('Skor kamu $pkSkorSaya, lawan $pkSkorLawan.'),
      actions:[
        TextButton(onPressed:()=>Navigator.pop(c),child:const Text('Tutup')),
        ElevatedButton(onPressed:()async{Navigator.pop(c);
          await supa('POST','rpc/selesai_pk',{'p_match':pkMatchId});
          akhiriPK('PK diakhiri');},
          child:const Text('Akhiri PK')),
      ]));
    return;
  }
  showModalBottomSheet(context:context,builder:(c)=>Container(
    padding:const EdgeInsets.all(16),
    child:Column(mainAxisSize:MainAxisSize.min,children:[
      const Text('Mulai PK 5 Menit',style:TextStyle(fontSize:17,fontWeight:FontWeight.bold)),
      const SizedBox(height:12),
      ListTile(leading:const Icon(Icons.shuffle,color:Color(0xFFC2185B)),
        title:const Text('PK Acak'),
        subtitle:const Text('Sistem carikan lawan, dihitung untuk tugas reward'),
        onTap:(){Navigator.pop(c);cariPKAcak();}),
      ListTile(leading:const Icon(Icons.group,color:Color(0xFFC2185B)),
        title:const Text('PK Teman'),
        subtitle:const Text('Undang host yang sedang live'),
        onTap:(){Navigator.pop(c);menuPKTeman();}),
    ])));
}

'''

if 'mulaiPantauanPK' in s:
    print('PK sudah terpasang')
else:
    # sisipkan metode PK sebelum initLiveKit
    i=s.find('Future<void> initLiveKit()')
    if i<0: raise SystemExit('initLiveKit tidak ketemu')
    s=s[:i]+metode+s[i:]
    print('ok metode PK terpasang')

    # mulai pantauan PK saat masuk room
    lama='muatCekin();_sambungRealtimeGift();'
    if lama in s:
        s=s.replace(lama,'muatCekin();mulaiPantauanPK();_sambungRealtimeGift();',1)
        print('ok pantauan PK aktif')
    else:
        print('titik initState tidak ketemu')

    # bersihkan PK saat keluar room
    lama='timerMasuk?.cancel();lkListener?.dispose();lkRoom?.disconnect();'
    if lama in s:
        s=s.replace(lama,'timerMasuk?.cancel();pkTimer?.cancel();pkPoll?.cancel();pkListener?.dispose();pkRoom?.disconnect();lkListener?.dispose();lkRoom?.disconnect();',1)
        print('ok pembersihan PK')

    # layar bagi dua
    lama='return RepaintBoundary(key:kunciLayar,child:SizedBox.expand(child:lk.VideoTrackRenderer(lkTrack!,fit:rtc.RTCVideoViewObjectFit.RTCVideoViewObjectFitCover)));'
    baru="""if(pkTrack!=null)return Stack(children:[Row(children:[Expanded(child:lk.VideoTrackRenderer(lkTrack!,fit:rtc.RTCVideoViewObjectFit.RTCVideoViewObjectFitCover)),Expanded(child:lk.VideoTrackRenderer(pkTrack!,fit:rtc.RTCVideoViewObjectFit.RTCVideoViewObjectFitCover))]),Positioned(top:90,left:16,right:16,child:Container(padding:const EdgeInsets.symmetric(horizontal:14,vertical:8),decoration:BoxDecoration(color:Colors.black54,borderRadius:BorderRadius.circular(20)),child:Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[Text('$pkSkorSaya',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:17)),const Text('PK',style:TextStyle(color:Color(0xFFFFC24B),fontWeight:FontWeight.w900,fontSize:17)),Text('$pkSkorLawan',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:17))])))]);return RepaintBoundary(key:kunciLayar,child:SizedBox.expand(child:lk.VideoTrackRenderer(lkTrack!,fit:rtc.RTCVideoViewObjectFit.RTCVideoViewObjectFitCover)));"""
    if lama in s:
        s=s.replace(lama,baru,1)
        print('ok layar bagi dua PK')
    else:
        print('titik video tidak ketemu persis')

    # tombol PK di menu host, setelah tombol Ajak
    i=s.find("kotak(Icons.group_add,'Ajak'")
    if i>=0:
        j=s.find('\n',i)
        s=s[:j+1]+"kotak(Icons.sports_mma,'PK',(){Navigator.pop(c);menuPK();}),\n"+s[j+1:]
        print('ok tombol PK di menu host')
    else:
        print('tombol Ajak tidak ketemu')
    p.write_text(s)
