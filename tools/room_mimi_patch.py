import pathlib
p = pathlib.Path('lib/main.dart')
s = p.read_text()

def ganti(lama, baru, nama):
    global s
    if lama in s:
        s = s.replace(lama, baru, 1)
        print('ok', nama)
    else:
        print('tidak ketemu:', nama)

# 1) bot melayang yang lama disembunyikan (diganti yang masuk baris atas)
ganti("Positioned(top:40,right:8,child:GestureDetector(",
      "Positioned(top:-100,right:8,child:GestureDetector(",
      "bot melayang disembunyikan")

# 2) foto host dikecilin dikit
ganti("child:CircleAvatar(radius:24,backgroundColor:const Color(0xFF4A0E8F),",
      "child:CircleAvatar(radius:20,backgroundColor:const Color(0xFF4A0E8F),",
      "foto host dikecilin")

# 3) nama host dikecilin dikit biar muat satu baris
ganti("style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:17,shadows:[Shadow(color:Colors.black,blurRadius:6)])",
      "style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:15,shadows:[Shadow(color:Colors.black,blurRadius:6)])",
      "nama host dikecilin")

# 4) tombol + Follow jadi tombol hati kecil kayak Mimi
ganti("child:const Text('+ Follow',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:12))",
      "child:const Icon(Icons.favorite,color:Colors.white,size:14)",
      "follow jadi hati")

# 5) ID di bawah nama dibuang (sudah ada ID di baris Hour)
ganti("Text('ID ${widget.host.ownerId??''}',style:const TextStyle(color:Colors.white,fontSize:12,fontWeight:FontWeight.bold,shadows:[Shadow(color:Colors.black,blurRadius:4)]))",
      "const SizedBox.shrink()",
      "ID dobel dibuang")

# 6) pill ikon mata diganti pill bot: 3 foto rubah + angka, sejajar di baris atas
lama_mata = ("Container(padding:const EdgeInsets.symmetric(horizontal:10,vertical:5),"
  "decoration:BoxDecoration(color:Colors.black45,borderRadius:BorderRadius.circular(16)),"
  "child:Row(mainAxisSize:MainAxisSize.min,children:[const Icon(Icons.remove_red_eye,color:Colors.white,size:16),"
  "const SizedBox(width:5),Text('${botPenonton+jmlPenonton}',"
  "style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold,fontSize:13))]))")
baru_bot = ("GestureDetector(onTap:()=>showModalBottomSheet(context:context,"
  "backgroundColor:const Color(0xFF1A0A2E),builder:(_)=>ListView.builder(itemCount:botPenonton,"
  "itemBuilder:(_,i)=>ListTile(leading:CircleAvatar(backgroundImage:AssetImage(fotoBot[i%fotoBot.length])),"
  "title:Text(namaBot[i],style:const TextStyle(color:Colors.white)),"
  "subtitle:const Text('Penonton',style:TextStyle(color:Colors.white54))))),"
  "child:Container(padding:const EdgeInsets.symmetric(horizontal:6,vertical:3),"
  "decoration:BoxDecoration(color:Colors.black45,borderRadius:BorderRadius.circular(999),"
  "border:Border.all(color:Colors.white24)),"
  "child:Row(mainAxisSize:MainAxisSize.min,children:["
  "for(int i=0;i<3&&i<fotoBot.length;i++)"
  "Padding(padding:EdgeInsets.only(left:i==0?0:3),"
  "child:CircleAvatar(radius:12,backgroundColor:Colors.purple,backgroundImage:AssetImage(fotoBot[i]))),"
  "const SizedBox(width:6),"
  "Text('${botPenonton+jmlPenonton}',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:13)),"
  "const SizedBox(width:4)])))")
ganti(lama_mata, baru_bot, "bot masuk baris atas")

p.write_text(s)
print('selesai')
