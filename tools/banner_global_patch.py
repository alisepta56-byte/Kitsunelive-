import pathlib
p = pathlib.Path('lib/main.dart')
s = p.read_text()
def ganti(lama, baru, nama):
    global s
    print(nama, s.count(lama))
    s = s.replace(lama, baru)

ganti("RealtimeChannel? _giftChannel;",
      "RealtimeChannel? _giftChannel;RealtimeChannel? _globalChannel;Map<String,dynamic>? bannerGlobal;int bannerGlobalSeq=0;Timer? timerBannerGlobal;",
      'variabel')

ganti("if(_giftChannel!=null){Supabase.instance.client.removeChannel(_giftChannel!);_giftChannel=null;}",
      "if(_giftChannel!=null){Supabase.instance.client.removeChannel(_giftChannel!);_giftChannel=null;}timerBannerGlobal?.cancel();if(_globalChannel!=null){Supabase.instance.client.removeChannel(_globalChannel!);_globalChannel=null;}",
      'dispose')

global_kode = """void _sambungRealtimeGift(){
  _globalChannel=Supabase.instance.client.channel('gift-global-$userIdKu').onPostgresChanges(event:PostgresChangeEvent.insert,schema:'public',table:'chat_room',callback:(payload){
    if(!mounted)return;
    final row=payload.newRecord;
    if(row['room']?.toString()==widget.host.name)return;
    final pesan=row['pesan']?.toString()??'';
    if(!pesan.startsWith(_giftEventPrefix))return;
    try{
      final data=Map<String,dynamic>.from(jsonDecode(pesan.substring(_giftEventPrefix.length)) as Map);
      final cashback=(data['cashback'] as num?)?.toInt()??0;
      final jackpot=(data['jackpot'] as num?)?.toInt()??0;
      final win=jackpot>0?jackpot:cashback;
      if(win<20000)return;
      final seq=++bannerGlobalSeq;
      setState(()=>bannerGlobal={'nama':data['sender_name']?.toString()??'Pengguna','foto':data['sender_photo']?.toString()??'','gift':data['gift_name']?.toString()??'Gift','win':win});
      timerBannerGlobal?.cancel();
      timerBannerGlobal=Timer(const Duration(seconds:4),(){if(mounted&&bannerGlobalSeq==seq)setState(()=>bannerGlobal=null);});
    }catch(_){}
  }).subscribe();"""
ganti("void _sambungRealtimeGift(){", global_kode, 'channel global')

pill = "if(bannerGlobal!=null)Positioned(left:0,bottom:268,child:TweenAnimationBuilder<double>(key:ValueKey(bannerGlobalSeq),tween:Tween(begin:0,end:1),duration:const Duration(milliseconds:400),curve:Curves.easeOutCubic,builder:(_,v,anak)=>Transform.translate(offset:Offset(-340*(1-v),0),child:anak),child:Container(padding:const EdgeInsets.fromLTRB(6,6,16,6),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFFFF5C8A),Color(0xFF7B2FFF)]),borderRadius:const BorderRadius.only(topRight:Radius.circular(999),bottomRight:Radius.circular(999)),border:Border.all(color:const Color(0xFFFFD76A),width:1.5),boxShadow:const [BoxShadow(color:Colors.black45,blurRadius:8)]),child:Row(mainAxisSize:MainAxisSize.min,children:["
pill += "CircleAvatar(radius:20,backgroundColor:Colors.white24,backgroundImage:(bannerGlobal!['foto'] as String).isNotEmpty?NetworkImage(bannerGlobal!['foto'] as String):null,child:(bannerGlobal!['foto'] as String).isEmpty?const Icon(Icons.person,color:Colors.white,size:20):null),const SizedBox(width:8),"
pill += r"Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisSize:MainAxisSize.min,children:[Row(mainAxisSize:MainAxisSize.min,children:[Text('${bannerGlobal!['nama']}  Kirim',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold,fontSize:13)),const SizedBox(width:4),Image.asset(gambarGift((bannerGlobal!['gift'] as String).replaceAll(RegExp(r' x\d+$'),'').split(' ').skip(1).join(' ')),width:22,height:22,errorBuilder:(_,__,___)=>const SizedBox(width:22))]),Text('Mendapat ${formatRupiah(bannerGlobal!['win'] as int)}',style:const TextStyle(color:Color(0xFFFFE9A8),fontSize:12,fontWeight:FontWeight.bold))]),"
pill += "const SizedBox(width:10),const Text('WIN',style:TextStyle(color:Color(0xFFFFD76A),fontSize:20,fontWeight:FontWeight.w900,fontStyle:FontStyle.italic))])))),\n"
ganti("if(comboGift!=null)Positioned(right:8,bottom:100", pill + "if(comboGift!=null)Positioned(right:8,bottom:100", 'pill')

p.write_text(s)
print('selesai')
