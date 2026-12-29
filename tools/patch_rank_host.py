import pathlib, re, sys
p = pathlib.Path('lib/main.dart')
s = p.read_text()

def ganti(label, lama, baru):
    global s
    n = s.count(lama)
    print(label, ':', n)
    if n != 1:
        print('GAGAL, patch dibatalkan')
        sys.exit(1)
    s = s.replace(lama, baru, 1)

ganti('deklarasi rankHost',
  'List<MapEntry<String,int>> rankHost=[];',
  'List rankHost=[];Map rankSaya={};String sesiRank=\'\';int hitungUlangDetik=0;')

muat_baru = r'''Future<void> muatRankHost({bool paksa=false})async{
if(!paksa&&rankTerakhir!=null&&DateTime.now().difference(rankTerakhir!).inSeconds<30)return;
rankTerakhir=DateTime.now();
final r=await supa('POST','rpc/rank_room_host',{'p_host':widget.host.ownerId??userIdKu});
if(r is! Map||!mounted)return;
setState((){rankHost=(r['daftar'] as List?)??[];rankSaya=(r['saya'] as Map?)??{};sesiRank='${r['sesi']??''}';hitungUlangDetik=(r['hitung_ulang_detik'] as num?)?.toInt()??0;});
}
Future<void> bukaRankHost()async{
await muatRankHost(paksa:true);
if(!mounted)return;
final rankNo=(rankSaya['rank'] as num?)?.toInt()??0;
final rate=(rankSaya['rate'] as num?)?.toInt()??0;
final poin=(rankSaya['poin_gift'] as num?)?.toInt()??0;
final menit=(rankSaya['menit_sesi'] as num?)?.toInt()??0;
final sudah=(rankSaya['sudah_masuk'] as num?)?.toInt()??0;
String fmtDetik(int d)=>'${(d~/60).toString().padLeft(2,'0')}:${(d%60).toString().padLeft(2,'0')}';
showModalBottomSheet(context:context,isScrollControlled:true,backgroundColor:const Color(0xFF1E0B33),shape:const RoundedRectangleBorder(borderRadius:BorderRadius.vertical(top:Radius.circular(24))),builder:(c)=>SizedBox(height:MediaQuery.of(c).size.height*.86,child:Padding(padding:const EdgeInsets.fromLTRB(16,16,16,8),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
const Text('EVENT Rank Room Host Harian',style:TextStyle(color:Colors.white,fontSize:20,fontWeight:FontWeight.w900)),
Text('Poin gift 6 menit terakhir - Hitung ulang berikutnya ${fmtDetik(hitungUlangDetik)}',style:const TextStyle(color:Colors.white70,fontSize:12)),
const SizedBox(height:10),
Container(padding:const EdgeInsets.all(12),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF4A0E8F),Color(0xFF1A0A2E)]),borderRadius:BorderRadius.circular(16),border:Border.all(color:const Color(0xFFFFC24B))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
Row(children:[const Text('POSISI ROOM INI',style:TextStyle(color:Color(0xFFFFD76A),fontWeight:FontWeight.w900)),const Spacer(),Text(rankNo>0?'Rank #$rankNo':'Belum masuk Top 50',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900))]),
const SizedBox(height:6),
Text('Rate Sekarang: $rate diamond/menit',style:const TextStyle(color:Colors.white,fontSize:16,fontWeight:FontWeight.w900)),
Text('${formatRupiah(poin)} poin gift - Sudah masuk sesi ini ${formatRupiah(sudah)} diamond - Menit dibayar $menit/240',style:const TextStyle(color:Colors.white70,fontSize:12)),
])),
const SizedBox(height:10),
const Text('00.00-09.00 semua rank 5/menit - 09.00-18.00 Rank 1-10/11-20/21-50: 50/25/10 - 18.00-00.00: 100/50/20. Jam normal hanya Top 50, maks 4 jam per sesi.',style:TextStyle(color:Colors.white70,fontSize:11)),
const SizedBox(height:10),
const Text('RANK 1-50',style:TextStyle(color:Color(0xFFFFD76A),fontWeight:FontWeight.w900)),
const SizedBox(height:8),
Expanded(child:rankHost.isEmpty?const Center(child:Text('Belum ada host masuk rank periode ini',style:TextStyle(color:Colors.white54))):ListView.builder(itemCount:rankHost.length,itemBuilder:(c,i){
final e=rankHost[i] as Map;
final posisi=(e['posisi'] as num?)?.toInt()??i+1;
final rank=(e['rank'] as num?)?.toInt()??posisi;
final poinHost=(e['poin_gift'] as num?)?.toInt()??0;
final rateHost=(e['rate'] as num?)?.toInt()??0;
final foto='${e['foto']??''}';
return Container(margin:const EdgeInsets.only(bottom:8),padding:const EdgeInsets.all(10),decoration:BoxDecoration(color:const Color(0xFF2A1245),borderRadius:BorderRadius.circular(14),border:Border.all(color:rank==1?const Color(0xFFFFC24B):rank==2?Colors.grey.shade300:rank==3?const Color(0xFFCD7F32):Colors.white12)),child:Row(children:[
SizedBox(width:38,child:Text('#$posisi',style:TextStyle(color:rank==1?const Color(0xFFFFD76A):Colors.white,fontSize:16,fontWeight:FontWeight.w900))),
CircleAvatar(radius:20,backgroundColor:Colors.purple,foregroundImage:foto.startsWith('http')?NetworkImage(foto):null,child:const Icon(Icons.person,color:Colors.white)),
const SizedBox(width:10),
Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
Text('${e['nama']??'Host'}',maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold)),
Text('ID ${e['host_id']} - ${formatRupiah(poinHost)} poin gift',style:const TextStyle(color:Colors.white54,fontSize:11)),
])),
Column(crossAxisAlignment:CrossAxisAlignment.end,children:[
Text('$rateHost/menit',style:const TextStyle(color:Color(0xFFFFD76A),fontWeight:FontWeight.w900)),
const Text('diamond',style:TextStyle(color:Colors.white54,fontSize:10)),
]),
]));
})),
]))));
}
'''
s, n = re.subn(
  r"Future<void> muatRankHost\(\)async\{.*?setState\(\(\)=>rankHost=urut\.take\(3\)\.toList\(\)\);\}",
  lambda _: muat_baru, s, count=1, flags=re.S)
print('muatRankHost :', n)
if n != 1:
    print('GAGAL, patch dibatalkan'); sys.exit(1)

banner_baru = r'''GestureDetector(onTap:()=>setState(()=>eventTampil=!eventTampil),child:Container(width:22,height:22,decoration:BoxDecoration(color:Colors.black54,shape:BoxShape.circle,border:Border.all(color:const Color(0xFFFFC24B))),child:Icon(eventTampil?Icons.remove:Icons.add,color:Colors.white,size:16))),const SizedBox(height:4),if(eventTampil)GestureDetector(onTap:bukaRankHost,child:SizedBox(width:84,height:112,child:Stack(children:[
Positioned.fill(child:ClipRRect(borderRadius:BorderRadius.circular(14),child:Image.asset('assets/images/banner_event_rank_host.webp',fit:BoxFit.cover,errorBuilder:(_,__,___)=>Container(decoration:BoxDecoration(gradient:const LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[Color(0xFF4A0E8F),Color(0xFF1A0A2E)]),borderRadius:BorderRadius.circular(14),border:Border.all(color:const Color(0xFFFFC24B),width:1.5)),child:const Center(child:Text('EVENT\nRank Room Host\nHarian',textAlign:TextAlign.center,style:TextStyle(color:Color(0xFFFFD76A),fontWeight:FontWeight.w900,fontSize:11))))))),
Positioned(left:5,right:5,bottom:7,child:Container(padding:const EdgeInsets.symmetric(vertical:3,horizontal:2),decoration:BoxDecoration(color:Colors.black54,borderRadius:BorderRadius.circular(20)),child:Text(((rankSaya['rank'] as num?)?.toInt()??0)>0?'Rank #${rankSaya['rank']}':'Belum masuk',textAlign:TextAlign.center,maxLines:1,style:const TextStyle(color:Colors.white,fontSize:10,fontWeight:FontWeight.bold)))),
]))),
'''
awal = s.index("GestureDetector(onTap:()=>setState(()=>eventTampil=!eventTampil)")
akhir = s.index("\n])),\n", awal)
s = s[:awal] + banner_baru + s[akhir:]
print('banner : 1')

ganti('bonus timer mati pas penonton masuk',
  'timerMasuk?.cancel();timerBonusMenit?.cancel();timerMasuk=Timer',
  'timerMasuk?.cancel();timerMasuk=Timer')

ganti('respon bonus permenit',
  "await supa('POST','rpc/klaim_bonus_permenit',{'p_host':userIdKu});",
  "final r=await supa('POST','rpc/klaim_bonus_permenit',{'p_host':userIdKu});\n    if(r is Map&&mounted)setState((){if(r['saldo_diamond']!=null)diamond=(r['saldo_diamond'] as num).toInt();rankSaya={...rankSaya,'rank':r['rank']??rankSaya['rank'],'rate':r['diamond']??0,'poin_gift':r['poin_gift']??rankSaya['poin_gift'],'menit_sesi':r['menit_sesi']??rankSaya['menit_sesi'],'sisa_menit':r['sisa_menit']??rankSaya['sisa_menit']};sesiRank='${r['sesi']??sesiRank}';});")

ganti('dispose timer bonus',
  'timerHadir?.cancel();if(_giftChannel!=null)',
  'timerHadir?.cancel();timerBonusMenit?.cancel();if(_giftChannel!=null)')

for lama, baru in [('Maks 2 jam per sesi','Maks 4 jam per sesi'),
                   ('Maksimal 2 jam per sesi','Maksimal 4 jam per sesi')]:
    if lama in s:
        s = s.replace(lama, baru)
        print('teks maks :', lama)

p.write_text(s)
print('PATCH OK')
