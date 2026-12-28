import pathlib, re
p = pathlib.Path('lib/main.dart'); s = p.read_text()
assert 'Informasi pemesanan' not in s, 'sudah dipatch'

baru = r'''
Widget halamanTopUp(){
int tab=0;int metode=0;int pilih=0;int? nominalOrder;int qrisKeOrder=1;int jmlOrder=0;bool proses=false;
final idCtrl=TextEditingController(text:'$userIdKu');
final metodes=['QRIS','DANA'];
final paket=[[10000,5],[20500,10],[42000,20],[110000,50],[230000,100]];
String fmt(int n){final t='$n';final b=StringBuffer();for(int i=0;i<t.length;i++){if(i>0&&(t.length-i)%3==0)b.write('.');b.write(t[i]);}return b.toString();}
return StatefulBuilder(builder:(context,setSt)=>Scaffold(backgroundColor:const Color(0xFFF4F4F6),body:SafeArea(child:ListView(padding:const EdgeInsets.fromLTRB(14,8,14,24),children:[
Row(children:[
GestureDetector(onTap:()=>Navigator.pop(context),child:const Icon(Icons.arrow_back_ios_new,color:Color(0xFF222222),size:22)),
const Expanded(child:Text('Isi Ulang',textAlign:TextAlign.center,style:TextStyle(color:Color(0xFF222222),fontSize:21,fontWeight:FontWeight.bold))),
const Icon(Icons.swap_horiz,color:Color(0xFF222222),size:24),
]),
const SizedBox(height:14),
Container(padding:const EdgeInsets.fromLTRB(16,14,16,14),decoration:BoxDecoration(borderRadius:BorderRadius.circular(16),gradient:const LinearGradient(colors:[Color(0xFFF59E0B),Color(0xFFD97706)])),child:Row(children:[
Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
const Text('Saldo Diamond',style:TextStyle(color:Colors.white70,fontSize:14)),
Text(fmt(diamond),style:const TextStyle(color:Colors.white,fontSize:30,fontWeight:FontWeight.bold)),
const Text('Untuk isi ulang melalui QRIS dan DANA.',style:TextStyle(color:Colors.white70,fontSize:12)),
])),
Container(padding:const EdgeInsets.symmetric(horizontal:18,vertical:8),decoration:BoxDecoration(color:const Color(0xFFFFF3D6),borderRadius:BorderRadius.circular(20)),child:const Text('Details',style:TextStyle(color:Color(0xFF9A3412),fontWeight:FontWeight.bold))),
])),
const SizedBox(height:18),
Row(children:[
for(int i=0;i<2;i++)Expanded(child:GestureDetector(onTap:()=>setSt(()=>tab=i),child:Column(children:[
Text(i==0?'Promo':'C2C',textAlign:TextAlign.center,style:TextStyle(color:tab==i?const Color(0xFF222222):const Color(0xFF9CA3AF),fontSize:19,fontWeight:FontWeight.bold)),
const SizedBox(height:6),
Container(width:26,height:3,decoration:BoxDecoration(color:tab==i?const Color(0xFF222222):Colors.transparent,borderRadius:BorderRadius.circular(2))),
]))),
]),
const SizedBox(height:16),
if(tab==1)GestureDetector(onTap:()=>showDialog(context:context,builder:(_)=>AlertDialog(title:const Text('Agent Reseller'),content:const Text('Beli diamond lewat Agent Reseller resmi Kitsune Live. Daftar jadi Agent Reseller lewat WA: 082379846686'),actions:[TextButton(onPressed:()=>Navigator.pop(context),child:const Text('Tutup'))])),child:ClipRRect(borderRadius:BorderRadius.circular(14),child:Image.asset('assets/images/banner_agent.webp',width:double.infinity,fit:BoxFit.cover))),
if(tab==1)const SizedBox(height:14),
Row(children:[
for(int i=0;i<2;i++)Expanded(child:GestureDetector(onTap:()=>setSt(()=>metode=i),child:Container(margin:EdgeInsets.only(right:i==0?10:0),padding:const EdgeInsets.symmetric(horizontal:16,vertical:14),decoration:BoxDecoration(color:metode==i?const Color(0xFFEDE9FE):Colors.white,borderRadius:BorderRadius.circular(26),border:Border.all(color:metode==i?const Color(0xFF7C3AED):const Color(0xFFE5E7EB),width:metode==i?1.6:1)),child:Row(children:[
Expanded(child:Text(metodes[i],style:const TextStyle(color:Color(0xFF222222),fontSize:17,fontWeight:FontWeight.bold))),
Text(i==0?'QRIS':'DANA',style:TextStyle(color:i==0?const Color(0xFFB91C1C):const Color(0xFF0284C7),fontSize:11,fontWeight:FontWeight.w900)),
])))),
]),
const SizedBox(height:14),
Container(padding:const EdgeInsets.symmetric(horizontal:14,vertical:4),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(14),border:Border.all(color:const Color(0xFFE5E7EB))),child:TextField(controller:idCtrl,keyboardType:TextInputType.number,style:const TextStyle(color:Color(0xFF222222),fontSize:18,fontWeight:FontWeight.bold),decoration:const InputDecoration(border:InputBorder.none,labelText:'ID Akun Tujuan',labelStyle:TextStyle(color:Color(0xFF6B7280)),hintText:'Masukkan ID akun'))),
const SizedBox(height:14),
GridView.builder(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),itemCount:paket.length,gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:3,mainAxisExtent:150,crossAxisSpacing:10,mainAxisSpacing:10),itemBuilder:(_,i){
final jml=paket[i][0];final harga=paket[i][1];
return GestureDetector(onTap:()=>setSt(()=>pilih=i),child:Container(padding:const EdgeInsets.all(8),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(14),border:Border.all(color:pilih==i?const Color(0xFF7C3AED):const Color(0xFFE5E7EB),width:pilih==i?1.8:1)),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
ClipRRect(borderRadius:BorderRadius.circular(10),child:Image.asset('assets/images/berlian${i+1}.png',width:64,height:46,fit:BoxFit.cover)),
const SizedBox(height:6),
FittedBox(child:Text(fmt(jml),style:const TextStyle(color:Color(0xFF222222),fontSize:17,fontWeight:FontWeight.bold))),
const Text('Diamond',style:TextStyle(color:Color(0xFF9CA3AF),fontSize:12)),
const SizedBox(height:6),
Container(padding:const EdgeInsets.symmetric(horizontal:14,vertical:5),decoration:BoxDecoration(color:const Color(0xFFEDE9FE),borderRadius:BorderRadius.circular(16)),child:Text('Rp ${harga}K',style:const TextStyle(color:Color(0xFF6D28D9),fontWeight:FontWeight.bold))),
])));
}),
const SizedBox(height:16),
const Text('Informasi pemesanan',style:TextStyle(color:Color(0xFF1E3A5F),fontSize:17,fontWeight:FontWeight.bold)),
const SizedBox(height:8),
Container(padding:const EdgeInsets.all(14),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(14)),child:Column(children:[
Row(children:[const Expanded(child:Text('Paket',style:TextStyle(color:Color(0xFF6B7280)))),Text('${fmt(paket[pilih][0])} Diamond',style:const TextStyle(fontWeight:FontWeight.bold))]),
const SizedBox(height:8),
Row(children:[const Expanded(child:Text('Metode',style:TextStyle(color:Color(0xFF6B7280)))),Text(metodes[metode],style:const TextStyle(fontWeight:FontWeight.bold))]),
const SizedBox(height:8),
Row(children:[const Expanded(child:Text('Harga',style:TextStyle(color:Color(0xFF6B7280)))),Text('Rp${fmt(paket[pilih][1]*1000)}',style:const TextStyle(fontWeight:FontWeight.bold))]),
const SizedBox(height:8),
const Text('BONUS TOP UP PERTAMA +10%, otomatis masuk, hanya 1x per akun. Jangan bayar ganda.',style:TextStyle(color:Color(0xFFB45309),fontSize:12)),
])),
const SizedBox(height:14),
GestureDetector(onTap:proses?null:()async{
final idTujuan=int.tryParse(idCtrl.text.trim())??0;
if(idTujuan<=0){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('ID akun belum diisi')));return;}
setSt(()=>proses=true);
final cek=await supa('POST','rpc/cek_id_ada',{'p_id':idTujuan});
if(cek!=true){setSt(()=>proses=false);if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('ID $idTujuan tidak ditemukan, cek lagi ID-nya')));return;}
final jml=paket[pilih][0];final harga=paket[pilih][1];
final qrisKe=idTujuan%2==0?2:1;final kode=100+DateTime.now().millisecondsSinceEpoch%900;final nominal=harga*1000+kode;
await supa('POST','topup_order',{'user_id':idTujuan,'diamond':jml,'harga':harga*1000,'nominal':nominal,'qris_ke':qrisKe,'metode':metodes[metode]});
setSt((){proses=false;nominalOrder=nominal;qrisKeOrder=qrisKe;jmlOrder=jml;});
},child:Container(padding:const EdgeInsets.symmetric(vertical:15),alignment:Alignment.center,decoration:BoxDecoration(borderRadius:BorderRadius.circular(26),gradient:const LinearGradient(colors:[Color(0xFF7C3AED),Color(0xFF9D4DFF)])),child:Text(proses?'Memproses...':'Bayar Sekarang',style:const TextStyle(color:Colors.white,fontSize:17,fontWeight:FontWeight.bold)))),
if(nominalOrder!=null)const SizedBox(height:16),
if(nominalOrder!=null)Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(16)),child:Column(children:[
Align(alignment:Alignment.centerLeft,child:Text(metode==0?'Pembayaran menggunakan QRIS':'Pembayaran menggunakan DANA',style:const TextStyle(color:Color(0xFF1E3A5F),fontSize:18,fontWeight:FontWeight.bold))),
const SizedBox(height:6),
const Align(alignment:Alignment.centerLeft,child:Text('QR Code Standar Pembayaran Nasional',style:TextStyle(color:Color(0xFF6B7280),fontSize:12))),
const SizedBox(height:12),
Image.asset('assets/images/qris$qrisKeOrder.png',width:260,errorBuilder:(_,__,___)=>const Text('QRIS belum dipasang')),
const SizedBox(height:12),
Text('Scan QRIS di atas, bayar persis Rp${fmt(nominalOrder!)}',textAlign:TextAlign.center,style:const TextStyle(color:Color(0xFFB45309),fontSize:19,fontWeight:FontWeight.bold)),
const SizedBox(height:8),
Text('Nominal harus persis sampai angka terakhir, itu kode order kamu. ${fmt(jmlOrder)} Diamond masuk ke ID ${idCtrl.text.trim()} setelah admin cocokkan mutasi.',textAlign:TextAlign.center,style:const TextStyle(color:Color(0xFF6B7280))),
])),
]))));
}
'''

s, n = re.subn(r'\nWidget halamanTopUp\(\)\{.*?\n\}\nFuture<void> bukaRoom', baru + '\nFuture<void> bukaRoom', s, count=1, flags=re.S)
assert n == 1, 'halamanTopUp tidak ketemu'
p.write_text(s)
print('topup qris oke')
