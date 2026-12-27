import pathlib
p=pathlib.Path('lib/main.dart');s=p.read_text()
if 'gabungAgencyPage' in s:print('sudah ada');raise SystemExit
W=r'''
Widget gabungAgencyPage(){
 final kode=TextEditingController();String pesan='';bool proses=false;Map? agencySaya;bool cek=false;
 return StatefulBuilder(builder:(context,set){
  if(!cek){cek=true;supa('GET','agency_host?host_id=eq.$userIdKu&select=*,agency(nama,user_id)&limit=1').then((r){if(r is List&&r.isNotEmpty&&context.mounted)set(()=>agencySaya=r.first as Map);});}
  return Scaffold(backgroundColor:const Color(0xFF12071F),appBar:AppBar(backgroundColor:const Color(0xFF12071F),elevation:0,iconTheme:const IconThemeData(color:Colors.white),title:const Text('My Agent',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w900)),centerTitle:true),
  body:ListView(padding:const EdgeInsets.all(20),children:[
   const Text('Gabung Agency',style:TextStyle(color:Colors.white,fontSize:20,fontWeight:FontWeight.w900)),
   const SizedBox(height:8),
   const Text('Minta kode ID akun agency ke agency kamu, lalu masukkan di bawah ini. Setelah gabung, agency dapat komisi dari poin kamu dan bisa bantu kamu live.',style:TextStyle(color:Colors.white60)),
   const SizedBox(height:24),
   if(agencySaya!=null)Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:const Color(0xFF1E0B33),borderRadius:BorderRadius.circular(16),border:Border.all(color:const Color(0xFFFF2E7E))),child:Text('Kamu sudah gabung agency: ${(agencySaya!['agency'] as Map?)?['nama']??''}\nKode ID agency: ${(agencySaya!['agency'] as Map?)?['user_id']??''}',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold)))
   else ...[
    TextField(controller:kode,keyboardType:TextInputType.number,style:const TextStyle(color:Colors.white),decoration:InputDecoration(labelText:'Kode ID Agency',labelStyle:const TextStyle(color:Colors.white60),hintText:'Contoh: 6666',hintStyle:const TextStyle(color:Colors.white30),filled:true,fillColor:const Color(0xFF1E0B33),border:OutlineInputBorder(borderRadius:BorderRadius.circular(14)))),
    const SizedBox(height:16),
    ElevatedButton(onPressed:proses?null:()async{
     final k=int.tryParse(kode.text.trim());
     if(k==null){set(()=>pesan='Kode ID harus angka.');return;}
     if(k==userIdKu){set(()=>pesan='Tidak bisa gabung agency sendiri.');return;}
     set((){proses=true;pesan='Mencari agency...';});
     final r=await supa('GET','agency?user_id=eq.$k&status=eq.aktif&select=*&limit=1');
     if(r is! List||r.isEmpty){if(context.mounted)set((){proses=false;pesan='Agency dengan kode $k tidak ditemukan atau belum aktif.';});return;}
     final ag=r.first as Map;
     final ins=await supa('POST','agency_host',{'agency_id':ag['id'],'host_id':userIdKu,'jenis':'host'});
     if(context.mounted)set((){proses=false;agencySaya={'agency':ag};pesan='Berhasil gabung agency ${ag['nama']}';});
    },style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFFFF2E7E),padding:const EdgeInsets.symmetric(vertical:16),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(14))),child:Text(proses?'Memproses...':'Gabung Agency',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900))),
   ],
   if(pesan.isNotEmpty)Padding(padding:const EdgeInsets.only(top:16),child:Text(pesan,textAlign:TextAlign.center,style:const TextStyle(color:Color(0xFFFF7A18),fontWeight:FontWeight.bold))),
   const SizedBox(height:28),
   Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:const Color(0xFF1E0B33),borderRadius:BorderRadius.circular(16)),child:Text('Punya agency sendiri? Kode ID agency kamu adalah ID akun kamu: $userIdKu\nKasih kode itu ke host yang mau gabung, mereka masukin di menu My Agent ini.',style:const TextStyle(color:Colors.white70))),
  ]));
 });
}
'''
s=s.replace("Widget menuAgency()=>Column(children:[",W+"\nWidget menuAgency()=>Column(children:[",1)
tile="""ListTile(leading:const Icon(Icons.key,color:Color(0xFFFF7A18)),title:const Text('Gabung Agency'),subtitle:const Text('Host masukin kode ID agency di sini'),trailing:const Icon(Icons.chevron_right),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>gabungAgencyPage()))),
"""
s=s.replace("Widget menuAgency()=>Column(children:[\n","Widget menuAgency()=>Column(children:[\n"+tile,1)
p.write_text(s);print('gabung agency terpasang')
