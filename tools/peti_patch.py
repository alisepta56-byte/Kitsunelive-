import pathlib,re
p=pathlib.Path('lib/main.dart');s=p.read_text()
def rep(a,b):
    global s
    assert s.count(a)==1,(a[:60],s.count(a))
    s=s.replace(a,b)
rep("Widget pusatRewardPage(){int tab=0;",
"Widget pusatRewardPage(){int tab=0;int menit=-1;bool klaim=false;int gift=0;bool petiBuka=false;int hadiah=0;")
s2=re.sub(r"0:\[\['Siaran langsung selama 60 menit'.*?'\+500 diamond'\],","0:[",s,count=1)
assert s2!=s; s=s2
rep("return StatefulBuilder(builder:(context,setS)=>Column(children:[",
"return StatefulBuilder(builder:(context,setS){if(menit==-1){menit=0;supa('POST','rpc/status_tugas',{}).then((r){if(r is Map)setS((){menit=(r['menit'] as num?)?.toInt()??0;klaim=r['klaim']==true;gift=(r['gift'] as num?)?.toInt()??0;});});}return Column(children:[")
rep("child:const Text('Mulai',style:TextStyle(fontWeight:FontWeight.w900)))]))]))]));}",
"child:const Text('Mulai',style:TextStyle(fontWeight:FontWeight.w900)))]))]))]);});}")
kartu="""if(tab==0)Container(margin:const EdgeInsets.only(bottom:12),padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(16)),child:Row(children:[Image.asset(petiBuka?'assets/images/peti_terbuka.webp':'assets/images/peti_tertutup.webp',width:84,height:84),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('Siaran langsung selama 60 menit',style:TextStyle(fontSize:16,fontWeight:FontWeight.w900,color:Color(0xFF1A1A2E))),Text('($menit/60) Gift masuk hari ini: $gift poin'),Text(petiBuka?'Peti terbuka: +$hadiah poin':klaim?'Peti hari ini sudah diklaim. Reset jam 00.00.':'Isi peti 1.000-7.000 poin, makin banyak gift makin besar.',style:const TextStyle(color:Colors.black54))])),ElevatedButton(onPressed:(menit>=60&&!klaim)?()async{final r=await supa('POST','rpc/klaim_peti',{});if(r is Map&&r['ok']==true){setS((){klaim=true;petiBuka=true;hadiah=(r['hadiah'] as num).toInt();});}else if(context.mounted){ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(r is Map?'${r['pesan']}':'Gagal klaim, coba lagi')));}}:null,style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFFFF2E7E),foregroundColor:Colors.white,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(30))),child:Text(klaim?'Sudah':'Klaim',style:const TextStyle(fontWeight:FontWeight.w900)))])),"""
rep("Expanded(child:ListView(padding:const EdgeInsets.all(14),children:[",
"Expanded(child:ListView(padding:const EdgeInsets.all(14),children:["+kartu)
rep("Timer? timerMasuk;","Timer? timerMasuk;Timer? timerPeti;")
rep("mulaiHadir();_sambungRealtimeGift();",
"mulaiHadir();if(widget.isHost&&!widget.host.isTestRoom){supa('POST','rpc/catat_menit_live',{});timerPeti=Timer.periodic(const Duration(minutes:1),(_){if(mounted)supa('POST','rpc/catat_menit_live',{});});}_sambungRealtimeGift();")
rep("@override void dispose(){comboTimer?.cancel();",
"@override void dispose(){timerPeti?.cancel();comboTimer?.cancel();")
p.write_text(s);print('PETI OK')
