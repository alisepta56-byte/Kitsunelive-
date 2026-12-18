import 'package:flutter/material.dart';
void main()=>runApp(const KitsuneApp());
class KitsuneApp extends StatelessWidget{
const KitsuneApp({super.key});
@override Widget build(BuildContext context)=>MaterialApp(
debugShowCheckedModeBanner:false,title:'Kitsune Live',
theme:ThemeData.dark().copyWith(scaffoldBackgroundColor:const Color(0xFF12081F),colorScheme:const ColorScheme.dark(primary:Color(0xFFFF7A18))),
home:const HomePage());}
class Host{final String name;final int viewers;final String title;const Host(this.name,this.viewers,this.title);}
class HomePage extends StatefulWidget{const HomePage({super.key});@override State<HomePage> createState()=>_HomePageState();}
class _HomePageState extends State<HomePage>{
int diamond=9600;
final hosts=const[Host('Mimi',1284,'Live santai, request lagu'),Host('Rara',842,'PK jam 8 malam'),Host('Sinta',517,'Ngobrol bareng yuk'),Host('Dewi',296,'First live, support ya')];
void topUp(){showModalBottomSheet(context:context,builder:(_)=>Padding(padding:const EdgeInsets.all(16),child:Column(mainAxisSize:MainAxisSize.min,children:[
const Text('TOP UP DIAMOND',style:TextStyle(fontSize:18,fontWeight:FontWeight.bold)),
ListTile(title:const Text('Rp10.000 = 9.600 💎'),trailing:ElevatedButton(onPressed:(){setState(()=>diamond+=9600);Navigator.pop(context);},child:const Text('Beli'))),
ListTile(title:const Text('Rp100.000 = 98.100 💎'),trailing:ElevatedButton(onPressed:(){setState(()=>diamond+=98100);Navigator.pop(context);},child:const Text('Beli'))),
const Text('Order asli WA: 082379846686')])));}
@override Widget build(BuildContext context)=>Scaffold(
appBar:AppBar(title:const Text('🦊 KITSUNE LIVE'),actions:[TextButton(onPressed:topUp,child:Text('💎 $diamond +',style:const TextStyle(color:Colors.white)))]),
body:GridView.builder(padding:const EdgeInsets.all(12),gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:2,childAspectRatio:0.75,crossAxisSpacing:12,mainAxisSpacing:12),itemCount:hosts.length,
itemBuilder:(_,i){final h=hosts[i];return InkWell(onTap:()async{final sisa=await Navigator.push<int>(context,MaterialPageRoute(builder:(_)=>LiveRoom(host:h,diamond:diamond)));if(sisa!=null)setState(()=>diamond=sisa);},
child:Container(decoration:BoxDecoration(color:const Color(0xFF2A1545),borderRadius:BorderRadius.circular(16)),padding:const EdgeInsets.all(12),
child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('🔴 LIVE',style:TextStyle(color:Colors.redAccent)),const Spacer(),
Text(h.name,style:const TextStyle(fontSize:20,fontWeight:FontWeight.bold)),Text(h.title),Text('👁 ${h.viewers} penonton')])));}),
floatingActionButton:FloatingActionButton.extended(onPressed:(){Navigator.push(context,MaterialPageRoute(builder:(_)=>const LiveRoom(host:Host('Kamu',0,'Live pertamaku'),diamond:0,isHost:true)));},label:const Text('GO LIVE'),icon:const Icon(Icons.videocam)));}
class LiveRoom extends StatefulWidget{final Host host;final int diamond;final bool isHost;const LiveRoom({super.key,required this.host,required this.diamond,this.isHost=false});@override State<LiveRoom> createState()=>_LiveRoomState();}
class _LiveRoomState extends State<LiveRoom>{
late int diamond=widget.diamond;int giftMasuk=0;
final chat=<String>['Halo kak!','Suaranya jelas','Gift meluncur 🔥'];
final input=TextEditingController();
void kirimGift(int harga,String nama){if(diamond<harga){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Diamond kurang, top up dulu ya')));return;}
setState((){diamond-=harga;giftMasuk+=harga;chat.add('Kamu kirim $nama ($harga 💎)');});}
@override Widget build(BuildContext context)=>Scaffold(
appBar:AppBar(title:Text('${widget.host.name} • 👁 ${widget.host.viewers}'),leading:IconButton(icon:const Icon(Icons.arrow_back),onPressed:()=>Navigator.pop(context,diamond))),
body:Column(children:[
Container(height:320,width:double.infinity,color:Colors.black,child:Center(child:Text(widget.isHost?'📷 Kamera kamu di sini\n(nanti sambung Agora)':'📺 Video ${widget.host.name} di sini\n(nanti sambung Agora)',textAlign:TextAlign.center))),
Padding(padding:const EdgeInsets.all(8),child:Text('💎 Saldo kamu: $diamond | 🎁 Gift masuk: $giftMasuk')),
Expanded(child:ListView.builder(itemCount:chat.length,itemBuilder:(_,i)=>ListTile(dense:true,title:Text(chat[i])))),
if(!widget.isHost)Row(mainAxisAlignment:MainAxisAlignment.spaceEvenly,children:[
ElevatedButton(onPressed:()=>kirimGift(100,'🌹 Mawar'),child:const Text('🌹 100')),
ElevatedButton(onPressed:()=>kirimGift(1000,'🚗 Mobil'),child:const Text('🚗 1.000')),
ElevatedButton(onPressed:()=>kirimGift(9600,'🦊 Kitsune'),child:const Text('🦊 9.600'))]),
Padding(padding:const EdgeInsets.all(8),child:Row(children:[
Expanded(child:TextField(controller:input,decoration:const InputDecoration(hintText:'Tulis chat...'))),
IconButton(icon:const Icon(Icons.send),onPressed:(){if(input.text.trim().isEmpty)return;setState(()=>chat.add('Kamu: ${input.text.trim()}'));input.clear();})]))])));}