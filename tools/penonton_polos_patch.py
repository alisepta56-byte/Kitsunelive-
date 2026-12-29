import pathlib
p = pathlib.Path('lib/main.dart')
s = p.read_text()
awal = s

s = s.replace(
 "child:Container(padding:const EdgeInsets.symmetric(horizontal:6,vertical:3),decoration:BoxDecoration(color:Colors.black45,borderRadius:BorderRadius.circular(999),border:Border.all(color:Colors.white24)),child:Row(mainAxisSize:MainAxisSize.min,children:[for(int i=0;i<3&&i<fotoBot.length;i++)Padding(padding:EdgeInsets.only(left:i==0?0:3),child:CircleAvatar(radius:12,backgroundColor:Colors.purple,backgroundImage:AssetImage(fotoBot[i]))),const SizedBox(width:6),Text('${botPenonton+jmlPenonton}',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:13)),const SizedBox(width:4)]))",
 "child:Row(mainAxisSize:MainAxisSize.min,children:[for(int i=0;i<3&&i<fotoBot.length;i++)Padding(padding:EdgeInsets.only(left:i==0?0:6),child:CircleAvatar(radius:14,backgroundColor:Colors.purple,backgroundImage:AssetImage(fotoBot[i]))),const SizedBox(width:8),Text('${botPenonton+jmlPenonton}',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:14,shadows:[Shadow(color:Colors.black,blurRadius:4)]))])"
)

p.write_text(s)
print('penonton polos oke' if s != awal else 'TIDAK ADA YANG BERUBAH')
