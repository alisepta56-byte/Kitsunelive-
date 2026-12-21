import 'login_page.dart';
import 'pulau_seru.dart';
import 'dart:ui' as ui;
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' hide Column,Offset, InkWell;
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:agora_rtc_engine/agora_rtc_engine.dart' hide Column,Offset, InkWell;
import 'package:permission_handler/permission_handler.dart' hide Column,Offset, InkWell;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart' hide Column,Offset, InkWell;
import 'fitur_panel.dart';
const agoraAppId='bc0cc1f5c7a9486894f7b100416d5c8f';
int luckyWin=0;
final musikSlot=AudioPlayer();
Future<void> mulaiMusik()async{try{await musikSlot.stop();await musikSlot.setReleaseMode(ReleaseMode.loop);await musikSlot.setVolume(0.6);await musikSlot.play(AssetSource('musik_slot.wav'));}catch(_){}}
Future<void> mulaiMusikJungle()async{try{await jungleMusik.stop();await jungleMusik.setReleaseMode(ReleaseMode.loop);await jungleMusik.setVolume(0.6);await jungleMusik.play(AssetSource('jungle.wav'));}catch(_){}}
void stopMusik(){try{musikSlot.stop();}catch(_){}}
final jungleMusik=AudioPlayer();
void cring(){try{AudioPlayer().play(AssetSource('cring.wav'));}catch(_){}}
Future<void> bunyiSlot(double rate,double vol)async{try{final p=AudioPlayer();await p.setVolume(vol);await p.setPlaybackRate(rate);await p.play(AssetSource('cring.wav'));p.onPlayerComplete.listen((_)=>p.dispose());}catch(_){}}
Future<void> suaraMenang(int menang,int taruhan)async{
if(menang<=0)return;
if(menang>=taruhan*50){for(int i=0;i<8;i++){bunyiSlot(0.8+i*0.15,1);await Future.delayed(const Duration(milliseconds:180));}}
else if(menang>=taruhan*25){for(int i=0;i<6;i++){bunyiSlot(0.9+i*0.15,1);await Future.delayed(const Duration(milliseconds:200));}}
else if(menang>=taruhan*10){for(int i=0;i<4;i++){bunyiSlot(1+i*0.2,0.95);await Future.delayed(const Duration(milliseconds:220));}}
else{bunyiSlot(1.2,0.9);await Future.delayed(const Duration(milliseconds:250));bunyiSlot(1.5,0.9);}}
Future<void> suaraKolomBerhenti(int jumlahKolom,bool turbo,bool antisipasi)async{
for(int i=0;i<jumlahKolom;i++){
await Future.delayed(Duration(milliseconds:i==0?(turbo?650:1250):(turbo?150:240)));
bunyiSlot(0.7+i*0.18,0.65);}
if(antisipasi){for(int i=0;i<5;i++){await Future.delayed(const Duration(milliseconds:240));bunyiSlot(0.55+i*0.22,0.8);}}}

const agoraChannel='Kitsune-channel';
int userIdKu=0;
int levelKu=42;
int expKu=0;
int kacangKu=1000;
Map? agencyKu;
bool sayaAdmin=false;
int kacangHariIniKu=0;
bool hpRoot=false;
bool hpEmulator=false;
const versiApp=136;
const supaUrl='https://dxgccarbzmnrldtkpyoe.supabase.co';
const supaKey='sb_publishable_zPidsMExl837ql8wuf3GVQ_ro21R_iQ';
String? liveIdAktif;int hbCountKu=0;
Future<dynamic> supa(String method,String path,[Object? body])async{
try{
final c=HttpClient();
final r=await c.openUrl(method,Uri.parse('$supaUrl/rest/v1/$path'));
r.headers.set('apikey',supaKey);
r.headers.set('Authorization','Bearer $supaKey');
r.headers.set('Content-Type','application/json');
r.headers.set('Prefer','return=representation');
if(body!=null)r.write(jsonEncode(body));
final resp=await r.close();
final txt=await resp.transform(utf8.decoder).join();
c.close();
return txt.isEmpty?null:jsonDecode(txt);
}catch(_){return null;}
}

final namaProfil=ValueNotifier<String>('KITSUNE');final fotoProfil=ValueNotifier<String>('');
String bioProfil='Halo, aku suka live!';


const vipHarga=[10000,50000,150000,400000,1000000,2500000,6000000,15000000,35000000,80000000];
int vipLevel(){int v=0;for(final h in vipHarga){if(expKu>=h)v++;}return v;}
String vipFmt(int n)=>n>=1000000?'${(n/1000000).toStringAsFixed(n%1000000==0?0:1)} jt':n>=1000?'${n~/1000} rb':'$n';
class VipBanner extends StatefulWidget{const VipBanner({super.key});@override State<VipBanner> createState()=>_VipBannerState();}
class _VipBannerState extends State<VipBanner> with SingleTickerProviderStateMixin{
late final AnimationController c=AnimationController(vsync:this,duration:const Duration(milliseconds:900))..repeat(reverse:true);
@override void dispose(){c.dispose();super.dispose();}
@override Widget build(BuildContext context){final v=vipLevel();final sisa=v>=10?0:vipHarga[v]-expKu;
return AnimatedBuilder(animation:c,builder:(_,__)=>Transform.scale(scale:1+c.value*.015,child:InkWell(onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const VipPage())),
child:Container(padding:const EdgeInsets.all(14),decoration:BoxDecoration(borderRadius:BorderRadius.circular(18),
gradient:LinearGradient(colors:[Color.lerp(const Color(0xFF3B0764),const Color(0xFF7C3AED),c.value)!,const Color(0xFFB45309)]),
boxShadow:[BoxShadow(color:Colors.amber.withOpacity(.35+c.value*.4),blurRadius:12+c.value*14)]),
child:Row(children:[const Text('👑',style:TextStyle(fontSize:30)),const SizedBox(width:10),
Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
Text(v==0?'SUPER VIP':'SUPER VIP $v',style:const TextStyle(color:Color(0xFFFFD700),fontSize:20,fontWeight:FontWeight.w900)),
Text(v>=10?'Level tertinggi, sultan beneran':'${vipFmt(sisa)} lagi untuk upgrade ke VIP ${v+1}',style:const TextStyle(color:Colors.white,fontSize:12)),
const SizedBox(height:6),ClipRRect(borderRadius:BorderRadius.circular(99),child:LinearProgressIndicator(value:v>=10?1:(expKu/vipHarga[v]).clamp(0,1),minHeight:7,backgroundColor:Colors.black38,color:const Color(0xFFFFD700)))])),
const SizedBox(width:8),Container(padding:const EdgeInsets.symmetric(horizontal:12,vertical:8),decoration:BoxDecoration(color:const Color(0xFFFFD700),borderRadius:BorderRadius.circular(99)),
child:const Text('Dapat VIP',style:TextStyle(color:Colors.black,fontWeight:FontWeight.w900)))])))));}}
class VipPage extends StatelessWidget{const VipPage({super.key});
@override Widget build(BuildContext context){final v=vipLevel();
const untung=['Badge VIP di nama + chat','Bingkai profil emas','Efek masuk room rubah emas','Warna chat emas','Gift khusus VIP','Nama di atas daftar penonton','Bonus time lucky sampai +20%','Diskon gift sampai 10%','Anti kick di VIP 8 ke atas'];
return Scaffold(backgroundColor:const Color(0xFF160A2E),appBar:AppBar(backgroundColor:Colors.transparent,title:const Text('👑 VIP')),
body:ListView(padding:const EdgeInsets.all(16),children:[const VipBanner(),const SizedBox(height:18),
const Text('Level VIP 1 - 10',style:TextStyle(fontSize:18,fontWeight:FontWeight.w900,color:Colors.white)),const SizedBox(height:10),
SingleChildScrollView(scrollDirection:Axis.horizontal,child:Row(children:[for(int i=1;i<=10;i++)
Container(margin:const EdgeInsets.only(right:8),padding:const EdgeInsets.all(12),decoration:BoxDecoration(borderRadius:BorderRadius.circular(16),
color:i<=v?const Color(0xFFFFD700):const Color(0xFF2A1B4A),border:Border.all(color:i==v?Colors.white:Colors.amber,width:i==v?3:1)),
child:Column(children:[Text(i==10?'👑':'🛡️',style:const TextStyle(fontSize:24)),
Text('VIP $i',style:TextStyle(fontWeight:FontWeight.w900,color:i<=v?Colors.black:Colors.white)),
Text(vipFmt(vipHarga[i-1]),style:TextStyle(fontSize:11,color:i<=v?Colors.black54:Colors.white54)),
Text(i<=v?'Aktif':'🔒',style:const TextStyle(fontSize:11))]))])),
const SizedBox(height:20),const Text('Keuntungan VIP',style:TextStyle(fontSize:18,fontWeight:FontWeight.w900,color:Colors.white)),
for(final u in untung)ListTile(leading:const Text('✨'),title:Text(u,style:const TextStyle(color:Colors.white))),
const SizedBox(height:12),Container(padding:const EdgeInsets.all(14),decoration:BoxDecoration(color:const Color(0xFF2A1B4A),borderRadius:BorderRadius.circular(16)),
child:Text('VIP 1 biasa aja: badge perunggu, chat kuning, bonus time +0%, masih bisa di-kick.\n\nVIP 10 sultan beneran: badge hitam emas mahkota, rubah emas full layar, chat emas, nomor 1 di penonton, bonus time +20%, diskon gift 10%, anti kick.',
style:const TextStyle(color:Colors.white,height:1.4)))]));}}



double slotPeluang=30;int slotMaxWin=1000000;
bool slotNyala=true;bool slotTurboBoleh=true;bool slotAutoBoleh=true;
class SlotPanel extends StatefulWidget{const SlotPanel({super.key});
@override State<SlotPanel> createState()=>_SlotPanelState();}
class _SlotPanelState extends State<SlotPanel>{
@override Widget build(BuildContext context)=>Scaffold(
backgroundColor:const Color(0xFF450A0A),
appBar:AppBar(backgroundColor:Colors.transparent,title:const Text('Panel Slot Tiger')),
body:ListView(padding:const EdgeInsets.all(16),children:[
SwitchListTile(value:slotNyala,onChanged:(v){setState(()=>slotNyala=v);simpanPanelServer();},
title:const Text('Game nyala',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w900))),
Text('Peluang menang: ${slotPeluang.round()}%',
style:const TextStyle(color:Color(0xFFFFD700),fontSize:18,fontWeight:FontWeight.w900)),
Slider(value:slotPeluang,min:0,max:100,divisions:20,
onChanged:(v){setState(()=>slotPeluang=v);simpanPanelServer();}),
Text('Max WIN: $slotMaxWin',
style:const TextStyle(color:Color(0xFFFFD700),fontSize:18,fontWeight:FontWeight.w900)),
Wrap(spacing:8,children:[for(final m in [10000,100000,1000000,10000000])
ChoiceChip(label:Text('$m'),selected:slotMaxWin==m,
onSelected:(_){setState(()=>slotMaxWin=m);simpanPanelServer();})]),
SwitchListTile(value:slotTurboBoleh,onChanged:(v){setState(()=>slotTurboBoleh=v);simpanPanelServer();},
title:const Text('Pemain boleh TURBO',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w900))),
SwitchListTile(value:slotAutoBoleh,onChanged:(v){setState(()=>slotAutoBoleh=v);simpanPanelServer();},
title:const Text('Pemain boleh AUTO',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w900))),
]));}


Future<void> muatPanelServer()async{try{
final r=await Supabase.instance.client.from('game_panel').select().eq('id',1).single();
slotPeluang=(r['peluang_tiger'] as num).toDouble();
slotMaxWin=(r['max_win'] as num).toInt();
slotNyala=r['tiger_on']==true;
slotTurboBoleh=r['turbo_on']==true;
slotAutoBoleh=r['auto_on']==true;
final u=Supabase.instance.client.auth.currentUser;
if(u!=null){final sd=await Supabase.instance.client.from('saldo_game').select('merah').eq('user_id',u.id).maybeSingle();
if(sd!=null)berlianMerahKu=(sd['merah'] as num).toInt();}
}catch(_){}}
Future<void> simpanPanelServer()async{try{
await Supabase.instance.client.rpc('ubah_panel',params:{
'p_tiger':slotPeluang.round(),'p_jungle':slotPeluang.round(),
'p_max':slotMaxWin,'p_tiger_on':slotNyala,'p_jungle_on':slotNyala});
}catch(_){}}
Widget simbolGambar(String h,double uk){
const m={'macan':'macan','t7':'t7','ampau':'ampau','ceri':'ceri','lonceng':'lonceng','koin':'koin','berlian':'berlian_merah','10':'s10','J':'sJ','Q':'sQ','K':'sK','A':'sA','singa':'singa','gorila':'gorila','buaya':'buaya','badak':'badak','gajah':'gajah','WILD':'wild'};
return Image.asset('assets/${m[h]??h}.webp',width:uk,height:uk,fit:BoxFit.cover,
errorBuilder:(_,__,___)=>Text(h,style:TextStyle(fontSize:uk*0.4,color:Colors.white,fontWeight:FontWeight.w900)));}

// ===== REEL ASLI: strip panjang digeser, ngerem lembut, berhenti satu-satu =====
class ReelKolom extends StatefulWidget{
final List<String> simbol;final List<String> akhir;final int spinKe;
final int durasiMs;final bool antisipasi;final double tinggiSel;final Color latar;
const ReelKolom({super.key,required this.simbol,required this.akhir,required this.spinKe,required this.durasiMs,this.antisipasi=false,required this.tinggiSel,required this.latar});
@override State<ReelKolom> createState()=>_ReelKolomState();}
class _ReelKolomState extends State<ReelKolom> with SingleTickerProviderStateMixin{
late final AnimationController c=AnimationController(vsync:this);
List<String> strip=[];bool jalan=false;
@override void initState(){super.initState();strip=widget.akhir;}
@override void didUpdateWidget(ReelKolom o){super.didUpdateWidget(o);
if(o.spinKe!=widget.spinKe&&widget.spinKe>0){
final r=Random(widget.spinKe*7919+widget.akhir.join().hashCode);
final jumlah=widget.antisipasi?34:24;
strip=[...o.akhir,for(int i=0;i<jumlah;i++)widget.simbol[r.nextInt(widget.simbol.length)],...widget.akhir];
jalan=true;c.duration=Duration(milliseconds:widget.durasiMs+(widget.antisipasi?1300:0));
c.forward(from:0).whenComplete((){if(mounted)setState((){jalan=false;strip=widget.akhir;});});}}
@override void dispose(){c.dispose();super.dispose();}
@override Widget build(BuildContext context){
final total=(strip.length-3)*widget.tinggiSel;
return Container(height:widget.tinggiSel*3,clipBehavior:Clip.antiAlias,
decoration:BoxDecoration(color:widget.latar,borderRadius:BorderRadius.circular(10),
border:Border.all(color:widget.antisipasi&&jalan?const Color(0xFFFFD700):Colors.transparent,width:3),
boxShadow:widget.antisipasi&&jalan?[const BoxShadow(color:Colors.amber,blurRadius:18)]:null),
child:AnimatedBuilder(animation:c,builder:(_,__){
final t=const Cubic(0.12,0.82,0.08,1.03).transform(c.value.clamp(0.0,1.0));
return Transform.translate(offset:Offset(0,-total*t),
child:Column(children:[for(final h in strip)SizedBox(height:widget.tinggiSel,
child:Center(child:simbolGambar(h,widget.tinggiSel*0.92)))]));}));}}
String labelWin(int menang,int taruhan)=>menang<=0?'':menang>=taruhan*50?'👑 JACKPOT':menang>=taruhan*25?'🔥 MEGA WIN':menang>=taruhan*10?'⭐ BIG WIN':'WIN';
class SlotPage extends StatefulWidget{const SlotPage({super.key});@override State<SlotPage> createState()=>_SlotPageState();}
class _SlotPageState extends State<SlotPage>{int putaran=0;
@override void initState(){super.initState();mulaiMusik();muatPanelServer().then((_){if(mounted)setState((){});});}
@override void dispose(){stopMusik();super.dispose();}
static const simbol=['macan','t7','ampau','ceri','lonceng','koin','berlian'];
static const bayar={'macan':100,'t7':50,'ampau':25,'ceri':5,'lonceng':15,'koin':20,'berlian':30};
List<String> hasil=['macan','ampau','koin','ceri','lonceng','berlian','koin','ampau','macan'];
int taruhan=100;int menang=0;bool muter=false;bool auto=false;bool turbo=false;int spinKe=0;bool antisipasi=false;
Future<void> spin()async{if(muter)return;if(!slotNyala)return;
if(berlianMerahKu<taruhan){auto=false;ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Berlian merah tidak cukup, tukar dulu')));return;}
int menangServer=0;int saldoServer=berlianMerahKu;
try{final rs=await Supabase.instance.client.rpc('spin_game',params:{'p_game':'tiger','p_bet':taruhan});
menangServer=(rs['menang'] as num).toInt();saldoServer=(rs['saldo'] as num).toInt();
}catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Spin gagal: $e')));return;}
final r=Random();
List<String> h;
if(menangServer>0){
final baris=r.nextInt(3);final rasio=menangServer~/taruhan;
String sWin=simbol[3];int beda=99999;
bayar.forEach((k,v){if((v-rasio).abs()<beda){beda=(v-rasio).abs();sWin=k;}});
h=[for(int i=0;i<9;i++)simbol[r.nextInt(simbol.length)]];
for(int col=0;col<3;col++)h[baris*3+col]=(col==2&&r.nextBool())?'macan':sWin; // macan=WILD
}else{
h=[for(int i=0;i<9;i++)simbol[r.nextInt(simbol.length)]];
for(int baris=0;baris<3;baris++){if(h[baris*3]==h[baris*3+1]&&h[baris*3+1]==h[baris*3+2])h[baris*3+2]=simbol[(simbol.indexOf(h[baris*3])+1)%simbol.length];}}
antisipasi=menangServer>=taruhan*10;
setState((){muter=true;menang=0;hasil=h;spinKe++;berlianMerahKu=saldoServer-menangServer;});bunyiSlot(0.5,0.7);suaraKolomBerhenti(3,turbo,antisipasi);
await Future.delayed(Duration(milliseconds:(turbo?950:1750)+(antisipasi?1300:0)));
if(!mounted)return;
setState((){menang=menangServer;berlianMerahKu=saldoServer;muter=false;antisipasi=false;});
suaraMenang(menangServer,taruhan);
if(auto&&mounted){await Future.delayed(const Duration(milliseconds:700));spin();}}
Widget chip(int t,Color c)=>InkWell(onTap:()=>setState(()=>taruhan=t),
child:Container(padding:const EdgeInsets.symmetric(horizontal:16,vertical:9),
decoration:BoxDecoration(color:c,borderRadius:BorderRadius.circular(99),
border:Border.all(color:taruhan==t?Colors.white:const Color(0xFFFFD700),width:taruhan==t?3:1.5),
boxShadow:[if(taruhan==t)const BoxShadow(color:Colors.amber,blurRadius:14)]),
child:Text('$t',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:16))));
@override Widget build(BuildContext context){
final lebar=MediaQuery.of(context).size.width;
final sel=((lebar-56)/3).clamp(84.0,118.0);
return Scaffold(body:Container(width:double.infinity,height:double.infinity,
decoration:const BoxDecoration(image:DecorationImage(image:AssetImage('assets/tiger_bg.webp'),fit:BoxFit.cover,colorFilter:ColorFilter.mode(Colors.black26,BlendMode.darken))),
child:SafeArea(child:Padding(padding:const EdgeInsets.fromLTRB(12,8,12,12),child:Column(children:[
Row(children:[IconButton(onPressed:()=>Navigator.pop(context),icon:const Icon(Icons.arrow_back,color:Colors.white)),
Image.asset('assets/tiger_logo.webp',height:64),const Spacer(),
Container(padding:const EdgeInsets.symmetric(horizontal:14,vertical:7),
decoration:BoxDecoration(color:Colors.black54,borderRadius:BorderRadius.circular(99),border:Border.all(color:const Color(0xFFFFD700))),
child:Text('💎 $berlianMerahKu',style:const TextStyle(color:Colors.white,fontSize:17,fontWeight:FontWeight.w900))),
if(sayaAdmin)IconButton(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const SlotPanel())),icon:const Icon(Icons.settings,color:Color(0xFFFFD700),size:28))]),
const SizedBox(height:8),
Container(padding:const EdgeInsets.all(6),
decoration:BoxDecoration(borderRadius:BorderRadius.circular(18),
gradient:const LinearGradient(colors:[Color(0xFFFFD700),Color(0xFFB45309),Color(0xFFFFD700)]),
boxShadow:[BoxShadow(color:Colors.amber.withOpacity(muter?0.9:0.45),blurRadius:muter?30:16)]),
child:Container(padding:const EdgeInsets.all(4),decoration:BoxDecoration(color:const Color(0xFFFFF3C4),borderRadius:BorderRadius.circular(14)),
child:Row(children:[for(int col=0;col<3;col++)Expanded(child:Padding(padding:const EdgeInsets.symmetric(horizontal:2),
child:ReelKolom(simbol:simbol,akhir:[hasil[col],hasil[col+3],hasil[col+6]],spinKe:spinKe,
durasiMs:(turbo?650:1250)+col*280,antisipasi:antisipasi&&col==2,tinggiSel:sel,latar:const Color(0xFFFFF3C4))))]))),
SizedBox(height:86,child:Center(child:menang>0?Column(mainAxisAlignment:MainAxisAlignment.center,children:[
Text(labelWin(menang,taruhan),style:const TextStyle(color:Color(0xFFFFD700),fontSize:38,fontWeight:FontWeight.w900,shadows:[Shadow(color:Colors.black,blurRadius:12)])),
Text('+💎 $menang',style:const TextStyle(color:Colors.white,fontSize:30,fontWeight:FontWeight.w900,shadows:[Shadow(color:Colors.black,blurRadius:12)]))])
:const Text('WIN  0',style:TextStyle(color:Colors.white70,fontSize:22,fontWeight:FontWeight.w900)))),
const Spacer(),
Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,crossAxisAlignment:CrossAxisAlignment.end,children:[
Column(children:[InkWell(onTap:slotTurboBoleh?()=>setState(()=>turbo=!turbo):null,
child:CircleAvatar(radius:34,backgroundColor:turbo?const Color(0xFFFFD700):Colors.black54,
child:Text('⚡\nTURBO',textAlign:TextAlign.center,style:TextStyle(color:turbo?Colors.black:Colors.white,fontWeight:FontWeight.w900,fontSize:11)))),
const SizedBox(height:8),
Row(children:[IconButton(onPressed:()=>setState(()=>taruhan=taruhan>10?taruhan-10:10),icon:const Icon(Icons.remove_circle,color:Colors.amber)),
Text('BET\n💎 $taruhan',textAlign:TextAlign.center,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900)),
IconButton(onPressed:()=>setState(()=>taruhan+=10),icon:const Icon(Icons.add_circle,color:Colors.amber))])]),
InkWell(onTap:muter?null:spin,child:Container(width:118,height:118,alignment:Alignment.center,
decoration:BoxDecoration(shape:BoxShape.circle,border:Border.all(color:const Color(0xFFFFD700),width:5),
gradient:const RadialGradient(colors:[Color(0xFFEF4444),Color(0xFF991B1B)]),
boxShadow:[BoxShadow(color:Colors.amber.withOpacity(.85),blurRadius:28)]),
child:Text(muter?'...':'SPIN',style:const TextStyle(color:Colors.white,fontSize:30,fontWeight:FontWeight.w900,letterSpacing:1)))),
Column(children:[InkWell(onTap:slotAutoBoleh?(){setState(()=>auto=!auto);if(auto)spin();}:null,
child:CircleAvatar(radius:34,backgroundColor:auto?const Color(0xFFFFD700):Colors.black54,
child:Text('↻\nAUTO',textAlign:TextAlign.center,style:TextStyle(color:auto?Colors.black:Colors.white,fontWeight:FontWeight.w900,fontSize:11)))),
const SizedBox(height:8),
TextButton(onPressed:()=>setState(()=>taruhan=5000),child:const Text('👑 MAX BET',style:TextStyle(color:Color(0xFFFFD700),fontWeight:FontWeight.w900)))]),
])])))));}}


class JunglePage extends StatefulWidget{const JunglePage({super.key});
@override State<JunglePage> createState()=>_JunglePageState();}
class _JunglePageState extends State<JunglePage>{
@override void initState(){super.initState();mulaiMusikJungle();muatPanelServer().then((_){if(mounted)setState((){});});try{jungleMusik.setReleaseMode(ReleaseMode.loop);jungleMusik.setVolume(0.4);jungleMusik.play(AssetSource('jungle.wav'));}catch(_){}}
@override void dispose(){try{jungleMusik.stop();}catch(_){}super.dispose();}
static const simbol=['10','J','Q','K','A','singa','gorila','buaya','badak','gajah','WILD'];
static const bayar={'10':3,'J':3,'Q':4,'K':6,'A':5,'singa':100,'gorila':50,'buaya':15,'badak':20,'gajah':25,'WILD':100};
List<String> hasil=['A','J','Q','WILD','K','badak','badak','A','Q','gorila','A','buaya','buaya','J','K'];
int taruhan=150;int menang=0;bool muter=false;bool turbo=false;int spinKe=0;bool antisipasi=false;
int jackpot=195125;
Future<void> spin()async{if(muter||!slotNyala)return;
if(berlianMerahKu<taruhan){ScaffoldMessenger.of(context).showSnackBar(
const SnackBar(content:Text('Berlian merah tidak cukup, tukar dulu')));return;}
int menangServer=0;int saldoServer=berlianMerahKu;
try{final rs=await Supabase.instance.client.rpc('spin_game',params:{'p_game':'jungle','p_bet':taruhan});
menangServer=(rs['menang'] as num).toInt();saldoServer=(rs['saldo'] as num).toInt();
}catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Spin gagal: $e')));return;}
final r=Random();List<String> h;
if(menangServer>0){
final baris=r.nextInt(3);final panjang=3+r.nextInt(3);
final pilihan=['singa','gorila','gajah','badak','buaya','A','K','Q'];
final sWin=pilihan[r.nextInt(pilihan.length)];
h=[for(int i=0;i<15;i++)simbol[r.nextInt(simbol.length)]];
for(int col=0;col<panjang;col++)h[baris*5+col]=(col==1&&r.nextBool())?'WILD':sWin;
}else{
h=[for(int i=0;i<15;i++)simbol[r.nextInt(10)]];
for(int baris=0;baris<3;baris++){if(h[baris*5]==h[baris*5+1]&&h[baris*5+1]==h[baris*5+2])h[baris*5+2]=simbol[(simbol.indexOf(h[baris*5])+1)%10];}}
antisipasi=menangServer>=taruhan*10;
setState((){muter=true;menang=0;hasil=h;spinKe++;berlianMerahKu=saldoServer-menangServer;jackpot+=taruhan~/10;});bunyiSlot(0.5,0.7);suaraKolomBerhenti(5,turbo,antisipasi);
await Future.delayed(Duration(milliseconds:(turbo?1150:2150)+(antisipasi?1300:0)));
if(!mounted)return;
setState((){menang=menangServer;berlianMerahKu=saldoServer;muter=false;antisipasi=false;});
suaraMenang(menangServer,taruhan);}
Color warna(String x)=>x=='A'?Colors.red.shade400:x=='J'?Colors.green.shade400:
x=='Q'?Colors.pink.shade300:x=='K'?Colors.blue.shade300:Colors.white;

@override Widget build(BuildContext context)=>Scaffold(
body:Container(decoration:const BoxDecoration(image:DecorationImage(image:AssetImage('assets/jungle_bg.webp'),fit:BoxFit.cover)),


child:SafeArea(child:ListView(padding:const EdgeInsets.all(12),children:[
Row(children:[IconButton(onPressed:()=>Navigator.pop(context),
icon:const Icon(Icons.arrow_back,color:Colors.white)),
Container(padding:const EdgeInsets.symmetric(horizontal:12,vertical:6),
decoration:BoxDecoration(color:Colors.brown.shade800,borderRadius:BorderRadius.circular(12)),
child:Text('Jungle Hunt  💎 $berlianMerahKu',
style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900))),
const Spacer(),
if(sayaAdmin)IconButton(onPressed:()=>Navigator.push(context,
MaterialPageRoute(builder:(_)=>const SlotPanel())),
icon:const Icon(Icons.settings,color:Color(0xFFFFD700)))]),
Center(child:Image.asset('assets/jungle_logo.webp',height:110)),
const SizedBox(height:10),
Center(child:Container(padding:const EdgeInsets.symmetric(horizontal:26,vertical:6),
decoration:BoxDecoration(color:Colors.brown.shade900,borderRadius:BorderRadius.circular(99),
border:Border.all(color:const Color(0xFFD97706),width:3)),
child:Text('JACKPOT\n$jackpot',textAlign:TextAlign.center,
style:const TextStyle(color:Color(0xFFFACC15),fontSize:20,fontWeight:FontWeight.w900)))),
const SizedBox(height:8),
Container(padding:const EdgeInsets.all(8),
decoration:BoxDecoration(color:const Color(0xFF451A03),borderRadius:BorderRadius.circular(18),
border:Border.all(color:const Color(0xFFD97706),width:5)),
child:Row(children:[for(int col=0;col<5;col++)Expanded(child:Padding(padding:const EdgeInsets.symmetric(horizontal:2),
child:ReelKolom(simbol:simbol,akhir:[hasil[col],hasil[col+5],hasil[col+10]],spinKe:spinKe,
durasiMs:(turbo?650:1250)+col*220,antisipasi:antisipasi&&col>=3,tinggiSel:78,latar:Colors.brown.shade800))))])),
const SizedBox(height:12),
Container(padding:const EdgeInsets.symmetric(vertical:8),alignment:Alignment.center,
decoration:BoxDecoration(color:Colors.blue.shade900,borderRadius:BorderRadius.circular(16)),
child:Text('$menang\n${menang>0?labelWin(menang,taruhan):'WIN'}',textAlign:TextAlign.center,
style:const TextStyle(color:Colors.white,fontSize:20,fontWeight:FontWeight.w900))),
const SizedBox(height:12),
Row(children:[
InkWell(onTap:slotTurboBoleh?()=>setState(()=>turbo=!turbo):null,
child:Container(width:64,height:58,alignment:Alignment.center,
decoration:BoxDecoration(color:turbo?Colors.amber:Colors.orange.shade700,
borderRadius:BorderRadius.circular(14)),child:const Text('⚡',style:TextStyle(fontSize:30)))),
IconButton(onPressed:()=>setState(()=>taruhan=taruhan>10?taruhan-10:10),
icon:const Icon(Icons.remove_circle,color:Colors.amber,size:36)),
Column(children:[Text('💎 $taruhan',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900)),
const Text('TOTAL BET',style:TextStyle(color:Colors.white54,fontSize:11))]),
IconButton(onPressed:()=>setState(()=>taruhan+=10),
icon:const Icon(Icons.add_circle,color:Colors.amber,size:36)),
const Spacer(),
InkWell(onTap:muter?null:spin,child:Container(width:110,height:62,alignment:Alignment.center,
decoration:BoxDecoration(borderRadius:BorderRadius.circular(16),
gradient:const LinearGradient(colors:[Color(0xFF4ADE80),Color(0xFF16A34A)])),
child:Text(muter?'...':'SPIN',style:const TextStyle(color:Colors.white,fontSize:26,fontWeight:FontWeight.w900))))]),
const SizedBox(height:10),
Text('3 sama dari kiri menang, WILD ganti simbol apa aja, 3 WILD = JACKPOT',
textAlign:TextAlign.center,style:TextStyle(color:Colors.white70)),
]]))));}


int berlianMerahKu=0;
class TukarPage extends StatefulWidget{const TukarPage({super.key});
@override State<TukarPage> createState()=>_TukarPageState();}
class _TukarPageState extends State<TukarPage>{int jumlah=1000;
void tukar(bool keMerah){setState((){
if(keMerah){if(berlianMerahKu<jumlah)return;berlianMerahKu-=jumlah;berlianMerahKu+=jumlah;}
else{if(berlianMerahKu<jumlah)return;berlianMerahKu-=jumlah;berlianMerahKu+=jumlah;}});
ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:
Text(keMerah?'Berhasil tukar $jumlah diamond jadi berlian merah':'Berhasil tukar $jumlah berlian merah jadi diamond')));}
@override Widget build(BuildContext context)=>Scaffold(backgroundColor:const Color(0xFF1A0A2E),
appBar:AppBar(backgroundColor:Colors.transparent,title:const Text('Tukar Diamond')),
body:Padding(padding:const EdgeInsets.all(16),child:Column(children:[
Row(mainAxisAlignment:MainAxisAlignment.spaceEvenly,children:[
Column(children:[const Text('💎',style:TextStyle(fontSize:44)),
Text('$berlianMerahKu',style:const TextStyle(color:Colors.white,fontSize:22,fontWeight:FontWeight.w900)),
const Text('Diamond',style:TextStyle(color:Colors.white54))]),
const Text('⇄',style:TextStyle(color:Color(0xFFFFD700),fontSize:40,fontWeight:FontWeight.w900)),
Column(children:[const Text('🔴',style:TextStyle(fontSize:44)),
Text('$berlianMerahKu',style:const TextStyle(color:Colors.redAccent,fontSize:22,fontWeight:FontWeight.w900)),
const Text('Berlian Merah',style:TextStyle(color:Colors.white54))])]),
const SizedBox(height:24),
Wrap(spacing:8,children:[for(final j in [100,500,1000,5000,10000,50000])
ChoiceChip(label:Text('$j'),selected:jumlah==j,onSelected:(_)=>setState(()=>jumlah=j))]),
const SizedBox(height:24),
SizedBox(width:double.infinity,height:54,child:ElevatedButton(
style:ElevatedButton.styleFrom(backgroundColor:Colors.red.shade700,foregroundColor:Colors.white),
onPressed:()=>tukar(true),child:Text('💎 $jumlah  →  🔴 $jumlah',
style:const TextStyle(fontSize:18,fontWeight:FontWeight.w900)))),
const SizedBox(height:12),
SizedBox(width:double.infinity,height:54,child:ElevatedButton(
style:ElevatedButton.styleFrom(backgroundColor:Colors.blue.shade700,foregroundColor:Colors.white),
onPressed:()=>tukar(false),child:Text('🔴 $jumlah  →  💎 $jumlah',
style:const TextStyle(fontSize:18,fontWeight:FontWeight.w900)))),
const SizedBox(height:16),
const Text('Berlian merah buat main game.\nMenang game dapat berlian merah, bisa ditukar balik jadi diamond.',
textAlign:TextAlign.center,style:TextStyle(color:Colors.white54,height:1.5))])));}

Future<String?> unggahFotoServer(String path)async{
  try{
    final nama='cover_${userIdKu}_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final client=HttpClient();
    final req=await client.putUrl(Uri.parse('$supaUrl/storage/v1/object/foto/$nama'));
    req.headers.set('apikey',supaKey);
    req.headers.set('Authorization','Bearer $supaKey');
    req.headers.set('Content-Type','image/jpeg');
    req.headers.set('x-upsert','true');
    req.add(await File(path).readAsBytes());
    final res=await req.close();
    await res.drain();
    client.close();
    if(res.statusCode>=200&&res.statusCode<300)return '$supaUrl/storage/v1/object/public/foto/$nama';
  }catch(_){}
  return null;
}
