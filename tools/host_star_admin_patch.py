from pathlib import Path
import re

p = Path('lib/main.dart')
s = p.read_text()

kode = r"""
String formatStar(int v)=>v.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'),(m)=>'.');

class AdminHostStarPage extends StatefulWidget{
  const AdminHostStarPage({super.key});
  @override State<AdminHostStarPage> createState()=>_AdminHostStarPageState();
}

class _AdminHostStarPageState extends State<AdminHostStarPage>{
  List pengajuan=[];List aktif=[];bool muat=true;bool proses=false;
  @override void initState(){super.initState();muatData();}

  Future<void> muatData()async{
    if(mounted)setState(()=>muat=true);
    try{
      final r1=mapStar(await supa('POST','rpc/admin_pengajuan_host_star',{}));
      final r2=mapStar(await supa('POST','rpc/admin_daftar_host_star',{}));
      if(!mounted)return;
      setState((){
        pengajuan=r1?['ok']==true?List.from(r1?['data']??[]):[];
        aktif=r2?['ok']==true?List.from(r2?['data']??[]):[];
        muat=false;
      });
      if(r2?['ok']!=true)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(teksStar(r2?['pesan']))));
    }catch(e){
      if(mounted){setState(()=>muat=false);ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Gagal memuat Host Star: $e')));}
    }
  }

  Future<void> putuskan(Map<String,dynamic> item,bool terima,[String? alasan])async{
    if(proses)return;setState(()=>proses=true);
    try{
      final r=mapStar(await supa('POST','rpc/admin_putuskan_host_star',{'p_id':angkaStar(item['id']),'p_terima':terima,'p_alasan':alasan}));
      if(!mounted)return;
      final pesan=teksStar(r?['pesan']);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(pesan.isEmpty?'Keputusan disimpan':pesan)));
      await muatData();
    }catch(e){
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Gagal menyimpan keputusan: $e')));
    }finally{if(mounted)setState(()=>proses=false);}
  }

  Future<void> tolak(Map<String,dynamic> item)async{
    final kontrol=TextEditingController(text:'Penampilan, makeup, atau cover live belum sesuai standar Host Star.');
    final alasan=await showDialog<String>(context:context,builder:(ctx)=>AlertDialog(
      title:const Text('Tolak Host Star'),
      content:TextField(controller:kontrol,maxLines:3,decoration:const InputDecoration(labelText:'Alasan penolakan',border:OutlineInputBorder())),
      actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Batal')),ElevatedButton(onPressed:()=>Navigator.pop(ctx,kontrol.text.trim()),child:const Text('Tolak'))],
    ));
    if(alasan==null)return;
    await putuskan(item,false,alasan.isEmpty?'Penampilan, makeup, atau cover live belum sesuai standar Host Star.':alasan);
  }

  Future<void> cabut(Map<String,dynamic> item)async{
    final nama=teksStar(item['nama']).isEmpty?'Host':teksStar(item['nama']);
    final yakin=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(
      title:const Text('Cabut Host Star'),
      content:Text('$nama ID ${angkaStar(item['user_id'])} akan dicabut dari Host Star. Tugas reward Host Star langsung hilang dan dia tidak bisa claim lagi.'),
      actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Batal')),ElevatedButton(onPressed:()=>Navigator.pop(ctx,true),style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFFFF2E7E),foregroundColor:Colors.white),child:const Text('Cabut'))],
    ));
    if(yakin!=true||proses)return;setState(()=>proses=true);
    try{
      final r=mapStar(await supa('POST','rpc/admin_cabut_host_star',{'p_user_id':angkaStar(item['user_id'])}));
      if(!mounted)return;
      final pesan=teksStar(r?['pesan']);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(pesan.isEmpty?'Host Star dicabut':pesan)));
      await muatData();
    }catch(e){
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Gagal mencabut Host Star: $e')));
    }finally{if(mounted)setState(()=>proses=false);}
  }

  Widget kepala(Map<String,dynamic> item){
    final foto=teksStar(item['foto_profil']);
    return Row(children:[
      CircleAvatar(radius:26,backgroundColor:Colors.purple,backgroundImage:foto.startsWith('http')?NetworkImage(foto):null,child:foto.startsWith('http')?null:const Icon(Icons.person,color:Colors.white)),
      const SizedBox(width:12),
      Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(teksStar(item['nama']).isEmpty?'Host':teksStar(item['nama']),style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:16)),
        Text('ID ${angkaStar(item['user_id'])} - HOST Lv.${angkaStar(item['level_host'])}',style:const TextStyle(color:Colors.white60,fontSize:12)),
      ])),
    ]);
  }

  Widget coverHost(Map<String,dynamic> item){
    final cover=teksStar(item['cover']);
    if(!cover.startsWith('http'))return const SizedBox.shrink();
    return Padding(padding:const EdgeInsets.only(top:12),child:ClipRRect(borderRadius:BorderRadius.circular(12),child:Image.network(cover,height:160,width:double.infinity,fit:BoxFit.cover,errorBuilder:(_,__,___)=>const SizedBox.shrink())));
  }

  Widget kartuPengajuan(Map<String,dynamic> item)=>Container(
    margin:const EdgeInsets.only(bottom:14),padding:const EdgeInsets.all(14),
    decoration:BoxDecoration(color:const Color(0xFF1E0B33),borderRadius:BorderRadius.circular(16)),
    child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      kepala(item),coverHost(item),const SizedBox(height:12),
      Text('Total live ${(angkaStar(item['total_menit'])/60).toStringAsFixed(1)} jam - Check-in ${angkaStar(item['checkin_total'])} - Follower ${angkaStar(item['follower'])}',style:const TextStyle(color:Colors.white70,fontSize:12)),
      const SizedBox(height:12),
      Row(children:[
        Expanded(child:OutlinedButton(onPressed:proses?null:()=>tolak(item),style:OutlinedButton.styleFrom(foregroundColor:const Color(0xFFFF8FAB),side:const BorderSide(color:Color(0xFFFF2E7E))),child:const Text('Tolak'))),
        const SizedBox(width:10),
        Expanded(child:ElevatedButton(onPressed:proses?null:()=>putuskan(item,true),style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFF00A86B),foregroundColor:Colors.white),child:const Text('Terima'))),
      ]),
    ]),
  );

  Widget kartuAktif(Map<String,dynamic> item){
    final rata=angkaStar(item['rata_gift_7']);final hariEval=angkaStar(item['hari_evaluasi']);
    final status=rata>=150000?'Aman':rata>=100000?'Peringatan':'Di Bawah Target';
    final warna=rata>=150000?Colors.greenAccent:rata>=100000?const Color(0xFFFFD76A):const Color(0xFFFF8FAB);
    return Container(
      margin:const EdgeInsets.only(bottom:14),padding:const EdgeInsets.all(14),
      decoration:BoxDecoration(color:const Color(0xFF1E0B33),borderRadius:BorderRadius.circular(16),border:Border.all(color:warna)),
      child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        kepala(item),coverHost(item),const SizedBox(height:12),
        Text('Status evaluasi: $status${hariEval<7?' - masa percobaan':''}',style:TextStyle(color:warna,fontWeight:FontWeight.w900)),
        const SizedBox(height:6),
        Text('Hari ini siang ${angkaStar(item['menit_siang'])}/60 menit, claim ${boolStar(item['klaim_siang'])?'sudah':'belum'}',style:const TextStyle(color:Colors.white70,fontSize:12)),
        Text('Hari ini malam ${angkaStar(item['menit_malam'])}/120 menit, claim ${boolStar(item['klaim_malam'])?'sudah':'belum'}',style:const TextStyle(color:Colors.white70,fontSize:12)),
        Text('Gift hari ini ${formatStar(angkaStar(item['gift_hari_ini']))} diamond',style:const TextStyle(color:Colors.white70,fontSize:12)),
        Text('Gift 7 hari ${formatStar(angkaStar(item['gift_7_hari']))} diamond, rata-rata ${formatStar(rata)}/hari dari $hariEval hari evaluasi',style:const TextStyle(color:Colors.white70,fontSize:12)),
        Text('Live 7 hari: ${angkaStar(item['hari_live_7'])} hari, ${angkaStar(item['menit_7'])} menit, claim siang ${angkaStar(item['klaim_siang_7'])}x, claim malam ${angkaStar(item['klaim_malam_7'])}x',style:const TextStyle(color:Colors.white70,fontSize:12)),
        Text('Check-in ${angkaStar(item['checkin_total'])} - Follower ${angkaStar(item['follower'])}',style:const TextStyle(color:Colors.white70,fontSize:12)),
        const SizedBox(height:12),
        SizedBox(width:double.infinity,child:OutlinedButton(onPressed:proses?null:()=>cabut(item),style:OutlinedButton.styleFrom(foregroundColor:const Color(0xFFFF8FAB),side:const BorderSide(color:Color(0xFFFF2E7E)),padding:const EdgeInsets.symmetric(vertical:13)),child:const Text('Cabut Host Star',style:TextStyle(fontWeight:FontWeight.w900)))),
      ]),
    );
  }

  @override Widget build(BuildContext context)=>Scaffold(
    backgroundColor:const Color(0xFF12071F),
    appBar:AppBar(backgroundColor:const Color(0xFF12071F),elevation:0,iconTheme:const IconThemeData(color:Colors.white),title:const Text('Panel Host Star',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w900)),centerTitle:true),
    body:muat?const Center(child:CircularProgressIndicator(color:Color(0xFFFF2E7E))):ListView(padding:const EdgeInsets.all(14),children:[
      const Text('Pengajuan Masuk',style:TextStyle(color:Colors.white,fontSize:17,fontWeight:FontWeight.w900)),
      const SizedBox(height:10),
      if(pengajuan.isEmpty)const Padding(padding:EdgeInsets.only(bottom:14),child:Text('Belum ada pengajuan Host Star',style:TextStyle(color:Colors.white60))),
      ...pengajuan.map((e)=>kartuPengajuan(Map<String,dynamic>.from(e as Map))),
      const SizedBox(height:8),
      const Text('Host Star Aktif',style:TextStyle(color:Colors.white,fontSize:17,fontWeight:FontWeight.w900)),
      const SizedBox(height:10),
      if(aktif.isEmpty)const Text('Belum ada Host Star aktif',style:TextStyle(color:Colors.white60)),
      ...aktif.map((e)=>kartuAktif(Map<String,dynamic>.from(e as Map))),
    ]),
  );
}
"""

if 'admin_daftar_host_star' in s:
    print('Panel admin Host Star aktif sudah ada')
else:
    pola = r'class AdminHostStarPage extends StatefulWidget\{.*?\n\}\s+(?=Widget panelTugasPolicy\(\))'
    s_baru, jumlah = re.subn(pola, lambda m: kode.strip() + '\n\n', s, count=1, flags=re.S)
    if jumlah == 0:
        raise SystemExit('Anchor AdminHostStarPage tidak ketemu')
    p.write_text(s_baru)
    print('Panel admin Host Star aktif dan tombol cabut ditambah')
