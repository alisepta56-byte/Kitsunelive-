import pathlib
p=pathlib.Path('lib/main.dart');s=p.read_text()
def ganti(a,b,nama):
    global s
    assert s.count(a)==1,(nama,s.count(a))
    s=s.replace(a,b);print('OK',nama)

# 1) bubble VIP di chat room: baca tag [VIPx], gambar jadi latar bubble
ganti(r"final teks=e.replaceAll(RegExp(r'\[Lv\.\d+\] ?'),'');",
r"""final mv=RegExp(r'\[VIP(\d+)\]').firstMatch(e);final vip=mv!=null?int.parse(mv.group(1)!):(e.startsWith('Kamu:')?vipLevel():0);final teks=e.replaceAll(RegExp(r'\[(Lv\.|VIP)\d+\] ?'),'');if(vip>0)return Container(margin:const EdgeInsets.symmetric(vertical:2),width:250,constraints:const BoxConstraints(minHeight:46),padding:const EdgeInsets.fromLTRB(36,11,30,11),decoration:BoxDecoration(image:DecorationImage(image:AssetImage('assets/images/bubble_vip${vip}_kitsune.webp'),fit:BoxFit.fill)),child:Row(mainAxisSize:MainAxisSize.min,children:[Container(margin:const EdgeInsets.only(right:5),padding:const EdgeInsets.symmetric(horizontal:6,vertical:1),decoration:BoxDecoration(color:Colors.black54,borderRadius:BorderRadius.circular(20)),child:Text('VIP$vip',style:const TextStyle(color:Color(0xFFFFD76A),fontSize:10,fontWeight:FontWeight.w900))),Flexible(child:Text(teks,maxLines:2,overflow:TextOverflow.ellipsis,style:const TextStyle(color:Colors.white,fontSize:12.5,fontWeight:FontWeight.bold,shadows:[Shadow(color:Colors.black,blurRadius:5)])))]));""",
'bubble vip')

# 2) kirim chat bawa tag VIP
ganti("'nama':'[Lv.$levelKu]",
"'nama':'[Lv.$levelKu]${vipLevel()>0?' [VIP${vipLevel()}]':''}",
'tag vip kirim')

# 3) frame avatar VIP di foto profil sendiri (diam, tidak bergoyang)
ganti("builder:(_,f,__)=>Container(width:86,height:86,",
"builder:(_,f,__)=>SizedBox(width:104,height:104,child:Stack(alignment:Alignment.center,children:[Container(width:vipLevel()>0?74:86,height:vipLevel()>0?74:86,",
'frame mulai')
ganti("Image.network(f,width:86,height:86","Image.network(f,width:74,height:74",'foto 74')
ganti(":const Center(child:LogoRubah(ukuran:62))))),",
r""":const Center(child:LogoRubah(ukuran:62))),if(vipLevel()>0)IgnorePointer(child:Image.asset('assets/images/avatar_vip${vipLevel()}_kitsune.webp',width:104,height:104,fit:BoxFit.contain))])))),""",
'frame tutup')

p.write_text(s);print('SELESAI')
