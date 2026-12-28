from pathlib import Path

p = Path('lib/main.dart')
s = p.read_text()

kode = r"""
int angkaStar(dynamic v)=>v is num?v.toInt():(int.tryParse('${v??''}')??0);
bool boolStar(dynamic v)=>v==true||v=='true';
String teksStar(dynamic v)=>v?.toString()??'';
Map<String,dynamic>? mapStar(dynamic r){if(r is Map)return Map<String,dynamic>.from(r);if(r is List&&r.isNotEmpty&&r.first is Map)return Map<String,dynamic>.from(r.first as Map);return null;}

Widget bannerHostStar(BuildContext context)=>GestureDetector(
  onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const HostStarPage())),
  child:Container(
    height:92,width:double.infinity,padding:const EdgeInsets.all(14),
    decoration:BoxDecoration(borderRadius:BorderRadius.circular(14),gradient:const LinearGradient(colors:[Color(0xFF3B0A6D),Color(0xFFFF2E7E),Color(0xFFFFB800)])),
    child:const Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisAlignment:MainAxisAlignment.center,children:[
      Text('INGIN JADI HOST STAR?',style:TextStyle(color:Colors.white,fontSize:18,fontWeight:FontWeight.w900)),
      SizedBox(height:4),
      Text('Live siang 1 jam + malam 2 jam, dapat Rp25.000 per hari',style:TextStyle(color:Colors.white,fontSize:12,fontWeight:FontWeight.bold)),
      Text('Klik untuk lihat syarat',style:TextStyle(color:Colors.white70,fontSize:11)),
    ]),
  ),
);

Widget hostStarRewardCard()=>const HostStarRewardCard();

class HostStarRewardCard extends StatefulWidget{
  const HostStarRewardCard({super.key});
  @override State<HostStarRewardCard> createState()=>_HostStarRewardCardState();
}

class _HostStarRewardCardState extends State<HostStarRewardCard>{
  Map<String,dynamic>? d;
  bool proses=false;

  @override void initState(){super.initState();muat();}

  Future<void> muat()async{
    try{
      final r=await supa('POST','rpc/syarat_host_star',{});
      if(!mounted)return;
      setState(()=>d=mapStar(r));
    }catch(_){}
  }

  Future<void> klaim(String sesi)async{
    if(proses)return;
    setState(()=>proses=true);
    try{
      final r=mapStar(await supa('POST','rpc/klaim_host_star',{'p_sesi':sesi}));
      if(!mounted)return;
      final pesan=teksStar(r?['pesan']);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(pesan.isEmpty?'Claim diproses':pesan)));
      await muat();
    }catch(e){
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Gagal claim: $e')));
    }finally{
      if(mounted)setState(()=>proses=false);
    }
  }

  Widget baris(String judul,String sub,int menit,int target,String hadiah,bool sudah,String sesi){
    final cukup=menit>=target;
    return Padding(
      padding:const EdgeInsets.only(top:12),
      child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Row(children:[
          Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text(judul,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900)),
            Text('$sub - $menit/$target menit - $hadiah',style:const TextStyle(color:Colors.white70,fontSize:12)),
          ])),
          ElevatedButton(
            onPressed:(!sudah&&cukup&&!proses)?()=>klaim(sesi):null,
            style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFFFF2E7E),foregroundColor:Colors.white),
            child:Text(sudah?'Sudah Claim':cukup?'Claim':'Belum Cukup'),
          ),
        ]),
        const SizedBox(height:6),
        LinearProgressIndicator(value:target==0?0:(menit/target).clamp(0.0,1.0),minHeight:7,backgroundColor:Colors.white24,color:const Color(0xFFFFC24B)),
      ]),
    );
  }

  @override Widget build(BuildContext context){
    if(d==null||!boolStar(d?['is_host_star']))return const SizedBox.shrink();
    return Container(
      margin:const EdgeInsets.only(bottom:12),padding:const EdgeInsets.all(14),
      decoration:BoxDecoration(borderRadius:BorderRadius.circular(16),gradient:const LinearGradient(colors:[Color(0xFF3B0A6D),Color(0xFFB5179E)])),
      child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        const Text('HOST STAR',style:TextStyle(color:Colors.white,fontSize:17,fontWeight:FontWeight.w900)),
        const Text('Bonus harian total Rp25.000. Sesi siang dan malam tidak bisa saling menambal.',style:TextStyle(color:Colors.white70,fontSize:12)),
        baris('Live Siang','Sebelum 18.00 WIB',angkaStar(d?['menit_siang']),60,'30.000 poin',boolStar(d?['klaim_siang']),'siang'),
        baris('Live Malam','Mulai 18.00 WIB',angkaStar(d?['menit_malam']),120,'70.000 poin',boolStar(d?['klaim_malam']),'malam'),
      ]),
    );
  }
}

class HostStarPage extends StatefulWidget{
  const HostStarPage({super.key});
  @override State<HostStarPage> createState()=>_HostStarPageState();
}

class _HostStarPageState extends State<HostStarPage>{
  Map<String,dynamic>? d;
  bool muat=true;
  bool proses=false;
  bool setujuJadwal=false;
  bool setujuMakeupCover=false;
  bool setujuEksklusif=false;

  @override void initState(){super.initState();muatData();}

  Future<void> muatData()async{
    if(mounted)setState(()=>muat=true);
    try{
      final r=await supa('POST','rpc/syarat_host_star',{});
      if(!mounted)return;
      setState((){d=mapStar(r);muat=false;});
    }catch(_){
      if(mounted)setState(()=>muat=false);
    }
  }

  Future<void> daftar()async{
    if(proses)return;
    setState(()=>proses=true);
    try{
      final r=mapStar(await supa('POST','rpc/daftar_host_star',{
        'p_setuju_jadwal':setujuJadwal,
        'p_setuju_makeup_cover':setujuMakeupCover,
        'p_setuju_eksklusif':setujuEksklusif,
      }));
      if(!mounted)return;
      final pesan=teksStar(r?['pesan']);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(pesan.isEmpty?'Pengajuan diproses':pesan)));
      await muatData();
    }catch(e){
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Gagal daftar: $e')));
    }finally{
      if(mounted)setState(()=>proses=false);
    }
  }

  Widget barisSyarat(String judul,String nilai,bool lolos)=>Padding(
    padding:const EdgeInsets.symmetric(vertical:7),
    child:Row(children:[
      Icon(lolos?Icons.check_circle:Icons.radio_button_unchecked,color:lolos?Colors.greenAccent:Colors.white38,size:22),
      const SizedBox(width:10),
      Expanded(child:Text(judul,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold))),
      Text(nilai,style:TextStyle(color:lolos?Colors.greenAccent:Colors.white60,fontWeight:FontWeight.w900)),
    ]),
  );

  Widget persetujuan(String judul,bool nilai,ValueChanged<bool?> ubah)=>CheckboxListTile(
    value:nilai,onChanged:ubah,contentPadding:EdgeInsets.zero,
    activeColor:const Color(0xFFFF2E7E),checkColor:Colors.white,
    controlAffinity:ListTileControlAffinity.leading,
    title:Text(judul,style:const TextStyle(color:Colors.white,fontSize:13)),
  );

  @override Widget build(BuildContext context){
    final star=boolStar(d?['is_host_star']);
    final semua=boolStar(d?['semua_lolos']);
    final status=teksStar(d?['pengajuan_status']);
    final alasan=teksStar(d?['pengajuan_alasan']);
    final bisaDaftar=semua&&setujuJadwal&&setujuMakeupCover&&setujuEksklusif&&!star&&status!='menunggu';

    return Scaffold(
      backgroundColor:const Color(0xFF12071F),
      appBar:AppBar(backgroundColor:const Color(0xFF12071F),elevation:0,iconTheme:const IconThemeData(color:Colors.white),title:const Text('Host Star',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w900)),centerTitle:true),
      body:muat
        ? const Center(child:CircularProgressIndicator(color:Color(0xFFFF2E7E)))
        : d==null
          ? Center(child:Column(mainAxisSize:MainAxisSize.min,children:[
              const Text('Gagal memuat syarat Host Star',style:TextStyle(color:Colors.white)),
              const SizedBox(height:12),
              ElevatedButton(onPressed:muatData,child:const Text('Coba Lagi')),
            ]))
          : ListView(padding:const EdgeInsets.all(16),children:[
              Container(
                padding:const EdgeInsets.all(16),
                decoration:BoxDecoration(borderRadius:BorderRadius.circular(16),gradient:const LinearGradient(colors:[Color(0xFF3B0A6D),Color(0xFFFF2E7E),Color(0xFFFFB800)])),
                child:const Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                  Text('HOST STAR',style:TextStyle(color:Colors.white,fontSize:22,fontWeight:FontWeight.w900)),
                  SizedBox(height:6),
                  Text('Siang live 60 menit sebelum 18.00 WIB: claim 30.000 poin',style:TextStyle(color:Colors.white,fontWeight:FontWeight.bold)),
                  Text('Malam live 120 menit mulai 18.00 WIB: claim 70.000 poin',style:TextStyle(color:Colors.white,fontWeight:FontWeight.bold)),
                  Text('Total Rp25.000 per hari, tanpa syarat gift.',style:TextStyle(color:Colors.white70,fontSize:12)),
                ]),
              ),
              const SizedBox(height:16),
              if(star)Container(
                padding:const EdgeInsets.all(14),
                decoration:BoxDecoration(color:const Color(0xFF123D2A),borderRadius:BorderRadius.circular(14)),
                child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                  const Text('Kamu sudah jadi Host Star',style:TextStyle(color:Colors.greenAccent,fontWeight:FontWeight.w900,fontSize:16)),
                  const Text('Tugas siang dan malam otomatis muncul di Pusat Reward.',style:TextStyle(color:Colors.white70,fontSize:12)),
                  const SizedBox(height:10),
                  ElevatedButton(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>pusatRewardPage())),style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFFFF2E7E),foregroundColor:Colors.white),child:const Text('Buka Pusat Reward')),
                ]),
              ),
              if(status=='menunggu')Container(
                padding:const EdgeInsets.all(14),
                decoration:BoxDecoration(color:const Color(0xFF3A2A00),borderRadius:BorderRadius.circular(14)),
                child:const Text('Pengajuan kamu sedang diperiksa admin. Admin juga memeriksa penampilan, makeup, dan cover live.',style:TextStyle(color:Color(0xFFFFD76A),fontWeight:FontWeight.bold)),
              ),
              if(status=='ditolak'&&!star)Container(
                padding:const EdgeInsets.all(14),
                decoration:BoxDecoration(color:const Color(0xFF4A1020),borderRadius:BorderRadius.circular(14)),
                child:Text('Pengajuan sebelumnya ditolak: $alasan',style:const TextStyle(color:Color(0xFFFFB3C6),fontWeight:FontWeight.bold)),
              ),
              const SizedBox(height:18),
              const Text('Syarat Wajib',style:TextStyle(color:Colors.white,fontSize:16,fontWeight:FontWeight.w900)),
              const SizedBox(height:8),
              Container(
                padding:const EdgeInsets.symmetric(horizontal:14,vertical:8),
                decoration:BoxDecoration(color:const Color(0xFF1E0B33),borderRadius:BorderRadius.circular(16)),
                child:Column(children:[
                  barisSyarat('Verifikasi host disetujui',boolStar(d?['terverifikasi'])?'Lolos':'Belum',boolStar(d?['terverifikasi'])),
                  barisSyarat('Level Host minimal Lv.5','Lv.${angkaStar(d?['level_host'])}/5',angkaStar(d?['level_host'])>=5),
                  barisSyarat('Akun host minimal 7 hari','${angkaStar(d?['akun_hari'])}/7 hari',angkaStar(d?['akun_hari'])>=7),
                  barisSyarat('Total live minimal 20 jam','${(angkaStar(d?['total_menit'])/60).toStringAsFixed(1)}/20 jam',angkaStar(d?['total_menit'])>=1200),
                  barisSyarat('Live 5 hari dalam 7 hari terakhir','${angkaStar(d?['hari_live_7'])}/5 hari',angkaStar(d?['hari_live_7'])>=5),
                  barisSyarat('Check-in penonton minimal 50','${angkaStar(d?['checkin_total'])}/50',angkaStar(d?['checkin_total'])>=50),
                  barisSyarat('Follower minimal 100','${angkaStar(d?['follower'])}/100',angkaStar(d?['follower'])>=100),
                ]),
              ),
              const SizedBox(height:18),
              const Text('Persetujuan',style:TextStyle(color:Colors.white,fontSize:16,fontWeight:FontWeight.w900)),
              const SizedBox(height:8),
              Container(
                padding:const EdgeInsets.symmetric(horizontal:14,vertical:8),
                decoration:BoxDecoration(color:const Color(0xFF1E0B33),borderRadius:BorderRadius.circular(16)),
                child:Column(children:[
                  persetujuan('Saya bersedia live siang 60 menit sebelum 18.00 WIB dan malam 120 menit mulai 18.00 WIB.',setujuJadwal,(v)=>setState(()=>setujuJadwal=v??false)),
                  persetujuan('Saya bersedia tampil makeup rapi, cover live bagus, dan penampilan sesuai standar Host Star.',setujuMakeupCover,(v)=>setState(()=>setujuMakeupCover=v??false)),
                  persetujuan('Saya bersedia live eksklusif di Kitsune Live selama menjadi Host Star.',setujuEksklusif,(v)=>setState(()=>setujuEksklusif=v??false)),
                ]),
              ),
              const SizedBox(height:18),
              ElevatedButton(
                onPressed:(bisaDaftar&&!proses)?daftar:null,
                style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFFFF2E7E),foregroundColor:Colors.white,padding:const EdgeInsets.symmetric(vertical:15)),
                child:Text(proses?'Mengirim...':star?'Sudah Jadi Host Star':status=='menunggu'?'Menunggu Pemeriksaan Admin':'Daftar Host Star',style:const TextStyle(fontWeight:FontWeight.w900)),
              ),
              if(!semua&&!star)const Padding(
                padding:EdgeInsets.only(top:10),
                child:Text('Tombol daftar aktif setelah semua syarat centang hijau dan semua persetujuan dicentang.',style:TextStyle(color:Colors.white54,fontSize:12),textAlign:TextAlign.center),
              ),
              if(userIdKu==6666)Padding(
                padding:const EdgeInsets.only(top:14),
                child:OutlinedButton(
                  onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const AdminHostStarPage())),
                  style:OutlinedButton.styleFrom(foregroundColor:Colors.white,side:const BorderSide(color:Color(0xFFFF2E7E)),padding:const EdgeInsets.symmetric(vertical:14)),
                  child:const Text('Panel Admin Host Star',style:TextStyle(fontWeight:FontWeight.w900)),
                ),
              ),
            ]),
    );
  }
}

class AdminHostStarPage extends StatefulWidget{
  const AdminHostStarPage({super.key});
  @override State<AdminHostStarPage> createState()=>_AdminHostStarPageState();
}

class _AdminHostStarPageState extends State<AdminHostStarPage>{
  List data=[];
  bool muat=true;
  bool proses=false;

  @override void initState(){super.initState();muatData();}

  Future<void> muatData()async{
    if(mounted)setState(()=>muat=true);
    try{
      final r=mapStar(await supa('POST','rpc/admin_pengajuan_host_star',{}));
      if(!mounted)return;
      if(r?['ok']==true){
        setState((){data=List.from(r?['data']??[]);muat=false;});
      }else{
        setState(()=>muat=false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(teksStar(r?['pesan']))));
      }
    }catch(e){
      if(mounted){
        setState(()=>muat=false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Gagal memuat pengajuan: $e')));
      }
    }
  }

  Future<void> putuskan(Map<String,dynamic> item,bool terima,[String? alasan])async{
    if(proses)return;
    setState(()=>proses=true);
    try{
      final r=mapStar(await supa('POST','rpc/admin_putuskan_host_star',{
        'p_id':angkaStar(item['id']),
        'p_terima':terima,
        'p_alasan':alasan,
      }));
      if(!mounted)return;
      final pesan=teksStar(r?['pesan']);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(pesan.isEmpty?'Keputusan disimpan':pesan)));
      await muatData();
    }catch(e){
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Gagal menyimpan keputusan: $e')));
    }finally{
      if(mounted)setState(()=>proses=false);
    }
  }

  Future<void> tolak(Map<String,dynamic> item)async{
    final kontrol=TextEditingController(text:'Penampilan, makeup, atau cover live belum sesuai standar Host Star.');
    final alasan=await showDialog<String>(
      context:context,
      builder:(ctx)=>AlertDialog(
        title:const Text('Tolak Host Star'),
        content:TextField(controller:kontrol,maxLines:3,decoration:const InputDecoration(labelText:'Alasan penolakan',border:OutlineInputBorder())),
        actions:[
          TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Batal')),
          ElevatedButton(onPressed:()=>Navigator.pop(ctx,kontrol.text.trim()),child:const Text('Tolak')),
        ],
      ),
    );
    if(alasan==null)return;
    await putuskan(item,false,alasan.isEmpty?'Penampilan, makeup, atau cover live belum sesuai standar Host Star.':alasan);
  }

  @override Widget build(BuildContext context)=>Scaffold(
    backgroundColor:const Color(0xFF12071F),
    appBar:AppBar(backgroundColor:const Color(0xFF12071F),elevation:0,iconTheme:const IconThemeData(color:Colors.white),title:const Text('Pengajuan Host Star',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w900)),centerTitle:true),
    body:muat
      ? const Center(child:CircularProgressIndicator(color:Color(0xFFFF2E7E)))
      : data.isEmpty
        ? const Center(child:Text('Belum ada pengajuan Host Star',style:TextStyle(color:Colors.white70)))
        : ListView.builder(
            padding:const EdgeInsets.all(14),
            itemCount:data.length,
            itemBuilder:(context,i){
              final item=Map<String,dynamic>.from(data[i] as Map);
              final foto=teksStar(item['foto_profil']);
              final cover=teksStar(item['cover']);
              return Container(
                margin:const EdgeInsets.only(bottom:14),padding:const EdgeInsets.all(14),
                decoration:BoxDecoration(color:const Color(0xFF1E0B33),borderRadius:BorderRadius.circular(16)),
                child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                  Row(children:[
                    CircleAvatar(radius:26,backgroundColor:Colors.purple,backgroundImage:foto.startsWith('http')?NetworkImage(foto):null,child:foto.startsWith('http')?null:const Icon(Icons.person,color:Colors.white)),
                    const SizedBox(width:12),
                    Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                      Text(teksStar(item['nama']).isEmpty?'Host':teksStar(item['nama']),style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:16)),
                      Text('ID ${angkaStar(item['user_id'])} - HOST Lv.${angkaStar(item['level_host'])}',style:const TextStyle(color:Colors.white60,fontSize:12)),
                    ])),
                  ]),
                  if(cover.startsWith('http'))Padding(
                    padding:const EdgeInsets.only(top:12),
                    child:ClipRRect(borderRadius:BorderRadius.circular(12),child:Image.network(cover,height:160,width:double.infinity,fit:BoxFit.cover,errorBuilder:(_,__,___)=>const SizedBox.shrink())),
                  ),
                  const SizedBox(height:12),
                  Text('Total live ${(angkaStar(item['total_menit'])/60).toStringAsFixed(1)} jam - Check-in ${angkaStar(item['checkin_total'])} - Follower ${angkaStar(item['follower'])}',style:const TextStyle(color:Colors.white70,fontSize:12)),
                  const SizedBox(height:12),
                  Row(children:[
                    Expanded(child:OutlinedButton(onPressed:proses?null:()=>tolak(item),style:OutlinedButton.styleFrom(foregroundColor:const Color(0xFFFF8FAB),side:const BorderSide(color:Color(0xFFFF2E7E))),child:const Text('Tolak'))),
                    const SizedBox(width:10),
                    Expanded(child:ElevatedButton(onPressed:proses?null:()=>putuskan(item,true),style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFF00A86B),foregroundColor:Colors.white),child:const Text('Terima'))),
                  ]),
                ]),
              );
            },
          ),
  );
}

"""

if 'class HostStarPage' not in s:
    anchor = 'Widget panelTugasPolicy()'
    if anchor not in s:
        raise SystemExit('Anchor panelTugasPolicy tidak ketemu')
    s = s.replace(anchor, kode + '\n' + anchor, 1)
    print('Kode Host Star ditambah')
else:
    print('Kode Host Star sudah ada')

if 'hostStarRewardCard(),...tugasBaru' not in s:
    if '...tugasBaru,' not in s:
        raise SystemExit('Anchor tugasBaru tidak ketemu')
    s = s.replace('...tugasBaru,', 'hostStarRewardCard(),...tugasBaru,', 1)
    print('Kartu Host Star masuk Pusat Reward')

lama_banner = "Padding(padding:const EdgeInsets.only(top:6),child:BannerGeser(onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>DaftarHostPage())))),"
baru_banner = "Column(children:[Padding(padding:const EdgeInsets.only(top:6),child:BannerGeser(onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>DaftarHostPage())))),const SizedBox(height:8),Padding(padding:const EdgeInsets.symmetric(horizontal:8),child:bannerHostStar(context))]),"
if 'child:bannerHostStar(context)' not in s:
    if lama_banner not in s:
        raise SystemExit('Anchor banner beranda tidak ketemu')
    s = s.replace(lama_banner, baru_banner, 1)
    print('Banner Host Star masuk beranda')

lama_host = "const SizedBox(height:10),Row(children:[const Expanded(child:Text('Reward tugas live di Pusat Reward'"
baru_host = "bannerHostStar(context),const SizedBox(height:10),Row(children:[const Expanded(child:Text('Reward tugas live di Pusat Reward'"
if baru_host not in s:
    if lama_host not in s:
        raise SystemExit('Anchor Pusat Host tidak ketemu')
    s = s.replace(lama_host, baru_host, 1)
    print('Banner Host Star masuk Pusat Host')

p.write_text(s)
print('Patch Host Star selesai')
