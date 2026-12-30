import pathlib,sys
p=pathlib.Path('lib/main.dart');s=p.read_text()
q=pathlib.Path('pubspec.yaml');t=q.read_text()
if 'TokoKitsunePage' in s:
    print('SUDAH ADA');sys.exit()
anchors=[
 "import 'fitur_panel.dart';",
 "else if(label=='Bantuan'){return bantuanKitsunePage();}",
 "profilItem(context,Icons.help,'Bantuan',''),",
]
for a in anchors:
    if s.count(a)!=1:
        print('ANCHOR GAGAL:',a);sys.exit(1)
if 'video_player:' not in t and t.count('  supabase_flutter: ^2.8.0\n')!=1:
    print('ANCHOR PUBSPEC GAGAL');sys.exit(1)
s=s.replace(anchors[0],anchors[0]+"\nimport 'package:video_player/video_player.dart';")
s=s.replace(anchors[1],"else if(label=='Toko'){return const TokoKitsunePage();}\n  "+anchors[1])
s=s.replace(anchors[2],"profilItem(context,Icons.storefront,'Toko',''),\n      "+anchors[2])
s+=r'''

class TokoKitsunePage extends StatefulWidget{const TokoKitsunePage({super.key});@override State<TokoKitsunePage> createState()=>_TokoKitsunePageState();}
class _TokoKitsunePageState extends State<TokoKitsunePage>{
 static const _kat=[['bingkai','Bingkai'],['skin','Skin Profil'],['gelembung','Gelembung Chat'],['tema','Tema Pesta'],['kendaraan','Kendaraan']];
 bool _muat=true;bool _koleksiSaja=false;String _kategori='bingkai';String? _proses;
 List<Map<String,dynamic>> _items=[];Map<String,Map<String,dynamic>> _koleksi={};int _diamond=0;
 String _fmt(int v)=>v.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'),(m)=>'${m[1]}.');
 String _url(Map it,String ext)=>'https://live.kitsunelive.my.id/toko/${it['kode']}.$ext';
 @override void initState(){super.initState();_muatData();}
 Future<void> _muatData() async{
  try{
   final a=await supa('GET','toko_item?select=*&order=kategori.asc,urutan.asc');
   final b=await supa('GET','koleksi_user?user_id=eq.$userIdKu&select=*');
   final c=await supa('GET','saldo?id=eq.$userIdKu&select=diamond');
   if(!mounted)return;
   setState((){
    if(a is List)_items=a.map((e)=>Map<String,dynamic>.from(e as Map)).toList();
    _koleksi={};
    if(b is List){for(final e in b){final m=Map<String,dynamic>.from(e as Map);_koleksi['${m['item_kode']}']=m;}}
    if(c is List&&c.isNotEmpty)_diamond=((c.first as Map)['diamond'] as num?)?.toInt()??0;
    _muat=false;
   });
  }catch(e){if(mounted)setState(()=>_muat=false);_pesan('Gagal muat toko: $e');}
 }
 void _pesan(String s){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(s)));}
 bool _aktif(Map it){final k=_koleksi['${it['kode']}'];if(k==null)return false;final t=DateTime.tryParse('${k['berakhir']}');return t!=null&&t.isAfter(DateTime.now());}
 int _sisaHari(Map it){final k=_koleksi['${it['kode']}'];final t=k==null?null:DateTime.tryParse('${k['berakhir']}');if(t==null)return 0;final d=t.difference(DateTime.now()).inDays+1;return d<0?0:d;}
 Future<void> _beli(Map it) async{
  final harga=(it['harga'] as num).toInt();
  final ok=await showDialog<bool>(context:context,builder:(d)=>AlertDialog(
   title:Text('Beli ${it['nama']}'),
   content:Text('Harga ${_fmt(harga)} diamond untuk ${it['durasi_hari']} hari.\nDiamond kamu: ${_fmt(_diamond)}'),
   actions:[TextButton(onPressed:()=>Navigator.pop(d,false),child:const Text('Batal')),ElevatedButton(onPressed:()=>Navigator.pop(d,true),child:const Text('Beli'))]));
  if(ok!=true)return;
  setState(()=>_proses='${it['kode']}');
  try{
   final r=await supa('POST','rpc/beli_item',{'p_id':userIdKu,'p_kode':'${it['kode']}'});
   if(r=='ok'){_pesan('${it['nama']} berhasil dibeli');await _muatData();}
   else if(r=='diamond_kurang')_pesan('Diamond kamu kurang');
   else _pesan('Gagal beli: $r');
  }catch(e){_pesan('Gagal beli: $e');}
  if(mounted)setState(()=>_proses=null);
 }
 Future<void> _pakai(Map it,String kode) async{
  setState(()=>_proses='${it['kode']}');
  try{
   final r=await supa('POST','rpc/pakai_item',{'p_id':userIdKu,'p_kategori':'${it['kategori']}','p_kode':kode});
   if(r=='ok'){_pesan(kode==''?'Item dilepas':'${it['nama']} dipakai');await _muatData();}
   else _pesan('Gagal pakai: $r');
  }catch(e){_pesan('Gagal pakai: $e');}
  if(mounted)setState(()=>_proses=null);
 }
 Widget _pratinjau(Map it,bool besar){
  final kat='${it['kategori']}';
  if(kat=='bingkai'){
   return Stack(alignment:Alignment.center,children:[
    ValueListenableBuilder<String>(valueListenable:fotoProfil,builder:(_,foto,__)=>CircleAvatar(radius:besar?68:27,backgroundColor:const Color(0xFF2A1B4A),backgroundImage:foto.startsWith('http')?NetworkImage(foto):null,child:foto.startsWith('http')?null:Icon(Icons.person,color:Colors.white70,size:besar?56:24))),
    Image.network(_url(it,'webp'),width:besar?230:92,height:besar?230:92,fit:BoxFit.contain,errorBuilder:(_,__,___)=>const SizedBox()),
   ]);
  }
  if(kat=='gelembung'){
   return Stack(alignment:Alignment.center,children:[
    Image.network(_url(it,'webp'),width:besar?320:130,fit:BoxFit.contain,errorBuilder:(_,__,___)=>const SizedBox()),
    Padding(padding:EdgeInsets.symmetric(horizontal:besar?52:22),child:Text('Halo, ini contoh chat',textAlign:TextAlign.center,maxLines:2,style:TextStyle(color:Colors.white,fontSize:besar?16:9,fontWeight:FontWeight.w700))),
   ]);
  }
  if(kat=='kendaraan'){
   return Image.network(_url(it,'webp'),width:besar?340:140,fit:BoxFit.contain,errorBuilder:(_,__,___)=>const SizedBox());
  }
  if(!besar){
   return ClipRRect(borderRadius:BorderRadius.circular(10),child:Image.network(_url(it,'jpg'),fit:BoxFit.cover,width:double.infinity,height:double.infinity,errorBuilder:(_,__,___)=>const ColoredBox(color:Color(0xFF2A1B4A))));
  }
  return Center(child:AspectRatio(aspectRatio:9/16,child:ClipRRect(borderRadius:BorderRadius.circular(18),child:Stack(fit:StackFit.expand,children:[
   _VideoLoop(url:_url(it,'mp4'),poster:_url(it,'jpg')),
   if(kat=='skin')Positioned(left:14,bottom:14,child:Row(children:[
     ValueListenableBuilder<String>(valueListenable:fotoProfil,builder:(_,foto,__)=>CircleAvatar(radius:22,backgroundColor:const Color(0xFF2A1B4A),backgroundImage:foto.startsWith('http')?NetworkImage(foto):null,child:foto.startsWith('http')?null:const Icon(Icons.person,color:Colors.white70))),
     const SizedBox(width:8),
     ValueListenableBuilder<String>(valueListenable:namaProfil,builder:(_,nama,__)=>Text(nama,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:16))),
   ])),
   if(kat=='tema')const Positioned(left:0,right:0,bottom:16,child:Text('Contoh tema pesta',textAlign:TextAlign.center,style:TextStyle(color:Colors.white,fontWeight:FontWeight.w800))),
  ]))));
 }
 void _lihat(Map it){
  final aktif=_aktif(it);final dipakai=_koleksi['${it['kode']}']?['dipakai']==true;
  showDialog(context:context,builder:(d)=>Dialog(backgroundColor:const Color(0xFF241447),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(20)),child:Padding(padding:const EdgeInsets.all(18),child:Column(mainAxisSize:MainAxisSize.min,children:[
   Text('${it['nama']}',style:const TextStyle(color:Colors.white,fontSize:19,fontWeight:FontWeight.w900)),
   const SizedBox(height:6),
   Text(aktif?'Sisa ${_sisaHari(it)} hari':'${_fmt((it['harga'] as num).toInt())} diamond / ${it['durasi_hari']} hari',style:const TextStyle(color:Color(0xFFFFD76A),fontWeight:FontWeight.w800)),
   const SizedBox(height:14),
   SizedBox(height:330,child:_pratinjau(it,true)),
   const SizedBox(height:14),
   Row(children:[
    Expanded(child:OutlinedButton(onPressed:()=>Navigator.pop(d),child:const Text('Tutup'))),
    const SizedBox(width:10),
    Expanded(child:ElevatedButton(style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFFFF5C8A),foregroundColor:Colors.white),onPressed:(){Navigator.pop(d);if(aktif){_pakai(it,dipakai?'':'${it['kode']}');}else{_beli(it);}},child:Text(!aktif?'Beli':(dipakai?'Lepas':'Pakai')))),
   ]),
  ]))));
 }
 @override Widget build(BuildContext context){
  final daftar=_items.where((it)=>_koleksiSaja?_aktif(it):it['kategori']==_kategori).toList();
  return Scaffold(
   backgroundColor:const Color(0xFF1B1035),
   appBar:AppBar(backgroundColor:const Color(0xFF1B1035),elevation:0,title:const Text('Toko Kitsune',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w900)),iconTheme:const IconThemeData(color:Colors.white),actions:[
    Padding(padding:const EdgeInsets.only(right:14),child:Row(children:[const Icon(Icons.diamond,color:Color(0xFFFFD76A),size:19),const SizedBox(width:5),Text(_fmt(_diamond),style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900))])),
   ]),
   body:_muat?const Center(child:CircularProgressIndicator(color:Color(0xFFFF5C8A))):Column(children:[
    Padding(padding:const EdgeInsets.fromLTRB(14,6,14,0),child:Row(children:[
     ChoiceChip(label:const Text('Semua Item'),selected:!_koleksiSaja,onSelected:(_)=>setState(()=>_koleksiSaja=false)),
     const SizedBox(width:8),
     ChoiceChip(label:const Text('Koleksi Saya'),selected:_koleksiSaja,onSelected:(_)=>setState(()=>_koleksiSaja=true)),
    ])),
    if(!_koleksiSaja)SizedBox(height:52,child:ListView(scrollDirection:Axis.horizontal,padding:const EdgeInsets.symmetric(horizontal:14,vertical:8),children:[
     for(final k in _kat)Padding(padding:const EdgeInsets.only(right:8),child:ChoiceChip(label:Text(k[1]),selected:_kategori==k[0],selectedColor:const Color(0xFFFF5C8A),labelStyle:TextStyle(color:_kategori==k[0]?Colors.white:Colors.black87,fontWeight:FontWeight.w800),onSelected:(_)=>setState(()=>_kategori=k[0]))),
    ])),
    Expanded(child:daftar.isEmpty?Center(child:Text(_koleksiSaja?'Koleksi kamu masih kosong':'Item belum ada',style:const TextStyle(color:Colors.white70))):GridView.builder(
     padding:const EdgeInsets.all(14),
     gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:3,crossAxisSpacing:10,mainAxisSpacing:10,childAspectRatio:0.62),
     itemCount:daftar.length,
     itemBuilder:(c,i){
      final it=daftar[i];final aktif=_aktif(it);final dipakai=_koleksi['${it['kode']}']?['dipakai']==true;
      return InkWell(onTap:()=>_lihat(it),borderRadius:BorderRadius.circular(16),child:Container(
       decoration:BoxDecoration(color:const Color(0xFF2A1B4A),borderRadius:BorderRadius.circular(16),border:Border.all(color:dipakai?const Color(0xFFFFD76A):Colors.white12,width:dipakai?2:1)),
       padding:const EdgeInsets.all(8),
       child:Column(children:[
        Expanded(child:Center(child:_pratinjau(it,false))),
        const SizedBox(height:6),
        Text('${it['nama']}',maxLines:2,textAlign:TextAlign.center,overflow:TextOverflow.ellipsis,style:const TextStyle(color:Colors.white,fontSize:12,fontWeight:FontWeight.w800,height:1.15)),
        const SizedBox(height:4),
        Text(aktif?'Sisa ${_sisaHari(it)} hari':'${_fmt((it['harga'] as num).toInt())} diamond',style:const TextStyle(color:Color(0xFFFFD76A),fontSize:11,fontWeight:FontWeight.w800)),
        const SizedBox(height:6),
        SizedBox(width:double.infinity,height:32,child:ElevatedButton(
         style:ElevatedButton.styleFrom(backgroundColor:dipakai?const Color(0xFFFFD76A):const Color(0xFFFF5C8A),foregroundColor:dipakai?Colors.black:Colors.white,padding:EdgeInsets.zero,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(10))),
         onPressed:_proses!=null?null:(){if(aktif){_pakai(it,dipakai?'':'${it['kode']}');}else{_beli(it);}},
         child:_proses=='${it['kode']}'?const SizedBox(width:16,height:16,child:CircularProgressIndicator(strokeWidth:2,color:Colors.white)):Text(!aktif?'Beli':(dipakai?'Lepas':'Pakai'),style:const TextStyle(fontWeight:FontWeight.w900,fontSize:13)),
        )),
       ]),
      ));
     },
    )),
   ]),
  );
 }
}
class _VideoLoop extends StatefulWidget{final String url;final String poster;const _VideoLoop({required this.url,required this.poster});@override State<_VideoLoop> createState()=>_VideoLoopState();}
class _VideoLoopState extends State<_VideoLoop>{
 VideoPlayerController? _c;
 @override void initState(){super.initState();_mulai();}
 Future<void> _mulai() async{
  final c=VideoPlayerController.networkUrl(Uri.parse(widget.url));_c=c;
  try{await c.initialize();await c.setLooping(true);await c.setVolume(0);await c.play();if(mounted)setState((){});}catch(_){}
 }
 @override void dispose(){_c?.dispose();super.dispose();}
 @override Widget build(BuildContext context){
  final c=_c;
  if(c==null||!c.value.isInitialized)return Image.network(widget.poster,fit:BoxFit.cover,errorBuilder:(_,__,___)=>const ColoredBox(color:Color(0xFF2A1B4A)));
  return FittedBox(fit:BoxFit.cover,clipBehavior:Clip.hardEdge,child:SizedBox(width:c.value.size.width,height:c.value.size.height,child:VideoPlayer(c)));
 }
}
'''
p.write_text(s)
if 'video_player:' not in t:
    t=t.replace('  supabase_flutter: ^2.8.0\n','  supabase_flutter: ^2.8.0\n  video_player: ^2.9.2\n')
    q.write_text(t)
print('TOKO PATCH OK')
