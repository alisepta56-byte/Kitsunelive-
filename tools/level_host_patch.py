import pathlib,sys
p=pathlib.Path('lib/main.dart');s=p.read_text()
if '_phLevelHost' in s:
    print('Sudah pernah dipatch');sys.exit()
def ganti(s,a,b,label):
    c=s.count(a)
    if c!=1:
        print('GAGAL',label,'ketemu',c);sys.exit(1)
    return s.replace(a,b)
s=ganti(s,"Widget pusatHostPage()=>StatefulBuilder(builder:(context,setS){",
"Widget pusatHostPage(){bool levelMuat=false;return StatefulBuilder(builder:(context,setS){if(!levelMuat){levelMuat=true;supa('POST','rpc/status_level_host',{'p_id':userIdKu}).then((r){if(r is Map&&context.mounted)setS((){_phExpHost=(r['exp_host'] as num?)?.toInt()??0;_phLevelHost=(r['level_host'] as num?)?.toInt()??1;_phBonusLevel=(r['bonus_tersedia'] as num?)?.toInt()??0;});});}",
'muat status level host')
s=ganti(s,"\nbool _phMuat=false;","\n}\nbool _phMuat=false;",'tutup pusatHostPage')
s=ganti(s,"bool _phMuat=false;int _phMenit=0,_phGift=0,_phCekin=0;String _phLevel='-';List _phHistori=[];",
"bool _phMuat=false;int _phMenit=0,_phGift=0,_phCekin=0;String _phLevel='-';List _phHistori=[];int _phLevelHost=1,_phExpHost=0,_phBonusLevel=0;",
'field level host')
s=ganti(s,"Widget kartu(IconData i",
"final targetLevelHost=_phLevelHost>=300?_phExpHost:20000*(_phLevelHost+1)*(_phLevelHost+1);final awalLevelHost=_phLevelHost<=1?0:20000*_phLevelHost*_phLevelHost;final kurangLevelHost=targetLevelHost-_phExpHost;final bonusBerikutnya=_phLevelHost<10?10000:_phLevelHost<20?25000:_phLevelHost<50?50000:_phLevelHost<100?100000:_phLevelHost<200?250000:500000;Widget kartu(IconData i",
'hitung progress')
s=ganti(s,"kartu(Icons.favorite,const Color(0xFFAB47BC),'Level Host',_phLevel)",
"kartu(Icons.favorite,const Color(0xFFAB47BC),'Level Host','Lv.$_phLevelHost')",
'kartu level host')
kartu_klaim="""Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:const Color(0xFF1E0B33),borderRadius:BorderRadius.circular(18),border:Border.all(color:const Color(0xFFFFC24B).withOpacity(.6))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Row(children:[const Expanded(child:Text('Level Host',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:16))),Text('Lv.$_phLevelHost',style:const TextStyle(color:Color(0xFFFFC24B),fontWeight:FontWeight.w900,fontSize:18))]),const SizedBox(height:6),Text('Total gift masuk ${formatRupiah(_phExpHost)}',style:const TextStyle(color:Colors.white60,fontSize:12)),const SizedBox(height:10),LinearProgressIndicator(value:_phLevelHost>=300?1:((_phExpHost-awalLevelHost)/(targetLevelHost-awalLevelHost)).clamp(0.0,1.0),minHeight:10,borderRadius:BorderRadius.circular(8),backgroundColor:Colors.white12,color:const Color(0xFFFFC24B)),const SizedBox(height:8),Text(_phLevelHost>=300?'Level maksimum tercapai':'Kurang ${formatRupiah(kurangLevelHost)} gift lagi ke Lv.${_phLevelHost+1}, bonus klaim ${formatRupiah(bonusBerikutnya)} poin',style:const TextStyle(color:Colors.white70,fontSize:12)),const SizedBox(height:12),SizedBox(width:double.infinity,height:46,child:ElevatedButton(style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFFFF2E7E)),onPressed:_phBonusLevel>0?()async{final r=await supa('POST','rpc/klaim_bonus_level_host',{'p_id':userIdKu});if(r is Map&&context.mounted){final b=(r['bonus'] as num?)?.toInt()??0;setS((){_phBonusLevel=0;saldoPoin+=b;});ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(b>0?'Bonus level host +${formatRupiah(b)} poin masuk':'Belum ada bonus yang bisa diklaim')));}}:null,child:Text(_phBonusLevel>0?'Klaim Bonus ${formatRupiah(_phBonusLevel)} Poin':'Belum Ada Bonus Klaim',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold))))])),const SizedBox(height:14),
  """
s=ganti(s,"  Row(children:[kartu(Icons.schedule",kartu_klaim+"  Row(children:[kartu(Icons.schedule",'kartu klaim')
p.write_text(s);print('OK level host')
