import pathlib
p=pathlib.Path('lib/main.dart');s=p.read_text()
if 'pusatHostPage' in s:print('sudah ada');raise SystemExit
W=r'''
Widget pusatHostPage()=>StatefulBuilder(builder:(context,setS){
 if(!_phMuat){_phMuat=true;
  supa('POST','rpc/status_tugas',{}).then((r){if(r is Map&&context.mounted)setS((){_phMenit=(r['menit'] as num?)?.toInt()??0;_phGift=(r['gift'] as num?)?.toInt()??0;_phCekin=(r['cekin'] as num?)?.toInt()??0;final eg=r['earning'];if(eg is Map)_phLevel='${eg['level']??'-'}';});});
  ambilHistoriPoin().then((h){if(context.mounted)setS(()=>_phHistori=h);});
 }
 final kini=DateTime.now();int hariIni=0;final perHari=List<int>.filled(7,0);
 for(final e in _phHistori){final j=(e['jumlah'] as num?)?.toInt()??0;final d=DateTime.tryParse('${e['created_at']}')?.toLocal();if(j<=0||d==null)continue;final selisih=DateTime(kini.year,kini.month,kini.day).difference(DateTime(d.year,d.month,d.day)).inDays;if(selisih==0)hariIni+=j;if(selisih>=0&&selisih<7)perHari[6-selisih]+=j;}
 final maks=perHari.fold(1,(a,b)=>b>a?b:a);const namaHari=['Sen','Sel','Rab','Kam','Jum','Sab','Min'];
 Widget kartu(IconData i,Color c,String label,String nilai)=>Expanded(child:Container(padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:const Color(0xFF1E0B33),borderRadius:BorderRadius.circular(16),border:Border.all(color:Colors.white12)),child:Row(children:[Container(padding:const EdgeInsets.all(8),decoration:BoxDecoration(color:c,borderRadius:BorderRadius.circular(12)),child:Icon(i,color:Colors.white,size:20)),const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(label,style:const TextStyle(color:Colors.white60,fontSize:11)),Text(nilai,style:const TextStyle(color:Colors.white,fontSize:17,fontWeight:FontWeight.w900))]))])));
 return Scaffold(backgroundColor:const Color(0xFF12071F),appBar:AppBar(backgroundColor:const Color(0xFF12071F),elevation:0,iconTheme:const IconThemeData(color:Colors.white),title:const Text('Pusat Host',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w900)),centerTitle:true),
 body:ListView(padding:const EdgeInsets.all(16),children:[
  Container(padding:const EdgeInsets.all(14),decoration:BoxDecoration(color:const Color(0xFF1E0B33),borderRadius:BorderRadius.circular(18),border:Border.all(color:const Color(0xFFFF2E7E).withOpacity(.5))),child:Row(children:[
   CircleAvatar(radius:28,backgroundColor:const Color(0xFF3A1459),backgroundImage:fotoProfil.value.isNotEmpty?NetworkImage(fotoProfil.value):null,child:fotoProfil.value.isEmpty?const Icon(Icons.person,color:Colors.white):null),
   const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Text(namaProfil.value,style:const TextStyle(color:Colors.white,fontSize:18,fontWeight:FontWeight.w900)),
    Text('ID $userIdKu',style:const TextStyle(color:Colors.white54,fontSize:12)),
    const SizedBox(height:6),Row(children:[Chip(label:Text('Host',style:TextStyle(fontSize:11)),visualDensity:VisualDensity.compact),SizedBox(width:6),Chip(label:Text('Level $levelKu',style:TextStyle(fontSize:11)),visualDensity:VisualDensity.compact)])
   ]))])),
  const SizedBox(height:14),
  Container(padding:const EdgeInsets.all(18),decoration:BoxDecoration(borderRadius:BorderRadius.circular(20),gradient:const LinearGradient(colors:[Color(0xFF6A1B9A),Color(0xFFFF2E7E)])),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
   const Text('Pendapatan Hari Ini',style:TextStyle(color:Colors.white70)),
   Text('${formatRupiah(hariIni)} poin',style:const TextStyle(color:Colors.white,fontSize:32,fontWeight:FontWeight.w900)),
   Row(children:[Text('setara Rp${formatRupiah(hariIni~/4)}',style:const TextStyle(color:Colors.white70)),const Spacer(),
   ElevatedButton(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>poinPage())),style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFFFF7A18)),child:const Text('Tarik Poin'))])
  ])),
  const SizedBox(height:14),
  Row(children:[kartu(Icons.schedule,const Color(0xFFFF2E7E),'Menit Live Hari Ini','$_phMenit menit'),const SizedBox(width:10),kartu(Icons.groups,const Color(0xFF7C4DFF),'Pengikut',formatRupiah(jumlahPenggemar))]),
  const SizedBox(height:10),
  Row(children:[kartu(Icons.card_giftcard,const Color(0xFFFF7A18),'Gift Diterima',formatRupiah(_phGift)),const SizedBox(width:10),kartu(Icons.favorite,const Color(0xFFAB47BC),'Level Host',_phLevel)]),
  const SizedBox(height:10),
  Row(children:[kartu(Icons.event_available,const Color(0xFFEC407A),'Check-in Penonton','$_phCekin/10'),const SizedBox(width:10),kartu(Icons.emoji_events,const Color(0xFFFFA000),'Saldo Poin',formatRupiah(saldoPoin))]),
  const SizedBox(height:14),
  Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:const Color(0xFF1E0B33),borderRadius:BorderRadius.circular(18),border:Border.all(color:Colors.white12)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
   const Text('Pendapatan 7 Hari Terakhir',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w900)),
   const SizedBox(height:14),
   Row(crossAxisAlignment:CrossAxisAlignment.end,children:[for(int i=0;i<7;i++)Expanded(child:Column(children:[
     Container(height:14+86*(perHari[i]/maks),margin:const EdgeInsets.symmetric(horizontal:6),decoration:BoxDecoration(borderRadius:BorderRadius.circular(8),gradient:const LinearGradient(begin:Alignment.bottomCenter,end:Alignment.topCenter,colors:[Color(0xFFFF2E7E),Color(0xFFFF7A18)]))),
     const SizedBox(height:6),Text(namaHari[(kini.weekday-7+i)%7],style:const TextStyle(color:Colors.white54,fontSize:11))
   ]))])
  ])),
  const SizedBox(height:14),
  Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:const Color(0xFF1E0B33),borderRadius:BorderRadius.circular(18),border:Border.all(color:const Color(0xFFFF2E7E).withOpacity(.5))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
   Row(children:[const Expanded(child:Text('Target Live 180 Menit',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w900))),Text('$_phMenit/180',style:const TextStyle(color:Color(0xFFFF7A18),fontWeight:FontWeight.w900))]),
   const SizedBox(height:10),LinearProgressIndicator(value:(_phMenit/180).clamp(0,1),minHeight:10,borderRadius:BorderRadius.circular(8),backgroundColor:Colors.white12,color:const Color(0xFFFF2E7E)),
   const SizedBox(height:10),Row(children:[const Expanded(child:Text('Reward tugas live di Pusat Reward',style:TextStyle(color:Colors.white60,fontSize:12))),
   ElevatedButton(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>pusatRewardPage())),style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFFFF2E7E)),child:const Text('Klaim'))])
  ])),
  const SizedBox(height:16),
  const Text('Riwayat',style:TextStyle(color:Colors.white,fontSize:16,fontWeight:FontWeight.w900)),
  const SizedBox(height:8),
  if(_phHistori.isEmpty)const Text('Belum ada riwayat poin',style:TextStyle(color:Colors.white54)),
  for(final e in _phHistori.take(5))Container(margin:const EdgeInsets.only(bottom:8),padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:const Color(0xFF1E0B33),borderRadius:BorderRadius.circular(14)),child:Row(children:[
   const Icon(Icons.stars,color:Color(0xFFFF7A18)),const SizedBox(width:10),
   Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('${e['kategori']??'Poin'}',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold)),Text(tglHistori('${e['created_at']}'),style:const TextStyle(color:Colors.white54,fontSize:11))])),
   Text('${((e['jumlah'] as num?)??0)>=0?'+':''}${formatRupiah(((e['jumlah'] as num?)??0).toInt())} poin',style:const TextStyle(color:Color(0xFFFF5C9E),fontWeight:FontWeight.w900))
  ])),
 ]));
});
bool _phMuat=false;int _phMenit=0,_phGift=0,_phCekin=0;String _phLevel='-';List _phHistori=[];
'''
s=s.replace("Widget halamanFitur(String label)",W+"\nWidget halamanFitur(String label)",1)
s=s.replace("else if(label=='Hadiah'){isi=pusatRewardPage();}","else if(label=='Hadiah'){isi=pusatRewardPage();}else if(label=='Pusat Host'){return pusatHostPage();}",1)
p.write_text(s);print('pusat host terpasang')
