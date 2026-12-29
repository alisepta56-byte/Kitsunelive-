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

# 1) kartu menu Set Jackpot di panel admin
lama_menu = "Card(color:Colors.white,child:ListTile(leading:const Icon(Icons.campaign,color:Color(0xFF7B1FA2)),title:const Text('Kirim Pengumuman'),subtitle:const Text('Masuk ke Notifikasi Sistem semua akun atau ID tertentu'),trailing:const Icon(Icons.chevron_right),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>halamanKirimPengumuman())))),"
baru_menu = lama_menu + "\nCard(color:Colors.white,child:ListTile(leading:const Icon(Icons.emoji_events,color:Color(0xFFFFB300)),title:const Text('Set Jackpot'),subtitle:const Text('Kasih jackpot ke ID user tertentu'),trailing:const Icon(Icons.chevron_right),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>setJackpotPage())))),"
ganti(lama_menu, baru_menu, "menu Set Jackpot")

# 2) halaman set jackpot
halaman = '''
Widget setJackpotPage(){
  final idCtrl=TextEditingController();
  final nominalCtrl=TextEditingController();
  String pesan='';
  bool sibuk=false;
  return StatefulBuilder(builder:(context,set)=>Scaffold(
    backgroundColor:const Color(0xFFFFF7FA),
    appBar:AppBar(backgroundColor:const Color(0xFFFFF7FA),elevation:0,iconTheme:const IconThemeData(color:Color(0xFF1A1A2E)),title:const Text('Set Jackpot',style:TextStyle(color:Color(0xFF1A1A2E),fontWeight:FontWeight.w900))),
    body:ListView(padding:const EdgeInsets.all(16),children:[
      const Text('Jackpot cair pas user itu kirim Lucky berikutnya, sebesar nominal yang diset. Nominal 1.000 sampai 5.000.000.',style:TextStyle(color:Colors.grey)),
      const SizedBox(height:16),
      TextField(controller:idCtrl,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'ID User',border:OutlineInputBorder(),filled:true,fillColor:Colors.white)),
      const SizedBox(height:12),
      TextField(controller:nominalCtrl,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Nominal Jackpot',hintText:'Contoh 50000',border:OutlineInputBorder(),filled:true,fillColor:Colors.white)),
      const SizedBox(height:16),
      ElevatedButton(style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFFFFB300),padding:const EdgeInsets.symmetric(vertical:14)),onPressed:sibuk?null:()async{
        final id=int.tryParse(idCtrl.text.trim());
        final nominal=int.tryParse(nominalCtrl.text.trim());
        if(id==null||nominal==null){set(()=>pesan='ID sama nominal harus angka');return;}
        set((){sibuk=true;pesan='';});
        final r=await supa('POST','rpc/set_jackpot_panel',{'p_user':id,'p_nominal':nominal});
        set((){sibuk=false;pesan=r==null?'Gagal, cek ID sama nominalnya':r.toString();});
      },child:Text(sibuk?'Mengirim...':'Set Jackpot',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:16))),
      const SizedBox(height:10),
      OutlinedButton(style:OutlinedButton.styleFrom(padding:const EdgeInsets.symmetric(vertical:14)),onPressed:sibuk?null:()async{
        final id=int.tryParse(idCtrl.text.trim());
        if(id==null){set(()=>pesan='ID harus angka');return;}
        set((){sibuk=true;pesan='';});
        final r=await supa('POST','rpc/set_jackpot_panel',{'p_user':id,'p_nominal':0});
        set((){sibuk=false;pesan=r==null?'Gagal membatalkan':r.toString();});
      },child:const Text('Batalkan Jackpot ID Ini',style:TextStyle(fontWeight:FontWeight.bold))),
      if(pesan.isNotEmpty)Padding(padding:const EdgeInsets.only(top:16),child:Text(pesan,style:const TextStyle(fontWeight:FontWeight.bold,fontSize:15))),
    ]),
  ));
}

'''
ganti("Widget persetujuanAgencyPage(){", halaman + "Widget persetujuanAgencyPage(){", "halaman set jackpot")

p.write_text(s)
print('selesai')
