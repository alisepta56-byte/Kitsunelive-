import pathlib
p = pathlib.Path('lib/main.dart')
s = p.read_text()
def ganti(lama, baru, nama):
    global s
    print(nama, s.count(lama))
    s = s.replace(lama, baru)

# 1. Payload event gift bawa level pengirim dan nama host
ganti("'sender_name':namaProfil.value,'sender_photo':fotoProfil.value,",
      "'sender_name':namaProfil.value,'sender_photo':fotoProfil.value,'level':levelKu,'host':widget.host.namaTampil??widget.host.name,",
      'payload')

# 2. Pembuat entri chat gift
helper = """String entriGiftChat(String pengirim,int lv,String host,String gift,int cashback,int jackpot,String tier){final win=jackpot>0?' \\u2022 ${tier.isEmpty?'JACKPOT':tier} WIN +$jackpot':cashback>0?' \\u2022 WIN +$cashback':'';return '\\u0001GIFT|${jsonEncode({'lv':lv,'nama':pengirim,'host':host,'gift':gift,'win':win})}';}
"""
ganti("Future<void> _kirimEventGift({", helper + "Future<void> _kirimEventGift({", 'helper')

# 3. Gift sendiri langsung masuk chat
ganti("await supa('POST','chat_room',{",
      "if(mounted)setState(()=>chat.add(entriGiftChat(namaProfil.value,levelKu,widget.host.namaTampil??widget.host.name,namaGift,cashback,jackpot,tier)));\n    await supa('POST','chat_room',{",
      'sendiri')

# 4. Gift orang lain masuk chat dari realtime
ganti("if(pengirim==namaProfil.value)return;final anim=",
      "setState(()=>chat.add(entriGiftChat(pengirim,(data['level'] as num?)?.toInt()??0,data['host']?.toString()??(widget.host.namaTampil??widget.host.name),namaGift,cashback,jackpot,tingkat)));\n          if(pengirim==namaProfil.value)return;final anim=",
      'orang lain')

# 5. Buang entri chat lama biar tidak dobel
ganti("chat.add('Kamu kirim $nama ($harga \\U0001f48e)');", "", 'buang lama normal')
import re
s, n = re.subn(r"if\(jackpot>0\)chat\.add\(jackpot>0\?.*?belum menang'\);", "", s, count=1)
print('buang lama jackpot', n)

# 6. Gambar entri gift di bubbleChat
render = r"""if(e.startsWith('\u0001GIFT|')){try{final d=Map<String,dynamic>.from(jsonDecode(e.substring(6)) as Map);final giftMentah=d['gift']?.toString()??'';final giftBersih=giftMentah.replaceAll(RegExp(r' x\d+$'),'').split(' ').skip(1).join(' ');final qty=RegExp(r'x(\d+)$').firstMatch(giftMentah)?.group(1)??'1';return Container(margin:const EdgeInsets.symmetric(vertical:2),padding:const EdgeInsets.symmetric(horizontal:8,vertical:4),decoration:BoxDecoration(color:const Color(0xCC1E0A3C),borderRadius:BorderRadius.circular(16),border:Border.all(color:const Color(0x66FFC24B))),child:Row(mainAxisSize:MainAxisSize.min,children:[Container(margin:const EdgeInsets.only(right:6),padding:const EdgeInsets.symmetric(horizontal:6,vertical:1),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF6A1BFF),Color(0xFFFF2E9A)]),borderRadius:BorderRadius.circular(8)),child:Text('Lv.${d['lv']??0}',style:const TextStyle(color:Colors.white,fontSize:10,fontWeight:FontWeight.bold))),Flexible(child:Text('${d['nama']} Dikirim ke ${d['host']}',style:const TextStyle(color:Colors.white,fontSize:13))),const SizedBox(width:4),Image.asset(gambarGift(giftBersih),width:26,height:26,errorBuilder:(_,__,___)=>const SizedBox(width:26)),Flexible(child:Text(' $giftBersih x$qty${d['win']??''}',style:const TextStyle(color:Color(0xFFFFD76A),fontSize:13,fontWeight:FontWeight.bold)))]));}catch(_){}}"""
ganti("Widget bubbleChat(String e){", "Widget bubbleChat(String e){" + render, 'render')

p.write_text(s)
print('selesai')
