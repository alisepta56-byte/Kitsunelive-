import pathlib
p=pathlib.Path('lib/main.dart')
s=p.read_text()
fungsi="\nWidget halamanKirimPengumuman(){\n final judulC=TextEditingController();final isiC=TextEditingController();final idC=TextEditingController();bool proses=false;String pesan='';\n return StatefulBuilder(builder:(context,set)=>Scaffold(backgroundColor:const Color(0xFFFFF7FA),appBar:AppBar(backgroundColor:const Color(0xFFFFF7FA),elevation:0,iconTheme:const IconThemeData(color:Color(0xFF1A1A2E)),title:const Text('Kirim Pengumuman',style:TextStyle(color:Color(0xFF1A1A2E),fontWeight:FontWeight.w900))),\n body:ListView(padding:const EdgeInsets.all(16),children:[\n  const Text('Pengumuman masuk ke kotak Notifikasi Sistem di halaman Pesan. ID tujuan dikosongkan artinya kirim ke semua akun.',style:TextStyle(color:Colors.black54,height:1.4)),\n  const SizedBox(height:16),\n  TextField(controller:judulC,decoration:InputDecoration(labelText:'Judul',filled:true,fillColor:Colors.white,border:OutlineInputBorder(borderRadius:BorderRadius.circular(14)))),\n  const SizedBox(height:12),\n  TextField(controller:isiC,maxLines:5,decoration:InputDecoration(labelText:'Isi pengumuman',filled:true,fillColor:Colors.white,border:OutlineInputBorder(borderRadius:BorderRadius.circular(14)))),\n  const SizedBox(height:12),\n  TextField(controller:idC,keyboardType:TextInputType.number,decoration:InputDecoration(labelText:'ID tujuan (kosong = semua akun)',filled:true,fillColor:Colors.white,border:OutlineInputBorder(borderRadius:BorderRadius.circular(14)))),\n  const SizedBox(height:16),\n  ElevatedButton(style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFF7B1FA2),padding:const EdgeInsets.symmetric(vertical:16),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(14))),onPressed:proses?null:()async{\n   final judul=judulC.text.trim();final isi=isiC.text.trim();final id=int.tryParse(idC.text.trim());\n   if(judul.isEmpty||isi.isEmpty){set(()=>pesan='Judul dan isi wajib diisi');return;}\n   if(idC.text.trim().isNotEmpty&&id==null){set(()=>pesan='ID tujuan harus angka');return;}\n   set((){proses=true;pesan='';});\n   await supa('POST','rpc/admin_kirim_pengumuman',{'p_judul':judul,'p_isi':isi,'p_user':id});\n   set((){proses=false;pesan=id==null?'Pengumuman terkirim ke semua akun':'Pengumuman terkirim ke ID $id';});\n  },child:Text(proses?'Mengirim...':'Kirim Pengumuman',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold,fontSize:16))),\n  const SizedBox(height:14),\n  Text(pesan,style:const TextStyle(fontWeight:FontWeight.bold,color:Color(0xFF7B1FA2))),\n ])));\n}\n"
kartu="Card(color:Colors.white,child:ListTile(leading:const Icon(Icons.campaign,color:Color(0xFF7B1FA2)),title:const Text('Kirim Pengumuman'),subtitle:const Text('Masuk ke Notifikasi Sistem semua akun atau ID tertentu'),trailing:const Icon(Icons.chevron_right),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>halamanKirimPengumuman())))),\n"
if 'halamanKirimPengumuman' in s:
 print('sudah terpasang')
else:
 i=s.index('Widget panelAdminPage()')
 s=s[:i]+fungsi.strip()+'\n'+s[i:]
 i=s.index('Widget panelAdminPage()')
 j=s.index('Widget persetujuanAgencyPage()',i)
 seg=s[i:j]
 k=seg.rindex('],')
 seg=seg[:k]+kartu+seg[k:]
 s=s[:i]+seg+s[j:]
 p.write_text(s)
 print('pengumuman patch ok')
