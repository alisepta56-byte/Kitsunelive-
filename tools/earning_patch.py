import pathlib
p=pathlib.Path('lib/main.dart');s=p.read_text()
def rep(a,b):
    global s;assert s.count(a)==1,(a[:60],s.count(a));s=s.replace(a,b)
rep("bool hostBaru=false;bool sudahHost=false;int sisaHari=0;",
"bool hostBaru=false;bool sudahHost=false;int sisaHari=0;String levelHost='-';int pend7=0;int rewardJam=0;int maksJam=0;")
rep("sisaHari=(r['sisa_hari'] as num?)?.toInt()??0;});});}",
"""sisaHari=(r['sisa_hari'] as num?)?.toInt()??0;final eg=r['earning'];if(eg is Map){levelHost='${eg['level']??'-'}';pend7=(eg['pendapatan7'] as num?)?.toInt()??0;rewardJam=(eg['reward_jam'] as num?)?.toInt()??0;maksJam=(eg['maks_jam'] as num?)?.toInt()??0;}});});}""")
rep("for(var t in data[tab]!.where((t)=>tab!=0||!sudahHost||hostBaru||kodeTugas(t[0])=='bonusgift'))Container(",
"""if(tab==0&&sudahHost&&!hostBaru)Container(margin:const EdgeInsets.only(bottom:12),padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(16)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
Text('Earning Level Host: $levelHost',style:const TextStyle(fontSize:17,fontWeight:FontWeight.w900,color:Color(0xFF1A1A2E))),
const SizedBox(height:6),
Text('Pendapatan gift 7 hari terakhir: $pend7 poin\\nReward: $rewardJam poin/jam, maks $maksJam jam/hari\\nLive hari ini: $menit menit. Klaim setelah selesai live, 1x sehari.',style:const TextStyle(color:Colors.black54,height:1.4)),
const SizedBox(height:10),
const Text('S ≥80jt: 250rb/jam maks 4 jam\\nA ≥50jt: 160rb/jam maks 4 jam\\nB ≥20jt: 100rb/jam maks 4 jam\\nC ≥12jt: 80rb/jam maks 3 jam\\nD ≥7jt: 50rb/jam maks 3 jam\\nE ≥4,5jt: 35rb/jam maks 3 jam\\nF ≥2,5jt: 20rb/jam maks 3 jam\\nG ≥1jt: 15rb/jam maks 2 jam\\nH ≥500rb: 10rb/jam maks 2 jam\\nI ≥300rb: 6rb/jam maks 2 jam',style:TextStyle(color:Colors.black54,height:1.45)),
const SizedBox(height:12),
ElevatedButton(style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFFFF2E7E),foregroundColor:Colors.white,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(30))),onPressed:sudah.contains('earning')?null:()async{final r=await supa('POST','rpc/klaim_tugas',{'p_kode':'earning'});if(!context.mounted)return;if(r is Map&&r['ok']==true){setS(()=>sudah.add('earning'));ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('+${r['hadiah']} poin earning masuk')));}else{ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(r is Map?'${r['pesan']}':'Klaim gagal, coba lagi')));}},child:Text(sudah.contains('earning')?'Earning Sudah Diklaim':'Klaim Earning',style:const TextStyle(fontWeight:FontWeight.w900)))])),
for(var t in data[tab]!.where((t)=>tab!=0||!sudahHost||hostBaru||kodeTugas(t[0])=='bonusgift'))Container(""")
p.write_text(s);print('EARNING OK')
