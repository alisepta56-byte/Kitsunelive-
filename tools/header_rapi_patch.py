import pathlib,sys
p=pathlib.Path('lib/main.dart');s=p.read_text()
if 'avatarBaris(i,11)' in s:
    print('Sudah pernah dipatch');sys.exit()
def ganti(s,a,b,label):
    c=s.count(a)
    if c!=1:
        print('GAGAL',label,'ketemu',c);sys.exit(1)
    return s.replace(a,b)
lv_asli="Container(padding:const EdgeInsets.symmetric(horizontal:8,vertical:2),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFFFFD76A),Color(0xFFFF7A18)]),borderRadius:BorderRadius.circular(10),border:Border.all(color:const Color(0xFFFFC24B))),child:FutureBuilder<int>(future:ambilLevelUser(widget.host.ownerId),initialData:cacheLevelUser[widget.host.ownerId]??1,builder:(_,sn)=>Text('Lv User ${sn.data??1}',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:12))))"
lv_kecil=lv_asli.replace('horizontal:8','horizontal:7').replace('fontSize:12','fontSize:11')
s=ganti(s,"Padding(padding:const EdgeInsets.fromLTRB(10,8,10,4),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[",
"Padding(padding:const EdgeInsets.fromLTRB(8,6,8,2),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[",'padding header')
s=ganti(s,"child:CircleAvatar(radius:20,backgroundColor:const Color(0xFF4A0E8F),backgroundImage:(widget.host.cover",
"child:CircleAvatar(radius:18,backgroundColor:const Color(0xFF4A0E8F),backgroundImage:(widget.host.cover",'avatar host')
s=ganti(s,"const SizedBox(width:9),\nExpanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[",
"const SizedBox(width:7),\nExpanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[",'jarak avatar host')
s=ganti(s,"Text((widget.host.namaTampil??widget.host.name).toUpperCase(),maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:15,shadows:[Shadow(color:Colors.black,blurRadius:6)]))",
"Text((widget.host.namaTampil??widget.host.name).toUpperCase(),maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:14,shadows:[Shadow(color:Colors.black,blurRadius:6)]))",'nama host')
s=ganti(s,"Container(padding:const EdgeInsets.symmetric(horizontal:10,vertical:2),decoration:BoxDecoration(color:Colors.black54,borderRadius:BorderRadius.circular(6)),child:Text('${persen.toStringAsFixed(2).replaceAll('.',',')}%',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:12)))",
"Container(padding:const EdgeInsets.symmetric(horizontal:7,vertical:2),decoration:BoxDecoration(color:Colors.black54,borderRadius:BorderRadius.circular(6)),child:Text('${persen.toStringAsFixed(2).replaceAll('.',',')}%',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:11)))",'persen level host')
s=ganti(s,"const SizedBox(width:7),"+lv_asli,"",'pindah Lv User')
s=ganti(s,"content:Text('Mengikuti host ini')));},child:Container(padding:const EdgeInsets.symmetric(horizontal:12,vertical:4),decoration:BoxDecoration",
"content:Text('Mengikuti host ini')));},child:Container(padding:const EdgeInsets.symmetric(horizontal:9,vertical:3),decoration:BoxDecoration",'tombol follow')
s=ganti(s,"for(int i=0;i<3;i++)Padding(padding:EdgeInsets.only(left:i==0?0:6),child:avatarBaris(i,14)),const SizedBox(width:8),Text('${botPenonton+jmlPenonton}',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:14,shadows:[Shadow(color:Colors.black,blurRadius:4)]))",
"for(int i=0;i<3;i++)Padding(padding:EdgeInsets.only(left:i==0?0:3),child:avatarBaris(i,11)),const SizedBox(width:6),Text('${botPenonton+jmlPenonton}',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:13,shadows:[Shadow(color:Colors.black,blurRadius:4)]))",'avatar penonton')
s=ganti(s,"const SizedBox(width:7),\nContainer(decoration:const BoxDecoration(color:Colors.black45,shape:BoxShape.circle),child:IconButton(icon:const Icon(Icons.close",
"const SizedBox(width:5),\nContainer(decoration:const BoxDecoration(color:Colors.black45,shape:BoxShape.circle),child:IconButton(icon:const Icon(Icons.close",'jarak tombol X')
s=ganti(s,"IconButton(icon:const Icon(Icons.close,color:Colors.white,size:20),padding:const EdgeInsets.all(6),constraints:const BoxConstraints(),onPressed:()=>Navigator.pop(context,diamond))",
"IconButton(icon:const Icon(Icons.close,color:Colors.white,size:18),padding:const EdgeInsets.all(5),constraints:const BoxConstraints(),onPressed:()=>Navigator.pop(context,diamond))",'tombol X')
s=ganti(s,"Padding(padding:const EdgeInsets.fromLTRB(8,4,8,2),child:Row(children:[\nContainer(padding:const EdgeInsets.symmetric(horizontal:9,vertical:5),decoration:BoxDecoration(color:Colors.black54,borderRadius:BorderRadius.circular(16)",
"Padding(padding:const EdgeInsets.fromLTRB(8,2,8,2),child:Row(children:[\nContainer(padding:const EdgeInsets.symmetric(horizontal:9,vertical:5),decoration:BoxDecoration(color:Colors.black54,borderRadius:BorderRadius.circular(16)",'padding baris Hour')
s=ganti(s,"Container(padding:const EdgeInsets.symmetric(horizontal:9,vertical:5),decoration:BoxDecoration(color:Colors.black54,borderRadius:BorderRadius.circular(16),border:Border.all(color:Colors.white24)),child:const Row(mainAxisSize:MainAxisSize.min,children:[Icon(Icons.bar_chart,color:Color(0xFFFFD76A),size:16),SizedBox(width:4),Text('Hour 100+',style:TextStyle(color:Colors.white,fontWeight:FontWeight.bold,fontSize:12))]))",
"Container(padding:const EdgeInsets.symmetric(horizontal:7,vertical:4),decoration:BoxDecoration(color:Colors.black54,borderRadius:BorderRadius.circular(16),border:Border.all(color:Colors.white24)),child:const Row(mainAxisSize:MainAxisSize.min,children:[Icon(Icons.bar_chart,color:Color(0xFFFFD76A),size:15),SizedBox(width:3),Text('Hour 100+',style:TextStyle(color:Colors.white,fontWeight:FontWeight.bold,fontSize:11))]))",'Hour')
bar="Expanded(child:Container(height:20,decoration:BoxDecoration(color:const Color(0xFF123A6B),borderRadius:BorderRadius.circular(12),border:Border.all(color:Colors.white24)),child:const Center(child:Text('10    55,00%',style:TextStyle(color:Colors.white,fontSize:11,fontWeight:FontWeight.bold))))),"
s=ganti(s,"const SizedBox(width:8),\n"+bar,
"const SizedBox(width:6),"+lv_kecil+",const SizedBox(width:6),\n"+bar,'Lv User di baris Hour')
s=ganti(s,"child:const Center(child:Text('10    55,00%',style:TextStyle(color:Colors.white,fontSize:11,fontWeight:FontWeight.bold))))),\nconst SizedBox(width:8),\nText('ID: ${widget.host.ownerId??''}',style:const TextStyle(color:Colors.white,fontSize:12,fontWeight:FontWeight.bold,shadows:[Shadow(color:Colors.black,blurRadius:4)])),",
"child:const Center(child:Text('10    55,00%',style:TextStyle(color:Colors.white,fontSize:11,fontWeight:FontWeight.bold))))),\nconst SizedBox(width:6),\nText('ID: ${widget.host.ownerId??''}',style:const TextStyle(color:Colors.white,fontSize:11,fontWeight:FontWeight.bold,shadows:[Shadow(color:Colors.black,blurRadius:4)])),",'ID host')
p.write_text(s);print('OK header room rapi')
