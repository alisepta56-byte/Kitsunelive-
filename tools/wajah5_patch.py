import pathlib
p=pathlib.Path('lib/main.dart');s=p.read_text()
def rep(a,b):
    global s;assert s.count(a)==1,(a[:60],s.count(a));s=s.replace(a,b)
rep("body:FutureBuilder(future:supa('GET','chat_room?select=room,nama,pesan,created_at&order=created_at.desc&limit=50'),builder:(c,snap){if(!snap.hasData)return const Center(child:CircularProgressIndicator(color:Color(0xFFFF2E7E)));if(snap.data is! List||snap.data.isEmpty)return const Center(child:Text('Belum ada pesan.\\nMasuk room host dan sapa mereka 🦊',textAlign:TextAlign.center));final seen=<String>{};final rooms=[];final rowsPesan=snap.data.where((e)=>(e['pesan']?.toString()??'').startsWith('__KITLIVE_GIFT__:')==false).toList();",
"body:FutureBuilder(future:Future.wait([supa('GET','chat_room?select=room,nama,pesan,created_at&order=created_at.desc&limit=50'),supa('POST','rpc/ambil_pesan_sistem',{})]),builder:(c,snap){if(!snap.hasData)return const Center(child:CircularProgressIndicator(color:Color(0xFFFF2E7E)));final semua=snap.data as List;final chatRows=semua[0] is List?semua[0] as List:[];final sistemRows=semua[1] is List?semua[1] as List:[];if(chatRows.isEmpty&&sistemRows.isEmpty)return const Center(child:Text('Belum ada pesan.',textAlign:TextAlign.center));final seen=<String>{};final rooms=[];final rowsPesan=chatRows.where((e)=>(e['pesan']?.toString()??'').startsWith('__KITLIVE_GIFT__:')==false).toList();")
rep("return ListView(padding:const EdgeInsets.all(12),children:rooms.map((e)=>Card(",
"return ListView(padding:const EdgeInsets.all(12),children:[...sistemRows.map((e)=>Card(color:const Color(0xFFFFF3E0),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16)),child:ListTile(leading:const CircleAvatar(backgroundColor:Color(0xFFFF9800),child:Icon(Icons.campaign,color:Colors.white)),title:Text('${e['judul']}',style:const TextStyle(fontWeight:FontWeight.w900)),subtitle:Text('${e['isi']}')))),...rooms.map((e)=>Card(")
rep("maxLines:1,overflow:TextOverflow.ellipsis)))).toList());}));",
"maxLines:1,overflow:TextOverflow.ellipsis)))]);}));")
p.write_text(s);print('BAGIAN 5 OK')
