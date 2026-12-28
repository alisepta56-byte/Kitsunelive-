from pathlib import Path

p = Path('lib/main.dart')
s = p.read_text()

start = s.find('int berlianMerahKu=0;')
end = s.find('\nFuture<bool> izinFoto', start)
if start < 0 or end < 0:
    raise SystemExit('Blok TukarPage tidak ketemu')

baru = r'''
int berlianMerahKu=0;
class TukarPage extends StatefulWidget{const TukarPage({super.key});
@override State<TukarPage> createState()=>_TukarPageState();}
class _TukarPageState extends State<TukarPage>{
int saldoBerlian=0;int saldoKacang=0;bool proses=false;String? riwayat;
final input=TextEditingController();
String rp(int v)=>v.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'),(m)=>'${m[1]}.');
@override void initState(){super.initState();saldoKacang=berlianMerahKu;muatSaldo();}
@override void dispose(){input.dispose();super.dispose();}
Future<void> muatSaldo()async{
try{final r=await supa('GET','saldo?id=eq.$userIdKu&select=diamond,kacang');
if(mounted&&r is List&&r.isNotEmpty)setState((){
saldoBerlian=int.tryParse('${r[0]['diamond']}')??0;
saldoKacang=int.tryParse('${r[0]['kacang']}')??0;
berlianMerahKu=saldoKacang;kacangKu=saldoKacang;});}catch(_){}}
void pesan(String t)=>ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(t)));
void persen(int p){final j=saldoBerlian*p~/100;input.text='$j';setState((){});}
Future<void> tukar()async{
final jumlah=int.tryParse(input.text.replaceAll('.','').trim())??0;
if(jumlah<=0){pesan('Masukkan jumlah berlian dulu');return;}
if(jumlah>saldoBerlian){pesan('Saldo berlian tidak cukup');return;}
setState(()=>proses=true);
final r=await supa('POST','rpc/tukar_berlian_kacang',{'p_id':userIdKu,'p_jumlah':jumlah});
if(!mounted)return;setState(()=>proses=false);
if(r is List&&r.isNotEmpty){setState((){
saldoBerlian=int.tryParse('${r[0]['diamond']}')??saldoBerlian;
saldoKacang=int.tryParse('${r[0]['kacang']}')??saldoKacang;
berlianMerahKu=saldoKacang;kacangKu=saldoKacang;
riwayat='Tukar ${rp(jumlah)} Berlian jadi ${rp(jumlah)} Kacang';});
input.clear();pesan('Berhasil tukar ${rp(jumlah)} Berlian jadi ${rp(jumlah)} Kacang');
}else pesan('Tukar gagal, cek saldo berlian kamu');}
Widget chipPersen(int p)=>GestureDetector(onTap:()=>persen(p),child:Container(
padding:const EdgeInsets.symmetric(horizontal:10,vertical:4),
decoration:BoxDecoration(color:const Color(0xFFDCCFF5),borderRadius:BorderRadius.circular(6)),
child:Text('$p%',style:const TextStyle(color:Color(0xFF5E35B1),fontWeight:FontWeight.bold,fontSize:13))));
@override Widget build(BuildContext context)=>Scaffold(
backgroundColor:Colors.white,
appBar:AppBar(backgroundColor:Colors.white,foregroundColor:Colors.black,elevation:0,centerTitle:true,
title:const Text('Berlian ke Kacang',style:TextStyle(fontWeight:FontWeight.w900)),
actions:[IconButton(icon:const Icon(Icons.receipt_long_outlined),onPressed:()=>showDialog(context:context,builder:(c)=>AlertDialog(title:const Text('Riwayat Tukar'),content:Text(riwayat??'Belum ada penukaran di sesi ini.'),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('Tutup'))])))]),
body:Padding(padding:const EdgeInsets.all(16),child:Column(children:[
Stack(alignment:Alignment.center,children:[
Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
Expanded(child:Container(height:210,padding:const EdgeInsets.all(14),
decoration:BoxDecoration(color:const Color(0xFFEDE7F6),borderRadius:BorderRadius.circular(16)),
child:Column(children:[
const Icon(Icons.diamond,color:Color(0xFF8E24AA),size:54),
const SizedBox(height:6),
const Text('Berlian',style:TextStyle(color:Colors.black,fontSize:18,fontWeight:FontWeight.w900)),
Text('Saldo:${rp(saldoBerlian)}',style:const TextStyle(color:Colors.black87)),
const SizedBox(height:10),
TextField(controller:input,keyboardType:TextInputType.number,textAlign:TextAlign.center,
style:const TextStyle(color:Colors.black,fontWeight:FontWeight.bold),
decoration:InputDecoration(hintText:'0',filled:true,fillColor:Colors.white,
contentPadding:const EdgeInsets.symmetric(vertical:8),
border:OutlineInputBorder(borderRadius:BorderRadius.circular(8),borderSide:BorderSide(color:Colors.grey.shade300)),
enabledBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(8),borderSide:BorderSide(color:Colors.grey.shade300)))),
const SizedBox(height:8),
Row(mainAxisAlignment:MainAxisAlignment.center,children:[chipPersen(10),const SizedBox(width:6),chipPersen(50),const SizedBox(width:6),chipPersen(100)]),
]))),
const SizedBox(width:12),
Expanded(child:Container(height:210,padding:const EdgeInsets.all(14),
decoration:BoxDecoration(color:const Color(0xFFFFF3CD),borderRadius:BorderRadius.circular(16)),
child:Column(children:[
const SizedBox(height:10),
Transform.rotate(angle:-.6,child:Container(width:56,height:36,
decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFFFFCA28),Color(0xFFFF8F00)]),borderRadius:BorderRadius.circular(30)))),
const SizedBox(height:16),
const Text('Kacang',style:TextStyle(color:Colors.black,fontSize:18,fontWeight:FontWeight.w900)),
Text('Saldo:${rp(saldoKacang)}',style:const TextStyle(color:Colors.black87)),
]))),
]),
GestureDetector(onTap:()=>pesan('Penukaran hanya dari Berlian ke Kacang'),
child:Container(width:46,height:46,decoration:const BoxDecoration(color:Color(0xFF7B1FA2),shape:BoxShape.circle),
child:const Icon(Icons.swap_horiz,color:Colors.white,size:26))),
]),
const SizedBox(height:18),
const Text('1 Berlian = 1 Kacang, Kacang hanya untuk digunakan dalam game',
textAlign:TextAlign.center,style:TextStyle(color:Colors.grey,fontSize:15,height:1.4)),
const SizedBox(height:34),
SizedBox(width:double.infinity,height:56,child:ElevatedButton(
onPressed:proses?null:tukar,
style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFF7B1FA2),foregroundColor:Colors.white,
shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(28))),
child:Text(proses?'Memproses...':'Tukar',style:const TextStyle(fontSize:18,fontWeight:FontWeight.w900)))),
])));}
'''

s = s[:start] + baru.strip('\n') + s[end:]
s = s.replace('TUKAR BERLIAN MERAH', 'TUKAR BERLIAN KE KACANG', 1)
p.write_text(s)
print('OK halaman Berlian ke Kacang')
