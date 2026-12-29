import pathlib
p=pathlib.Path('lib/main.dart'); s=p.read_text()

lama="int giftMasuk=0;"
baru=("int giftMasuk=0;int botPenonton=50;Timer? timerBot;"
      "List<String> namaBot=[];List<String> fotoBot=[];")
if lama in s and 'botPenonton' not in s:
    s=s.replace(lama,baru,1); print('ok tempat bot')
else:
    print('tempat bot tidak ketemu / sudah ada')

metode='''
void mulaiBot(){
  final acak=Random();
  const awal=['dimas','putri','agus','rendra','sari','budi','rina','fajar','dewi','yoga',
    'nisa','eko','tania','rizki','maya','dedi','lia','hendra','sinta','bayu','ayu','galih',
    'fitri','andi','wulan','irfan','dina','rehan','sekar','taufik'];
  const akhir=['saja','aja','nih','dong','banget','selalu','terus','lagi','dulu','kok'];
  namaBot=List.generate(70,(i){
    final n=awal[acak.nextInt(awal.length)];
    switch(acak.nextInt(4)){
      case 0: return '${n}_${acak.nextInt(90)+10}';
      case 1: return '$n${n.substring(n.length-1)*2}';
      case 2: return '$n.${akhir[acak.nextInt(akhir.length)]}';
      default: return '$n${acak.nextInt(900)+100}';
    }
  });
  fotoBot=[
    'assets/images/level_perunggu.png','assets/images/level_perak.png',
    'assets/images/level_emas.png','assets/images/level_biru.png',
    'assets/images/level_merah.png','assets/images/level_hitam_emas.png',
  ]..shuffle(acak);
  botPenonton=50;
  timerBot?.cancel();
  timerBot=Timer.periodic(const Duration(minutes:5),(_){
    if(!mounted)return;
    final gerak=acak.nextInt(9)-4;
    setState(()=>botPenonton=(botPenonton+gerak).clamp(38,62));
  });
}
'''
if 'void mulaiBot()' not in s:
    i=s.find('Future<void> mulaiHadir()')
    if i<0: raise SystemExit('mulaiHadir tidak ketemu')
    s=s[:i]+metode.lstrip('\n')+s[i:]
    print('ok cara bikin bot')
else:
    print('cara bikin bot sudah ada')

lama="mulaiHadir();"
if lama in s and 'mulaiHadir();mulaiBot();' not in s:
    s=s.replace(lama,"mulaiHadir();mulaiBot();",1); print('ok bot mulai pas live')
else:
    print('mulaiHadir tidak ketemu / sudah ada')

lama="timerPeti?.cancel();"
if lama in s and 'timerBot?.cancel();timerPeti' not in s:
    s=s.replace(lama,"timerBot?.cancel();"+lama,1); print('ok bot berhenti pas keluar')
else:
    print('dispose tidak ketemu / sudah ada')

lama=("const Positioned(top:0,left:0,right:0,height:200,child:DecoratedBox("
      "decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,"
      "end:Alignment.bottomCenter,colors:[Colors.black87,Colors.transparent])))),")
tampilan=lama+"""
Positioned(top:46,right:10,child:GestureDetector(
  onTap:()=>showModalBottomSheet(context:context,backgroundColor:const Color(0xFF1A0A2E),
    builder:(_)=>ListView.builder(itemCount:botPenonton,
      itemBuilder:(_,i)=>ListTile(
        leading:CircleAvatar(backgroundImage:AssetImage(fotoBot[i%fotoBot.length])),
        title:Text(namaBot[i],style:const TextStyle(color:Colors.white)),
        subtitle:const Text('Penonton',style:TextStyle(color:Colors.white54))))),
  child:Container(padding:const EdgeInsets.symmetric(horizontal:6,vertical:3),
    decoration:BoxDecoration(color:Colors.black45,borderRadius:BorderRadius.circular(999),
      border:Border.all(color:Colors.white24)),
    child:Row(mainAxisSize:MainAxisSize.min,children:[
      for(int i=0;i<3&&i<fotoBot.length;i++)
        Padding(padding:EdgeInsets.only(left:i==0?0:3),
          child:CircleAvatar(radius:13,backgroundColor:Colors.purple,
            backgroundImage:AssetImage(fotoBot[i]))),
      const SizedBox(width:6),
      Text('${botPenonton+jmlPenonton}',
        style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:13)),
      const SizedBox(width:4),
    ])))),
"""
if lama in s and 'botPenonton+jmlPenonton' not in s:
    s=s.replace(lama,tampilan,1); print('ok foto rubah kanan atas')
else:
    print('baris atas room tidak ketemu / sudah ada')

p.write_text(s)
print('selesai')
