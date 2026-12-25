import pathlib
p=pathlib.Path('lib/main.dart');s=p.read_text()
def ganti(a,b):
    global s
    assert a in s, 'TIDAK KETEMU: '+a[:60]
    s=s.replace(a,b,1);print('OK',a[:50])
ganti('int tab=0;int metode=0;int pilih=0;',r"int tab=0;int metode=0;int pilih=0;final idCtrl=TextEditingController(text:'$userIdKu');")
ganti('itemCount:paket.length,',r"""itemCount:paket.length,""")
s=s.replace('GridView.builder(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),itemCount:paket.length,',
r"""Container(padding:const EdgeInsets.symmetric(horizontal:14,vertical:4),decoration:BoxDecoration(color:const Color(0xFF1D1038),borderRadius:BorderRadius.circular(14),border:Border.all(color:const Color(0xFFFFC24B))),child:TextField(controller:idCtrl,keyboardType:TextInputType.number,style:const TextStyle(color:Colors.white,fontSize:18,fontWeight:FontWeight.bold),decoration:const InputDecoration(border:InputBorder.none,labelText:'ID Akun Tujuan',labelStyle:TextStyle(color:Color(0xFFFFC24B)),hintText:'Masukkan ID akun',hintStyle:TextStyle(color:Colors.white38)))),const SizedBox(height:14),GridView.builder(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),itemCount:paket.length,""",1)
print('OK kolom ID')
ganti(r"return GestureDetector(onTap:()async{setSt(()=>pilih=i);final qrisKe=userIdKu%2==0?2:1;final nominal=harga*1000+userIdKu%1000;await supa('POST','topup_order',{'user_id':userIdKu,",
r"return GestureDetector(onTap:()async{setSt(()=>pilih=i);final idTujuan=int.tryParse(idCtrl.text.trim())??0;if(idTujuan<=0){showDialog(context:context,builder:(_)=>AlertDialog(backgroundColor:const Color(0xFF1D1038),content:const Text('ID akun belum diisi',style:TextStyle(color:Colors.white)),actions:[TextButton(onPressed:()=>Navigator.pop(context),child:const Text('Tutup'))]));return;}final cek=await supa('GET','saldo?id=eq.$idTujuan&select=id');if(cek is! List||cek.isEmpty){if(context.mounted)showDialog(context:context,builder:(_)=>AlertDialog(backgroundColor:const Color(0xFF1D1038),content:Text('ID $idTujuan tidak ditemukan, cek lagi ID-nya',style:const TextStyle(color:Colors.white)),actions:[TextButton(onPressed:()=>Navigator.pop(context),child:const Text('Tutup'))]));return;}final qrisKe=idTujuan%2==0?2:1;final kode=100+DateTime.now().millisecondsSinceEpoch%900;final nominal=harga*1000+kode;await supa('POST','topup_order',{'user_id':idTujuan,")
ganti(r"const Text('Nominal harus persis sampai angka terakhir, itu kode ID kamu. Diamond masuk setelah admin cocokkan mutasi. Bonus top up pertama +10% otomatis, 1x per akun.'",
r"Text('Nominal harus persis sampai angka terakhir, itu kode order kamu. Diamond masuk ke ID $idTujuan setelah admin cocokkan mutasi. Bonus top up pertama +10% otomatis, 1x per akun.'")
p.write_text(s);print('SELESAI')
