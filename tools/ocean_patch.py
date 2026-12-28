import pathlib
p = pathlib.Path('lib/main.dart'); s = p.read_text()
assert 'class OceanPage' not in s, 'OceanPage sudah ada'

kode = r'''
// ===== OCEAN HUNT =====
class ReelOcean extends StatefulWidget{
  final List<String> simbol;final List<String> akhir;final int spinKe;
  final int durasiMs;final bool antisipasi;final double tinggiSel;final List<bool> sorot;
  const ReelOcean({super.key,required this.simbol,required this.akhir,required this.spinKe,required this.durasiMs,this.antisipasi=false,required this.tinggiSel,required this.sorot});
  @override State<ReelOcean> createState()=>_ReelOceanState();}
class _ReelOceanState extends State<ReelOcean> with SingleTickerProviderStateMixin{
  late final AnimationController c=AnimationController(vsync:this);
  List<String> strip=[];bool jalan=false;
  @override void initState(){super.initState();strip=widget.akhir;}
  @override void didUpdateWidget(ReelOcean o){super.didUpdateWidget(o);
    if(o.spinKe!=widget.spinKe&&widget.spinKe>0){
      final r=Random(widget.spinKe*7919+widget.akhir.join().hashCode);
      final jumlah=widget.antisipasi?34:24;
      strip=[...o.akhir,for(int i=0;i<jumlah;i++)widget.simbol[r.nextInt(widget.simbol.length)],...widget.akhir];
      jalan=true;c.duration=Duration(milliseconds:widget.durasiMs+(widget.antisipasi?1300:0));
      c.forward(from:0).whenComplete((){if(mounted)setState((){jalan=false;strip=widget.akhir;});});}}
  @override void dispose(){c.dispose();super.dispose();}
  Widget gambar(String h,double uk){
    final huruf=['10','J','Q','K','A'].contains(h);
    return Image.asset(huruf?'assets/s$h.webp':'assets/$h.webp',width:uk,height:uk,fit:BoxFit.contain);}
  @override Widget build(BuildContext context){
    final total=(strip.length-3)*widget.tinggiSel;
    return Container(height:widget.tinggiSel*3,clipBehavior:Clip.antiAlias,
      decoration:BoxDecoration(color:const Color(0xFF2A0050),
        border:Border.all(color:widget.antisipasi&&jalan?const Color(0xFFFFD700):const Color(0xFFB45309),width:widget.antisipasi&&jalan?3:1)),
      child:RepaintBoundary(child:AnimatedBuilder(animation:c,
        child:Column(children:[for(int i=0;i<strip.length;i++)
          Container(height:widget.tinggiSel,alignment:Alignment.center,
            decoration:(!jalan&&i<3&&widget.sorot[i])?BoxDecoration(color:const Color(0xFF7C3AED),
              border:Border.all(color:const Color(0xFFC084FC),width:2)):null,
            child:gambar(strip[i],widget.tinggiSel*0.92))]),
        builder:(_,anak){final t=Curves.easeOutQuart.transform(c.value);
          return Transform.translate(offset:Offset(0,-total*t),child:anak);})));}}

class OceanPage extends StatefulWidget{const OceanPage({super.key});@override State<OceanPage> createState()=>_OceanPageState();}
class _OceanPageState extends State<OceanPage>{
  @override void initState(){super.initState();mulaiMusikJungle();muatPanelServer().then((_){if(mounted)setState((){});});}
  @override void dispose(){auto=false;try{jungleMusik.stop();}catch(_){}super.dispose();}
  static const simbol=['10','J','Q','K','A','penyu','buntal','kerang','hiu','angler','gurita'];
  static const bayar={'10':3,'J':3,'Q':4,'K':6,'A':5,'penyu':15,'buntal':20,'kerang':25,'hiu':50,'angler':50,'gurita':100};
  List<String> hasil=['J','buntal','Q','gurita','Q','buntal','10','A','10','K','K','A','10','K','10'];
  static const daftarBet=[60,120,240,480,960];
  int idxBet=2;int get taruhan=>daftarBet[idxBet];
  int menang=0;bool muter=false;bool turbo=false;bool auto=false;int spinKe=0;bool antisipasi=false;
  Set<int> menangSel={};
  Future<void> spin()async{if(muter||!slotNyala){auto=false;return;}
    if(berlianMerahKu<taruhan){auto=false;ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Berlian merah tidak cukup, tukar dulu')));return;}
    int menangServer=0;int saldoServer=berlianMerahKu;
    setState((){muter=true;menang=0;menangSel={};});
    try{final rs=await Supabase.instance.client.rpc('spin_game',params:{'p_game':'jungle','p_bet':taruhan});
      menangServer=(rs['menang'] as num).toInt();saldoServer=(rs['saldo'] as num).toInt();
    }catch(e){if(mounted){setState(()=>muter=false);ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Spin gagal: $e')));}return;}
    final r=Random();List<String> h;int barisWin=-1;
    if(menangServer>0){
      final baris=barisWin=r.nextInt(3);final rasio=menangServer~/taruhan;
      String sWin=simbol[0];int beda=99999;
      bayar.forEach((k,v){if((v-rasio).abs()<beda){beda=(v-rasio).abs();sWin=k;}});
      h=[for(int i=0;i<15;i++)simbol[r.nextInt(simbol.length)]];
      for(int col=0;col<3;col++)h[baris*5+col]=sWin;
      if(r.nextBool())h[baris*5+3]=sWin;
    }else{
      h=[for(int i=0;i<15;i++)simbol[r.nextInt(simbol.length)]];
    }
    for(int baris=0;baris<3;baris++){
      if(baris!=barisWin&&h[baris*5]==h[baris*5+1]&&h[baris*5+1]==h[baris*5+2])
        h[baris*5+2]=simbol[(simbol.indexOf(h[baris*5])+1)%simbol.length];}
    antisipasi=menangServer>=taruhan*10;
    setState((){hasil=h;spinKe++;berlianMerahKu=saldoServer-menangServer;});
    bunyiSlot(0.5,0.7);suaraKolomBerhenti(5,turbo,antisipasi);
    await Future.delayed(Duration(milliseconds:(turbo?1100:1900)+(antisipasi?1300:0)));
    if(!mounted){berlianMerahKu=saldoServer;return;}
    setState((){menang=menangServer;berlianMerahKu=saldoServer;muter=false;antisipasi=false;
      menangSel=barisWin<0?{}:{barisWin*5,barisWin*5+1,barisWin*5+2};});
    suaraMenang(menangServer,taruhan);
    if(auto&&mounted){await Future.delayed(const Duration(milliseconds:700));spin();}}
'''

kode += r'''
  Widget tombolBulat(Widget isi,VoidCallback? tekan,{double uk=52,Color warna=const Color(0xFF7C3AED)}){
    return GestureDetector(onTap:tekan,child:Container(width:uk,height:uk,alignment:Alignment.center,
      decoration:BoxDecoration(shape:BoxShape.circle,color:tekan==null?Colors.grey.shade700:warna,
        border:Border.all(color:Colors.white24,width:2),
        boxShadow:[BoxShadow(color:Colors.black.withOpacity(0.4),blurRadius:6,offset:const Offset(0,3))]),
      child:isi));}
  @override Widget build(BuildContext context){
    final lebar=MediaQuery.of(context).size.width;
    final sel=((lebar-64)/5).clamp(46.0,74.0);
    return Scaffold(backgroundColor:const Color(0xFF1E0050),
      body:SafeArea(child:Column(children:[
        Expanded(child:Stack(children:[
          Positioned.fill(child:Image.asset('assets/ocean_bg.webp',fit:BoxFit.cover)),
          Positioned(top:8,left:8,child:tombolBulat(const Icon(Icons.arrow_back,color:Colors.white),()=>Navigator.pop(context),uk:42,warna:Colors.black54)),
        ])),
        Container(color:const Color(0xFF2A0050),padding:const EdgeInsets.symmetric(horizontal:14,vertical:7),
          child:Row(children:[
            const Icon(Icons.diamond,color:Color(0xFFFF2D55),size:22),
            const SizedBox(width:6),
            Text('$berlianMerahKu',style:const TextStyle(color:Colors.white,fontSize:18,fontWeight:FontWeight.bold)),
            const Spacer(),
            if(menang>0)Text('${labelWin(menang,taruhan)}  $menang',style:const TextStyle(color:Color(0xFFFFD700),fontSize:18,fontWeight:FontWeight.w900)),
          ])),
        Container(margin:const EdgeInsets.fromLTRB(8,6,8,0),padding:const EdgeInsets.fromLTRB(8,6,8,10),
          decoration:BoxDecoration(borderRadius:BorderRadius.circular(16),
            gradient:const LinearGradient(colors:[Color(0xFF4C1D95),Color(0xFF2A0050)],begin:Alignment.topCenter,end:Alignment.bottomCenter),
            border:Border.all(color:const Color(0xFFF59E0B),width:2)),
          child:Column(children:[
            Container(padding:const EdgeInsets.symmetric(horizontal:26,vertical:3),
              decoration:BoxDecoration(color:const Color(0xFF7C2D12),borderRadius:BorderRadius.circular(20),
                border:Border.all(color:const Color(0xFFF59E0B),width:1.5)),
              child:const Text('TREASURES',style:TextStyle(color:Color(0xFFFFE29A),fontSize:15,fontWeight:FontWeight.w900,letterSpacing:3))),
            const SizedBox(height:8),
            Row(mainAxisAlignment:MainAxisAlignment.center,children:[
              for(int col=0;col<5;col++)...[
                SizedBox(width:sel,child:ReelOcean(simbol:simbol,
                  akhir:[hasil[col],hasil[5+col],hasil[10+col]],
                  spinKe:spinKe,durasiMs:(turbo?650:900)+col*(turbo?110:200),
                  antisipasi:col==4&&antisipasi,tinggiSel:sel,
                  sorot:[menangSel.contains(col),menangSel.contains(5+col),menangSel.contains(10+col)])),
                if(col<4)const SizedBox(width:4),
              ]]),
          ])),
        Padding(padding:const EdgeInsets.fromLTRB(12,12,12,14),child:Row(
          mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[
            tombolBulat(Icon(Icons.bolt,color:turbo?const Color(0xFFFFD700):Colors.white,size:28),
              (){setState(()=>turbo=!turbo);},uk:50),
            tombolBulat(const Icon(Icons.remove,color:Colors.white,size:28),
              (!muter&&idxBet>0)?(){setState(()=>idxBet--);}:null,uk:50),
            Column(mainAxisSize:MainAxisSize.min,children:[
              const Text('TOTAL BET',style:TextStyle(color:Colors.white70,fontSize:11,fontWeight:FontWeight.bold,letterSpacing:1)),
              Text('$taruhan',style:const TextStyle(color:Colors.white,fontSize:24,fontWeight:FontWeight.w900)),
            ]),
            tombolBulat(const Icon(Icons.add,color:Colors.white,size:28),
              (!muter&&idxBet<daftarBet.length-1)?(){setState(()=>idxBet++);}:null,uk:50),
            tombolBulat(Text(auto?'STOP':'AUTO',style:const TextStyle(color:Colors.white,fontSize:12,fontWeight:FontWeight.w900)),
              (){setState(()=>auto=!auto);if(auto)spin();},uk:50,warna:auto?const Color(0xFFDC2626):const Color(0xFF7C3AED)),
            GestureDetector(onTap:muter?null:spin,
              child:Container(width:82,height:82,alignment:Alignment.center,
                decoration:BoxDecoration(shape:BoxShape.circle,
                  gradient:RadialGradient(colors:muter?[Colors.grey.shade600,Colors.grey.shade800]:[const Color(0xFF4ADE80),const Color(0xFF15803D)]),
                  border:Border.all(color:Colors.white,width:3),
                  boxShadow:[BoxShadow(color:Colors.black.withOpacity(0.5),blurRadius:8,offset:const Offset(0,4))]),
                child:Text(muter?'...':'SPIN',style:const TextStyle(color:Colors.white,fontSize:19,fontWeight:FontWeight.w900,letterSpacing:1)))),
          ])),
      ])));}
}

'''

assert 'class JunglePage' in s, 'JunglePage tidak ketemu'
s = s.replace('class JunglePage', kode + 'class JunglePage', 1)

import re
tile = ("GestureDetector(onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const OceanPage())),"
"child:Container(height:110,width:double.infinity,alignment:Alignment.bottomLeft,padding:const EdgeInsets.all(12),"
"decoration:BoxDecoration(borderRadius:BorderRadius.circular(16),"
"image:const DecorationImage(image:AssetImage('assets/ocean_bg.webp'),fit:BoxFit.cover)),"
"child:const Text('OCEAN HUNT',style:TextStyle(color:Colors.white,fontSize:22,fontWeight:FontWeight.w900,"
"shadows:[Shadow(color:Colors.black,blurRadius:8)])))),const SizedBox(height:10),")
m = re.search(r"const JunglePage\(\)\)\)\),const SizedBox\(height:10\),", s)
if m:
    s = s[:m.end()] + tile + s[m.end():]
    print('menu Ocean ditambah')
else:
    print('PERINGATAN menu Jungle tidak ketemu, OceanPage tetap masuk')

p.write_text(s)
print('ocean patch oke')
