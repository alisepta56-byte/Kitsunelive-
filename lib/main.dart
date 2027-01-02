import 'ikon_hidup.dart';
import 'mobil_kitsune_gift.dart';
import 'gift_animation_overlay.dart';
import 'kitsune_sakura_gift.dart';
import 'admin_dashboard.dart';
import 'login_page.dart';
import 'pulau_seru.dart';
import 'tentang_kitsune.dart';
import 'dart:ui' as ui;
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'jackpot_hidup.dart';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:livekit_client/livekit_client.dart' as lk;
import 'package:orbit_beauty/orbit_beauty.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart' as rtc;
import 'package:url_launcher/url_launcher.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:open_filex/open_filex.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/rendering.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'fitur_panel.dart';
import 'package:video_player/video_player.dart';
class AnimasiGiftSekali extends StatefulWidget{final String aset;const AnimasiGiftSekali({Key? key,required this.aset}):super(key:key);@override State<AnimasiGiftSekali> createState()=>_AnimasiGiftSekaliState();}
class _AnimasiGiftSekaliState extends State<AnimasiGiftSekali>{var _bytes;@override void initState(){super.initState();rootBundle.load(widget.aset).then((d){if(mounted)setState(()=>_bytes=d.buffer.asUint8List(d.offsetInBytes,d.lengthInBytes));});}@override void dispose(){if(_bytes!=null)PaintingBinding.instance.imageCache.evict(MemoryImage(_bytes));super.dispose();}@override Widget build(BuildContext context){if(_bytes==null)return const SizedBox.expand();return Image.memory(_bytes,width:double.infinity,height:double.infinity,fit:BoxFit.contain,gaplessPlayback:false);}}

int luckyWin=0;
final musikSlot=AudioPlayer();
Future<void> mulaiMusik()async{try{await musikSlot.stop();await musikSlot.setReleaseMode(ReleaseMode.loop);await muatVolume();await musikSlot.setVolume(0.6*volumeMusik);await musikSlot.play(AssetSource('musik_slot.mp3'));}catch(_){}}
Future<void> mulaiMusikJungle()async{try{await jungleMusik.stop();await jungleMusik.setReleaseMode(ReleaseMode.loop);await muatVolume();await jungleMusik.setVolume(0.6*volumeMusik);await jungleMusik.play(AssetSource('jungle.mp3'));}catch(_){}}
void stopMusik(){try{musikSlot.stop();}catch(_){}}
Future<void> mulaiMusikOcean()async{try{await musikSlot.stop();await musikSlot.setReleaseMode(ReleaseMode.loop);await muatVolume();await musikSlot.setVolume(0.55*volumeMusik);await musikSlot.play(AssetSource('ocean.mp3'));}catch(_){}}
final jungleMusik=AudioPlayer();
final _cringPlayer=AudioPlayer();final _jackpotPlayer=AudioPlayer();int _jpKe=0;final _jpPool=List.generate(6,(_){final p=AudioPlayer();p.setPlayerMode(PlayerMode.lowLatency);p.setReleaseMode(ReleaseMode.stop);p.setSource(AssetSource('jackpot.mp3'));return p;});Future<void> suaraJackpot()async{try{await _jackpotPlayer.stop();await _jackpotPlayer.setVolume(1);await _jackpotPlayer.play(AssetSource('jackpot.mp3'));}catch(_){}}void cring(){try{_cringPlayer.stop();_cringPlayer.play(AssetSource('cring.mp3'));}catch(_){}}
final mobilPlayer=AudioPlayer();
Future<void> bunyiMobil()async{try{if(mobilPlayer.state==PlayerState.playing)return;await mobilPlayer.play(AssetSource('mobil.mp3'));}catch(_){}}

double volumeMusik=0.7;double volumeSuara=0.8;double volumeLive=0.7;void Function(double)? aturVolumeLiveAktif;bool _volumeDimuat=false;
Future<void> muatVolume()async{if(_volumeDimuat)return;_volumeDimuat=true;try{final p=await SharedPreferences.getInstance();volumeMusik=p.getDouble('volume_musik')??0.7;volumeSuara=p.getDouble('volume_suara')??0.8;volumeLive=p.getDouble('volume_live')??0.7;}catch(_){}}
Future<void> simpanVolume()async{try{final p=await SharedPreferences.getInstance();await p.setDouble('volume_musik',volumeMusik);await p.setDouble('volume_suara',volumeSuara);await p.setDouble('volume_live',volumeLive);}catch(_){}}
Future<void> tampilPengaturanSuara(BuildContext context)async{
  await muatVolume();if(!context.mounted)return;
  showModalBottomSheet<void>(context:context,backgroundColor:const Color(0xFF1F1235),shape:const RoundedRectangleBorder(borderRadius:BorderRadius.vertical(top:Radius.circular(22))),builder:(c)=>StatefulBuilder(builder:(c,setDlg)=>Padding(padding:const EdgeInsets.fromLTRB(22,18,22,28),child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:[
    const Text('Pengaturan Suara',style:TextStyle(color:Colors.white,fontSize:20,fontWeight:FontWeight.w900)),
    const SizedBox(height:16),
    Text('Musik ${(volumeMusik*100).round()}%',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w800)),
    Slider(value:volumeMusik,activeColor:const Color(0xFFFFD700),onChanged:(v){setDlg(()=>volumeMusik=v);musikSlot.setVolume(0.55*v);jungleMusik.setVolume(0.6*v);simpanVolume();}),
    Text('Suara Dapat ${(volumeSuara*100).round()}%',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w800)),
    Slider(value:volumeSuara,activeColor:const Color(0xFFFF2E88),onChanged:(v){setDlg(()=>volumeSuara=v);simpanVolume();}),
    Text('Suara Live ${(volumeLive*100).round()}%',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w800)),
    Slider(value:volumeLive,activeColor:const Color(0xFF00C2FF),onChanged:(v){setDlg(()=>volumeLive=v);aturVolumeLiveAktif?.call(v);simpanVolume();}),
  ]))));
}
Widget tombolGarisTiga(BuildContext context)=>IconButton(onPressed:()=>tampilPengaturanSuara(context),icon:const Icon(Icons.menu,color:Colors.white,size:30),tooltip:'Suara');
final _slotPool=List.generate(6,(_){final p=AudioPlayer();p.setPlayerMode(PlayerMode.lowLatency);p.setReleaseMode(ReleaseMode.stop);p.setAudioContext(AudioContext(android:const AudioContextAndroid(contentType:AndroidContentType.sonification,usageType:AndroidUsageType.game,audioFocus:AndroidAudioFocus.none)));p.setSource(AssetSource('cring.mp3'));return p;});int _slotKe=0;
Future<void> bunyiSlot(double rate,double vol,[bool musik=false])async{try{final p=_slotPool[_slotKe++%_slotPool.length];await p.stop();await p.setVolume(vol*(musik?volumeMusik:volumeSuara));await p.setPlaybackRate(rate);await p.resume();}catch(_){}}

Future<void> suaraMenang(int menang,int taruhan)async{
if(menang<=0)return;
if(menang>=taruhan*50){for(int i=0;i<8;i++){bunyiSlot(0.8+i*0.15,1);await Future.delayed(const Duration(milliseconds:180));}}
else if(menang>=taruhan*25){for(int i=0;i<6;i++){bunyiSlot(0.9+i*0.15,1);await Future.delayed(const Duration(milliseconds:200));}}
else if(menang>=taruhan*10){for(int i=0;i<4;i++){bunyiSlot(1+i*0.2,0.95);await Future.delayed(const Duration(milliseconds:220));}}
else{bunyiSlot(1.2,0.9);await Future.delayed(const Duration(milliseconds:250));bunyiSlot(1.5,0.9);}}
Future<void> suaraKolomBerhenti(int jumlahKolom,bool turbo,bool antisipasi)async{
for(int i=0;i<jumlahKolom;i++){
await Future.delayed(Duration(milliseconds:i==0?(turbo?450:650):(turbo?70:110)));
bunyiSlot(0.7+i*0.18,0.65);}
if(antisipasi){for(int i=0;i<5;i++){await Future.delayed(const Duration(milliseconds:140));bunyiSlot(0.55+i*0.22,0.8);}}}

int userIdKu=0;
int levelKu=42;
int expKu=0;
int totalExpLevelKu(int lv){if(lv<=1)return 0;if(lv<=10)return (122*pow(lv,2.69)).round();return (59753*pow(lv/10,3.6)).round();}
int levelDariExpKu(int e){int lv=1;while(lv<300&&e>=totalExpLevelKu(lv+1))lv++;return lv;}
double progresExpKu(){final a=totalExpLevelKu(levelKu);final b=totalExpLevelKu(levelKu+1);if(b<=a)return 1;return ((expKu-a)/(b-a)).clamp(0.0,1.0);}
final Map<int,int> cacheLevelHost={};
Future<int> ambilLevelHost(int? id)async{if(id==null)return 1;if(cacheLevelHost.containsKey(id))return cacheLevelHost[id]!;
  try{final r=await supa('GET','profil_publik?id=eq.$id&select=level_host');
    if(r is List&&r.isNotEmpty){final lv=int.tryParse('${r[0]['level_host']}')??1;cacheLevelHost[id]=lv;return lv;}}catch(_){}
  return 1;}
final Map<int,int> cacheLevelUser={};Future<int> ambilLevelUser(int? id)async{if(id==null)return 1;if(cacheLevelUser.containsKey(id))return cacheLevelUser[id]!;try{final r=await supa('GET','profil_publik?id=eq.$id&select=level');if(r is List&&r.isNotEmpty){final lv=int.tryParse('${r[0]['level']}')??1;cacheLevelUser[id]=lv;return lv;}}catch(_){}return 1;}final Map<int,Map> cacheStatusLevelHost={};final Map<int,int> waktuStatusLevelHost={};Future<Map?> ambilStatusLevelHost(int? id)async{if(id==null)return null;final sekarang=DateTime.now().millisecondsSinceEpoch;if(cacheStatusLevelHost.containsKey(id)&&sekarang-(waktuStatusLevelHost[id]??0)<5000)return cacheStatusLevelHost[id];waktuStatusLevelHost[id]=sekarang;try{final r=await supa('POST','rpc/status_level_host',{'p_id':id});if(r is Map){cacheStatusLevelHost[id]=r;return r;}}catch(_){}return cacheStatusLevelHost[id];}int kacangKu=1000;
Map? agencyKu;
Widget gambarNet(String u,{double? width,double? height,BoxFit? fit,ImageErrorWidgetBuilder? errorBuilder,int? cacheWidth})=>Image.network(u,width:width,height:height,fit:fit,errorBuilder:errorBuilder,cacheWidth:cacheWidth??1080);
bool sayaAdmin=false;int vipTierKu=0;String vipSampaiKu='';bool sayaHost=false;String statusHostKu='';bool sayaReseller=false;int stokDiamondKu=0;int saldoStokResellerKu=0;int depositResellerTerbesarKu=0;
int kacangHariIniKu=0;
bool hpRoot=false;
bool hpEmulator=false;
String? perangkatIdKu;
final opsiMicLive=lk.AudioCaptureOptions(echoCancellation:true,noiseSuppression:true,autoGainControl:false);Future<void> aturJalurVolumeLive(bool live)async{try{await const MethodChannel('kitsune/perangkat').invokeMethod('aturJalurVolume',live);}catch(_){}}Future<String?> ambilPerangkatId()async{if(perangkatIdKu!=null)return perangkatIdKu;try{perangkatIdKu=await const MethodChannel('kitsune/perangkat').invokeMethod<String>('androidId');}catch(_){}if(perangkatIdKu==null||perangkatIdKu!.length<8){try{final info=await DeviceInfoPlugin().androidInfo;perangkatIdKu='tanpa-android-id-'+info.model;}catch(_){}}return perangkatIdKu;}
const versiApp=int.fromEnvironment('BUILD',defaultValue:101);
const supaUrl='https://vfycfdlrvbeqrnanmxua.supabase.co';
const supaKey='sb_publishable_tYxzH5oO1Vl9-g8rv0GLUA_CWPecngS';
String? liveIdAktif;int hbCountKu=0;
final HttpClient _httpSupa=HttpClient()..connectionTimeout=const Duration(seconds:8)..idleTimeout=const Duration(seconds:60);
final _supaJalan=<String,Future<dynamic>>{};Future<void>? _refreshAuthJalan;
Future<dynamic> supa(String method,String path,[Object? body]){if(method!='GET')return _supaAsli(method,path,body);final ada=_supaJalan[path];if(ada!=null)return ada;final f=_supaAsli(method,path,body);_supaJalan[path]=f;f.whenComplete(()=>_supaJalan.remove(path));return f;}
Future<dynamic> _supaAsli(String method,String path,[Object? body])async{
try{
try{final sesiAuth=Supabase.instance.client.auth.currentSession;final expAuth=sesiAuth?.expiresAt;if(sesiAuth!=null&&expAuth!=null&&expAuth*1000<DateTime.now().millisecondsSinceEpoch+60000){_refreshAuthJalan??=Supabase.instance.client.auth.refreshSession().timeout(const Duration(seconds:5)).then<void>((_){}).catchError((_){}).whenComplete((){_refreshAuthJalan=null;});await _refreshAuthJalan;}}catch(_){}final c=_httpSupa;
final lewatCache=(method=='GET'&&(path.startsWith('hosts?')||path.startsWith('profil_publik?')))||(method=='POST'&&(path.startsWith('rpc/rank_room_host')||path.startsWith('rpc/ranking_')||path.startsWith('rpc/status_level_host')));
final r=await c.openUrl(method,Uri.parse(lewatCache?'https://live.kitsunelive.my.id/cache/$path':'$supaUrl/rest/v1/$path'));
r.headers.set('apikey',supaKey);
final token=(lewatCache||path.startsWith('rpc/daftar_angpau'))?supaKey:(Supabase.instance.client.auth.currentSession?.accessToken??supaKey);r.headers.set('Authorization','Bearer $token');
r.headers.set('Content-Type','application/json');
r.headers.set('Prefer','return=representation');
if(body!=null)r.write(jsonEncode(body));
final resp=await r.close().timeout(const Duration(seconds:8));
final txt=await resp.transform(utf8.decoder).join().timeout(const Duration(seconds:8));
if(resp.statusCode<200||resp.statusCode>=300){
  debugPrint('SUPABASE ERROR ${resp.statusCode} [$method $path]: $txt');
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'kitsune_supabase_error',
      'HTTP ${resp.statusCode} [$method $path]: $txt',
    );
  } catch (_) {}
  try {
    final f = File('/storage/emulated/0/Download/kitsune_supabase_error.txt');
    await f.writeAsString(
      'SUPABASE ERROR ${resp.statusCode} [$method $path]: $txt\n',
      mode: FileMode.append,
    );
  } catch (_) {}
}
return txt.isEmpty?null:jsonDecode(txt);
}catch(e){
  debugPrint('SUPABASE CONNECTION ERROR [$method $path]: $e');
  return null;
}
}

final namaProfil=ValueNotifier<String>('KITSUNE');final fotoProfil=ValueNotifier<String>('');
String bioProfil='Halo, aku suka live!';

Future<void> main() async{WidgetsFlutterBinding.ensureInitialized();await Supabase.initialize(url:supaUrl,anonKey:supaKey);runApp(const KitsuneApp());}

String formatRupiah(int n){final t=n.toString();final b=StringBuffer();for(int i=0;i<t.length;i++){if(i>0&&(t.length-i)%3==0)b.write('.');b.write(t[i]);}return b.toString();}
const vipHarga=[10000,50000,150000,400000,1000000,2500000,6000000,15000000,20500000,80000000];
int vipLevel(){if(vipTierKu<1||vipTierKu>4)return 0;final s=DateTime.tryParse(vipSampaiKu);if(s==null||!s.isAfter(DateTime.now()))return 0;return vipTierKu;}
String vipFmt(int n)=>n>=1000000?'${(n/1000000).toStringAsFixed(n%1000000==0?0:1)} jt':n>=1000?'${n~/1000} rb':'$n';
class VipBanner extends StatefulWidget{const VipBanner({super.key});@override State<VipBanner> createState()=>_VipBannerState();}
class _VipBannerState extends State<VipBanner> with SingleTickerProviderStateMixin{
late final AnimationController c=AnimationController(vsync:this,duration:const Duration(milliseconds:900))..repeat(reverse:true);
@override void dispose(){c.dispose();super.dispose();}
@override Widget build(BuildContext context){final aktif=vipTierKu>=1&&vipTierKu<=4&&DateTime.tryParse(vipSampaiKu)!=null&&DateTime.parse(vipSampaiKu).isAfter(DateTime.now());final namaTier=aktif?const ['','VIP Biasa','VIP Super','VIP Berlian','SVIP'][vipTierKu]:'KITSUNE VIP';
return AnimatedBuilder(animation:c,builder:(_,__)=>Transform.scale(scale:1+c.value*.015,child:InkWell(onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const VipPage())),
child:Container(padding:const EdgeInsets.all(10),decoration:BoxDecoration(borderRadius:BorderRadius.circular(12),
gradient:LinearGradient(colors:[Color.lerp(const Color(0xFF3B0764),const Color(0xFF7C3AED),c.value)!,const Color(0xFFB45309)]),
boxShadow:[BoxShadow(color:Colors.amber.withOpacity(.35+c.value*.4),blurRadius:8+c.value*8)]),
child:Row(children:[IkonGambar('assets/images/ikon_vip.webp',ukuran:34),const SizedBox(width:8),
Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
Text(namaTier,style:const TextStyle(color:Color(0xFFFFD700),fontSize:16,fontWeight:FontWeight.w900)),
Text(aktif?'Aktif sampai ${vipSampaiKu.substring(0,10)}':'VIP Biasa - SVIP, mulai 320.000 diamond / 30 hari',style:const TextStyle(color:Colors.white,fontSize:11)),
const SizedBox(height:2),Text('Ambil berlian tiap hari',style:const TextStyle(color:Colors.white70,fontSize:10))])),
const SizedBox(width:8),Container(padding:const EdgeInsets.symmetric(horizontal:10,vertical:6),decoration:BoxDecoration(color:const Color(0xFFFFD700),borderRadius:BorderRadius.circular(99)),
child:Text(aktif?'Perpanjang':'Buka VIP',style:const TextStyle(color:Colors.black,fontSize:12,fontWeight:FontWeight.w900)))])))));}}
class VipPage extends StatefulWidget{const VipPage({super.key});@override State<VipPage> createState()=>_VipPageState();}
class _TierVip{final String nama;final int harga;final int perHari;final Color warna;final IconData ikon;const _TierVip(this.nama,this.harga,this.perHari,this.warna,this.ikon);}
class _VipPageState extends State<VipPage>{
static const _tiers=[_TierVip('VIP Biasa',320000,11200,Color(0xFFFF5FA2),Icons.star),_TierVip('VIP Super',1600000,56000,Color(0xFF35C4FF),Icons.diamond),_TierVip('VIP Berlian',3200000,112000,Color(0xFFE040FB),Icons.diamond_outlined),_TierVip('SVIP',6400000,224000,Color(0xFFFFB300),Icons.emoji_events)];
final _pc=PageController(initialPage:2);int _i=2;
@override void dispose(){_pc.dispose();super.dispose();}
String _angka(int n){var s='$n';var hasil='';while(s.length>3){hasil='.${s.substring(s.length-3)}$hasil';s=s.substring(0,s.length-3);}return '$s$hasil';}
void _pesan(String s)=>ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(s)));
void _info(String judul,String isi){showDialog(context:context,builder:(c)=>AlertDialog(backgroundColor:const Color(0xFF1D1038),title:Text(judul,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900)),content:Text(isi,style:const TextStyle(color:Colors.white70,height:1.4)),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('Tutup'))]));}
void _beli(_TierVip t){showDialog(context:context,builder:(c)=>AlertDialog(backgroundColor:const Color(0xFF1D1038),title:Text('Buka ${t.nama}',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900)),content:Text('${t.nama} aktif 30 hari seharga ${_angka(t.harga)} diamond. Setiap hari bisa ambil ${_angka(t.perHari)} berlian.',style:const TextStyle(color:Colors.white70,height:1.4)),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('Batal')),ElevatedButton(onPressed:()async{Navigator.pop(c);final r=await supa('POST','rpc/beli_vip',{'p_pengirim':userIdKu,'p_tier':_tiers.indexOf(t)+1});if(!mounted)return;if(r is List&&r.isNotEmpty){final saldo=(r[0]['saldo_baru'] as num).toInt();vipTierKu=(r[0]['vip_tier_baru'] as num?)?.toInt()??vipTierKu;vipSampaiKu='${r[0]['vip_sampai_baru']??''}';(await SharedPreferences.getInstance()).setInt('diamond',saldo);if(mounted)setState((){});_pesan('${t.nama} aktif 30 hari. Sisa diamond ${_angka(saldo)}');}else{final prefs=await SharedPreferences.getInstance();_pesan(prefs.getString('kitsune_supabase_error')??'Beli VIP gagal, diamond tidak dipotong');}},child:const Text('Buka'))]));}
Future<void> _ambil(_TierVip t)async{final r=await supa('POST','rpc/ambil_vip',{'p_pengirim':userIdKu});if(!mounted)return;if(r is List&&r.isNotEmpty){final saldo=(r[0]['saldo_baru'] as num).toInt();final dapat=(r[0]['dapat'] as num?)?.toInt()??0;(await SharedPreferences.getInstance()).setInt('diamond',saldo);_pesan('Berhasil ambil ${_angka(dapat)} berlian. Sisa diamond ${_angka(saldo)}');}else{final prefs=await SharedPreferences.getInstance();_pesan(prefs.getString('kitsune_supabase_error')??'Belum bisa ambil berlian VIP');}}
void _ke(int i){_pc.animateToPage(i,duration:const Duration(milliseconds:350),curve:Curves.easeOutCubic);}
Widget _ikonManfaat(IconData ikon,String label,String isi,Color warna)=>Expanded(child:InkWell(onTap:()=>_info(label,isi),borderRadius:BorderRadius.circular(16),child:Padding(padding:const EdgeInsets.symmetric(vertical:6),child:Column(children:[Container(width:52,height:52,decoration:BoxDecoration(shape:BoxShape.circle,color:warna.withOpacity(.16),border:Border.all(color:warna)),child:Icon(ikon,color:warna,size:26)),const SizedBox(height:6),Text(label,textAlign:TextAlign.center,maxLines:2,style:const TextStyle(color:Colors.white,fontSize:10,fontWeight:FontWeight.w700))]))));
Widget _halaman(_TierVip t,int i){return SingleChildScrollView(padding:const EdgeInsets.fromLTRB(16,12,16,24),child:Column(children:[
InkWell(onTap:()=>_info('Efek Masuk ${t.nama}','Rubah kitsune ${t.nama} muncul pas kamu masuk room.'),borderRadius:BorderRadius.circular(24),child:ClipRRect(borderRadius:BorderRadius.circular(24),child:SizedBox(height:275,width:double.infinity,child:LayoutBuilder(builder:(context,c){final w=c.maxWidth;final iw=w*1.55;final ih=iw*2096/1184;return Stack(children:[Positioned(left:-(iw-w)/2,top:-ih*.145,width:iw,height:ih,child:ColorFiltered(colorFilter:ColorFilter.mode(t.warna.withOpacity(.14),BlendMode.overlay),child:Image.asset('assets/images/vip_berlian.webp',fit:BoxFit.fill))),Positioned(left:0,right:0,bottom:0,height:110,child:DecoratedBox(decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[Colors.transparent,Colors.black.withOpacity(.72)])))),Positioned(left:12,right:12,bottom:14,child:Text(t.nama,textAlign:TextAlign.center,style:TextStyle(color:Colors.white,fontSize:38,fontWeight:FontWeight.w900,shadows:[Shadow(color:t.warna,blurRadius:18)])))]);})))) ,
const SizedBox(height:12),
Row(children:[Expanded(child:i>0?InkWell(onTap:()=>_ke(i-1),child:Column(children:[Icon(_tiers[i-1].ikon,color:_tiers[i-1].warna),Text(_tiers[i-1].nama,style:const TextStyle(color:Colors.white70,fontSize:12))])):const SizedBox()),Container(padding:const EdgeInsets.symmetric(horizontal:16,vertical:9),decoration:BoxDecoration(color:t.warna.withOpacity(.18),borderRadius:BorderRadius.circular(999),border:Border.all(color:t.warna)),child:Row(mainAxisSize:MainAxisSize.min,children:[Icon(t.ikon,color:t.warna,size:18),const SizedBox(width:6),Text(t.nama,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900))])),Expanded(child:i<_tiers.length-1?InkWell(onTap:()=>_ke(i+1),child:Column(children:[Icon(_tiers[i+1].ikon,color:_tiers[i+1].warna),Text(_tiers[i+1].nama,style:const TextStyle(color:Colors.white70,fontSize:12))])):const SizedBox())]),
const SizedBox(height:10),
Row(mainAxisAlignment:MainAxisAlignment.center,children:List.generate(_tiers.length,(d)=>GestureDetector(onTap:()=>_ke(d),child:Container(margin:const EdgeInsets.symmetric(horizontal:4),width:d==i?22:8,height:8,decoration:BoxDecoration(color:d==i?t.warna:Colors.white24,borderRadius:BorderRadius.circular(99)))))),
const SizedBox(height:14),
InkWell(onTap:()=>_ambil(t),borderRadius:BorderRadius.circular(24),child:Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:const Color(0xFF241047),borderRadius:BorderRadius.circular(24),border:Border.all(color:t.warna.withOpacity(.65))),child:Column(children:[const Text('Hak Istimewa VIP',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w900)),const SizedBox(height:10),Row(children:[logoBerlian(64),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('+${_angka(t.perHari)} / hari',style:const TextStyle(color:Colors.white,fontSize:26,fontWeight:FontWeight.w900)),const SizedBox(height:8),ElevatedButton(onPressed:()=>_ambil(t),style:ElevatedButton.styleFrom(backgroundColor:t.warna,foregroundColor:Colors.white),child:const Text('Ambil Berlian')),const Text('Ambil Berlian Eksklusif Setiap Hari',style:TextStyle(color:Colors.white60,fontSize:11))]))])]))),
const SizedBox(height:14),
Row(children:[_ikonManfaat(Icons.workspace_premium,'Lencana VIP','Lencana ${t.nama} tampil di samping namamu.',t.warna),_ikonManfaat(Icons.chat_bubble,'Efek Chat','Bubble chat khusus ${t.nama}.',t.warna),_ikonManfaat(Icons.meeting_room,'Efek Masuk','Animasi rubah kitsune pas masuk room.',t.warna),_ikonManfaat(Icons.auto_awesome,'Tema Eksklusif','Tema profil dan room khusus ${t.nama}.',t.warna),_ikonManfaat(Icons.support_agent,'Prioritas Support','Laporanmu diprioritaskan admin.',t.warna)]),
const SizedBox(height:16),
InkWell(onTap:()=>_beli(t),borderRadius:BorderRadius.circular(999),child:Container(height:58,decoration:BoxDecoration(gradient:LinearGradient(colors:[t.warna,const Color(0xFF7B2FF7)]),borderRadius:BorderRadius.circular(999)),child:const Center(child:Text('Buka Sekarang',style:TextStyle(color:Colors.white,fontSize:22,fontWeight:FontWeight.w900))))),
const SizedBox(height:10),
InkWell(onTap:()=>_info(t.nama,'${t.nama} aktif selama 30 hari sejak dibuka.'),child:Text('${t.nama} Aktif Selama 30 Hari',style:const TextStyle(color:Colors.white60,fontSize:12))),
]));}
@override Widget build(BuildContext context){final t=_tiers[_i];return Scaffold(backgroundColor:const Color(0xFF12051F),body:Container(decoration:const BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[Color(0xFF1D0636),Color(0xFF12051F)])),child:SafeArea(child:Column(children:[
Padding(padding:const EdgeInsets.fromLTRB(8,6,8,2),child:Row(children:[IconButton(onPressed:()=>Navigator.pop(context),icon:const Icon(Icons.arrow_back_ios_new,color:Colors.white)),Expanded(child:InkWell(onTap:()=>_info('Kitsune Live VIP','Geser kiri kanan buat lihat tier VIP lain.'),child:const Text('KITSUNE LIVE',textAlign:TextAlign.center,style:TextStyle(color:Color(0xFFFFD76A),fontSize:20,fontWeight:FontWeight.w900,letterSpacing:2)))),IconButton(onPressed:()=>_pesan('Status VIP diperbarui'),icon:const Icon(Icons.refresh,color:Colors.white))])),
Padding(padding:const EdgeInsets.symmetric(horizontal:16,vertical:8),child:Container(padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:Colors.white.withOpacity(.06),borderRadius:BorderRadius.circular(20),border:Border.all(color:t.warna.withOpacity(.55))),child:Row(children:[
InkWell(onTap:()=>_info(namaProfil.value,'ID: $userIdKu'),child:Container(padding:const EdgeInsets.all(3),decoration:BoxDecoration(shape:BoxShape.circle,border:Border.all(color:const Color(0xFFFFD76A),width:2)),child:ClipOval(child:SizedBox(width:54,height:54,child:ValueListenableBuilder<String>(valueListenable:fotoProfil,builder:(_,foto,__)=>foto.startsWith('http')?gambarNet(foto,fit:BoxFit.cover,errorBuilder:(_,__,___)=>const ColoredBox(color:Color(0xFF2A1B4A))):const ColoredBox(color:Color(0xFF2A1B4A),child:Icon(Icons.person,color:Colors.white70))))))),
const SizedBox(width:10),
Expanded(child:InkWell(onTap:()=>_info(namaProfil.value,'ID: $userIdKu'),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[ValueListenableBuilder<String>(valueListenable:namaProfil,builder:(_,nama,__)=>Text(nama,maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(color:Colors.white,fontSize:19,fontWeight:FontWeight.w900))),Text('ID: $userIdKu',style:const TextStyle(color:Colors.white60,fontSize:12)),const SizedBox(height:4),Container(padding:const EdgeInsets.symmetric(horizontal:8,vertical:3),decoration:BoxDecoration(color:Colors.black38,borderRadius:BorderRadius.circular(999),border:Border.all(color:Colors.white24)),child:const Text('Belum Dibuka',style:TextStyle(color:Colors.white70,fontSize:11,fontWeight:FontWeight.w700)))]))),
InkWell(onTap:()=>_beli(t),borderRadius:BorderRadius.circular(999),child:Container(padding:const EdgeInsets.symmetric(horizontal:10,vertical:8),decoration:BoxDecoration(color:t.warna.withOpacity(.2),borderRadius:BorderRadius.circular(999),border:Border.all(color:t.warna)),child:Text('${_angka(t.harga)}/Bulan',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:12)))),
]))),
Expanded(child:PageView.builder(controller:_pc,onPageChanged:(i)=>setState(()=>_i=i),itemCount:_tiers.length,itemBuilder:(context,i)=>_halaman(_tiers[i],i))),
]))));}
}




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
final sd=await supa('GET','saldo?id=eq.$userIdKu&select=kacang');
if(sd is List&&sd.isNotEmpty){berlianMerahKu=int.tryParse('${sd[0]['kacang']}')??berlianMerahKu;kacangKu=berlianMerahKu;}
}catch(_){}}
Future<void> simpanPanelServer()async{try{
await Supabase.instance.client.rpc('ubah_panel',params:{
'p_tiger':slotPeluang.round(),'p_jungle':slotPeluang.round(),
'p_max':slotMaxWin,'p_tiger_on':slotNyala,'p_jungle_on':slotNyala});
}catch(_){}}
Widget simbolGambar(String h,double uk){
const m={'macan':'macan','t7':'t7','ampau':'ampau','ceri':'ceri','lonceng':'lonceng','koin':'koin','berlian':'berlian_merah','10':'s10','J':'sJ','Q':'sQ','K':'sK','A':'sA','singa':'singa','gorila':'images/scatter_kitsune_jungle','buaya':'buaya','badak':'badak','gajah':'gajah','WILD':'images/wild_kitsune_jungle','gurita':'images/wild_kitsune_ocean','kerang':'images/scatter_kitsune_ocean'};
return Image.asset('assets/${m[h]??h}.webp',width:uk,height:uk,fit:BoxFit.cover,cacheWidth:(uk*1.5).round(),filterQuality:FilterQuality.medium,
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
final jumlah=widget.antisipasi?16:10;
strip=[...o.akhir,for(int i=0;i<jumlah;i++)widget.simbol[r.nextInt(widget.simbol.length)],...widget.akhir];
jalan=true;c.duration=Duration(milliseconds:widget.durasiMs+(widget.antisipasi?700:0));
c.forward(from:0).whenComplete((){if(mounted)setState((){jalan=false;strip=widget.akhir;});});}}
@override void dispose(){c.dispose();super.dispose();}
@override Widget build(BuildContext context){
final total=(strip.length-3)*widget.tinggiSel;
return Container(height:widget.tinggiSel*3,clipBehavior:Clip.antiAlias,
decoration:BoxDecoration(color:widget.latar,borderRadius:BorderRadius.circular(10),
border:Border.all(color:widget.antisipasi&&jalan?const Color(0xFFFFD700):Colors.transparent,width:3),
boxShadow:widget.antisipasi&&jalan?[const BoxShadow(color:Colors.amber,blurRadius:18)]:null),
child:RepaintBoundary(child:AnimatedBuilder(animation:c,
child:Column(children:[for(final h in strip)SizedBox(height:widget.tinggiSel,child:Center(child:simbolGambar(h,widget.tinggiSel*0.92)))]),
builder:(_,anak){final t=Curves.easeOutQuart.transform(c.value);return Transform.translate(offset:Offset(0,-total*t),child:anak);})));}}
String labelWin(int menang,int taruhan)=>menang<=0?'':menang>=taruhan*50?'JACKPOT':menang>=taruhan*25?'MEGA WIN':menang>=taruhan*10?'BIG WIN':'WIN';

class SelTiger extends StatefulWidget{final List<String> simbol;final String akhir;final int spinKe;final int durasiMs;final bool antisipasi;final double tinggiSel;final bool sorot;final bool redup;final bool kunci;
const SelTiger({super.key,required this.simbol,required this.akhir,required this.spinKe,required this.durasiMs,this.antisipasi=false,required this.tinggiSel,this.sorot=false,this.redup=false,this.kunci=false});
@override State<SelTiger> createState()=>_SelTigerState();}
class _SelTigerState extends State<SelTiger> with SingleTickerProviderStateMixin{
late final AnimationController c=AnimationController(vsync:this);List<String> strip=[];bool jalan=false;
@override void initState(){super.initState();strip=[widget.akhir];}
@override void didUpdateWidget(SelTiger o){super.didUpdateWidget(o);
  if(o.spinKe!=widget.spinKe&&widget.spinKe>0){
    if(widget.kunci){strip=[widget.akhir];jalan=false;return;}
    final r=Random(widget.spinKe*7919+widget.akhir.hashCode+widget.durasiMs);
    final jumlah=min((widget.durasiMs/170).round(),10)+(widget.antisipasi?4:0);
    strip=[widget.akhir,for(int i=0;i<jumlah;i++)widget.simbol[r.nextInt(widget.simbol.length)],o.akhir];
    jalan=true;c.duration=Duration(milliseconds:widget.durasiMs+(widget.antisipasi?800:0));
    c.forward(from:0).whenComplete((){if(mounted)setState((){jalan=false;strip=[widget.akhir];});});
  }}
@override void dispose(){c.dispose();super.dispose();}
String aset(String h){if(h=='macan')return 'assets/images/wild_kitsune_tiger.webp';if(h=='ampau')return 'assets/images/scatter_kitsune_tiger.webp';if(h=='berlian')return 'assets/berlian_merah.webp';return 'assets/$h.webp';}
Widget gambar(String h,double uk){
  if(h=='kosong')return Container(width:uk*0.42,height:uk*0.42,decoration:BoxDecoration(shape:BoxShape.circle,border:Border.all(color:const Color(0xFFD6A419).withOpacity(0.35),width:3)));
  return Image.asset(aset(h),width:uk,height:uk,fit:BoxFit.cover,cacheWidth:(uk*1.5).round(),filterQuality:FilterQuality.low);}
@override Widget build(BuildContext context){
  final total=(strip.length-1)*widget.tinggiSel;final nyala=!jalan&&(widget.sorot||widget.kunci);
  return Container(height:widget.tinggiSel,clipBehavior:Clip.antiAlias,
    decoration:BoxDecoration(borderRadius:BorderRadius.circular(14),gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:nyala?[const Color(0xFFFF2E88),const Color(0xFF7C3AED)]:[const Color(0xFF5B21B6),const Color(0xFF2A0A54)]),
      border:Border.all(color:(widget.kunci||nyala||(widget.antisipasi&&jalan))?const Color(0xFFFFD700):const Color(0xFF8B5CF6),width:(widget.kunci||nyala||(widget.antisipasi&&jalan))?3:1.5),
      boxShadow:nyala?[BoxShadow(color:Colors.amber.withOpacity(0.75),blurRadius:14)]:null),
    child:Stack(children:[
      RepaintBoundary(child:AnimatedBuilder(animation:c,
        child:Column(children:[for(int i=0;i<strip.length;i++)Container(height:widget.tinggiSel,alignment:Alignment.center,
          child:(!jalan&&widget.redup)?Opacity(opacity:0.32,child:gambar(strip[i],widget.tinggiSel*0.92)):gambar(strip[i],widget.tinggiSel*0.92))]),
        builder:(_,anak){final x=c.value;var t=const Cubic(0.1,0.72,0.16,1).transform(x);
          if(x>0.86&&x<1)t+=sin((x-0.86)/0.14*pi)*0.010;
          final regang=jalan?1.0:1.0;
          return Transform.translate(offset:Offset(0,-total*(1-t)),child:anak);})),
      if(!jalan&&widget.akhir=='macan')Positioned(bottom:2,left:0,right:0,child:Center(child:Container(
        padding:const EdgeInsets.symmetric(horizontal:7,vertical:1),
        decoration:BoxDecoration(color:const Color(0xFF991B1B),borderRadius:BorderRadius.circular(99),border:Border.all(color:const Color(0xFFFFD700))),
        child:const Text('WILD',style:TextStyle(color:Colors.white,fontSize:10,fontWeight:FontWeight.w900,letterSpacing:1))))),
    ]));}}
class SlotPage extends StatefulWidget{const SlotPage({super.key});@override State<SlotPage> createState()=>_SlotPageState();}
class _SlotPageState extends State<SlotPage>{int putaran=0;
@override void initState(){super.initState();mulaiMusikTiger();hasil.shuffle();muatPanelServer().then((_){if(mounted)setState((){});});}
@override void dispose(){stopMusikTiger();super.dispose();}
static const simbol=['macan','ampau','hoki','koin','berlian','lentera','lonceng','ceri'];static const kolam=['ampau','hoki','koin','koin','berlian','berlian','lentera','lentera','lonceng','lonceng','ceri','ceri','ceri','macan'];static const garis=[[0,1,2],[3,4,5],[6,7,8],[0,3,6],[1,4,7],[2,5,8],[0,4,8],[2,4,6]];
static const bayar={'macan':250,'ampau':100,'hoki':25,'koin':10,'berlian':8,'lentera':5,'lonceng':5,'ceri':3};
List<String> hasil=['macan','ampau','koin','ceri','lonceng','berlian','koin','ampau','macan'];
static const daftarBet=[100,250,500,1000,2500,5000,10000,20000,40000];int idxBet=0;int get taruhan=>daftarBet[idxBet];int menang=0;bool muter=false;bool auto=false;bool turbo=false;int spinKe=0;bool antisipasi=false;Set<int> menangSel={};Set<int> kunciSel={};String banner='';int putaranMs=1400;Timer? musikTimer;int nadaKe=0;

  bool garisMenang(List<String> h,List<int> g){String? s;for(final i in g){if(h[i]!='macan'&&h[i]!='kosong'){s=h[i];break;}}if(s==null)return g.every((i)=>h[i]=='macan');return g.every((i)=>h[i]==s||h[i]=='macan');}
  Set<int> selMenang(List<String> h){final s=<int>{};for(final g in garis)if(garisMenang(h,g))s.addAll(g);return s;}
  void rusakGaris(List<String> h,Random r,[Set<int> aman=const{}]){const isi=['ceri','lonceng','lentera','berlian','koin','hoki'];int buruk()=>garis.where((g)=>garisMenang(h,g)&&!g.every(aman.contains)).length;for(int ulang=0;ulang<80&&buruk()>0;ulang++){bool berubah=false;for(final g in garis){if(!garisMenang(h,g)||g.every(aman.contains))continue;final calon=g.where((i)=>!aman.contains(i)).toList()..shuffle(r);for(final i in calon){final lama=h[i];final sebelum=buruk();bool ketemu=false;final pilihan=[...isi]..shuffle(r);for(final baru in pilihan){if(baru==lama)continue;h[i]=baru;if(buruk()<sebelum){ketemu=true;break;}}if(ketemu){berubah=true;break;}else{h[i]=lama;}}}if(!berubah)break;}}
  String simbolMenang(int rasio){String sWin='ceri';int beda=99999;bayar.forEach((k,v){if(k=='macan'&&rasio<100)return;if((v-rasio).abs()<beda){beda=(v-rasio).abs();sWin=k;}});return sWin;}
  List<String> buatHasil(int menangServer,Random r){
    if(menangServer<=0){final h=[for(int i=0;i<9;i++)kolam[r.nextInt(kolam.length)]];rusakGaris(h,r);return h;}
    final rasio=menangServer~/taruhan;final sWin=simbolMenang(rasio);
    if(rasio>=100)return [for(int i=0;i<9;i++)(i%3==1&&r.nextBool())?'macan':sWin];
    final g=garis[r.nextInt(garis.length)];final h=[for(int i=0;i<9;i++)kolam[r.nextInt(kolam.length)]];
    for(int k=0;k<3;k++)h[g[k]]=(k==2&&r.nextBool())?'macan':sWin;
    rusakGaris(h,r,g.toSet());return h;
  }
  List<String> buatHasilFitur(int menangServer,Random r,String sFitur){const isi=['ceri','lonceng','lentera','berlian','koin','hoki'];final h=[for(int i=0;i<9;i++)isi[r.nextInt(isi.length)]];if(menangServer>0){final g=garis[r.nextInt(garis.length)];for(int k=0;k<3;k++)h[g[k]]=(k==1&&r.nextBool())?'macan':sFitur;rusakGaris(h,r,g.toSet());final sisa=[for(int i=0;i<9;i++)if(!g.contains(i))i]..shuffle(r);int tambah=r.nextInt(3);for(final i in sisa){if(tambah<=0)break;final lama=h[i];h[i]=r.nextBool()?'macan':sFitur;if(garis.any((x)=>!x.every(g.toSet().contains)&&garisMenang(h,x))){h[i]=lama;}else{tambah--;}}}else{rusakGaris(h,r);final posisi=[0,1,2,3,4,5,6,7,8]..shuffle(r);int pasang=0;for(final i in posisi){if(pasang>=4)break;final lama=h[i];h[i]=pasang.isEven?'macan':sFitur;if(selMenang(h).isNotEmpty){h[i]=lama;}else{pasang++;}}}return h;}
  void mulaiMusikTiger(){stopMusik();musikTimer?.cancel();const nada=[1.26,1.5,1.68,1.5,1.26,1.12,1.26,1.0,1.12,1.26,1.5,1.26,1.12,1.0,1.12,1.26,1.5,1.68,2.0,1.68,1.5,1.26,1.5,1.68,1.5,1.26,1.12,1.26,1.12,1.0,1.12,1.0];
    musikTimer=Timer.periodic(const Duration(milliseconds:380),(t){if(!mounted){t.cancel();return;}bunyiSlot(nada[nadaKe%nada.length],0.07,true);if(nadaKe%8==0)bunyiSlot(0.45,0.22,true);if(nadaKe%4==2)bunyiSlot(0.56,0.10,true);nadaKe++;});}
  void stopMusikTiger(){musikTimer?.cancel();stopMusik();}
  void suaraGong(){bunyiSlot(0.42,1);bunyiSlot(0.63,0.7);bunyiSlot(0.84,0.5);}
  Future<void> suaraReelTiger()async{final awal=turbo?620:putaranMs;final jeda=turbo?90:300;
    for(int i=0;i<3;i++){
      if(i==2&&antisipasi){await Future.delayed(Duration(milliseconds:jeda));for(int k=0;k<4;k++){if(!mounted)return;bunyiSlot(0.38+k*0.09,0.85);await Future.delayed(const Duration(milliseconds:190));}}
      else{await Future.delayed(Duration(milliseconds:i==0?awal:jeda));}
      if(!mounted)return;bunyiSlot(0.62+i*0.13,1);
    }}
  Future<void> spin()async{if(muter)return;if(!slotNyala){auto=false;return;}
    if(berlianMerahKu<taruhan){auto=false;ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Saldo kacang tidak cukup, tukar dulu')));return;}
    int menangServer=0;int saldoServer=berlianMerahKu;final r0=Random();setState((){muter=true;menang=0;menangSel={};kunciSel={};banner='';putaranMs=900;hasil=[for(int i=0;i<9;i++)kolam[r0.nextInt(kolam.length)]];spinKe++;});bunyiSlot(0.45,0.45);
    try{final rs=await Supabase.instance.client.rpc('spin_game_kacang',params:{'p_id':userIdKu,'p_nama_game':'tiger','p_taruhan':taruhan});
      menangServer=(rs['menang'] as num).toInt();saldoServer=(rs['saldo'] as num).toInt();
    }catch(e){if(mounted){setState(()=>muter=false);ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Spin gagal: $e')));}return;}
    final r=Random();final rasio=menangServer~/taruhan;final fitur=r.nextInt(100)==0;final full=rasio>=100;
    antisipasi=menangServer>=taruhan*10;
    Future<void> tungguReel()async{await Future.delayed(Duration(milliseconds:(turbo?800:putaranMs+600)+(antisipasi?800:0)));}
    if(!fitur){
      final h=buatHasil(menangServer,r);
      setState((){muter=true;menang=0;menangSel={};kunciSel={};banner='';putaranMs=900;hasil=h;spinKe++;berlianMerahKu=saldoServer-menangServer;kacangKu=berlianMerahKu;});
      bunyiSlot(0.45,0.45);suaraReelTiger();await tungguReel();
      if(!mounted){berlianMerahKu=saldoServer;kacangKu=saldoServer;return;}
      setState((){menang=menangServer;berlianMerahKu=saldoServer;kacangKu=saldoServer;muter=false;antisipasi=false;menangSel=selMenang(h);banner=full?'FULL x10':'';});
      suaraMenang(menangServer,taruhan);if(full)suaraGong();
    }else{
      final sFitur=menangServer>0?simbolMenang(rasio):'ampau';
      final hFinal=buatHasilFitur(menangServer,r,sFitur);
      final terkunci=[for(int i=0;i<9;i++)if(hFinal[i]==sFitur||hFinal[i]=='macan')i]..shuffle(r);
      final tahap1=terkunci.take((terkunci.length/3).ceil()).toSet();
      final tahap2=terkunci.take((terkunci.length*2/3).ceil()).toSet();
      List<String> papan(Set<int> kunci,bool kosong){final pool=kolam.where((x)=>x!=sFitur&&x!='macan').toList();
        return [for(int i=0;i<9;i++)kunci.contains(i)?hFinal[i]:(kosong?'kosong':pool[r.nextInt(pool.length)])];}
      setState((){muter=true;menang=0;menangSel={};kunciSel={};banner='';putaranMs=900;hasil=papan(tahap1,false);spinKe++;berlianMerahKu=saldoServer-menangServer;kacangKu=berlianMerahKu;});
      bunyiSlot(0.45,0.45);suaraReelTiger();await tungguReel();
      if(!mounted){berlianMerahKu=saldoServer;kacangKu=saldoServer;return;}
      setState((){banner='FITUR MACAN';kunciSel=tahap1;hasil=papan(tahap1,true);});suaraGong();
      await Future.delayed(const Duration(milliseconds:1000));if(!mounted)return;
      setState((){putaranMs=900;hasil=papan(tahap2,true);spinKe++;kunciSel=tahap1;});
      suaraReelTiger();await tungguReel();if(!mounted)return;
      setState((){kunciSel=tahap2;});suaraGong();
      await Future.delayed(const Duration(milliseconds:700));if(!mounted)return;
      setState((){hasil=hFinal;spinKe++;kunciSel=tahap2;});
      suaraReelTiger();await tungguReel();
      if(!mounted){berlianMerahKu=saldoServer;kacangKu=saldoServer;return;}
      setState((){menang=menangServer;berlianMerahKu=saldoServer;kacangKu=saldoServer;muter=false;antisipasi=false;menangSel=selMenang(hFinal);banner='FITUR MACAN';kunciSel={};});
      suaraMenang(menangServer,taruhan);
    }
    if(auto&&mounted){await Future.delayed(const Duration(milliseconds:350));spin();}
  }
Widget chip(int t,Color c)=>InkWell(onTap:(){if(muter)return;setState((){int i=daftarBet.indexOf(t);idxBet=i<0?0:i;});},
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
Image.asset('assets/tiger_logo.webp',height:64),Image.asset('assets/images/logo_kitsune_game.webp',height:52),const Spacer(),IconButton(onPressed:()=>showDialog(context:context,builder:(c)=>AlertDialog(backgroundColor:const Color(0xFF1E0B33),title:const Text('Cara Main',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w900)),content:const Text('8 garis menang: 3 mendatar, 3 tegak, 2 diagonal.\nWILD mengganti semua simbol.\n\nWILD x250\nAmpau x100\nHoki x25\nKoin x10\nBerlian x8\nLentera x5\nLonceng x5\nCeri x3',style:TextStyle(color:Colors.white,height:1.5)),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('Tutup'))])),icon:const Icon(Icons.info_outline,color:Colors.white)),tombolGarisTiga(context),
Container(padding:const EdgeInsets.symmetric(horizontal:14,vertical:7),
decoration:BoxDecoration(color:Colors.black54,borderRadius:BorderRadius.circular(99),border:Border.all(color:const Color(0xFFFFD700))),
child:Row(mainAxisSize:MainAxisSize.min,children:[logoKacang(22),const SizedBox(width:6),Text('$berlianMerahKu',style:const TextStyle(color:Colors.white,fontSize:17,fontWeight:FontWeight.w900))])),
if(sayaAdmin)IconButton(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const SlotPanel())),icon:const Icon(Icons.settings,color:Color(0xFFFFD700),size:28))]),
const SizedBox(height:8),SizedBox(height:42,child:Center(child:banner.isEmpty?const SizedBox.shrink():Container(padding:const EdgeInsets.symmetric(horizontal:18,vertical:7),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFFEF4444),Color(0xFF991B1B)]),borderRadius:BorderRadius.circular(99),border:Border.all(color:const Color(0xFFFFD700),width:2),boxShadow:[BoxShadow(color:Colors.amber.withOpacity(0.8),blurRadius:18)]),child:Row(mainAxisSize:MainAxisSize.min,children:[Image.asset('assets/macan.webp',height:26),const SizedBox(width:8),Text(banner,style:const TextStyle(color:Colors.white,fontSize:19,fontWeight:FontWeight.w900,letterSpacing:1))])))),
Container(padding:const EdgeInsets.all(6),
decoration:BoxDecoration(borderRadius:BorderRadius.circular(18),
gradient:const LinearGradient(colors:[Color(0xFFFFD700),Color(0xFFB45309),Color(0xFFFFD700)]),
boxShadow:[BoxShadow(color:Colors.amber.withOpacity(muter?0.9:0.45),blurRadius:muter?30:16)]),
child:Container(padding:const EdgeInsets.all(4),decoration:BoxDecoration(color:const Color(0xFFFFF3C4),borderRadius:BorderRadius.circular(14)),
child:Row(children:[for(int col=0;col<3;col++)Expanded(child:Padding(padding:const EdgeInsets.symmetric(horizontal:2),
child:Column(children:[for(int baris=0;baris<3;baris++)SelTiger(simbol:kolam,akhir:hasil[baris*3+col],spinKe:spinKe,durasiMs:(turbo?620:putaranMs)+col*(turbo?90:300),antisipasi:antisipasi&&col==2,tinggiSel:sel,sorot:menangSel.contains(baris*3+col),redup:menangSel.isNotEmpty&&!menangSel.contains(baris*3+col),kunci:kunciSel.contains(baris*3+col))])))]))),
SizedBox(height:86,child:Center(child:menang>0?Column(mainAxisAlignment:MainAxisAlignment.center,children:[
Text(labelWin(menang,taruhan),style:const TextStyle(color:Color(0xFFFFD700),fontSize:38,fontWeight:FontWeight.w900,shadows:[Shadow(color:Colors.black,blurRadius:12)])),
TweenAnimationBuilder<int>(tween:IntTween(begin:0,end:menang),duration:const Duration(milliseconds:650),builder:(_,nilai,__)=>Text('+$nilai',style:const TextStyle(color:Colors.white,fontSize:30,fontWeight:FontWeight.w900,shadows:[Shadow(color:Colors.black,blurRadius:12)])))])
:const Text('WIN  0',style:TextStyle(color:Colors.white70,fontSize:22,fontWeight:FontWeight.w900)))),
const Spacer(),
Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,crossAxisAlignment:CrossAxisAlignment.end,children:[
Column(children:[InkWell(onTap:(slotTurboBoleh&&!muter)?()=>setState(()=>turbo=!turbo):null,
child:CircleAvatar(radius:34,backgroundColor:turbo?const Color(0xFFFFD700):Colors.black54,
child:Text('TURBO',textAlign:TextAlign.center,style:TextStyle(color:turbo?Colors.black:Colors.white,fontWeight:FontWeight.w900,fontSize:11)))),
const SizedBox(height:8),
Row(children:[IconButton(onPressed:(muter||idxBet==0)?null:()=>setState(()=>idxBet--),icon:const Icon(Icons.remove_circle,color:Colors.amber)),
Text('BET\n$taruhan',textAlign:TextAlign.center,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900)),
IconButton(onPressed:(muter||idxBet>=daftarBet.length-1)?null:()=>setState(()=>idxBet++),icon:const Icon(Icons.add_circle,color:Colors.amber))])]),
InkWell(onTap:muter?null:spin,child:Container(width:118,height:118,alignment:Alignment.center,
decoration:BoxDecoration(shape:BoxShape.circle,border:Border.all(color:const Color(0xFFFFD700),width:5),
gradient:RadialGradient(colors:muter?[const Color(0xFF9CA3AF),const Color(0xFF4B5563)]:[const Color(0xFFEF4444),const Color(0xFF991B1B)]),
boxShadow:[BoxShadow(color:Colors.amber.withOpacity(.85),blurRadius:28)]),
child:const Text('SPIN',style:const TextStyle(color:Colors.white,fontSize:30,fontWeight:FontWeight.w900,letterSpacing:1)))),
Column(children:[InkWell(onTap:slotAutoBoleh?(){setState(()=>auto=!auto);if(auto)spin();}:null,
child:CircleAvatar(radius:34,backgroundColor:auto?const Color(0xFFFFD700):Colors.black54,
child:Text('AUTO',textAlign:TextAlign.center,style:TextStyle(color:auto?Colors.black:Colors.white,fontWeight:FontWeight.w900,fontSize:11)))),
const SizedBox(height:8),
TextButton(onPressed:muter?null:()=>setState(()=>idxBet=daftarBet.length-1),child:const Text('MAX BET',style:TextStyle(color:Color(0xFFFFD700),fontWeight:FontWeight.w900)))]),
])])))));}}



// ===== OCEAN HUNT =====
class ReelOcean extends StatefulWidget{
  final List<String> simbol;final List<String> akhir;final int spinKe;
  final int durasiMs;final bool antisipasi;final double tinggiSel;final List<bool> sorot;final Color latar;final Color sorotWarna;
  const ReelOcean({super.key,required this.simbol,required this.akhir,required this.spinKe,required this.durasiMs,this.antisipasi=false,required this.tinggiSel,required this.sorot,this.latar=const Color(0xFF2A0050),this.sorotWarna=const Color(0xFFFF2E88)});
  @override State<ReelOcean> createState()=>_ReelOceanState();}
class _ReelOceanState extends State<ReelOcean> with SingleTickerProviderStateMixin{
  late final AnimationController c=AnimationController(vsync:this);
  List<String> strip=[];bool jalan=false;
  @override void initState(){super.initState();strip=widget.akhir;}
  @override void didUpdateWidget(ReelOcean o){super.didUpdateWidget(o);
    if(o.spinKe!=widget.spinKe&&widget.spinKe>0){
      final r=Random(widget.spinKe*7919+widget.akhir.join().hashCode);
      final jumlah=min((widget.durasiMs/170).round(),10)+(widget.antisipasi?4:0);
      strip=[...widget.akhir,for(int i=0;i<jumlah;i++)widget.simbol[r.nextInt(widget.simbol.length)],...o.akhir];
      jalan=true;c.duration=Duration(milliseconds:widget.durasiMs+(widget.antisipasi?800:0));
      c.forward(from:0).whenComplete((){if(mounted)setState((){jalan=false;strip=widget.akhir;});});}}
  @override void dispose(){c.dispose();super.dispose();}
  Widget gambar(String h,double uk){
    final huruf=['10','J','Q','K','A'].contains(h);
    return Image.asset(huruf?'assets/s$h.webp':'assets/$h.webp',width:uk,height:uk,fit:BoxFit.contain,cacheWidth:(uk*1.5).round(),filterQuality:FilterQuality.low);}
  @override Widget build(BuildContext context){
  Widget pil({required Widget isi,Color? warna,VoidCallback? tap})=>InkWell(onTap:tap,borderRadius:BorderRadius.circular(99),child:Container(height:52,padding:const EdgeInsets.symmetric(horizontal:10),alignment:Alignment.center,decoration:BoxDecoration(color:warna??const Color(0xFF2A0A54),borderRadius:BorderRadius.circular(99),border:Border.all(color:const Color(0xFFFFD700),width:1.5)),child:isi));
  return Scaffold(backgroundColor:Colors.transparent,body:Container(
   decoration:const BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[Color(0xFF7C3AED),Color(0xFF3B0764),Color(0xFF1E0B33)]),borderRadius:BorderRadius.vertical(top:Radius.circular(28)),border:Border(top:BorderSide(color:Color(0xFFFFD700),width:2.5))),
   child:SafeArea(top:false,child:LayoutBuilder(builder:(c,batas){
    final sel=((batas.maxWidth-78)/3).clamp(64.0,112.0);
    return Padding(padding:const EdgeInsets.fromLTRB(14,6,14,12),child:Column(children:[
     Row(children:[
      IconButton(onPressed:()=>showDialog(context:context,builder:(c)=>AlertDialog(backgroundColor:const Color(0xFF1E0B33),title:const Text('Cara Main',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w900)),content:const Text('8 garis menang: 3 mendatar, 3 tegak, 2 diagonal.\nWILD mengganti semua simbol.\n\nWILD x250\nAmpau x100\nHoki x25\nKoin x10\nBerlian x8\nLentera x5\nLonceng x5\nCeri x3',style:TextStyle(color:Colors.white,height:1.5)),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('Tutup'))])),icon:const Icon(Icons.info_outline,color:Colors.white)),
      Expanded(child:Center(child:Image.asset('assets/tiger_logo.webp',height:56,fit:BoxFit.contain))),
      if(sayaAdmin)IconButton(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const SlotPanel())),icon:const Icon(Icons.settings,color:Color(0xFFFFD700),size:24)),
      IconButton(onPressed:()=>Navigator.pop(context),icon:const Icon(Icons.close,color:Colors.white,size:28))]),
     SizedBox(height:30,child:Center(child:banner.isEmpty?const SizedBox.shrink():Container(padding:const EdgeInsets.symmetric(horizontal:16,vertical:4),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFFEF4444),Color(0xFF991B1B)]),borderRadius:BorderRadius.circular(99),border:Border.all(color:const Color(0xFFFFD700),width:2)),child:Text(banner,style:const TextStyle(color:Colors.white,fontSize:16,fontWeight:FontWeight.w900,letterSpacing:1))))),
     Stack(alignment:Alignment.center,children:[
      Container(padding:const EdgeInsets.all(7),decoration:BoxDecoration(borderRadius:BorderRadius.circular(22),gradient:const LinearGradient(colors:[Color(0xFFFFD700),Color(0xFFB45309),Color(0xFFFFD700)]),boxShadow:[BoxShadow(color:Colors.amber.withOpacity(muter?0.9:0.45),blurRadius:muter?30:16)]),
       child:Container(padding:const EdgeInsets.all(5),decoration:BoxDecoration(color:const Color(0xFF2A0A54),borderRadius:BorderRadius.circular(17)),
        child:Row(children:[for(int col=0;col<3;col++)Expanded(child:Column(children:[for(int baris=0;baris<3;baris++)Padding(padding:const EdgeInsets.all(3),child:SelTiger(simbol:kolam,akhir:hasil[baris*3+col],spinKe:spinKe,durasiMs:(turbo?620:putaranMs)+col*(turbo?90:300),antisipasi:antisipasi&&col==2,tinggiSel:sel,sorot:menangSel.contains(baris*3+col),redup:menangSel.isNotEmpty&&!menangSel.contains(baris*3+col),kunci:kunciSel.contains(baris*3+col)))]))]))),
      if(menang>0)Container(padding:const EdgeInsets.symmetric(horizontal:22,vertical:10),decoration:BoxDecoration(color:Colors.black.withOpacity(0.72),borderRadius:BorderRadius.circular(20),border:Border.all(color:const Color(0xFFFFD700),width:2)),
       child:Column(mainAxisSize:MainAxisSize.min,children:[Text(labelWin(menang,taruhan),style:const TextStyle(color:Color(0xFFFFD700),fontSize:34,fontWeight:FontWeight.w900)),
        TweenAnimationBuilder<int>(tween:IntTween(begin:0,end:menang),duration:const Duration(milliseconds:650),builder:(_,nilai,__)=>Text('+$nilai',style:const TextStyle(color:Colors.white,fontSize:26,fontWeight:FontWeight.w900)))]))]),
     const SizedBox(height:12),
     Row(children:[
      Expanded(flex:4,child:pil(isi:Row(mainAxisAlignment:MainAxisAlignment.center,children:[logoKacang(24),const SizedBox(width:6),Flexible(child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('Saldo Kacang',style:TextStyle(color:Colors.white70,fontSize:10,fontWeight:FontWeight.w700)),Text('$berlianMerahKu',maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(color:Colors.white,fontSize:17,fontWeight:FontWeight.w900))]))]))),
      const SizedBox(width:8),
      Expanded(flex:5,child:pil(isi:Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[
       InkWell(onTap:(muter||idxBet==0)?null:()=>setState(()=>idxBet--),child:const CircleAvatar(radius:15,backgroundColor:Color(0xFF4C1D95),child:Icon(Icons.remove,color:Colors.white,size:18))),
       Column(mainAxisSize:MainAxisSize.min,children:[const Text('Taruhan',style:TextStyle(color:Colors.white70,fontSize:10,fontWeight:FontWeight.w700)),Text('$taruhan',style:const TextStyle(color:Colors.white,fontSize:17,fontWeight:FontWeight.w900))]),
       InkWell(onTap:(muter||idxBet>=daftarBet.length-1)?null:()=>setState(()=>idxBet++),child:const CircleAvatar(radius:15,backgroundColor:Color(0xFFFF2E88),child:Icon(Icons.add,color:Colors.white,size:18)))]))),
      const SizedBox(width:8),
      Expanded(flex:3,child:pil(warna:auto?const Color(0xFFFFD700):const Color(0xFFFF2E88),tap:slotAutoBoleh?(){setState(()=>auto=!auto);if(auto)spin();}:null,isi:Row(mainAxisAlignment:MainAxisAlignment.center,children:[Icon(Icons.autorenew,color:auto?Colors.black:Colors.white,size:19),const SizedBox(width:4),Text('AUTO',style:TextStyle(color:auto?Colors.black:Colors.white,fontSize:15,fontWeight:FontWeight.w900))])))]),
     SizedBox(height:30,child:Row(mainAxisAlignment:MainAxisAlignment.center,children:[
      TextButton(onPressed:(slotTurboBoleh&&!muter)?()=>setState(()=>turbo=!turbo):null,child:Text('TURBO',style:TextStyle(color:turbo?const Color(0xFFFFD700):Colors.white60,fontWeight:FontWeight.w900,fontSize:12))),
      TextButton(onPressed:muter?null:()=>setState(()=>idxBet=daftarBet.length-1),child:const Text('MAX BET',style:TextStyle(color:Colors.white60,fontWeight:FontWeight.w900,fontSize:12))),
      if(menang==0)const Text('WIN 0',style:TextStyle(color:Colors.white38,fontWeight:FontWeight.w900,fontSize:12))])),
     InkWell(onTap:muter?null:spin,borderRadius:BorderRadius.circular(99),child:Container(height:60,width:double.infinity,alignment:Alignment.center,
      decoration:BoxDecoration(borderRadius:BorderRadius.circular(99),border:Border.all(color:const Color(0xFFFFD700),width:2.5),gradient:LinearGradient(colors:muter?[const Color(0xFF9CA3AF),const Color(0xFF4B5563)]:[const Color(0xFF4ADE80),const Color(0xFF16A34A)]),boxShadow:[BoxShadow(color:Colors.greenAccent.withOpacity(.55),blurRadius:22)]),
      child:Row(mainAxisAlignment:MainAxisAlignment.center,children:[const Text('SPIN',style:TextStyle(color:Colors.white,fontSize:30,fontWeight:FontWeight.w900,letterSpacing:2)),const SizedBox(width:10),Icon(Icons.autorenew,color:Colors.white,size:30)])))
    ]));
   }))));
 }
}

// ===== OCEAN HUNT =====
class ReelOcean extends StatefulWidget{
  final List<String> simbol;final List<String> akhir;final int spinKe;
  final int durasiMs;final bool antisipasi;final double tinggiSel;final List<bool> sorot;final Color latar;final Color sorotWarna;
  const ReelOcean({super.key,required this.simbol,required this.akhir,required this.spinKe,required this.durasiMs,this.antisipasi=false,required this.tinggiSel,required this.sorot,this.latar=const Color(0xFF2A0050),this.sorotWarna=const Color(0xFFFF2E88)});
  @override State<ReelOcean> createState()=>_ReelOceanState();}
class _ReelOceanState extends State<ReelOcean> with SingleTickerProviderStateMixin{
  late final AnimationController c=AnimationController(vsync:this);
  List<String> strip=[];bool jalan=false;
  @override void initState(){super.initState();strip=widget.akhir;}
  @override void didUpdateWidget(ReelOcean o){super.didUpdateWidget(o);
    if(o.spinKe!=widget.spinKe&&widget.spinKe>0){
      final r=Random(widget.spinKe*7919+widget.akhir.join().hashCode);
      final jumlah=min((widget.durasiMs/170).round(),10)+(widget.antisipasi?4:0);
      strip=[...widget.akhir,for(int i=0;i<jumlah;i++)widget.simbol[r.nextInt(widget.simbol.length)],...o.akhir];
      jalan=true;c.duration=Duration(milliseconds:widget.durasiMs+(widget.antisipasi?800:0));
      c.forward(from:0).whenComplete((){if(mounted)setState((){jalan=false;strip=widget.akhir;});});}}
  @override void dispose(){c.dispose();super.dispose();}
  Widget gambar(String h,double uk){
    final huruf=['10','J','Q','K','A'].contains(h);
    return Image.asset(huruf?'assets/s$h.webp':'assets/$h.webp',width:uk,height:uk,fit:BoxFit.contain,cacheWidth:(uk*1.5).round(),filterQuality:FilterQuality.low);}
  @override Widget build(BuildContext context){
    final total=(strip.length-3)*widget.tinggiSel;
    return Container(height:widget.tinggiSel*3,clipBehavior:Clip.antiAlias,
      decoration:BoxDecoration(color:widget.latar,
        border:Border.all(color:widget.antisipasi&&jalan?const Color(0xFFFFD700):const Color(0xFFB45309),width:widget.antisipasi&&jalan?3:1)),
      child:RepaintBoundary(child:AnimatedBuilder(animation:c,
        child:Column(children:[for(int i=0;i<strip.length;i++)
          Container(height:widget.tinggiSel,alignment:Alignment.center,
            decoration:(!jalan&&i<3&&widget.sorot[i])?BoxDecoration(color:widget.sorotWarna.withOpacity(0.33),
              border:Border.all(color:widget.sorotWarna,width:2.5)):null,
            child:(!jalan&&i<3&&widget.sorot.any((e)=>e)&&!widget.sorot[i])?Opacity(opacity:0.32,child:gambar(strip[i],widget.tinggiSel*0.92)):gambar(strip[i],widget.tinggiSel*0.92))]),
        builder:(_,anak){final x=c.value;var t=const Cubic(0.1,0.72,0.16,1).transform(x);if(x>0.86&&x<1)t+=sin((x-0.86)/0.14*pi)*0.010;final regang=jalan?1.0:1.0;
          return Transform.translate(offset:Offset(0,-total*(1-t)),child:anak);})));}}

class OceanPage extends StatefulWidget{const OceanPage({super.key});@override State<OceanPage> createState()=>_OceanPageState();}
class _OceanPageState extends State<OceanPage>{
  @override void initState(){super.initState();mulaiMusikOcean();hasil.shuffle();muatPanelServer().then((_){if(mounted)setState((){});});}
  @override void dispose(){auto=false;try{musikSlot.stop();}catch(_){}super.dispose();}
  static const simbol=['10','J','Q','K','A','penyu','buntal','kerang','hiu','angler','gurita'];
  static const bayar={'10':3,'J':3,'Q':4,'K':6,'A':5,'penyu':15,'buntal':20,'kerang':25,'hiu':50,'angler':50,'gurita':100};
  List<String> hasil=['J','buntal','Q','gurita','Q','buntal','10','A','10','K','K','A','10','K','10'];
  static const daftarBet=[150,300,750,1500,3000,6000,12000,20000];
  int idxBet=0;int get taruhan=>daftarBet[idxBet];
  int menang=0;bool muter=false;bool turbo=false;bool auto=false;int spinKe=0;bool antisipasi=false;
  Set<int> menangSel={};
  Future<void> spin()async{if(muter||!slotNyala){auto=false;return;}
    if(berlianMerahKu<taruhan){auto=false;ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Saldo kacang tidak cukup, tukar dulu')));return;}
    int menangServer=0;int saldoServer=berlianMerahKu;
    setState((){muter=true;menang=0;menangSel={};});bunyiSlot(0.45,0.45);
    try{final rs=await Supabase.instance.client.rpc('spin_game_kacang',params:{'p_id':userIdKu,'p_nama_game':'ocean','p_taruhan':taruhan});
      menangServer=(rs['menang'] as num).toInt();saldoServer=(rs['saldo'] as num).toInt();
    }catch(e){if(mounted){setState(()=>muter=false);ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Spin gagal: $e')));}return;}
    final r=Random();List<String> h;int barisWin=-1;
    if(menangServer>0){
      final baris=barisWin=r.nextInt(3);final rasio=menangServer~/taruhan;
      String sWin=simbol[0];int beda=99999;
      bayar.forEach((k,v){if((v-rasio).abs()<beda){beda=(v-rasio).abs();sWin=k;}});
      h=[for(int i=0;i<15;i++)simbol[r.nextInt(simbol.length)]];
      for(int col=0;col<3;col++)h[baris*5+col]=sWin;
      if(r.nextBool())h[baris*5+3]=sWin;
    }else{
      h=[for(int i=0;i<15;i++)simbol[r.nextInt(simbol.length)]];
    }
    for(int baris=0;baris<3;baris++){
      if(baris!=barisWin&&h[baris*5]==h[baris*5+1]&&h[baris*5+1]==h[baris*5+2])
        h[baris*5+2]=simbol[(simbol.indexOf(h[baris*5])+1)%simbol.length];}
    antisipasi=menangServer>=taruhan*10;
    setState((){hasil=h;spinKe++;berlianMerahKu=saldoServer-menangServer;kacangKu=berlianMerahKu;});
    suaraReelOcean();
    await Future.delayed(Duration(milliseconds:(turbo?1120:3050)+(antisipasi?800:0)));
    if(!mounted){berlianMerahKu=saldoServer;kacangKu=saldoServer;return;}
    setState((){menang=menangServer;berlianMerahKu=saldoServer;kacangKu=saldoServer;muter=false;antisipasi=false;
      menangSel=barisWin<0?{}:{for(int i=0;i<15;i++)if(hasil[i]==hasil[barisWin*5])i};});
    suaraMenang(menangServer,taruhan);
    if(auto&&mounted){await Future.delayed(const Duration(milliseconds:350));spin();}}

  Future<void> suaraReelOcean()async{final awal=turbo?650:1900;final jeda=turbo?90:260;for(int i=0;i<5;i++){await Future.delayed(Duration(milliseconds:i==0?awal:jeda+(i==4&&antisipasi?800:0)));if(!mounted)return;bunyiSlot(0.72+i*0.13,0.95);}}
  Widget tombolBulat(Widget isi,VoidCallback? tekan,{double uk=52,Color warna=const Color(0xFF7C3AED)}){
    return GestureDetector(onTap:tekan,child:Container(width:uk,height:uk,alignment:Alignment.center,
      decoration:BoxDecoration(shape:BoxShape.circle,color:tekan==null?Colors.grey.shade700:warna,
        border:Border.all(color:Colors.white24,width:2),
        boxShadow:[BoxShadow(color:Colors.black.withOpacity(0.4),blurRadius:6,offset:const Offset(0,3))]),
      child:isi));}
  @override Widget build(BuildContext context){
    final lebar=MediaQuery.of(context).size.width;
    final sel=((lebar-64)/5).clamp(46.0,74.0);
    return Scaffold(backgroundColor:const Color(0xFF1E0050),
      body:SafeArea(child:Column(children:[
        Expanded(child:Stack(children:[
          Positioned.fill(child:Image.asset('assets/ocean_bg.webp',fit:BoxFit.cover)),
          Positioned(top:8,left:8,child:tombolBulat(const Icon(Icons.arrow_back,color:Colors.white),()=>Navigator.pop(context),uk:42,warna:Colors.black54)),
          Positioned(top:8,left:58,child:tombolBulat(const Icon(Icons.menu,color:Colors.white),()=>tampilPengaturanSuara(context),uk:42,warna:Colors.black54)),Positioned(top:4,left:0,right:0,child:Center(heightFactor:1,child:Image.asset('assets/images/logo_kitsune_game.webp',height:72))),
        ])),
        Container(color:const Color(0xFF2A0050),padding:const EdgeInsets.symmetric(horizontal:14,vertical:7),
          child:Row(children:[
            logoKacang(24),
            const SizedBox(width:6),
            Text('$berlianMerahKu',style:const TextStyle(color:Colors.white,fontSize:18,fontWeight:FontWeight.bold)),
            const Spacer(),
            if(menang>0)Text('${labelWin(menang,taruhan)}  $menang',style:const TextStyle(color:Color(0xFFFFD700),fontSize:18,fontWeight:FontWeight.w900)),
          ])),
        Container(margin:const EdgeInsets.fromLTRB(8,6,8,0),padding:const EdgeInsets.fromLTRB(8,6,8,10),
          decoration:BoxDecoration(borderRadius:BorderRadius.circular(14),
            gradient:const LinearGradient(colors:[Color(0xFF4C1D95),Color(0xFF2A0050)],begin:Alignment.topCenter,end:Alignment.bottomCenter),
            border:Border.all(color:const Color(0xFFF59E0B),width:2)),
          child:Column(children:[
            Container(padding:const EdgeInsets.symmetric(horizontal:26,vertical:3),
              decoration:BoxDecoration(color:const Color(0xFF7C2D12),borderRadius:BorderRadius.circular(20),
                border:Border.all(color:const Color(0xFFF59E0B),width:1.5)),
              child:const Text('TREASURES',style:TextStyle(color:Color(0xFFFFE29A),fontSize:15,fontWeight:FontWeight.w900,letterSpacing:3))),
            const SizedBox(height:8),
            Row(mainAxisAlignment:MainAxisAlignment.center,children:[
              for(int col=0;col<5;col++)...[
                SizedBox(width:sel,child:ReelOcean(simbol:simbol,
                  akhir:[hasil[col],hasil[5+col],hasil[10+col]],
                  spinKe:spinKe,durasiMs:(turbo?650:1900)+col*(turbo?90:260),
                  antisipasi:col==4&&antisipasi,tinggiSel:sel,
                  sorot:[menangSel.contains(col),menangSel.contains(5+col),menangSel.contains(10+col)])),
                if(col<4)const SizedBox(width:4),
              ]]),
          ])),
        Padding(padding:const EdgeInsets.fromLTRB(12,12,12,14),child:Row(
          mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[
            tombolBulat(Icon(Icons.bolt,color:turbo?const Color(0xFFFFD700):Colors.white,size:28),
              (){setState(()=>turbo=!turbo);},uk:50),
            tombolBulat(const Icon(Icons.remove,color:Colors.white,size:28),
              (!muter&&idxBet>0)?(){setState(()=>idxBet--);}:null,uk:50),
            Column(mainAxisSize:MainAxisSize.min,children:[
              const Text('TOTAL BET',style:TextStyle(color:Colors.white70,fontSize:11,fontWeight:FontWeight.bold,letterSpacing:1)),
              Text('$taruhan',style:const TextStyle(color:Colors.white,fontSize:24,fontWeight:FontWeight.w900)),
            ]),
            tombolBulat(const Icon(Icons.add,color:Colors.white,size:28),
              (!muter&&idxBet<daftarBet.length-1)?(){setState(()=>idxBet++);}:null,uk:50),
            tombolBulat(Text(auto?'STOP':'AUTO',style:const TextStyle(color:Colors.white,fontSize:12,fontWeight:FontWeight.w900)),
              (){setState(()=>auto=!auto);if(auto)spin();},uk:50,warna:auto?const Color(0xFFDC2626):const Color(0xFF7C3AED)),
            GestureDetector(onTap:muter?null:spin,
              child:Container(width:82,height:82,alignment:Alignment.center,
                decoration:BoxDecoration(shape:BoxShape.circle,
                  gradient:RadialGradient(colors:muter?[Colors.grey.shade600,Colors.grey.shade800]:[const Color(0xFF4ADE80),const Color(0xFF15803D)]),
                  border:Border.all(color:Colors.white,width:3),
                  boxShadow:[BoxShadow(color:Colors.black.withOpacity(0.5),blurRadius:8,offset:const Offset(0,4))]),
                child:Text('SPIN',style:const TextStyle(color:Colors.white,fontSize:19,fontWeight:FontWeight.w900,letterSpacing:1)))),
          ])),
      ])));}
}

class JunglePage extends StatefulWidget{const JunglePage({super.key});
@override State<JunglePage> createState()=>_JunglePageState();}
class _JunglePageState extends State<JunglePage>{
@override void initState(){super.initState();mulaiMusikJungle();hasil.shuffle();muatPanelServer().then((_){if(mounted)setState((){});});}
@override void dispose(){try{jungleMusik.stop();}catch(_){}super.dispose();}
static const simbol=['10','J','Q','K','A','singa','gorila','buaya','badak','gajah','WILD'];
static const bayar={'10':3,'J':3,'Q':4,'K':6,'A':5,'singa':100,'gorila':50,'buaya':15,'badak':20,'gajah':25,'WILD':100};
List<String> hasil=['A','J','Q','WILD','K','badak','badak','A','Q','gorila','A','buaya','buaya','J','K'];
static const daftarBet=[150,300,600,1200,2000,5000,10000];int idxBet=0;int get taruhan=>daftarBet[idxBet];int menang=0;bool muter=false;bool turbo=false;int spinKe=0;bool antisipasi=false;
int jackpot=195125;Set<int> menangSel={};
Future<void> spin()async{if(muter||!slotNyala)return;
if(berlianMerahKu<taruhan){ScaffoldMessenger.of(context).showSnackBar(
const SnackBar(content:Text('Saldo kacang tidak cukup, tukar dulu')));return;}
int menangServer=0;int saldoServer=berlianMerahKu;setState((){muter=true;menang=0;menangSel={};});bunyiSlot(0.42,0.5);
try{final rs=await Supabase.instance.client.rpc('spin_game_kacang',params:{'p_id':userIdKu,'p_nama_game':'jungle','p_taruhan':taruhan});
menangServer=(rs['menang'] as num).toInt();saldoServer=(rs['saldo'] as num).toInt();
}catch(e){if(mounted){setState(()=>muter=false);ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Spin gagal: $e')));}return;}
final r=Random();List<String> h;int barisWin=-1;
if(menangServer>0){
final baris=barisWin=r.nextInt(3);final panjang=3;
final pilihan=['singa','gorila','gajah','badak','buaya','A','K','Q'];
final rasio=menangServer~/taruhan;String sWin=pilihan[0];int beda=99999;
for(final p in pilihan){if(((bayar[p]??0)-rasio).abs()<beda){beda=((bayar[p]??0)-rasio).abs();sWin=p;}}
h=[for(int i=0;i<15;i++)simbol[r.nextInt(simbol.length)]];
for(int col=0;col<panjang;col++)h[baris*5+col]=(col==1&&r.nextBool())?'WILD':sWin;
}else{
h=[for(int i=0;i<15;i++)simbol[r.nextInt(10)]];
for(int baris=0;baris<3;baris++){if(h[baris*5]==h[baris*5+1]&&h[baris*5+1]==h[baris*5+2])h[baris*5+2]=simbol[(simbol.indexOf(h[baris*5])+1)%10];}}
for(int b=0;b<3;b++){if(b!=barisWin&&h[b*5]==h[b*5+1]&&h[b*5+1]==h[b*5+2])h[b*5+2]=simbol[(simbol.indexOf(h[b*5])+1)%10];}
antisipasi=menangServer>=taruhan*10;
setState((){muter=true;menang=0;hasil=h;spinKe++;berlianMerahKu=saldoServer-menangServer;kacangKu=berlianMerahKu;jackpot+=taruhan~/10;});suaraReelJungle();
await Future.delayed(Duration(milliseconds:(turbo?1070:2820)+(antisipasi?800:0)));
if(!mounted){berlianMerahKu=saldoServer;kacangKu=saldoServer;return;}
setState((){menang=menangServer;berlianMerahKu=saldoServer;kacangKu=saldoServer;muter=false;antisipasi=false;menangSel=barisWin<0?{}:{for(int i=0;i<15;i++)if(hasil[i]==hasil[barisWin*5]||hasil[i]=='WILD')i};});
suaraMenang(menangServer,taruhan);}
Future<void> suaraReelJungle()async{final awal=turbo?620:1750;final jeda=turbo?90:240;for(int i=0;i<5;i++){if(i==4&&antisipasi){await Future.delayed(Duration(milliseconds:jeda));for(int k=0;k<4;k++){if(!mounted)return;bunyiSlot(0.38+k*0.09,0.85);await Future.delayed(const Duration(milliseconds:190));}}else{await Future.delayed(Duration(milliseconds:i==0?awal:jeda));}if(!mounted)return;bunyiSlot(0.62+i*0.13,1);}}
  Color warna(String x)=>x=='A'?Colors.red.shade400:x=='J'?Colors.green.shade400:
x=='Q'?Colors.pink.shade300:x=='K'?Colors.blue.shade300:Colors.white;

@override Widget build(BuildContext context)=>Scaffold(
body:Container(decoration:const BoxDecoration(image:DecorationImage(image:AssetImage('assets/jungle_bg.webp'),fit:BoxFit.cover)),


child:SafeArea(child:ListView(padding:const EdgeInsets.all(12),children:[
Row(children:[IconButton(onPressed:()=>Navigator.pop(context),
icon:const Icon(Icons.arrow_back,color:Colors.white)),
Container(padding:const EdgeInsets.symmetric(horizontal:12,vertical:6),
decoration:BoxDecoration(color:Colors.brown.shade800,borderRadius:BorderRadius.circular(12)),
child:Row(mainAxisSize:MainAxisSize.min,children:[Image.asset('assets/images/logo_kitsune_game.webp',height:34),const SizedBox(width:6),const Text('Jungle Hunt  ',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w900)),logoKacang(18),const SizedBox(width:5),Text('$berlianMerahKu',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900))])),
const Spacer(),tombolGarisTiga(context),
if(sayaAdmin)IconButton(onPressed:()=>Navigator.push(context,
MaterialPageRoute(builder:(_)=>const SlotPanel())),
icon:const Icon(Icons.settings,color:Color(0xFFFFD700)))]),
Center(child:Image.asset('assets/jungle_logo.webp',height:150)),
const SizedBox(height:10),
Center(child:Container(padding:const EdgeInsets.symmetric(horizontal:26,vertical:6),
decoration:BoxDecoration(color:Colors.brown.shade900,borderRadius:BorderRadius.circular(99),
border:Border.all(color:const Color(0xFFD97706),width:3)),
child:Text('JACKPOT  $jackpot',textAlign:TextAlign.center,
style:const TextStyle(color:Color(0xFFFACC15),fontSize:20,fontWeight:FontWeight.w900)))),
const SizedBox(height:8),
Container(padding:const EdgeInsets.all(8),
decoration:BoxDecoration(color:const Color(0xFF451A03),borderRadius:BorderRadius.circular(18),
border:Border.all(color:const Color(0xFFD97706),width:5)),
child:Row(children:[const Text('15',style:TextStyle(color:Color(0xFFFFE29A),fontWeight:FontWeight.w900)),const SizedBox(width:4),for(int col=0;col<5;col++)Expanded(child:Padding(padding:const EdgeInsets.symmetric(horizontal:2),
child:ReelOcean(simbol:simbol,akhir:[hasil[col],hasil[col+5],hasil[col+10]],spinKe:spinKe,
durasiMs:(turbo?620:1750)+col*(turbo?90:240),antisipasi:antisipasi&&col==4,tinggiSel:78,latar:const Color(0xFF052E16),sorotWarna:const Color(0xFFFFD700),sorot:[menangSel.contains(col),menangSel.contains(col+5),menangSel.contains(col+10)]))),const SizedBox(width:4),const Text('15',style:TextStyle(color:Color(0xFFFFE29A),fontWeight:FontWeight.w900))])),
const SizedBox(height:12),
Container(padding:const EdgeInsets.symmetric(vertical:8),alignment:Alignment.center,
decoration:BoxDecoration(color:Colors.blue.shade900,borderRadius:BorderRadius.circular(16)),
child:Text('$menang\n${menang>0?labelWin(menang,taruhan):'WIN'}',textAlign:TextAlign.center,
style:const TextStyle(color:Colors.white,fontSize:20,fontWeight:FontWeight.w900))),
const SizedBox(height:12),
Row(children:[
InkWell(onTap:(slotTurboBoleh&&!muter)?()=>setState(()=>turbo=!turbo):null,
child:Container(width:64,height:58,alignment:Alignment.center,
decoration:BoxDecoration(color:turbo?Colors.amber:Colors.orange.shade700,
borderRadius:BorderRadius.circular(14)),child:const Text('⚡',style:TextStyle(fontSize:30)))),
IconButton(onPressed:(muter||idxBet==0)?null:()=>setState(()=>idxBet--),
icon:const Icon(Icons.remove_circle,color:Colors.amber,size:36)),
Column(children:[Text('💎 $taruhan',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900)),
const Text('TOTAL BET',style:TextStyle(color:Colors.white54,fontSize:11))]),
IconButton(onPressed:(muter||idxBet>=daftarBet.length-1)?null:()=>setState(()=>idxBet++),
icon:const Icon(Icons.add_circle,color:Colors.amber,size:36)),
const Spacer(),
InkWell(onTap:muter?null:spin,child:Container(width:110,height:62,alignment:Alignment.center,
decoration:BoxDecoration(borderRadius:BorderRadius.circular(14),
gradient:const LinearGradient(colors:[Color(0xFF4ADE80),Color(0xFF16A34A)])),
child:Text(muter?'...':'SPIN',style:const TextStyle(color:Colors.white,fontSize:26,fontWeight:FontWeight.w900))))]),
const SizedBox(height:10),
Text('3 sama dari kiri menang, WILD ganti simbol apa aja',
textAlign:TextAlign.center,style:TextStyle(color:Colors.white70)),
]))));}


Widget logoBerlian(double u)=>Image.asset('assets/images/logo_berlian.webp',width:u,height:u,fit:BoxFit.contain,errorBuilder:(c,e,st)=>Icon(Icons.diamond,size:u,color:const Color(0xFF00B8D4))); Widget logoKacang(double u)=>Image.asset('assets/images/logo_kacang.webp',width:u,height:u,fit:BoxFit.contain,errorBuilder:(c,e,st)=>Icon(Icons.circle,size:u,color:Colors.orange)); int berlianMerahKu=0; class TukarPage extends StatefulWidget{const TukarPage({super.key});
@override State<TukarPage> createState()=>_TukarPageState();}
class _TukarPageState extends State<TukarPage>{
int saldoBerlian=0;int saldoKacang=0;bool proses=false;bool keKacang=true;String? riwayat;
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
void persen(int p){final j=(keKacang?saldoBerlian:saldoKacang)*p~/100;input.text='$j';setState((){});}
Future<void> tukar()async{
final jumlah=int.tryParse(input.text.replaceAll('.','').trim())??0;
if(jumlah<=0){pesan('Masukkan jumlah berlian dulu');return;}
if(jumlah>(keKacang?saldoBerlian:saldoKacang)){pesan(keKacang?'Saldo berlian tidak cukup':'Saldo kacang tidak cukup');return;}
setState(()=>proses=true);
final r=await supa('POST',keKacang?'rpc/tukar_berlian_kacang':'rpc/tukar_kacang_berlian',{'p_id':userIdKu,'p_jumlah':jumlah});
if(!mounted)return;setState(()=>proses=false);
if(r is List&&r.isNotEmpty){setState((){
saldoBerlian=int.tryParse('${r[0]['diamond']}')??saldoBerlian;
saldoKacang=int.tryParse('${r[0]['kacang']}')??saldoKacang;
berlianMerahKu=saldoKacang;kacangKu=saldoKacang;
riwayat='Tukar ${rp(jumlah)} ${keKacang?'Berlian':'Kacang'} jadi ${rp(jumlah)} ${keKacang?'Kacang':'Berlian'}';});
input.clear();pesan('Berhasil tukar ${rp(jumlah)} ${keKacang?'Berlian':'Kacang'} jadi ${rp(jumlah)} ${keKacang?'Kacang':'Berlian'}');
}else pesan(keKacang?'Tukar gagal, cek saldo berlian kamu':'Tukar gagal, cek saldo kacang kamu');}
Widget chipPersen(int p)=>GestureDetector(onTap:()=>persen(p),child:Container(
padding:const EdgeInsets.symmetric(horizontal:10,vertical:4),
decoration:BoxDecoration(color:const Color(0xFFDCCFF5),borderRadius:BorderRadius.circular(6)),
child:Text('$p%',style:const TextStyle(color:Color(0xFF5E35B1),fontWeight:FontWeight.bold,fontSize:13))));
@override Widget build(BuildContext context)=>Scaffold(
backgroundColor:Colors.white,
appBar:AppBar(backgroundColor:Colors.white,foregroundColor:Colors.black,elevation:0,centerTitle:true,
title:Text(keKacang?'Berlian ke Kacang':'Kacang ke Berlian',style:const TextStyle(fontWeight:FontWeight.w900)),
actions:[IconButton(icon:const Icon(Icons.receipt_long_outlined),onPressed:()=>showDialog(context:context,builder:(c)=>AlertDialog(title:const Text('Riwayat Tukar'),content:Text(riwayat??'Belum ada penukaran di sesi ini.'),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('Tutup'))])))]),
body:Padding(padding:const EdgeInsets.all(16),child:Column(children:[
Stack(alignment:Alignment.center,children:[
Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
Expanded(child:Container(height:210,padding:const EdgeInsets.all(14),
decoration:BoxDecoration(color:keKacang?const Color(0xFFEDE7F6):const Color(0xFFFFF3CD),borderRadius:BorderRadius.circular(16)),
child:Column(children:[
SizedBox(height:54,child:Center(child:keKacang?logoBerlian(54):logoKacang(54))), const SizedBox(height:6), Text(keKacang?'Berlian':'Kacang',style:const TextStyle(color:Colors.black,fontSize:18,fontWeight:FontWeight.w900)), Text('Saldo:${rp(keKacang?saldoBerlian:saldoKacang)}',style:const TextStyle(color:Colors.black87)),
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
decoration:BoxDecoration(color:keKacang?const Color(0xFFFFF3CD):const Color(0xFFEDE7F6),borderRadius:BorderRadius.circular(16)),
child:Column(children:[
SizedBox(height:54,child:Center(child:keKacang?logoKacang(54):logoBerlian(54))), const SizedBox(height:6), Text(keKacang?'Kacang':'Berlian',style:const TextStyle(color:Colors.black,fontSize:18,fontWeight:FontWeight.w900)), Text('Saldo:${rp(keKacang?saldoKacang:saldoBerlian)}',style:const TextStyle(color:Colors.black87)),
]))),
]),
GestureDetector(onTap:(){setState((){keKacang=!keKacang;input.clear();});},
child:Container(width:46,height:46,decoration:const BoxDecoration(color:Color(0xFF7B1FA2),shape:BoxShape.circle),
child:const Icon(Icons.swap_horiz,color:Colors.white,size:26))),
]),
const SizedBox(height:18),
Text(keKacang?'1 Berlian = 1 Kacang, Kacang hanya untuk digunakan dalam game':'1 Kacang = 1 Berlian, Berlian bisa dipakai untuk gift',
textAlign:TextAlign.center,style:TextStyle(color:Colors.grey,fontSize:15,height:1.4)),
const SizedBox(height:34),
SizedBox(width:double.infinity,height:56,child:ElevatedButton(
onPressed:proses?null:tukar,
style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFF7B1FA2),foregroundColor:Colors.white,
shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(28))),
child:Text(proses?'Memproses...':'Tukar',style:const TextStyle(fontSize:18,fontWeight:FontWeight.w900)))),
])));}
Future<bool> izinFoto(BuildContext c)async{var st=await Permission.photos.status;if(!st.isGranted)st=await Permission.photos.request();if(st.isGranted||st.isLimited)return true;if(c.mounted)showDialog(context:c,builder:(d)=>AlertDialog(title:const Text('Izin Foto Ditolak'),content:const Text('Galeri tidak bisa dibuka. Izinkan akses Foto dulu di Pengaturan.'),actions:[TextButton(onPressed:()=>Navigator.pop(d),child:const Text('Batal')),ElevatedButton(onPressed:(){Navigator.pop(d);openAppSettings();},child:const Text('Buka Pengaturan'))]));return false;}
class GerbangIzin extends StatefulWidget{const GerbangIzin({super.key});@override State<GerbangIzin> createState()=>_GI();}
class _GI extends State<GerbangIzin>{bool? ok;@override void initState(){super.initState();SharedPreferences.getInstance().then((p){if(mounted)setState(()=>ok=p.getBool('izin_ok')??false);});}
Future<void> minta()async{await [Permission.camera,Permission.microphone,Permission.notification].request();final p=await SharedPreferences.getInstance();await p.setBool('izin_ok',true);if(mounted)setState(()=>ok=true);}
@override Widget build(BuildContext c){if(ok==null)return const Scaffold(backgroundColor:Color(0xFF12071F),body:Center(child:CircularProgressIndicator(color:Color(0xFFFFC24B))));if(ok!)return const GerbangIzin();
Widget baris(IconData i,String j,String d)=>Container(margin:const EdgeInsets.only(bottom:12),padding:const EdgeInsets.all(14),decoration:BoxDecoration(color:Colors.white10,borderRadius:BorderRadius.circular(18),border:Border.all(color:const Color(0xFFFFC24B).withOpacity(0.5))),child:Row(children:[CircleAvatar(backgroundColor:const Color(0xFF7B2FF7),child:Icon(i,color:Colors.white)),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(j,style:const TextStyle(fontWeight:FontWeight.w900,fontSize:16)),Text(d,style:const TextStyle(color:Colors.white70,fontSize:12))]))]));
return Scaffold(backgroundColor:const Color(0xFF12071F),body:SafeArea(child:Padding(padding:const EdgeInsets.all(22),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[const SizedBox(height:26),const Center(child:LogoRubah(ukuran:92)),const SizedBox(height:14),const Text('Selamat Datang di KITLIVE',textAlign:TextAlign.center,style:TextStyle(fontSize:17,fontWeight:FontWeight.w900,color:Color(0xFFFFC24B))),const SizedBox(height:8),const Text('Izinkan akses berikut biar live, suara, dan foto profil kamu jalan lancar.',textAlign:TextAlign.center,style:TextStyle(color:Colors.white70)),const SizedBox(height:26),baris(Icons.videocam,'Kamera','Buat tampil saat kamu live'),baris(Icons.mic,'Mikrofon','Buat suara kamu terdengar penonton'),baris(Icons.photo_library,'Foto','Buat ganti foto profil dan cover'),baris(Icons.notifications,'Notifikasi','Buat info gift, host live, dan update'),const Spacer(),ElevatedButton(onPressed:minta,style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFFFF7A18),padding:const EdgeInsets.symmetric(vertical:16),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(18))),child:const Text('Izinkan Semua',style:TextStyle(fontSize:17,fontWeight:FontWeight.w900,color:Colors.white))),TextButton(onPressed:()async{final p=await SharedPreferences.getInstance();await p.setBool('izin_ok',true);if(mounted)setState(()=>ok=true);},child:const Text('Nanti saja',style:TextStyle(color:Colors.white54)))]))));}}
class TukarPoinPage extends StatefulWidget{final int saldo;const TukarPoinPage({super.key,required this.saldo});@override State<TukarPoinPage> createState()=>_TP();}
class _TP extends State<TukarPoinPage>{late int poin;int levelHostKu=1;bool levelHostSiap=false;@override void initState(){super.initState();poin=widget.saldo;ambilLevelHost(userIdKu).then((v){if(mounted)setState((){levelHostKu=v;levelHostSiap=true;});});}String rp(int v)=>v.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'),(m)=>'${m[1]}.');bool untukSaya=true;int pilih=80000;bool kustom=false;bool proses=false;final uid=TextEditingController();final jumlah=TextEditingController();
int get total=>kustom?(int.tryParse(jumlah.text.replaceAll('.',''))??0):pilih;
Future<void> tukar()async{
if(total<80000){pesan('Penukaran minimal 80.000 poin');return;}
if(total>poin){pesan('Saldo poin tidak mencukupi');return;}
final tujuan=untukSaya?userIdKu:int.tryParse(uid.text.trim());
if(tujuan==null){pesan('Masukkan ID Agent Reseller');return;}
if(!untukSaya&&tujuan==userIdKu){pesan('Itu ID kamu sendiri, pakai Untuk Saya');return;}
if(!untukSaya&&userIdKu!=6666){
  if(!levelHostSiap){levelHostKu=await ambilLevelHost(userIdKu);levelHostSiap=true;if(mounted)setState((){});}
  if(levelHostKu<5){pesan('Level Host minimal 5 untuk kirim ke Agent Reseller. Level Host kamu sekarang $levelHostKu');return;}
}
setState(()=>proses=true);
if(!untukSaya){
  final cek=await supa('POST','rpc/cek_agent_reseller',{'p_id':tujuan});
  if(!mounted)return;
  final data=(cek is List&&cek.isNotEmpty)?cek[0]:null;
  if(data==null||data['is_reseller']!=true){setState(()=>proses=false);pesan('ID tujuan bukan Agent Reseller');return;}
  final nama='${data['nama']??'Agent Reseller'}';
  final yakin=await showDialog<bool>(context:context,builder:(d)=>AlertDialog(
    title:const Text('Kirim ke Agent Reseller?'),
    content:Text('Nama: $nama\nID: $tujuan\nPoin dipotong: ${rp(total)}\nBerlian masuk stok reseller: ${rp(total*495~/1000)}'),
    actions:[TextButton(onPressed:()=>Navigator.pop(d,false),child:const Text('Batal')),ElevatedButton(onPressed:()=>Navigator.pop(d,true),child:const Text('Ya, Kirim'))]));
  if(!mounted)return;
  if(yakin!=true){setState(()=>proses=false);return;}
}
final r=await supa('POST','rpc/tukar_poin',{'p_pengirim':userIdKu,'p_tujuan':tujuan,'p_jumlah':total});
if(!mounted)return;
setState(()=>proses=false);
if(r is List&&r.isNotEmpty){
  final berlian=(r[0]['berlian_hasil'] as num?)?.toInt()??(total*495~/1000);
  setState(()=>poin=(r[0]['sisa_poin'] as num).toInt());
  pesan(untukSaya?'Berhasil tukar ${rp(total)} poin jadi ${rp(berlian)} berlian':'Berhasil kirim ${rp(berlian)} berlian ke stok Agent Reseller $tujuan');
  Navigator.pop(context);
}else if(r is Map&&r['message']!=null){
  pesan('${r['message']}');
}else{
  pesan('Tukar gagal, cek saldo poin kamu');
}
}
void pesan(String t)=>ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(t)));
Widget opsi(int v)=>GestureDetector(onTap:()=>setState((){pilih=v;kustom=false;}),child:Container(padding:const EdgeInsets.symmetric(vertical:18),decoration:BoxDecoration(color:!kustom&&pilih==v?const Color(0xFFF3E8FF):Colors.grey.shade100,borderRadius:BorderRadius.circular(16),border:Border.all(color:!kustom&&pilih==v?Colors.purple:Colors.transparent,width:2)),child:Column(children:[Text('💎 ${rp(v*495~/1000)}',style:const TextStyle(fontSize:20,fontWeight:FontWeight.w900,color:Colors.black)),Text('🪙 ${rp(v)}',style:const TextStyle(color:Colors.pink,fontWeight:FontWeight.bold))])) );
@override Widget build(BuildContext c)=>Scaffold(backgroundColor:Colors.white,appBar:AppBar(backgroundColor:Colors.white,foregroundColor:Colors.black,elevation:0,title:const Text('Tukar Poin ke Berlian',style:TextStyle(fontWeight:FontWeight.w900))),body:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
Container(padding:const EdgeInsets.all(18),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF7B2FF7),Color(0xFF3B0A8F)]),borderRadius:BorderRadius.circular(20)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('Poin tersisa',style:TextStyle(color:Colors.white70)),Text('${rp(poin)} 🪙',style:const TextStyle(color:Colors.white,fontSize:32,fontWeight:FontWeight.w900)),Text('ID saya: $userIdKu',style:const TextStyle(color:Colors.white70))])),
const SizedBox(height:16),
Row(children:[Expanded(child:ChoiceChip(label:const Center(child:Text('Untuk Saya',maxLines:1,softWrap:false,style:TextStyle(fontSize:13,fontWeight:FontWeight.w800))),selected:untukSaya,onSelected:(_)=>setState(()=>untukSaya=true))),const SizedBox(width:10),Expanded(child:ChoiceChip(label:const Center(child:Text('Untuk Orang Lain',maxLines:1,softWrap:false,style:TextStyle(fontSize:13,fontWeight:FontWeight.w800))),selected:!untukSaya,onSelected:(_)=>setState(()=>untukSaya=false)))]),
if(!untukSaya&&userIdKu!=6666&&levelHostSiap&&levelHostKu<5)Container(margin:const EdgeInsets.only(top:14),padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:Colors.orange.shade50,borderRadius:BorderRadius.circular(14),border:Border.all(color:Colors.orange)),child:Text('Level Host minimal 5 untuk kirim ke Agent Reseller. Level Host kamu sekarang $levelHostKu.',style:const TextStyle(color:Colors.deepOrange,fontWeight:FontWeight.w800))),if(!untukSaya)Padding(padding:const EdgeInsets.only(top:14),child:TextField(controller:uid,keyboardType:TextInputType.number,style:const TextStyle(color:Colors.black),decoration:InputDecoration(hintText:'Masukkan ID Agent Reseller',filled:true,fillColor:Colors.grey.shade100,border:OutlineInputBorder(borderRadius:BorderRadius.circular(16),borderSide:BorderSide.none)))),
const SizedBox(height:16),
GridView.count(crossAxisCount:2,shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),mainAxisSpacing:12,crossAxisSpacing:12,childAspectRatio:1.7,children:[opsi(80000),opsi(100000),opsi(200000),opsi(500000)]),
const SizedBox(height:12),
GestureDetector(onTap:()=>setState(()=>kustom=true),child:Container(padding:const EdgeInsets.all(14),decoration:BoxDecoration(color:kustom?const Color(0xFFF3E8FF):Colors.grey.shade100,borderRadius:BorderRadius.circular(16),border:Border.all(color:kustom?Colors.purple:Colors.transparent,width:2)),child:kustom?TextField(controller:jumlah,keyboardType:TextInputType.number,autofocus:true,onChanged:(_)=>setState((){}),style:const TextStyle(color:Colors.black,fontWeight:FontWeight.bold),decoration:const InputDecoration(hintText:'Kustom, minimal 80.000',border:InputBorder.none)):const Center(child:Text('Kustom >',style:TextStyle(color:Colors.purple,fontWeight:FontWeight.bold))))),
const SizedBox(height:16),
const Text('Aturan',style:TextStyle(color:Colors.black,fontSize:18,fontWeight:FontWeight.w900)),
const Text('1. Penukaran minimal 80.000 poin.\n2. 80.000 poin = 39.600 berlian.\n3. Kirim ke orang lain hanya ke Agent Reseller, pengirim wajib Level Host minimal 5.\n4. Penukaran tidak dapat dibatalkan.',style:TextStyle(color:Colors.black54)),
const Spacer(),
if(total>=80000)Padding(padding:const EdgeInsets.only(bottom:10),child:Text('🪙 ${rp(total)} = 💎 ${rp(total*495~/1000)}',textAlign:TextAlign.center,style:const TextStyle(color:Colors.purple,fontWeight:FontWeight.w900,fontSize:16))),
ElevatedButton(onPressed:proses?null:tukar,style:ElevatedButton.styleFrom(backgroundColor:Colors.purple,padding:const EdgeInsets.symmetric(vertical:16),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(28))),child:Text(proses?'Memproses...':'Konfirmasi Tukar',style:const TextStyle(color:Colors.white,fontSize:17,fontWeight:FontWeight.w900)))])));}
class KitsuneApp extends StatelessWidget{
const KitsuneApp({super.key});
@override Widget build(BuildContext context)=>MaterialApp(
debugShowCheckedModeBanner:false,title:'Kitsune Live',
theme:ThemeData.dark().copyWith(scaffoldBackgroundColor:const Color(0xFF12081F),colorScheme:const ColorScheme.dark(primary:Color(0xFFFF7A18)),snackBarTheme:const SnackBarThemeData(backgroundColor:Color(0xFF2A1850),contentTextStyle:TextStyle(color:Colors.white),behavior:SnackBarBehavior.floating,shape:RoundedRectangleBorder(borderRadius:BorderRadius.all(Radius.circular(16))))),
home:StreamBuilder<AuthState>(stream:Supabase.instance.client.auth.onAuthStateChange,builder:(ctx,snap){if(Supabase.instance.client.auth.currentSession!=null)return const MainShell();return LoginPage(onGoogle:()async{try{final g=await GoogleSignIn(serverClientId:'1087622351372-59004gle44nl3vti0ocootgio75r8stb.apps.googleusercontent.com').signIn();if(g==null)return;final auth=await g.authentication;await Supabase.instance.client.auth.signInWithIdToken(provider:OAuthProvider.google,idToken:auth.idToken!,accessToken:auth.accessToken);}catch(e){showDialog(context:ctx,builder:(d)=>AlertDialog(title:const Text('Login asli gagal'),content:Text('$e'),actions:[TextButton(onPressed:()=>Navigator.pop(d),child:const Text('OK'))]));}});; }));}

Future<String?> unggahFotoServer(String path,[String jenis='cover',int? idTarget])async{
  try{
    final nama='${jenis}_${idTarget??userIdKu}.jpg';
    final client=HttpClient();
    final req=await client.putUrl(Uri.parse('https://live.kitsunelive.my.id/foto/$nama'));
    req.headers.set('apikey',supaKey);
    final token=Supabase.instance.client.auth.currentSession?.accessToken??supaKey;req.headers.set('Authorization','Bearer $token');
    req.headers.set('Content-Type','image/jpeg');
    req.headers.set('x-upsert','true');
    final isiFoto=await File(path).readAsBytes();req.contentLength=isiFoto.length;req.add(isiFoto);
    final res=await req.close();
    await res.drain();
    client.close();
    if(res.statusCode>=200&&res.statusCode<300)return 'https://live.kitsunelive.my.id/foto/$nama?v=${DateTime.now().millisecondsSinceEpoch}';
  }catch(_){}
  return null;
}

Future<String?> unggahFotoVerifikasi(String path) async {
  try {
    final authId = Supabase.instance.client.auth.currentUser?.id;
    final token = Supabase.instance.client.auth.currentSession?.accessToken;
    if (authId == null || token == null) return null;

    final nama = '$authId/verifikasi.jpg';
    final client = HttpClient();
    final req = await client.putUrl(
      Uri.parse('$supaUrl/storage/v1/object/verifikasi-wajah/$nama'),
    );
    req.headers.set('apikey', supaKey);
    req.headers.set('Authorization', 'Bearer $token');
    req.headers.set('Content-Type', 'image/jpeg');
    req.headers.set('x-upsert', 'true');
    final isiFoto=await File(path).readAsBytes();req.contentLength=isiFoto.length;req.add(isiFoto);

    final res = await req.close();
    final response = await res.transform(utf8.decoder).join();
    client.close();

    if (res.statusCode >= 200 && res.statusCode < 300) return nama;
    debugPrint('Upload verifikasi gagal: ${res.statusCode} $response');
    return null;
  } catch (e) {
    debugPrint('Upload verifikasi error: $e');
    return null;
  }
}

class Host{
  final String name;
  final int viewers;
  final String title;
  final String? cover;
  final int? ownerId;
  final bool isTestRoom;final String? namaTampil;final String? fotoProfil;final String jenis;final int jumlahKursi;final String? roomId;final bool hostBaru;final bool lagiPk;

  const Host(this.name,this.viewers,this.title,{
    this.cover,
    this.ownerId,
    this.isTestRoom=false,this.namaTampil,this.fotoProfil,this.jenis='video',this.jumlahKursi=9,this.roomId,this.hostBaru=false,this.lagiPk=false,
  });
}
Widget avatarHost(Host h,double radius){final f=(h.fotoProfil!=null&&h.fotoProfil!.startsWith('http'))?h.fotoProfil!:((h.cover!=null&&h.cover!.startsWith('http'))?h.cover!:'');return CircleAvatar(radius:radius,backgroundColor:const Color(0xFFFF5C8A),backgroundImage:f.isNotEmpty?NetworkImage(f):null,child:f.isEmpty?Text(h.name.isEmpty?'H':h.name[0].toUpperCase(),style:TextStyle(color:Colors.white,fontWeight:FontWeight.bold,fontSize:radius*0.9)):null);}
int efekSaya=1;double beautyHalus=1,beautyCerah=.40,beautyMerah=0,beautyTajam=.55,beautyTirus=.10;int br720=1600000,br540=900000,br360=450000,br180=180000;double bCapSmooth=1,bCapCerah=.89,bKaliMerah=0,bKaliTirus=.17,bKaliTajam=.92,bKaliMata=0,bKaliBibir=0,bKaliContour=0,bKaliGlow=0,bKaliHighlight=0,bKaliLowLight=.65,bKaliVibrance=.22,bKaliKontras=.25,bKaliEyeDefine=0,bKaliLipGloss=0,bSuhu=.05,bTitik=.26,bGelap=.70,bBlur=1.5;Future<void> muatBeautyRemote()async{try{final r=await http.get(Uri.parse('https://live.kitsunelive.my.id/config.json'));if(r.statusCode!=200)return;final j=jsonDecode(r.body);final jb=j['beauty']??{};double ambil(String k,double d)=>(jb[k] as num?)?.toDouble()??d;bCapSmooth=ambil('smooth',bCapSmooth);bCapCerah=ambil('cerah',bCapCerah);bKaliMerah=ambil('merah',bKaliMerah);bKaliTirus=ambil('tirus',bKaliTirus);bKaliTajam=ambil('tajam',bKaliTajam);bKaliMata=ambil('mata',bKaliMata);bKaliBibir=ambil('bibir',bKaliBibir);bKaliContour=ambil('contour',bKaliContour);bKaliGlow=ambil('glow',bKaliGlow);bKaliHighlight=ambil('highlight',bKaliHighlight);bKaliLowLight=ambil('lowlight',bKaliLowLight);bKaliVibrance=ambil('vibrance',bKaliVibrance);bKaliKontras=ambil('kontras',bKaliKontras);bKaliEyeDefine=ambil('eyedefine',bKaliEyeDefine);bKaliLipGloss=ambil('lipgloss',bKaliLipGloss);bSuhu=ambil('suhu',bSuhu);bTitik=ambil('titik',bTitik);bGelap=ambil('gelap',bGelap);bBlur=ambil('blur',bBlur);final jv=j['video']??{};int ambilI(String k,int d)=>(jv[k] as num?)?.toInt()??d;br720=ambilI('br720',br720);br540=ambilI('br540',br540);br360=ambilI('br360',br360);br180=ambilI('br180',br180);}catch(_){}}
const List<List<double>> efekMatriks=[[1,0,0,0,0,0,1,0,0,0,0,0,1,0,0,0,0,0,1,0],[1.05,0,0,0,10,0,1.04,0,0,8,0,0,1.05,0,10,0,0,0,1,0],[1.04,0,0,0,8,0,1.02,0,0,6,0,0,1.03,0,8,0,0,0,1,0],[1.06,0,0,0,14,0,1.06,0,0,14,0,0,1.06,0,14,0,0,0,1,0],[1.05,0,.02,0,10,0,1.02,0,0,6,.02,0,1.05,0,10,0,0,0,1,0]];
bool _phMuat=false,_phSudahHost=true,_phHostBaru=true;int _phSisaHariBaru=0;int _phMenit=0,_phGift=0,_phCekin=0,_phSisaBonus=0,_phBatasBonus=0,_phTotalBonus=0;String _phLevel='-';List _phHistori=[];int _phLevelHost=1,_phExpHost=0,_phBonusLevel=0;int _tierProgres=0,_tierReward=0,_tierMaks=0,_tierSudah=0,_tierMenit=0,_tierKurang=0,_tierTargetBesok=0;String _tierKu='-';bool _tierBisa=false;

Future<Map<String,dynamic>> infoPerangkatReward()async{
  String model=''; bool fisik=true; String alasan='';
  try{
    final info=await DeviceInfoPlugin().androidInfo;
    model='${info.brand} ${info.model}';
    fisik=info.isPhysicalDevice;
    final tanda='${info.model} ${info.product} ${info.hardware} ${info.manufacturer}'.toLowerCase();
    if(!fisik||tanda.contains('emulator')||tanda.contains('sdk_gphone')||tanda.contains('generic')){
      alasan='emulator';
    }
  }catch(_){}
  final androidId=await ambilPerangkatId()??'';
  if(androidId.isEmpty||androidId.startsWith('tanpa-android-id')) alasan='identitas perangkat tidak wajar';
  return {'sidik':'$androidId|$model','android_id':androidId,'model':model,
    'curang':alasan.isNotEmpty,'alasan':alasan};
}

String kodeTugasDariJudul(String judul,bool baru){
  final j=judul.toLowerCase();
  if(j.contains('live jam ke-1')) return baru?'baru_live_1':'reguler_live_1';
  if(j.contains('live jam ke-2')) return baru?'baru_live_2':'reguler_live_2';
  if(j.contains('5 tiket')) return baru?'baru_cekin_5':'reguler_cekin_5';
  if(j.contains('10 tiket')) return baru?'baru_cekin_10':'reguler_cekin_10';
  if(j.contains('bonus gift 10.000')) return 'baru_gift_10000';
  if(j.contains('bonus gift 100.000')) return 'baru_gift_100000';if(j.contains('bonus gift 50.000')) return 'baru_gift_50000';if(j.contains('bonus gift 25.000')) return baru?'baru_gift_25000':'reguler_gift_25000';
  if(j.contains('selesaikan pk')) return 'pk_selesai';
  if(j.contains('menangkan pk')) return 'pk_menang';
  if(j.contains('skor pk')) return 'pk_skor_10000';
  return '';
}

Future<void> klaimTugasReward(BuildContext context,String judul,int mode)async{
  final kode=kodeTugasDariJudul(judul,mode==0);
  if(kode.isEmpty){
    showDialog(context:context,builder:(c)=>AlertDialog(title:Text(judul),
      content:const Text('Tugas ini diklaim otomatis oleh sistem setelah syaratnya tercapai.'),
      actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('Tutup')),ElevatedButton(onPressed:(){Navigator.pop(c);klaimTugasReward(context,judul,mode);},child:const Text('Klaim Sekarang'))]));
    return;
  }
  final d=await infoPerangkatReward();
  final r=await supa('POST','rpc/klaim_tugas_reward',{
    'p_akun_id':'$userIdKu','p_sidik_jari':d['sidik'],'p_android_id':d['android_id'],
    'p_model_hp':d['model'],'p_curang':d['curang'],'p_alasan':d['alasan'],'p_kode_tugas':kode});
  if(!context.mounted)return;
  final pesan=(r is Map)?'${r['pesan']??'Klaim gagal'}${r['ok']==true?' (+${r['poin']} Poin)':''}':'Klaim gagal, coba lagi';
  showDialog(context:context,builder:(c)=>AlertDialog(title:Text(judul),content:Text(pesan),
    actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('OK'))]));
}





Future<void> klaimEarning(BuildContext context)async{
  final r=await supa('POST','rpc/klaim_earning',{});
  if(!context.mounted)return;
  if(r is Map&&r['ok']==true){_tierSudah=(r['sudah_klaim_jam'] as num?)?.toInt()??_tierSudah+1;_tierBisa=_tierSudah<_tierMaks&&_tierMenit>=(_tierSudah+1)*60;}
  final pesan=(r is Map)?'${r['pesan']??'Klaim gagal'}${r['ok']==true?' (+${r['poin']} Poin)':''}':'Klaim gagal, coba lagi';
  showDialog(context:context,builder:(c)=>AlertDialog(title:const Text('Reward Tier'),content:Text(pesan),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('OK'))]));
}

int _modeReward=0;
Widget panelTugasPolicy(){bool tugasMuat=false;
  return StatefulBuilder(builder:(context,setState){
    int mode=_modeReward;
    return StatefulBuilder(builder:(context,setS){if(!tugasMuat){tugasMuat=true;supa('POST','rpc/status_tier',{}).then((r){if(r is Map&&context.mounted)setS((){_tierProgres=(r['progres'] as num?)?.toInt()??0;_tierKu='${r['tier']??'-'}';_tierReward=(r['reward_jam'] as num?)?.toInt()??0;_tierMaks=(r['maks_jam'] as num?)?.toInt()??0;_tierSudah=(r['sudah_klaim_jam'] as num?)?.toInt()??0;_tierMenit=(r['menit_live'] as num?)?.toInt()??0;_tierKurang=(r['kurang_naik'] as num?)?.toInt()??0;_tierTargetBesok=(r['target_gift_besok'] as num?)?.toInt()??0;_tierBisa=r['bisa_klaim']==true;});});supa('POST','rpc/status_tugas',{}).then((r){if(r is Map&&context.mounted)setS((){_phMenit=(r['menit'] as num?)?.toInt()??0;_phGift=(r['gift'] as num?)?.toInt()??0;_phCekin=(r['cekin'] as num?)?.toInt()??0;_phSudahHost=r['sudah_host']==true;_phHostBaru=r['host_baru']==true;_phSisaHariBaru=(r['sisa_hari'] as num?)?.toInt()??0;_phSisaBonus=(r['sisa_bonus'] as num?)?.toInt()??0;_phBatasBonus=(r['batas_bonus'] as num?)?.toInt()??0;_phTotalBonus=(r['total_bonus'] as num?)?.toInt()??0;if('$userIdKu'!='6666'&&mode==0&&!_phHostBaru)mode=1;if('$userIdKu'!='6666'&&mode==1&&_phHostBaru)mode=0;});});}Widget kartu(String judul,String syarat,String hadiah,double progres,String teksProgres){
        return Container(margin:const EdgeInsets.only(bottom:10),padding:const EdgeInsets.all(14),
          decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(14),
            boxShadow:[BoxShadow(color:Colors.black.withOpacity(0.05),blurRadius:8,offset:const Offset(0,2))]),
          child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Row(children:[Expanded(child:Text(judul,style:const TextStyle(fontSize:15,fontWeight:FontWeight.bold,color:Color(0xFF263238)))),
              Container(padding:const EdgeInsets.symmetric(horizontal:10,vertical:4),
                decoration:BoxDecoration(color:const Color(0xFFFCE4EC),borderRadius:BorderRadius.circular(20)),
                child:Text('$hadiah = Rp${formatRupiah((int.tryParse(hadiah.replaceAll(RegExp(r'[^0-9]'),''))??0)~/4)}',style:const TextStyle(color:Color(0xFFC2185B),fontWeight:FontWeight.bold,fontSize:13)))]),
            const SizedBox(height:4),
            Text(syarat,style:const TextStyle(fontSize:12.5,height:1.35,color:Color(0xFF607D8B))),
            const SizedBox(height:10),
            ClipRRect(borderRadius:BorderRadius.circular(6),
              child:LinearProgressIndicator(value:progres,minHeight:8,backgroundColor:const Color(0xFFFCE4EC),color:const Color(0xFFC2185B))),
            const SizedBox(height:8),
            Row(children:[Expanded(child:Text(teksProgres,style:const TextStyle(fontSize:12,color:Color(0xFF607D8B)))),
              ElevatedButton(onPressed:(){if(!_phSudahHost&&'$userIdKu'!='6666'){showDialog(context:context,builder:(c)=>AlertDialog(title:Text(judul),content:const Text('Reward ini khusus Host terverifikasi.'),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('OK'))]));return;}if('$userIdKu'!='6666'&&_phSudahHost&&((mode==0&&!_phHostBaru)||(mode==1&&_phHostBaru))){showDialog(context:context,builder:(c)=>AlertDialog(title:Text(judul),content:const Text('Reward ini sedang tidak aktif untuk masa host kamu.'),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('OK'))]));return;}if(judul.startsWith('Tier Jam Ke-')){final jam=int.tryParse(judul.replaceAll('Tier Jam Ke-',''))??0;String? pesan;if(_tierMaks==0)pesan='Capai Tier I dulu, target progres 315.000 Poin.';else if(jam<=_tierSudah)pesan='Reward jam ini sudah diklaim hari ini.';else if(jam>_tierSudah+1)pesan='Klaim Jam Ke-${_tierSudah+1} dulu.';else if(_tierMenit<jam*60)pesan='Live belum genap $jam jam. Sekarang $_tierMenit menit.';if(pesan!=null){showDialog(context:context,builder:(c)=>AlertDialog(title:Text(judul),content:Text(pesan!),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('OK'))]));return;}klaimEarning(context).then((_){if(context.mounted)setS((){});});return;}if(judul.startsWith('Tier ')&&!judul.startsWith('Tier Kamu')){showDialog(context:context,builder:(c)=>AlertDialog(title:Text(judul),content:const Text('Ini daftar target Tier, bukan tempat klaim. Klaim reward dari kartu Tier Jam di atas daftar ini, sesuai Tier Kamu.'),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('OK'))]));return;}if(judul.startsWith('Tier Kamu')){showDialog(context:context,builder:(c)=>AlertDialog(title:Text(judul),content:const Text('Klaim reward dari kartu Jam Ke-1, Jam Ke-2, dan seterusnya di bawah kartu ini.'),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('OK'))]));return;}if(progres>=1){klaimTugasReward(context,judul,mode);return;}
                showDialog(context:context,builder:(c)=>AlertDialog(
                  title:Text(judul),
                  content:Text('Syarat: $syarat\nHadiah: $hadiah\n\nKlaim sebelum pukul 00.00 WIB. Hadiah yang tidak diklaim hangus dan progres direset.'),
                  actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('Tutup'))]));
              },style:ElevatedButton.styleFrom(backgroundColor:(progres>=1&&!(judul.startsWith('Tier ')&&!judul.startsWith('Tier Kamu')&&!judul.startsWith('Tier Jam')))?const Color(0xFFC2185B):Colors.grey.shade400,foregroundColor:Colors.white,
                shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(20))),
                child:const Text('Klaim'))]),
          ]));
      }
      Widget judulBagian(String t,String sub){
        return Padding(padding:const EdgeInsets.only(top:14,bottom:10),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text(t,style:const TextStyle(fontSize:17,fontWeight:FontWeight.bold,color:Color(0xFFC2185B))),
          Text(sub,style:const TextStyle(fontSize:12.5,height:1.35,color:Color(0xFF607D8B)))]));
      }
      final tugasBaru=[
        kartu('Live Jam Ke-1','Live total 1 jam, wajah terlihat jelas, tanpa syarat Gift','6.000 Poin',(_phMenit/60).clamp(0,1),'$_phMenit / 60 menit'),
        kartu('Live Jam Ke-2','Live total 2 jam, wajah terlihat jelas, syarat Gift hari ini minimal 15.000 Poin','14.000 Poin',((_phMenit/120)<(_phGift/15000)?(_phMenit/120):(_phGift/15000)).clamp(0,1),'$_phMenit / 120 menit, Gift ${formatRupiah(_phGift)} / 15.000 Poin'),
        kartu('5 Tiket Check-in','Kumpulkan 5 tiket check-in penonton','8.000 Poin',(_phCekin/5).clamp(0,1),'$_phCekin / 5 tiket'),
        kartu('10 Tiket Check-in','Kumpulkan 10 tiket check-in penonton','Total 16.000 Poin',(_phCekin/10).clamp(0,1),'$_phCekin / 10 tiket'),
        kartu('Bonus Gift 10.000','Pendapatan Gift hari ini mencapai 10.000 Poin','3.000 Poin',(_phGift/10000).clamp(0,1),'${formatRupiah(_phGift)} / 10.000 Poin'),
        kartu('Bonus Gift 25.000','Pendapatan Gift hari ini mencapai 25.000 Poin','7.500 Poin',(_phGift/25000).clamp(0,1),'${formatRupiah(_phGift)} / 25.000 Poin'),
      kartu('Bonus Gift 50.000','Pendapatan Gift hari ini mencapai 50.000 Poin','15.000 Poin',(_phGift/50000).clamp(0,1),'${formatRupiah(_phGift)} / 50.000 Poin'),kartu('Bonus Gift 100.000','Pendapatan Gift hari ini mencapai 100.000 Poin','30.000 Poin',(_phGift/100000).clamp(0,1),'${formatRupiah(_phGift)} / 100.000 Poin'),];
      final tugasReguler=[
        kartu('Live Jam Ke-1','Live total 1 jam, syarat Gift hari ini minimal 15.000 Poin','2.000 Poin',(_phMenit/60).clamp(0,1),'$_phMenit / 60 menit'),
        kartu('Live Jam Ke-2','Live total 2 jam, syarat Gift hari ini minimal 15.000 Poin','6.000 Poin',(_phMenit/120).clamp(0,1),'$_phMenit / 120 menit'),
        kartu('5 Tiket Check-in','Kumpulkan 5 tiket check-in penonton','4.000 Poin',(_phCekin/5).clamp(0,1),'$_phCekin / 5 tiket'),
        kartu('10 Tiket Check-in','Kumpulkan 10 tiket check-in penonton','Total 10.000 Poin',(_phCekin/10).clamp(0,1),'$_phCekin / 10 tiket'),
        kartu('Bonus Gift 25.000','Pendapatan Gift hari ini mencapai 25.000 Poin','7.500 Poin',(_phGift/25000).clamp(0,1),'${formatRupiah(_phGift)} / 25.000 Poin'),
      ];
      final level=[
        ['S','112.000.000','250.000','4 jam',112000000],['A','70.000.000','160.000','4 jam',70000000],
        ['B','28.000.000','100.000','4 jam',28000000],['C','16.800.000','80.000','3 jam',16800000],
        ['D','9.800.000','50.000','3 jam',9800000],['E','6.300.000','35.000','3 jam',6300000],
        ['F','3.500.000','20.000','3 jam',3500000],['G','1.400.000','15.000','2 jam',1400000],
        ['H','700.000','10.000','2 jam',700000],['I','315.000','6.000','2 jam',315000],
      ];
      return ListView(padding:const EdgeInsets.all(14),children:[
        Container(padding:const EdgeInsets.all(14),decoration:BoxDecoration(
          gradient:const LinearGradient(colors:[Color(0xFFC2185B),Color(0xFFF06292)]),
          borderRadius:BorderRadius.circular(16)),
          child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text(mode==0?(_phSudahHost?'Reward Host Baru, sisa $_phSisaHariBaru hari':'Reward Host Baru'):mode==1?'Reward Host Reguler':mode==2?'Reward Tier Host':'Tugas Party dan PK',style:const TextStyle(color:Colors.white,fontSize:19,fontWeight:FontWeight.bold)),
            const SizedBox(height:4),
            Text(mode==0?'Host baru raih hingga 420.000 Poin di minggu pertama. Klaim sebelum pukul 00.00 WIB, lewat hangus.':mode==1?'Maksimal 34.000 Poin per hari setelah masa Host Baru selesai. Klaim sebelum pukul 00.00 WIB, lewat hangus.':mode==2?'Tier Kamu $_tierKu, reward ${formatRupiah(_tierReward)} Poin per jam live. Naik tier otomatis kalau progres Gift tembus target berikutnya.':'Hadiah Party dan PK dihitung per hari dan direset pukul 00.00 WIB.',style:const TextStyle(color:Colors.white,fontSize:12.5)),
          ])),
        const SizedBox(height:12),
        Row(children:[
          for(int i=0;i<4;i++) Expanded(child:Padding(padding:EdgeInsets.only(right:i<3?8:0),
            child:ElevatedButton(onPressed:(){if(i==0&&'$userIdKu'!='6666'&&_phSudahHost&&!_phHostBaru){showDialog(context:context,builder:(c)=>AlertDialog(title:const Text('Host Baru'),content:const Text('Bonus Host Baru sudah tidak aktif, masa 7 hari selesai atau hangus permanen karena room 2x dirobohkan sistem. Reward yang aktif sekarang Host Reguler.'),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('OK'))]));return;}if(i==1&&'$userIdKu'!='6666'&&_phSudahHost&&_phHostBaru){showDialog(context:context,builder:(c)=>AlertDialog(title:const Text('Host Reguler'),content:Text('Reward Host Reguler aktif setelah masa Host Baru selesai. Sisa masa Host Baru $_phSisaHariBaru hari lagi.'),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('OK'))]));return;}setS((){mode=i;_modeReward=i;});if(i==2)supa('POST','rpc/status_tier',{}).then((r){if(r is Map&&context.mounted)setS((){_tierProgres=(r['progres'] as num?)?.toInt()??0;_tierKu='${r['tier']??'-'}';_tierReward=(r['reward_jam'] as num?)?.toInt()??0;_tierMaks=(r['maks_jam'] as num?)?.toInt()??0;_tierSudah=(r['sudah_klaim_jam'] as num?)?.toInt()??0;_tierMenit=(r['menit_live'] as num?)?.toInt()??0;_tierKurang=(r['kurang_naik'] as num?)?.toInt()??0;_tierTargetBesok=(r['target_gift_besok'] as num?)?.toInt()??0;_tierBisa=r['bisa_klaim']==true;});});},
              style:ElevatedButton.styleFrom(
                backgroundColor:((i==0&&!_phHostBaru)||(i==1&&_phHostBaru))&&_phSudahHost&&'$userIdKu'!='6666'?const Color(0xFFEEEEEE):mode==i?const Color(0xFFC2185B):Colors.white,
                foregroundColor:mode==i?Colors.white:const Color(0xFFC2185B),
                shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(20),
                  side:const BorderSide(color:Color(0xFFC2185B)))),
              child:Text(['Baru','Reguler','Tier','Party/PK'][i],maxLines:1,softWrap:false,style:const TextStyle(fontSize:12))))),
        ]),
        if(mode==0) ...[
          judulBagian('Host Baru, 7 Hari Pertama','Maksimal 60.000 Poin per hari. Live Jam Ke-1 cair penuh tanpa syarat Gift. Live Jam Ke-2 syarat Gift hari ini minimal 15.000 Poin. Tugas lain cair penuh bila Gift hari ini minimal 50.000 Poin, di bawah itu cair 50%.'),
          hostStarRewardCard(),...tugasBaru,
        ],
        if(mode==1) ...[
          judulBagian('Host Reguler','Maksimal 34.000 Poin per hari setelah masa Host Baru selesai. Total bonus harian termasuk diamond per menit maksimal 50% Gift hari ini.'),
          ...tugasReguler,
        ],
        if(mode==2) ...[
          judulBagian('Tier Host','Progres dari Gift yang masuk. Setiap ganti hari progres lama dipotong 15%, lalu ditambah Gift hari ini. Reward Tier diklaim per genap 1 jam live, di luar tugas Host Reguler.'),
          kartu('Tier Kamu: $_tierKu','Progres ${formatRupiah(_tierProgres)} Poin. Kurang ${formatRupiah(_tierKurang)} Poin buat naik Tier berikutnya. Besok butuh Gift ${formatRupiah(_tierTargetBesok)} Poin biar Tier tidak turun.','${formatRupiah(_tierReward)} Poin/jam',_tierBisa?1:(_tierMaks==0?0:(_tierMenit/((_tierSudah+1)*60)).clamp(0,1)),'Klaim hari ini $_tierSudah / $_tierMaks jam, live $_tierMenit menit'),
          for(int jam=1;jam<=_tierMaks;jam++)
            kartu('Tier Jam Ke-$jam','Live total $jam jam, Tier $_tierKu','${formatRupiah(_tierReward)} Poin',jam<=_tierSudah?1:(_tierMenit/(jam*60)).clamp(0,1),jam<=_tierSudah?'Sudah diklaim hari ini':'$_tierMenit / ${jam*60} menit'),
          if(_tierMaks==0)
            kartu('Tier Jam Ke-1','Capai Tier I dulu, target progres 315.000 Poin','6.000 Poin',(_tierProgres/315000).clamp(0,1),'${formatRupiah(_tierProgres)} / 315.000 Poin'),
          judulBagian('Daftar Target Tier','Ini cuma daftar target, bukan tempat klaim. Klaimnya dari kartu Tier Jam di atas.'),
          for(final l in level)
            kartu('Tier ${l[0]}${l[0]==_tierKu?" - Tier Kamu":""}','Target progres ${l[1]} Poin, maksimal klaim ${l[3]} per hari. Klaim dari Tier Jam di atas','${l[2]} Poin/jam',(_tierProgres/(l[4] as int)).clamp(0,1),'${formatRupiah(_tierProgres)} / ${l[1]} Poin'),
        ],
        if(mode==3) ...[
          judulBagian('Tugas Party dan PK','Hadiah Party dan PK dihitung per hari dan direset pukul 00.00 WIB.'),
        kartu('Live Party 1 Jam','Live Party minimal 1 jam','Lucky Gift',0,'0 / 60 menit'),
        kartu('Selesaikan PK Acak','Selesaikan 1 PK Acak hari ini','200 Poin',0,'0 / 1 PK'),
        kartu('Menangkan PK Acak','Menangkan 1 PK Acak hari ini','400 Poin',0,'0 / 1 kemenangan'),
        kartu('Skor PK 10.000','Capai skor PK 10.000 hari ini','2.000 Poin',0,'0 / 10.000 skor'),
        ],
        const SizedBox(height:6),
        Container(padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:const Color(0xFFFFF3E0),borderRadius:BorderRadius.circular(12)),
          child:const Text('Aturan Reward: semua tugas reset setiap hari pukul 00.00 WIB mengikuti jam server. Satu HP hanya untuk satu akun. Penggunaan IP palsu, IMEI palsu, emulator, dan reset pabrik untuk mengganti identitas perangkat dilarang. Apabila terdeteksi, seluruh hadiah tugas menjadi 5 Poin per klaim. Gift dari akun sendiri, akun satu Agency untuk manipulasi, dan akun satu perangkat tidak dihitung. Wajah wajib terlihat selama Live, durasi yang dihentikan sistem tidak dihitung.',
            style:TextStyle(fontSize:12,color:Color(0xFF6D4C00)))),
      ]);
    });
  });
}


Widget halamanUndangHost(){
  bool muat=false; Map? data; String pesan=''; bool terikat=false; final kodeC=TextEditingController();
  const misi=[
    ['siaran_pertama','Undang Host','Selesaikan Siaran Pertama','+5.000 poin',30],
    ['pendapatan','Host Undangan','Capai Pendapatan 200.000 Poin','+40.000 poin',200000],
    ['jam1','Host Undangan','Siaran 1 Jam','+10.000 poin',60],
    ['jam5','Host Undangan','Siaran 5 Jam','+15.000 poin',300],
    ['jam8','Host Undangan','Siaran 8 Jam','+15.000 poin',480],
    ['jam12','Host Undangan','Siaran 12 Jam','+15.000 poin',720],
  ];
  const ikon=[Icons.videocam,Icons.diamond,Icons.schedule,Icons.schedule,Icons.schedule,Icons.schedule];
  return StatefulBuilder(builder:(context,setS){
    if(!muat){muat=true;supa('POST','rpc/status_undangan',{}).then((r){if(r is Map&&context.mounted)setS(()=>data=r);});supa('POST','rpc/status_kode_undangan',{}).then((r){if(r is Map&&context.mounted)setS(()=>terikat=r['terikat']==true);});}
    final kode='${data?['kode']??userIdKu}';
    final hosts=(data?['host'] is List)?data!['host'] as List:[];
    final sukses=hosts.where((h)=>h is Map&&h['disetujui']==true).length;
    Future<void> bagikan()async{
      final teks='Ayo jadi host di Kitsune Live, live dan dapatkan penghasilan. Download di https://kitsunelive.my.id/?undang=$kode lalu daftar host pakai kode undangan saya: $kode';
      await launchUrl(Uri.parse('https://wa.me/?text=${Uri.encodeComponent(teks)}'),mode:LaunchMode.externalApplication);
    }
    BoxDecoration kaca()=>BoxDecoration(color:const Color(0xB32A0A4A),borderRadius:BorderRadius.circular(18),border:Border.all(color:const Color(0x99FFC46B),width:1.2));
    Widget kartuMisi(List m,Map? host,int idx){
      final menit=(host?['menit'] as num?)?.toInt()??0;
      final pendapatan=(host?['pendapatan'] as num?)?.toInt()??0;
      final nilai=m[0]=='pendapatan'?pendapatan:menit;
      final target=m[4] as int;
      final sudah=(host?['sudah_klaim'] is List)&&(host!['sudah_klaim'] as List).contains(m[0]);
      final tercapai=host!=null&&nilai>=target;
      final terkunci=['jam5','jam8','jam12'].contains(m[0])&&host?['sudah_topup']!=true;
      return Container(margin:const EdgeInsets.only(bottom:10),padding:const EdgeInsets.all(12),decoration:kaca(),
        child:Row(children:[
          Container(width:54,height:54,decoration:BoxDecoration(shape:BoxShape.circle,gradient:const LinearGradient(colors:[Color(0xFF7B1FA2),Color(0xFFE91E63)]),border:Border.all(color:const Color(0xFFFFC46B),width:1.5)),
            child:Icon(terkunci?Icons.lock:ikon[idx],color:Colors.white,size:26)),
          const SizedBox(width:12),
          Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text('${m[1]}',style:const TextStyle(fontSize:16,fontWeight:FontWeight.bold,color:Colors.white)),
            Text('${m[2]}',style:const TextStyle(fontSize:13,color:Color(0xFFE1BEE7))),
            const SizedBox(height:5),
            Container(padding:const EdgeInsets.symmetric(horizontal:9,vertical:3),decoration:BoxDecoration(color:const Color(0x66000000),borderRadius:BorderRadius.circular(20),border:Border.all(color:const Color(0x66FFC46B))),
              child:Text('${m[3]}',style:const TextStyle(color:Color(0xFFFFD54F),fontWeight:FontWeight.bold,fontSize:12.5))),
            if(host!=null)Padding(padding:const EdgeInsets.only(top:4),child:Text(m[0]=='pendapatan'?'Progres: $pendapatan / 200.000 poin':'Progres: $menit / $target menit',style:const TextStyle(fontSize:12,color:Color(0xFFCE93D8)))),
              if(terkunci)const Padding(padding:EdgeInsets.only(top:2),child:Text('Terkunci: host undangan harus topup 1x dulu',style:TextStyle(fontSize:12,color:Color(0xFFFFD54F),fontWeight:FontWeight.bold))),
          ])),
          ElevatedButton(
            onPressed:sudah?null:()async{
              if(terkunci){setS(()=>pesan='Terkunci: host undangan harus topup 1x dulu');return;}if(host==null||!tercapai){bagikan();return;}
              final r=await supa('POST','rpc/klaim_undangan',{'p_host':host['id'],'p_kode':m[0]});
              if(!context.mounted)return;
              setS(()=>pesan=r is Map?'${r['pesan']??''}':'Gagal klaim');
              final d=await supa('POST','rpc/status_undangan',{});
              if(d is Map&&context.mounted)setS(()=>data=d);
            },
            style:ElevatedButton.styleFrom(backgroundColor:terkunci?Colors.grey.shade700:(tercapai&&!sudah?const Color(0xFFD81B60):const Color(0xFFE91E63)),foregroundColor:Colors.white,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(10))),
            child:Text(sudah?'Selesai':(terkunci?'Terkunci':(tercapai?'Klaim':'Mulai')),style:const TextStyle(fontWeight:FontWeight.bold))),
        ]));
    }
    Widget angka(IconData ic,String label,int nilai)=>Expanded(child:Column(children:[
      Container(width:58,height:58,decoration:BoxDecoration(shape:BoxShape.circle,gradient:const LinearGradient(colors:[Color(0xFF7B1FA2),Color(0xFFE91E63)]),border:Border.all(color:const Color(0xFFFFC46B),width:1.5)),
        child:Icon(ic,color:Colors.white,size:28)),
      const SizedBox(height:6),
      Text(label,style:const TextStyle(color:Color(0xFFE1BEE7),fontSize:13.5)),
      Text('$nilai',style:const TextStyle(color:Colors.white,fontSize:24,fontWeight:FontWeight.w900)),
    ]));
    return Stack(children:[
      Positioned.fill(child:Image.asset('assets/images/bg_kitsune.webp',fit:BoxFit.cover)),
      ListView(padding:const EdgeInsets.fromLTRB(14,14,14,90),children:[
        ClipRRect(borderRadius:BorderRadius.circular(18),child:Image.asset('assets/images/banner_undang_host.webp',fit:BoxFit.cover)),
        const SizedBox(height:14),
        Container(padding:const EdgeInsets.all(16),decoration:kaca(),child:Column(children:[
          Row(children:[angka(Icons.group_add,'Total Undangan',hosts.length),Container(width:1,height:90,color:const Color(0x55FFC46B)),angka(Icons.check_circle,'Sukses',sukses)]),
          const SizedBox(height:14),
          Row(children:[
            Expanded(child:Container(padding:const EdgeInsets.symmetric(horizontal:12,vertical:12),decoration:BoxDecoration(color:const Color(0x66000000),borderRadius:BorderRadius.circular(10),border:Border.all(color:const Color(0x88CE93D8))),
              child:Text('Kode saya: $kode',style:const TextStyle(fontWeight:FontWeight.bold,color:Color(0xFFFFD54F),fontSize:16)))),
            const SizedBox(width:8),
            ElevatedButton(onPressed:()async{await Clipboard.setData(ClipboardData(text:kode));if(context.mounted)setS(()=>pesan='Kode tersalin');},
              style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFFE91E63),foregroundColor:Colors.white,padding:const EdgeInsets.symmetric(horizontal:18,vertical:13)),child:const Text('Salin',style:TextStyle(fontWeight:FontWeight.bold))),
          ]),
          const SizedBox(height:12),
          SizedBox(width:double.infinity,child:ElevatedButton(onPressed:bagikan,
            style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFFE91E63),foregroundColor:Colors.white,padding:const EdgeInsets.symmetric(vertical:15),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(30))),
            child:const Row(mainAxisAlignment:MainAxisAlignment.center,children:[Icon(Icons.chat),SizedBox(width:8),Text('Bagikan ke WhatsApp',style:TextStyle(fontWeight:FontWeight.bold,fontSize:16))] ))),
          const SizedBox(height:10),
          SizedBox(width:double.infinity,child:OutlinedButton(onPressed:()async{await Clipboard.setData(ClipboardData(text:'https://kitsunelive.my.id/?undang=$kode'));if(context.mounted)setS(()=>pesan='Link tersalin, kode $kode langsung terhubung');},
            style:OutlinedButton.styleFrom(foregroundColor:const Color(0xFFFFD54F),side:const BorderSide(color:Color(0xFFFFC46B)),padding:const EdgeInsets.symmetric(vertical:13),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(30))),
            child:const Row(mainAxisAlignment:MainAxisAlignment.center,children:[Icon(Icons.link),SizedBox(width:8),Text('Salin Link Undangan',style:TextStyle(fontWeight:FontWeight.bold,fontSize:15))] ))),
          const SizedBox(height:16),
          const Align(alignment:Alignment.centerLeft,child:Text('Punya kode undangan?',style:TextStyle(color:Colors.white,fontWeight:FontWeight.bold,fontSize:15))),
          const SizedBox(height:8),
          if(terikat)const Align(alignment:Alignment.centerLeft,child:Text('Kode undangan sudah terhubung.',style:TextStyle(color:Color(0xFFFFD54F),fontWeight:FontWeight.bold)))
          else Row(children:[
            Expanded(child:TextField(controller:kodeC,keyboardType:TextInputType.number,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold),
              decoration:InputDecoration(hintText:'Masukkan kode undangan',hintStyle:const TextStyle(color:Color(0xFFCE93D8)),filled:true,fillColor:const Color(0x66000000),
                contentPadding:const EdgeInsets.symmetric(horizontal:12,vertical:12),
                enabledBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(10),borderSide:const BorderSide(color:Color(0x88CE93D8))),
                focusedBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(10),borderSide:const BorderSide(color:Color(0xFFFFC46B)))))),
            const SizedBox(width:8),
            ElevatedButton(onPressed:()async{
              final k=int.tryParse(kodeC.text.trim());
              if(k==null){setS(()=>pesan='Kode harus angka');return;}
              final r=await supa('POST','rpc/tautkan_kode_undangan',{'p_kode':k});
              final st=await supa('POST','rpc/status_kode_undangan',{});
              if(!context.mounted)return;
              setS((){terikat=st is Map&&st['terikat']==true;pesan=terikat?'Kode $k berhasil terhubung':(r is Map?'${r['pesan']??'Kode tidak ditemukan'}':'Kode tidak ditemukan');});
            },style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFFE91E63),foregroundColor:Colors.white,padding:const EdgeInsets.symmetric(horizontal:18,vertical:14)),
              child:const Text('Tautkan',style:TextStyle(fontWeight:FontWeight.bold))),
          ]),
        ])),
        if(pesan.isNotEmpty)Padding(padding:const EdgeInsets.only(top:12),child:Text(pesan,style:const TextStyle(color:Color(0xFFFFD54F),fontWeight:FontWeight.bold))),
        const SizedBox(height:20),
        const Center(child:Text('Misi Undangan Host',style:TextStyle(fontSize:19,fontWeight:FontWeight.w900,color:Colors.white))),
        const SizedBox(height:6),
        const Center(child:Text('Bonus dihitung per host undangan. Jam siaran dihitung 7 hari pertama sejak host disetujui.',textAlign:TextAlign.center,style:TextStyle(fontSize:12.5,color:Color(0xFFE1BEE7)))),
        const SizedBox(height:14),
        if(hosts.isEmpty)...[
          for(int i=0;i<misi.length;i++)kartuMisi(misi[i],null,i),
          const SizedBox(height:8),
          const Center(child:Text('Belum ada host undangan. Bagikan kode kamu sekarang.',style:TextStyle(color:Color(0xFFE1BEE7)))),
        ],
        for(final h in hosts)...[
          Padding(padding:const EdgeInsets.only(top:6,bottom:10),child:Text('${h['nama']??'Host'}  -  ${h['disetujui']==true?'Sudah disetujui':'Menunggu persetujuan'}  -  Bonus cair ${h['bonus_cair']??0} poin',
            style:const TextStyle(fontSize:15,fontWeight:FontWeight.bold,color:Color(0xFFFFD54F)))),
          for(int i=0;i<misi.length;i++)kartuMisi(misi[i],h as Map,i),
        ],
        const SizedBox(height:14),
        const Text('Aturan: kode undangan dimasukkan saat daftar host. Satu host hanya bisa memakai satu kode. Siaran harus wajah terlihat, siaran kosong tidak dihitung. Bonus masuk ke poin pengundang.',
          style:TextStyle(fontSize:12.5,color:Color(0xFFCE93D8),height:1.45)),
      ]),
    ]);
  });
}

Widget pusatRewardPage(){return Material(color:Colors.black,child:SafeArea(child:panelTugasPolicy()));}

Widget halamanTopUpUmum(int diamond){
int tab=0;int metode=0;int pilih=0;int? nominalOrder;int qrisKeOrder=1;int jmlOrder=0;bool proses=false;Timer? cekOrder;bool orderBerhasil=false;bool orderDitolak=false;
final idCtrl=TextEditingController(text:'$userIdKu');
final metodes=['QRIS','DANA'];
final paket=[[10000,5],[20500,10],[42000,20],[110000,50],[230000,100],[360000,155],[590000,252],[1790000,744],[2990000,1220],[6100000,2440],[18400000,7200],[26000000,10000]];
String fmt(int n){final t='$n';final b=StringBuffer();for(int i=0;i<t.length;i++){if(i>0&&(t.length-i)%3==0)b.write('.');b.write(t[i]);}return b.toString();}
return StatefulBuilder(builder:(context,setSt)=>Scaffold(backgroundColor:const Color(0xFFF4F4F6),body:SafeArea(child:ListView(padding:const EdgeInsets.fromLTRB(14,8,14,24),children:[
Row(children:[
GestureDetector(onTap:()=>Navigator.pop(context),child:const Icon(Icons.arrow_back_ios_new,color:Color(0xFF222222),size:22)),
const Expanded(child:Text('Isi Ulang',textAlign:TextAlign.center,style:TextStyle(color:Color(0xFF222222),fontSize:21,fontWeight:FontWeight.bold))),
const Icon(Icons.swap_horiz,color:Color(0xFF222222),size:24),
]),
const SizedBox(height:14),
Container(padding:const EdgeInsets.fromLTRB(16,14,16,14),decoration:BoxDecoration(borderRadius:BorderRadius.circular(14),gradient:const LinearGradient(colors:[Color(0xFFF59E0B),Color(0xFFD97706)])),child:Row(children:[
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
Image.asset('assets/images/ikon_berlian.webp',width:(38+i*3).toDouble(),height:46,fit:BoxFit.contain),
const SizedBox(height:6),
FittedBox(child:Text(fmt(jml),style:const TextStyle(color:Color(0xFF222222),fontSize:17,fontWeight:FontWeight.bold))),
const Text('Diamond',style:TextStyle(color:Color(0xFF9CA3AF),fontSize:12)),
const SizedBox(height:6),
Container(padding:const EdgeInsets.symmetric(horizontal:14,vertical:5),decoration:BoxDecoration(color:const Color(0xFFEDE9FE),borderRadius:BorderRadius.circular(16)),child:FittedBox(child:Text('Rp ${harga}K',style:const TextStyle(color:Color(0xFF6D28D9),fontWeight:FontWeight.bold)))),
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
final hasilOrder=await supa('POST','topup_order',{'user_id':idTujuan,'diamond':jml,'harga':harga*1000,'nominal':nominal,'qris_ke':qrisKe,'metode':metodes[metode]});if(hasilOrder is! List||hasilOrder.isEmpty){setSt(()=>proses=false);if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(hasilOrder is Map?'Order ditolak server: ${hasilOrder['message']??hasilOrder}':'Order gagal, cek koneksi lalu coba lagi')));return;}
setSt((){proses=false;nominalOrder=nominal;qrisKeOrder=qrisKe;jmlOrder=jml;orderBerhasil=false;orderDitolak=false;});cekOrder?.cancel();cekOrder=Timer.periodic(const Duration(seconds:3),(_)async{if(!context.mounted){cekOrder?.cancel();return;}final r=await supa('GET','topup_order?user_id=eq.$idTujuan&nominal=eq.$nominal&select=status&order=created_at.desc&limit=1');if(r is List&&r.isNotEmpty){final st='${r.first['status']}';if(st!='menunggu'){cekOrder?.cancel();if(context.mounted)setSt((){nominalOrder=null;orderBerhasil=st=='lunas'||st=='disetujui'||st=='sukses'||st=='berhasil';orderDitolak=!orderBerhasil;});}}});
},child:Container(padding:const EdgeInsets.symmetric(vertical:15),alignment:Alignment.center,decoration:BoxDecoration(borderRadius:BorderRadius.circular(26),gradient:const LinearGradient(colors:[Color(0xFF7C3AED),Color(0xFF9D4DFF)])),child:Text(proses?'Memproses...':'Bayar Sekarang',style:const TextStyle(color:Colors.white,fontSize:17,fontWeight:FontWeight.bold)))),
if(orderBerhasil)const SizedBox(height:16),if(orderBerhasil)Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:const Color(0xFFDCFCE7),borderRadius:BorderRadius.circular(16)),child:Text('Top up berhasil. ${fmt(jmlOrder)} Diamond sudah masuk ke ID ${idCtrl.text.trim()}.',textAlign:TextAlign.center,style:const TextStyle(color:Color(0xFF166534),fontSize:16,fontWeight:FontWeight.bold))),if(orderDitolak)const SizedBox(height:16),if(orderDitolak)Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:const Color(0xFFFEE2E2),borderRadius:BorderRadius.circular(16)),child:const Text('Top up ditolak admin. Hubungi admin kalau kamu sudah bayar.',textAlign:TextAlign.center,style:TextStyle(color:Color(0xFF991B1B),fontSize:16,fontWeight:FontWeight.bold))),if(nominalOrder!=null)const SizedBox(height:16),
if(nominalOrder!=null)Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(16)),child:Column(children:[
Align(alignment:Alignment.centerLeft,child:Text(metode==0?'Pembayaran menggunakan QRIS':'Pembayaran menggunakan DANA',style:const TextStyle(color:Color(0xFF1E3A5F),fontSize:18,fontWeight:FontWeight.bold))),
const SizedBox(height:6),
const Align(alignment:Alignment.centerLeft,child:Text('QR Code Standar Pembayaran Nasional',style:TextStyle(color:Color(0xFF6B7280),fontSize:12))),
const SizedBox(height:12),
Image.asset('assets/images/qris$qrisKeOrder.webp',width:260,errorBuilder:(_,__,___)=>const Text('QRIS belum dipasang')),
const SizedBox(height:12),
Text('Scan QRIS di atas, bayar persis Rp${fmt(nominalOrder!)}',textAlign:TextAlign.center,style:const TextStyle(color:Color(0xFFB45309),fontSize:19,fontWeight:FontWeight.bold)),
const SizedBox(height:8),
Text('Nominal harus persis sampai angka terakhir, itu kode order kamu. ${fmt(jmlOrder)} Diamond masuk ke ID ${idCtrl.text.trim()} setelah admin cocokkan mutasi.',textAlign:TextAlign.center,style:const TextStyle(color:Color(0xFF6B7280))),
])),
]))));
}

class MainShell extends StatefulWidget{const MainShell({super.key});@override State<MainShell> createState()=>_MainShellState();}
void panelGameRoom(BuildContext context){showModalBottomSheet(context:context,isScrollControlled:true,backgroundColor:Colors.transparent,builder:(_)=>FractionallySizedBox(heightFactor:.66,child:ClipRRect(borderRadius:const BorderRadius.vertical(top:Radius.circular(24)),child:gameHubRoomPage())));}
void panelGameIsi(BuildContext context,Widget isi,{bool skala=true}){showModalBottomSheet(context:context,isScrollControlled:true,backgroundColor:Colors.transparent,builder:(_)=>FractionallySizedBox(heightFactor:skala?.72:.92,child:ClipRRect(borderRadius:const BorderRadius.vertical(top:Radius.circular(24)),child:skala?FittedBox(fit:BoxFit.contain,alignment:Alignment.bottomCenter,child:SizedBox(width:400,height:780,child:isi)):isi)));}
Widget gameHubRoomPage()=>Builder(builder:(context)=>Scaffold(backgroundColor:const Color(0xFF12071F),appBar:AppBar(backgroundColor:const Color(0xFF1E0B33),title:const Text('🎮 Game')),body:ListView(padding:const EdgeInsets.all(16),children:[
GestureDetector(onTap:()=>panelGameIsi(context,const SlotPage()),child:ClipRRect(borderRadius:BorderRadius.circular(16),child:Image.asset('assets/images/banner_tiger_kitsune.webp',height:118,width:double.infinity,fit:BoxFit.cover))),const SizedBox(height:10),
GestureDetector(onTap:()=>panelGameIsi(context,const JunglePage()),child:ClipRRect(borderRadius:BorderRadius.circular(16),child:Image.asset('assets/images/banner_jungle_kitsune.webp',height:118,width:double.infinity,fit:BoxFit.cover))),const SizedBox(height:10),GestureDetector(onTap:()=>panelGameIsi(context,const OceanPage()),child:Container(height:118,width:double.infinity,alignment:Alignment.bottomLeft,padding:const EdgeInsets.all(12),decoration:BoxDecoration(borderRadius:BorderRadius.circular(14),image:const DecorationImage(image:AssetImage('assets/images/banner_ocean_kitsune.webp'),fit:BoxFit.cover)),child:const SizedBox.shrink())),const SizedBox(height:10),
ListTile(tileColor:const Color(0xFF7F1D1D),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16)),leading:logoBerlian(28),title:const Text('TUKAR BERLIAN KE KACANG',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w900)),trailing:const Text('MAIN',style:TextStyle(color:Color(0xFFFFD700),fontWeight:FontWeight.w900)),onTap:()=>panelGameIsi(context,const TukarPage(),skala:false)),
])));
class _MainShellState extends State<MainShell>{
int tab=0;int diamond=0;int userId=0;
List<Host> hostsServer=[];List<Host> get hosts=>hostsServer;Set<int> diikutiJelajah={};DateTime? jelajahTerakhir;bool jelajahSelesai=false;
String tabHome='Semua';
List<Host> get hostsTampil{
  if(tabHome=='New Host')return hostsServer.where((h)=>h.hostBaru).toList();
  if(tabHome=='PK')return hostsServer.where((h)=>h.lagiPk).toList();
  if(tabHome=='Ngobrol')return hostsServer.where((h)=>h.jenis=='video').toList();
  if(tabHome=='Game')return hostsServer.where((h)=>h.jenis.startsWith('party')).toList();
  if(tabHome=='Tari')return hostsServer.where((h)=>h.title.toLowerCase().contains('tari')||h.title.toLowerCase().contains('dance')).toList();
  return hostsServer;
}
@override void initState(){super.initState();muatId();muatHosts();cekUpdate();Timer.periodic(const Duration(minutes:5),(_){if(mounted)cekUpdate();});cekKeamanan();mulaiPantauNotifSistem();Timer.periodic(const Duration(seconds:20),(_){if(mounted)muatHosts();});}

 WebSocket? _ws;Timer? _hb;
dynamic _topupChannel;
int? _topupListenUserId;
 Future<void> sambungRealtime()async{return;try{
   _ws=await WebSocket.connect('${supaUrl.replaceFirst('https','wss')}/realtime/v1/websocket?apikey=$supaKey&vsn=1.0.0');
   _ws!.add(jsonEncode({'topic':'realtime:public:hosts','event':'phx_join','payload':{'config':{'postgres_changes':[{'event':'*','schema':'public','table':'hosts'}]}},'ref':'1'}));
   _hb?.cancel();_hb=Timer.periodic(const Duration(seconds:25),(_){try{_ws?.add(jsonEncode({'topic':'phoenix','event':'heartbeat','payload':{},'ref':'hb'}));}catch(_){}});
   _ws!.listen((m){if('$m'.contains('postgres_changes')&&mounted)muatHosts();},onDone:(){_hb?.cancel();if(mounted)Future.delayed(const Duration(seconds:5),sambungRealtime);},onError:(_){});
  }catch(_){if(mounted)Future.delayed(const Duration(seconds:10),sambungRealtime);}
 }
 Future<void> sambungRealtimeTopup(int id) async {
  if (_topupChannel != null && _topupListenUserId == id) return;

  final client = Supabase.instance.client;
  if (_topupChannel != null) {
    await client.removeChannel(_topupChannel);
    _topupChannel = null;
  }

  _topupListenUserId = id;
  _topupChannel = client
      .channel('topup-user-$id')
      .onPostgresChanges(
        event: PostgresChangeEvent.insert,
        schema: 'public',
        table: 'topup_manual',
        filter: PostgresChangeFilter(
          type: PostgresChangeFilterType.eq,
          column: 'user_id',
          value: id,
        ),
        callback: (payload) async {
          if (!mounted) return;
          final row = payload.newRecord;
          final pemilik = (row['user_id'] as num?)?.toInt();
          if (pemilik != id) return;
          final jumlah = (row['jumlah'] as num?)?.toInt() ?? 0;
          if (jumlah <= 0) return;
          await refreshSaldo();
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Selamat! Admin menambahkan $jumlah 💎 ke saldo kamu.'),
              duration: const Duration(seconds: 5),
            ),
          );
        },
      )
      .subscribe();
}

Future<void> muatHosts()async{
  final data=await supa(
    'GET',
    'hosts?select=id,nama,nama_tampil,penonton,judul,cover,owner_id,last_seen,jenis,jumlah_kursi&is_live=eq.true&last_seen=gte.${DateTime.now().toUtc().subtract(const Duration(seconds:45)).toIso8601String()}&order=created_at.desc'
  );
  if(data is List&&mounted){
    final f=await supa('POST','rpc/daftar_filter_home',{});
    final pkSet=<int>{};final baruSet=<int>{};
    if(f is Map){
      if(f['pk'] is List)for(final x in f['pk'] as List)pkSet.add((x as num).toInt());
      if(f['baru'] is List)for(final x in f['baru'] as List)baruSet.add((x as num).toInt());
    }
    if(!mounted)return;
    final ids=data.map((e)=>(e['owner_id'] as num?)?.toInt()).whereType<int>().toSet().toList();final fotoMap=<int,String>{};if(ids.isNotEmpty){final pf=await supa('GET','profil_publik?id=in.(${ids.join(',')})&select=id,foto_profil');if(pf is List)for(final x in pf){final id=(x['id'] as num?)?.toInt();final f='${x['foto_profil']??''}';if(id!=null&&f.startsWith('http'))fotoMap[id]=f;}}if(!mounted)return;setState(()=>hostsServer=data.map((e){
      final owner=e['owner_id']==null?null:(e['owner_id'] as num).toInt();
      final tampil=(e['nama_tampil'] as String?)?.trim();
      return Host(
        (tampil!=null&&tampil.isNotEmpty)?tampil:'${e['nama']??'Host'}',
        (e['penonton']??0) as int,
        '${e['judul']??''}',
        cover:e['cover'] as String?,fotoProfil:owner==null?null:fotoMap[owner],
        ownerId:owner,namaTampil:e['nama_tampil'] as String?,jenis:'${e['jenis']??'video'}',jumlahKursi:(e['jumlah_kursi'] as num?)?.toInt()??9,roomId:e['id']?.toString(),
        isTestRoom:[30004486,60098895,60802083].contains(owner),hostBaru:baruSet.contains(owner),lagiPk:pkSet.contains(owner),
      );
    }).toList());
  }
}
Future<void> unduhUpdate(BuildContext ctx,String link)async{Navigator.pop(ctx);final persen=ValueNotifier<double>(0);showDialog(context:context,barrierDismissible:false,builder:(_)=>AlertDialog(shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(24)),content:Column(mainAxisSize:MainAxisSize.min,children:[ClipRRect(borderRadius:BorderRadius.circular(16),child:Image.asset('assets/images/popup_update.webp',height:100,width:double.infinity,fit:BoxFit.cover,errorBuilder:(_,__,___)=>const SizedBox(height:100))),const SizedBox(height:14),const Text('Mengunduh Pembaruan',style:TextStyle(fontSize:18,fontWeight:FontWeight.w900,color:Color(0xFF6A1B9A))),const SizedBox(height:14),ValueListenableBuilder<double>(valueListenable:persen,builder:(_,v,__)=>Column(children:[LinearProgressIndicator(value:v>0?v:null,minHeight:10,borderRadius:BorderRadius.circular(8),color:const Color(0xFFEC407A),backgroundColor:const Color(0xFFF3E5F5)),const SizedBox(height:8),Text('${(v*100).round()}%',style:const TextStyle(fontWeight:FontWeight.bold))]))])));try{final res=await http.Client().send(http.Request('GET',Uri.parse(link)));final total=res.contentLength??0;var terima=0;final dir=await getExternalStorageDirectory()??await getApplicationDocumentsDirectory();final file=File('${dir.path}/KitsuneLive.apk');final sink=file.openWrite();await for(final potong in res.stream){terima+=potong.length;sink.add(potong);if(total>0)persen.value=terima/total;}await sink.close();if(mounted)Navigator.pop(context);await OpenFilex.open(file.path,type:'application/vnd.android.package-archive');}catch(e){if(mounted){Navigator.pop(context);ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Gagal mengunduh, coba lagi')));}}}
bool sedangCekUpdate=false;int updateSudahDitampil=0;bool popupUpdateTampil=false;bool belumUpdate=false;
Future<void> cekUpdate({bool manual=false})async{void kabar(String t){if(manual&&mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(t)));}if(sedangCekUpdate){kabar('Sedang cek update...');return;}sedangCekUpdate=true;try{const buildKu=versiApp;final r=await http.get(Uri.parse('https://api.github.com/repos/alisepta56-byte/Kitsunelive-/releases/latest'));if(r.statusCode!=200||!mounted){kabar('Gagal cek update, coba lagi');return;}final j=jsonDecode(r.body);final baru=int.tryParse('${j['tag_name']}'.replaceAll('build-',''))??0;belumUpdate=baru>buildKu;if(baru<=buildKu){kabar('Sudah versi terbaru 1.0.$buildKu');return;}if(!manual&&popupUpdateTampil)return;final aset=(j['assets'] as List).firstWhere((e)=>'${e['name']}'.endsWith('.apk'),orElse:()=>null);if(aset==null||!mounted){kabar('Update ada tapi file APK belum siap');return;}final link='${aset['browser_download_url']}';updateSudahDitampil=baru;popupUpdateTampil=true;await showDialog(context:context,builder:(ctx)=>Dialog(shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(24)),clipBehavior:Clip.antiAlias,child:Column(mainAxisSize:MainAxisSize.min,children:[Image.asset('assets/images/popup_update.webp',height:170,width:double.infinity,fit:BoxFit.cover,errorBuilder:(_,__,___)=>const SizedBox(height:170)),Padding(padding:const EdgeInsets.fromLTRB(20,16,20,20),child:Column(children:[const Text('Anda Belum Update',style:TextStyle(fontSize:22,fontWeight:FontWeight.w900,color:Color(0xFF6A1B9A))),const SizedBox(height:8),Text('Silahkan update ke versi 1.0.$baru',style:const TextStyle(fontWeight:FontWeight.bold,color:Color(0xFFFF8F00))),const SizedBox(height:18),GestureDetector(onTap:()=>unduhUpdate(ctx,link),child:Container(width:double.infinity,padding:const EdgeInsets.symmetric(vertical:14),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF8E24AA),Color(0xFFEC407A)]),borderRadius:BorderRadius.circular(28)),child:const Text('Perbarui Sekarang',textAlign:TextAlign.center,style:TextStyle(color:Colors.white,fontSize:17,fontWeight:FontWeight.w900)))),TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Nanti saja',style:TextStyle(color:Colors.grey)))]))])));popupUpdateTampil=false;}catch(_){popupUpdateTampil=false;kabar('Gagal cek update, coba lagi');}finally{sedangCekUpdate=false;}}
Future<void> cekKeamanan()async{
  const jalurRoot=['/system/bin/su','/system/xbin/su','/sbin/su','/system/su','/data/local/xbin/su','/data/local/bin/su','/data/local/su','/system/app/Superuser.apk','/system/app/SuperSU.apk','/sbin/.magisk','/data/adb/magisk','/data/adb/modules'];
  for(final j in jalurRoot){try{if(await File(j).exists()||await Directory(j).exists())hpRoot=true;}catch(_){}}
  try{final prop=(await File('/system/build.prop').readAsString()).toLowerCase();
    if(prop.contains('test-keys'))hpRoot=true;
    const tandaEmu=['generic','sdk_gphone','google_sdk','emulator','goldfish','ranchu','vbox','genymotion','nox','bluestacks','ldplayer','mumu','qemu'];
    for(final t in tandaEmu){if(prop.contains(t))hpEmulator=true;}
  }catch(_){}
  for(final j in ['/dev/qemu_pipe','/dev/socket/qemud','/sys/qemu_trace','/system/bin/qemu-props']){try{if(await File(j).exists())hpEmulator=true;}catch(_){}}
  if((hpRoot||hpEmulator)&&mounted){
    showDialog(context:context,barrierDismissible:false,builder:(_)=>AlertDialog(
      title:const Text('⚠️ Perangkat Terdeteksi'),
      content:Text('${hpRoot?'HP ini terdeteksi ROOT. ':''}${hpEmulator?'Perangkat ini terdeteksi EMULATOR / HP virtual. ':''}\n\nDemi keamanan, akun yang memakai root atau emulator bisa dibatasi dari gift, poin, dan penarikan.'),
      actions:[ElevatedButton(onPressed:()=>Navigator.pop(context),child:const Text('Saya Mengerti'))]));
  }
}
Future<void> refreshSaldo() async {
  final u = Supabase.instance.client.auth.currentUser;
  if (u == null) return;
  final rows = await supa(
    'GET',
    'saldo?auth_id=eq.${u.id}&select=id,diamond,poin,vip_tier,vip_sampai',
  );
  if (rows is! List || rows.isEmpty || !mounted) return;
  final akun = Map<String, dynamic>.from(rows.first as Map);
  setState(() {
    diamond = (akun['diamond'] as num?)?.toInt() ?? diamond;
    saldoPoin = (akun['poin'] as num?)?.toInt() ?? saldoPoin;
      vipTierKu = (akun['vip_tier'] as num?)?.toInt() ?? vipTierKu;
      vipSampaiKu = '${akun['vip_sampai'] ?? ''}';
  });
}


Future<void> prosesUndanganOtomatis()async{
  const MethodChannel('kitsune/perangkat').setMethodCallHandler((call)async{
    if(call.method=='kodeUndangan')await prosesUndanganOtomatis();
  });
  try{
    int? kode;
    try{
      final k=await const MethodChannel('kitsune/perangkat').invokeMethod('ambilKodeUndangan');
      kode=int.tryParse('${k??''}');
    }catch(_){}
    bool dariClipboard=false;
    if(kode==null){
      final c=await Clipboard.getData('text/plain');
      final m=RegExp(r'KITSUNE_UNDANG_(\d+)').firstMatch(c?.text??'');
      if(m!=null){kode=int.tryParse(m.group(1)!);dariClipboard=true;}
    }
    if(kode==null||kode<=0||kode==userIdKu)return;
    final st=await supa('POST','rpc/status_kode_undangan',{});
    if(st is Map&&st['terikat']==true){
      if(dariClipboard)await Clipboard.setData(const ClipboardData(text:''));
      return;
    }
    await supa('POST','rpc/tautkan_kode_undangan',{'p_kode':kode});
    if(dariClipboard)await Clipboard.setData(const ClipboardData(text:''));
    final st2=await supa('POST','rpc/status_kode_undangan',{});
    if(mounted&&st2 is Map&&st2['terikat']==true){
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content:Text('Kode undangan $kode berhasil terhubung')));
    }
  }catch(_){}
}

Future<void> muatId() async {
  final prefs = await SharedPreferences.getInstance();final idSimpan=prefs.getInt('user_id')??0;if(idSimpan>0&&mounted){setState((){userId=idSimpan;userIdKu=idSimpan;diamond=prefs.getInt('diamond')??diamond;saldoPoin=prefs.getInt('poin')??saldoPoin;expKu=prefs.getInt('exp')??expKu;levelKu=levelDariExpKu(expKu);});final nmSimpan=prefs.getString('nama_profil')??prefs.getString('nama')??'';if(nmSimpan.isNotEmpty)namaProfil.value=nmSimpan;}
  final u = Supabase.instance.client.auth.currentUser;

  if (u == null) {
    debugPrint('muatId: pengguna belum login');
    return;
  }

  final nm = (
    u.userMetadata?['full_name'] ??
    u.userMetadata?['name'] ??
    u.email ??
    'KITSUNE'
  ).toString();

  // Cari akun berdasarkan UUID Google Auth.
  var rows = await supa(
    'GET',
    'saldo?auth_id=eq.${u.id}&select=*',
  );

  if (rows is! List) {
    debugPrint('muatId: gagal membaca saldo');
    return;
  }

  // Buat akun baru hanya jika UUID belum terdaftar.
  if (rows.isEmpty) {
          final jk=await showDialog<String>(context:context,barrierDismissible:false,builder:(ctx){String? pilih;Widget opsi(String nilai,IconData ikon,List<Color> warna,String label,void Function(void Function()) ubah)=>GestureDetector(onTap:()=>ubah(()=>pilih=nilai),child:Column(children:[Container(width:96,height:96,decoration:BoxDecoration(gradient:LinearGradient(colors:warna),borderRadius:BorderRadius.circular(28),border:Border.all(color:pilih==nilai?Colors.black:Colors.transparent,width:3)),child:Icon(ikon,color:Colors.white,size:56)),const SizedBox(height:10),Row(mainAxisSize:MainAxisSize.min,children:[Icon(pilih==nilai?Icons.radio_button_checked:Icons.radio_button_unchecked,color:pilih==nilai?Colors.black:Colors.grey,size:20),const SizedBox(width:4),Text(label,style:TextStyle(color:pilih==nilai?Colors.black:Colors.grey,fontSize:16))])]));
return StatefulBuilder(builder:(ctx,setDlg)=>Dialog(insetPadding:EdgeInsets.zero,child:Container(width:double.infinity,height:double.infinity,decoration:const BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[Color(0xFFF3E8FF),Colors.white,Colors.white])),child:SafeArea(child:Column(children:[Align(alignment:Alignment.centerLeft,child:IconButton(icon:const Icon(Icons.arrow_back_ios,color:Colors.black),onPressed:()=>Navigator.pop(ctx))),const SizedBox(height:40),const Text('Pilih Jenis Kelamin',style:TextStyle(fontSize:26,fontWeight:FontWeight.w900)),const SizedBox(height:8),const Text('Setelah dipilih, jenis kelamin tidak bisa diubah.',style:TextStyle(color:Colors.grey)),const SizedBox(height:50),Row(mainAxisAlignment:MainAxisAlignment.spaceEvenly,children:[opsi('Wanita',Icons.female,const [Color(0xFFFF5FA2),Color(0xFFFF2E9A)],'Wanita',setDlg),opsi('Pria',Icons.male,const [Color(0xFF29C5F5),Color(0xFF1E8CFF)],'Pria',setDlg)]),const Spacer(),Padding(padding:const EdgeInsets.all(20),child:SizedBox(width:double.infinity,height:56,child:ElevatedButton(style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFFB388FF),disabledBackgroundColor:const Color(0xFFE6D9FF),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(28))),onPressed:pilih==null?null:()=>Navigator.pop(ctx,pilih),child:const Text('Mulai Sekarang',style:TextStyle(color:Colors.white,fontSize:17,fontWeight:FontWeight.bold)))))])))));});
      if(jk==null||!mounted)return;
      await supa('POST', 'saldo', {
      'auth_id': u.id,
      'diamond': 0,
      'level': 1,
      'exp': 0,
      'poin': 0,
      'kacang': 0,
      'kacang_hari_ini': 0,
      'bonus_diamond': 0,
      'is_bot': false,
      'nama': nm,
    'jenis_kelamin': jk,
      'perangkat_id': await ambilPerangkatId(),
});

    // Baca ulang agar ID berasal dari database.
    rows = await supa(
      'GET',
      'saldo?auth_id=eq.${u.id}&select=*',
    );
  }

  if (rows is! List || rows.isEmpty) {
    debugPrint('muatId: akun belum berhasil dibuat atau ditemukan');
    final err=(await SharedPreferences.getInstance()).getString('kitsune_supabase_error');
    if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(duration:const Duration(seconds:15),content:Text('Gagal buat akun: ${err??'tidak ada error'}')));
    return;
  }

  final akun = Map<String, dynamic>.from(rows.first as Map);
  final id = int.tryParse('${akun['id']}');

  if (id == null || id <= 0) {
    debugPrint('muatId: ID database tidak valid');
    return;
  }

  // Simpan ID yang benar-benar berasal dari database.
  await prefs.setInt('user_id', id);if(akun['perangkat_id']==null){final pid=await ambilPerangkatId();if(pid!=null)await supa('POST','rpc/catat_perangkat',{'p_perangkat':pid});}
  await prefs.remove('id_khusus');

  if (nm.isNotEmpty) {
    await prefs.setString('nama_profil', nm);
  }

  final d = int.tryParse('${akun['diamond']}') ?? 0;
  final lv = int.tryParse('${akun['level']}') ?? 42;
  final ex = int.tryParse('${akun['exp']}') ?? 0;
  final po = int.tryParse('${akun['poin']}') ?? 0;
  final ka = int.tryParse('${akun['kacang']}') ?? 1000;
  final kh = int.tryParse('${akun['kacang_hari_ini']}') ?? 0;

  if (!mounted) return;

  setState(() {
    userId = id;
    userIdKu = id;
    diamond = d;
    expKu = ex; levelKu = levelDariExpKu(expKu);
    saldoPoin = po;
    berlianMerahKu = ka;
    kacangHariIniKu = kh;
    sayaAdmin = false;vipTierKu=int.tryParse('${akun['vip_tier']}')??0;vipSampaiKu='${akun['vip_sampai']??''}';sayaReseller=akun['is_reseller']==true;stokDiamondKu=(int.tryParse('${akun['saldo_stok_reseller']}')??0)*44~/17;saldoStokResellerKu=int.tryParse('${akun['saldo_stok_reseller']}')??0;depositResellerTerbesarKu=int.tryParse('${akun['deposit_reseller_terbesar']}')??0;

    if ((akun['nama'] ?? '').toString().isNotEmpty) {
      namaProfil.value = akun['nama'].toString();
    }
    if ((akun['bio'] ?? '').toString().isNotEmpty) {
      bioProfil = akun['bio'].toString();
    }
    if ((akun['foto_profil'] ?? '').toString().isNotEmpty) {
      fotoProfil.value = akun['foto_profil'].toString();
    } else {
      final fotoLokal = prefs.getString('foto') ?? '';
      if (fotoLokal.isNotEmpty) {
        fotoProfil.value = fotoLokal;
        supa('PATCH', 'saldo?id=eq.$id', {'foto_profil': fotoLokal});
      }
    }
  });

  await prefs.setInt('diamond', d);await prefs.setInt('poin',po);await prefs.setInt('exp',ex);

  final admin = await supa(
    'GET',
    'admin_app?user_id=eq.$id&select=user_id',
  );

  if (mounted) {
    setState(() {
      sayaAdmin = id == 6666 || (admin is List && admin.isNotEmpty);
          peranAdminKu=sayaAdmin;
    });
  }

  final authIdHost = Supabase.instance.client.auth.currentUser?.id;
  if (authIdHost != null) {
    final vh = await supa('GET',
        'verifikasi_host?auth_id=eq.$authIdHost&select=status&order=created_at.desc');
    if (mounted) {
      setState(() {
        statusHostKu = (vh is List && vh.any((e)=>e['status']=='disetujui'))
            ? 'disetujui'
            : (vh is List && vh.isNotEmpty)
                ? (vh[0]['status'] ?? '').toString() : '';
        sayaHost = sayaAdmin || statusHostKu == 'disetujui';
            peranHostKu=statusHostKu=='disetujui'||userIdKu==6666;
      });
    }
  }

  final penggemar=await supa('GET','follow_user?diikuti=eq.$id&select=pengikut');
final favorit=await supa('GET','follow_user?pengikut=eq.$id&select=diikuti');
final kunjung=await supa('GET','kunjungan_profil?pemilik=eq.$id&select=pengunjung&limit=501');
if(mounted)setState((){
if(penggemar is List)jumlahPenggemar=penggemar.length;
if(favorit is List)jumlahFavorit=favorit.length;
if(penggemar is List&&favorit is List){
final gem=penggemar.map((e)=>((e as Map)['pengikut'] as num?)?.toInt()).whereType<int>().toSet();
final fav=favorit.map((e)=>((e as Map)['diikuti'] as num?)?.toInt()).whereType<int>().toSet();
jumlahTeman=fav.intersection(gem).length;
}
if(kunjung is List)jumlahPengunjung=kunjung.length;
});
final agency = await supa(
    'GET',
    'agency?user_id=eq.$id&select=*',
  );
  if (agency is List && agency.isNotEmpty && mounted) {
    setState(() => agencyKu = agency.first);
  }
  if (mounted) await sambungRealtimeTopup(id);
  if (mounted) await prosesUndanganOtomatis();
}

Future<void> topUp()async{await Navigator.push(context,MaterialPageRoute(builder:(_)=>halamanTopUpUmum(diamond)));await refreshSaldo();}
Future<void> bukaParty(String judul,int kursi,bool audio)async{
await cekUpdate();if(belumUpdate){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Anda belum update, silahkan update')));return;}final r=await supa('POST','rpc/party_buat_room',{'p_judul':judul,'p_jumlah_kursi':kursi,'p_audio':audio});
if(r is! Map||r['room_id']==null){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Gagal buka party: ${r is Map?(r['message']??r):r}')));return;}
liveIdAktif='${r['room_id']}';
await Navigator.push(context,MaterialPageRoute(builder:(_)=>PartyRoom(host:Host(namaProfil.value,0,judul,cover:fotoProfil.value,fotoProfil:fotoProfil.value,ownerId:userIdKu,namaTampil:namaProfil.value,jenis:audio?'party_audio':'party_video',jumlahKursi:kursi,roomId:'${r['room_id']}'),isHost:true)));
await muatHosts();
}
Future<void> bukaRoom(Host h,bool isHost)async{
if(isHost||h.ownerId==userIdKu){await cekUpdate();if(belumUpdate){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Anda belum update, silahkan update')));return;}}
if(h.jenis=='party'||h.jenis=='party_audio'||h.jenis=='party_video'){await Navigator.push(context,MaterialPageRoute(builder:(_)=>PartyRoom(host:h,isHost:h.ownerId==userIdKu)));await muatHosts();return;}
String? liveId;
if(isHost){
final authId=Supabase.instance.client.auth.currentUser?.id;
if(authId==null)return;
if(!sayaAdmin){
final verifikasi=await supa('GET','verifikasi_host?auth_id=eq.$authId&status=eq.disetujui&select=id');
if(verifikasi is! List||verifikasi.isEmpty){
if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Verifikasi host belum disetujui. Silakan lakukan verifikasi terlebih dahulu.')));
return;
}
}
final jeda=await supa('POST','rpc/cek_jeda_live',{});
if(jeda is Map&&((jeda['sisa_menit'] as num?)??0)>0){
 if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Room kamu dimatikan sistem karena wajah tidak kelihatan / room gelap. Bisa live lagi ${jeda['sisa_menit']} menit lagi.')));
 return;
}
final resLive=await supa('POST','rpc/mulai_live',{'p_judul':h.title,'p_nama_tampil':namaProfil.value,'p_cover':(h.cover!=null&&h.cover!.startsWith('http'))?h.cover:null});if(resLive is String){liveId=resLive;liveIdAktif=liveId;}else{final err=(await SharedPreferences.getInstance()).getString('kitsune_supabase_error');if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(duration:const Duration(seconds:12),content:Text('Gagal mulai live: ${err??resLive}')));return;}
}
final hostAktif=isHost?Host("Host$userIdKu",h.viewers,h.title,cover:h.cover,fotoProfil:fotoProfil.value,ownerId:userIdKu,namaTampil:namaProfil.value):h;final sisa=await Navigator.push<int>(context,MaterialPageRoute(builder:(_)=>LiveRoom(host:hostAktif,diamond:diamond,isHost:isHost)));await muatId();if(liveId!=null){await supa('PATCH','hosts?id=eq.$liveId',{'is_live':false});await muatHosts();}
if(sisa!=null&&mounted){setState(()=>diamond=sisa);await muatId();(await SharedPreferences.getInstance()).setInt('diamond',diamond);}}

Widget homePage()=>Scaffold(
backgroundColor:const Color(0xFFFFF7FA),
appBar:AppBar(backgroundColor:const Color(0xFFFFF7FA),elevation:0,toolbarHeight:44,title:Row(mainAxisSize:MainAxisSize.min,children:[const Text('KITSUNE',style:TextStyle(color:Color(0xFF1A1A2E),fontWeight:FontWeight.w900,letterSpacing:0.5,fontSize:15)),const SizedBox(width:5),LogoRubah(ukuran:23),const SizedBox(width:5),const Text('LIVE',style:TextStyle(color:Color(0xFFFF2E7E),fontWeight:FontWeight.w900,letterSpacing:0.5,fontSize:15))]),actions:[
IconButton(icon:const Icon(Icons.search,color:Color(0xFF1A1A2E),size:24),onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>cariPage()))),
Padding(padding:const EdgeInsets.only(right:10),child:InkWell(onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>sultanPage())),child:const Text('🏆',style:TextStyle(fontSize:24)))),
]),
body:Stack(children:[Column(children:[
SizedBox(height:36,child:ListView(scrollDirection:Axis.horizontal,padding:const EdgeInsets.symmetric(horizontal:8),children:['Semua','New Host','Ngobrol','PK','Game','Tari'].map((t)=>Padding(padding:const EdgeInsets.only(right:8),child:InkWell(onTap:(){setState(()=>tabHome=t);muatHosts();},borderRadius:BorderRadius.circular(14),child:Container(padding:const EdgeInsets.symmetric(horizontal:14,vertical:7),decoration:BoxDecoration(borderRadius:BorderRadius.circular(14),color:tabHome==t?null:Colors.white,gradient:tabHome==t?const LinearGradient(colors:[Color(0xFFFF5C8A),Color(0xFFFF8A3D)]):null,border:Border.all(color:const Color(0xFFFFD6E4))),child:Text(t,style:TextStyle(color:tabHome==t?Colors.white:const Color(0xFF555770),fontWeight:FontWeight.bold)))))).toList())),
Column(children:[Padding(padding:const EdgeInsets.only(top:6),child:BannerGeser(onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>DaftarHostPage()))))]),
Expanded(child:(hostsTampil.isEmpty?RefreshIndicator(onRefresh:muatHosts,child:ListView(physics:const AlwaysScrollableScrollPhysics(),children:[const SizedBox(height:220),Center(child:Text('Belum ada host live.\nJadilah yang pertama live',textAlign:TextAlign.center,style:TextStyle(fontSize:16,color:Color(0xFF555770))))])):RefreshIndicator(onRefresh:muatHosts,child:GridView.builder(physics:const AlwaysScrollableScrollPhysics(),
padding:const EdgeInsets.all(12),
gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:2,childAspectRatio:0.92,crossAxisSpacing:12,mainAxisSpacing:12),
itemCount:hostsTampil.length,
itemBuilder:(_,i){
final h=hostsTampil[i];
const foto=<String,String>{};
const lv=<String,int>{};
const cols=[[Color(0xFFFF9EC4),Color(0xFFFF5C8A)],[Color(0xFF8EC5FF),Color(0xFF5C8AFF)],[Color(0xFFC49EFF),Color(0xFF8A5CFF)],[Color(0xFFFFC48E),Color(0xFFFF8A3D)]];
return InkWell(onTap:()=>bukaRoom(h,false),borderRadius:BorderRadius.circular(20),child:Container(decoration:BoxDecoration(borderRadius:BorderRadius.circular(20),boxShadow:const [BoxShadow(color:Color(0x33FF5C8A),blurRadius:12,offset:Offset(0,4))]),child:ClipRRect(borderRadius:BorderRadius.circular(20),child:Stack(fit:StackFit.expand,children:[
if(h.cover!=null&&h.cover!.startsWith('http'))gambarNet(h.cover!,fit:BoxFit.cover,errorBuilder:(_,__,___)=>Container(decoration:BoxDecoration(gradient:LinearGradient(colors:cols[i%cols.length])))) else if(h.cover!=null)Image.file(File(h.cover!),fit:BoxFit.cover)
else if(foto[h.name]!=null)gambarNet(foto[h.name]!,fit:BoxFit.cover,errorBuilder:(_,__,___)=>Container(decoration:BoxDecoration(gradient:LinearGradient(colors:cols[i%cols.length]))))
else Container(decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:cols[i%cols.length])),child:Center(child:Text(h.name[0].toUpperCase(),style:TextStyle(fontSize:72,color:Colors.white.withOpacity(0.6),fontWeight:FontWeight.w900)))),
Positioned(top:10,left:10,child:Container(padding:const EdgeInsets.symmetric(horizontal:10,vertical:4),decoration:BoxDecoration(color:const Color(0xFFFF2E7E),borderRadius:BorderRadius.circular(20)),child:const Text('● LIVE',style:TextStyle(color:Colors.white,fontSize:11,fontWeight:FontWeight.w900)))),
Positioned(top:10,right:10,child:Container(padding:const EdgeInsets.symmetric(horizontal:8,vertical:4),decoration:BoxDecoration(color:Colors.white.withOpacity(0.55),borderRadius:BorderRadius.circular(20)),child:Text('👁 ${h.viewers}',style:const TextStyle(color:Color(0xFF1A1A2E),fontSize:11,fontWeight:FontWeight.bold)))),
Positioned(left:0,right:0,bottom:0,child:Container(padding:const EdgeInsets.all(10),decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[Colors.transparent,Colors.white.withOpacity(0.92)])),child:Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisSize:MainAxisSize.min,children:[
Row(children:[avatarHost(h,14),const SizedBox(width:6),Expanded(child:Text(h.name,maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(color:Color(0xFF1A1A2E),fontWeight:FontWeight.w900,fontSize:12)))]),
const SizedBox(height:3),
Text(h.title,maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(color:Color(0xFF555770),fontSize:12)),
const SizedBox(height:4),
Row(children:[Container(padding:const EdgeInsets.symmetric(horizontal:8,vertical:2),decoration:BoxDecoration(color:const Color(0xFFFFC93D),borderRadius:BorderRadius.circular(8)),child:Text('👑 Lv.${lv[h.name]??1}',style:const TextStyle(color:Colors.white,fontSize:11,fontWeight:FontWeight.w900))),const SizedBox(width:6),const Text('🇮🇩',style:TextStyle(fontSize:14))]),
]))),
]))));
}))))]),const Positioned.fill(child:IgnorePointer(child:SakuraJatuh()))]));
Widget placeholder(String teks)=>Scaffold(backgroundColor:const Color(0xFF12071F),appBar:AppBar(backgroundColor:const Color(0xFF12071F),iconTheme:const IconThemeData(color:Colors.white),title:Text(teks,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900))),body:Center(child:Text('$teks\nsegera hadir',textAlign:TextAlign.center,style:const TextStyle(color:Colors.white70,fontSize:16))));
int saldoPoin=0;int jumlahPenggemar=0;int jumlahFavorit=0;int jumlahTeman=0;int jumlahPengunjung=0;
String formatRupiah(int n){final t=n.toString();final b=StringBuffer();for(int i=0;i<t.length;i++){if(i>0&&(t.length-i)%3==0)b.write('.');b.write(t[i]);}return b.toString();}
final botToken=String.fromEnvironment('BOT_TOKEN');
final chatId=String.fromEnvironment('CHAT_ID');
Future<bool> kirimTelegram(String teks)async{
if(botToken.isEmpty||chatId.isEmpty)return false;
try{
final client=HttpClient();
final req=await client.postUrl(Uri.parse('https://api.telegram.org/bot$botToken/sendMessage'));
req.headers.contentType=ContentType.json;
req.write(jsonEncode({'chat_id':chatId,'text':teks}));
final res=await req.close();
await res.transform(utf8.decoder).join();
client.close();
return res.statusCode==200;
}catch(_){return false;}
}
Widget tarikPage(String m){
final nomor=TextEditingController();
final nama=TextEditingController();
final jumlah=TextEditingController();
bool loading=false;
return StatefulBuilder(builder:(context,setLocal)=>Scaffold(appBar:AppBar(title:Text('Tarik ke $m')),body:Padding(padding:const EdgeInsets.all(16),child:Column(children:[
TextField(controller:nomor,keyboardType:TextInputType.phone,decoration:InputDecoration(labelText:m=='Rekening Bank'?'Nomor rekening':'Nomor HP $m',border:const OutlineInputBorder())),
const SizedBox(height:12),
TextField(controller:nama,decoration:const InputDecoration(labelText:'Nama pemilik',border:OutlineInputBorder())),
const SizedBox(height:12),
TextField(controller:jumlah,keyboardType:TextInputType.number,decoration:InputDecoration(labelText:'Jumlah penarikan (poin)',helperText:'Saldo ${formatRupiah(saldoPoin)} poin = Rp${formatRupiah(saldoPoin~/4)} - WD pertama Rp20.000-Rp50.000 kelipatan Rp10.000 gratis potongan, selanjutnya minimal Rp100.000 kelipatan Rp50.000 potongan 3%',border:const OutlineInputBorder())),
Padding(padding:const EdgeInsets.only(top:8),child:Wrap(spacing:8,runSpacing:8,children:[for(final n in [80000,120000,160000,200000,400000,600000,800000])ActionChip(label:Text('Rp${formatRupiah(n~/4)}'),onPressed:()=>jumlah.text='$n'),ActionChip(label:const Text('Tarik Semua'),onPressed:(){final t=saldoPoin<=350000?(saldoPoin~/40000)*40000:(saldoPoin~/200000)*200000;jumlah.text=t>200000&&t<400000?'200000':'$t';})])),const SizedBox(height:20),
SizedBox(width:double.infinity,child:ElevatedButton(onPressed:loading?null:()async{
final j=int.tryParse(jumlah.text.replaceAll('.','').replaceAll(',','').trim())??0;
String pesan;
bool berhasil=false;
if(nomor.text.trim().isEmpty||nama.text.trim().isEmpty){pesan='Nomor dan nama wajib diisi.';}
else if(!((j>=80000&&j<=200000&&j%40000==0)||(j>=400000&&j%200000==0))){pesan='WD pertama Rp20.000-Rp50.000 kelipatan Rp10.000 (80.000-200.000 poin), selanjutnya minimal Rp100.000 kelipatan Rp50.000.';}
else if(nomor.text.replaceAll(RegExp(r'[^0-9]'),'').length<9){pesan='Nomor tidak valid, minimal 9 angka.';}else if(j>saldoPoin){pesan='Saldo tidak cukup. Saldo kamu ${formatRupiah(saldoPoin)} poin.';}
else{
setLocal(()=>loading=true);
var potong=await supa('POST','rpc/tarik_poin',{'p_id':userIdKu,'p_jumlah':j,'p_metode':m,'p_nomor':nomor.text.trim(),'p_nama':nama.text.trim()});if(potong is List&&potong.isNotEmpty)berhasil=await kirimTelegram(['Pengajuan penarikan','Metode: $m','Nomor: ${nomor.text.trim()}','Nama: ${nama.text.trim()}','Jumlah: ${formatRupiah(j)} poin = Rp${formatRupiah(j~/4)}',if(j>=400000)'Potongan 3%: Rp${formatRupiah(j~/4*3~/100)}','Uang masuk: Rp${formatRupiah(j>=400000?j~/4-j~/4*3~/100:j~/4)}','Sisa saldo: ${formatRupiah(saldoPoin-j)} poin'].join('\n'));
if(potong is List&&potong.isNotEmpty&&mounted)setState(()=>saldoPoin=potong[0]['sisa'] as int);
pesan=(potong is List&&potong.isNotEmpty)?'Pengajuan terkirim. Uang masuk Rp${formatRupiah(j>=400000?j~/4-j~/4*3~/100:j~/4)}${j>=400000?' setelah potongan 3%':' tanpa potongan'}, sedang diproses.':'Ditolak server. WD pertama Rp20.000-Rp50.000 kelipatan Rp10.000, selanjutnya minimal Rp100.000 kelipatan Rp50.000, saldo harus cukup, tidak ada pengajuan pending, dan nomor serta perangkat tidak dipakai akun lain.';
if(context.mounted)setLocal(()=>loading=false);
}
if(context.mounted)showDialog(context:context,builder:(_)=>AlertDialog(content:Text(pesan),actions:[TextButton(onPressed:(){Navigator.pop(context);if(berhasil)Navigator.pop(context);},child:const Text('OK'))]));
},child:Text(loading?'Mengirim...':'Ajukan Penarikan'))),
]))));
}
Widget opsiTarik(String m,IconData i,Color c)=>Builder(builder:(context)=>Card(child:ListTile(leading:CircleAvatar(backgroundColor:c,child:Icon(i,color:Colors.white)),title:Text(m),subtitle:const Text('WD pertama Rp20.000-Rp50.000 gratis potongan, selanjutnya minimal Rp100.000 potongan 3%'),trailing:const Icon(Icons.chevron_right),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>tarikPage(m))))));

Widget sultanPage(){
 int tabUtama=0;
 int tabPesona=0;
 int tabSultan=0;
 final cache=<String,Future<dynamic>>{};
 const kategori=['pesona','menang','skor','cekin'];
 const namaKategori=['Pesona','Menang','Skor','Check-in'];
 const periode=['harian','mingguan','bulanan'];
 const namaPeriode=['Harian','Mingguan','Bulanan'];
 const warna=[Color(0xFFE91E63),Color(0xFFD81B9A),Color(0xFF1565D8),Color(0xFF8E24AA)];
 int angka(dynamic v)=>(v as num?)?.toInt()??0;
 int nominal(String k,int r){
  if(k=='pesona'){
   if(r==1)return 2000000;
   if(r==2)return 800000;
   if(r==3)return 500000;
   if(r==4)return 300000;
   if(r==5)return 150000;
   if(r>=6&&r<=10)return 80000;
   if(r>=11&&r<=15)return 60000;
   if(r>=16&&r<=20)return 40000;
   if(r>=21&&r<=30)return 20000;
   if(r>=31&&r<=50)return 10000;
  }
  if(k=='menang'){
   if(r==1)return 400000;
   if(r==2)return 240000;
   if(r==3)return 160000;
   if(r>=4&&r<=5)return 100000;
   if(r>=6&&r<=10)return 60000;
   if(r>=11&&r<=20)return 30000;
   if(r>=21&&r<=30)return 20000;
   if(r>=31&&r<=50)return 10000;
  }
  if(k=='skor'){
   if(r==1)return 600000;
   if(r==2)return 360000;
   if(r==3)return 240000;
   if(r>=4&&r<=5)return 150000;
   if(r>=6&&r<=10)return 90000;
   if(r>=11&&r<=20)return 45000;
   if(r>=21&&r<=30)return 30000;
   if(r>=31&&r<=50)return 15000;
  }
  if(k=='cekin'){
   if(r==1)return 200000;
   if(r==2)return 150000;
   if(r==3)return 100000;
   if(r==4)return 50000;
   if(r==5)return 40000;
   if(r>=6&&r<=10)return 30000;
   if(r>=11&&r<=20)return 20000;
   if(r>=21&&r<=30)return 10000;
  }
  return 0;
 }
 int syarat(String k,int r){
  if(k=='cekin'){
   if(r==1)return 10000;
   if(r==2)return 7500;
   if(r==3)return 5000;
   if(r==4)return 2500;
   if(r==5)return 2000;
   if(r>=6&&r<=10)return 1500;
   if(r>=11&&r<=20)return 1000;
   if(r>=21&&r<=30)return 500;
   return 0;
  }
  return 2*nominal(k,r);
 }
 Future<dynamic> ambil(String kunci){
  return cache.putIfAbsent(kunci,(){
   if(kunci.startsWith('sultan_')){
    return supa('POST','rpc/ranking_sultan',{'p_periode':kunci.substring(7)});
   }
   return supa('POST','rpc/ranking_bonus',{'p_kategori':kunci});
  });
 }
 Widget avatar(Map e,double r){
  final foto='${e['foto']??''}';
  return CircleAvatar(radius:r,backgroundColor:Colors.white24,backgroundImage:foto.isNotEmpty?NetworkImage(foto):null,child:foto.isEmpty?Icon(Icons.person,color:Colors.white,size:r):null);
 }
 String labelSkor(String k,Map e){
  final skor=formatRupiah(angka(e['skor']));
  if(k=='menang'||k=='skor')return '$skor skor PK';
  if(k=='cekin')return '$skor poin check-in';
  if(k.startsWith('sultan'))return '$skor diamond terkirim';
  return '$skor poin';
 }
 List<List<dynamic>> tingkat(String k){
  if(k=='pesona')return [[1,'1'],[2,'2'],[3,'3'],[4,'4'],[5,'5'],[6,'6-10'],[11,'11-15'],[16,'16-20'],[21,'21-30'],[31,'31-50']];
  if(k=='cekin')return [[1,'1'],[2,'2'],[3,'3'],[4,'4'],[5,'5'],[6,'6-10'],[11,'11-20'],[21,'21-30']];
  return [[1,'1'],[2,'2'],[3,'3'],[4,'4-5'],[6,'6-10'],[11,'11-20'],[21,'21-30'],[31,'31-50']];
 }
 return StatefulBuilder(builder:(context,setS){
  final sultan=tabUtama==1;
  final kunci=sultan?'sultan_${periode[tabSultan]}':kategori[tabPesona];
  final warnaTab=sultan?const Color(0xFF9C6B12):warna[tabPesona];
  Widget tombolUtama(String teks,int nilai){
   final aktif=tabUtama==nilai;
   return InkWell(onTap:()=>setS(()=>tabUtama=nilai),child:Container(padding:const EdgeInsets.symmetric(horizontal:22,vertical:9),decoration:BoxDecoration(gradient:aktif?const LinearGradient(colors:[Color(0xFFFF2E7E),Color(0xFFFF8A00)]):null,color:aktif?null:const Color(0x66000000),border:Border.all(color:aktif?const Color(0xFFFFD76A):Colors.white24),borderRadius:BorderRadius.circular(999)),child:Text(teks,style:TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:16))));
  }
  Widget tombolSub(String teks,bool aktif,VoidCallback tekan){
   return Padding(padding:const EdgeInsets.only(right:8),child:InkWell(onTap:tekan,child:Container(padding:const EdgeInsets.symmetric(horizontal:18,vertical:8),decoration:BoxDecoration(gradient:aktif?const LinearGradient(colors:[Color(0xFFFF2E7E),Color(0xFFFF8A00)]):null,color:aktif?null:const Color(0x66000000),border:Border.all(color:aktif?const Color(0xFFFFD76A):Colors.white24),borderRadius:BorderRadius.circular(999)),child:Text(teks,style:TextStyle(color:Colors.white,fontWeight:FontWeight.w900)))));
  }
  final subTabs=<Widget>[];
  if(sultan){
   for(int i=0;i<periode.length;i++){
    final idx=i;
    subTabs.add(tombolSub(namaPeriode[idx],tabSultan==idx,()=>setS(()=>tabSultan=idx)));
   }
  }else{
   for(int i=0;i<kategori.length;i++){
    final idx=i;
    subTabs.add(tombolSub(namaKategori[idx],tabPesona==idx,()=>setS(()=>tabPesona=idx)));
   }
  }
  Widget podiumItem(List daftar,int idx,double radius,bool tengah){
   final ada=idx<daftar.length;
   final e=ada?daftar[idx] as Map:<String,dynamic>{};
   final rank=idx+1;
   return Expanded(child:Column(mainAxisSize:MainAxisSize.min,children:[
    Icon(tengah?Icons.emoji_events:Icons.military_tech,color:tengah?const Color(0xFFFFD76A):Colors.white,size:tengah?36:27),
    const SizedBox(height:4),
      Stack(alignment:Alignment.center,children:[
       if(tengah)Image.asset('assets/images/frame_rank1_kitsune.webp',width:(radius*2)+28,height:(radius*2)+22,fit:BoxFit.contain),
       Container(decoration:BoxDecoration(shape:BoxShape.circle,border:Border.all(color:tengah?const Color(0xFFFFD76A):(idx==1?const Color(0xFFC0C0C0):const Color(0xFFCD7F32)),width:tengah?4:3),boxShadow:[BoxShadow(color:Colors.black.withOpacity(.25),blurRadius:8,offset:const Offset(0,3))]),child:ada?avatar(e,radius):CircleAvatar(radius:radius,backgroundColor:Colors.white24,child:Text('$rank',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,shadows:[Shadow(color:Colors.black54,blurRadius:6)])))),
      ]),
    const SizedBox(height:6),
    Text(ada?'${e['nama']??'-'}':'-',maxLines:1,overflow:TextOverflow.ellipsis,textAlign:TextAlign.center,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900)),
    Text(ada?labelSkor(kunci,e):'Belum ada',maxLines:1,overflow:TextOverflow.ellipsis,textAlign:TextAlign.center,style:const TextStyle(color:Colors.white,fontSize:11,shadows:[Shadow(color:Colors.black54,blurRadius:6)])),
    if(!sultan)Padding(padding:const EdgeInsets.only(top:5),child:Container(padding:const EdgeInsets.symmetric(horizontal:9,vertical:4),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFFFF2E7E),Color(0xFFFF8A00)]),border:Border.all(color:const Color(0xFFFFD76A)),borderRadius:BorderRadius.circular(999)),child:Text('${formatRupiah(nominal(kategori[tabPesona],rank))} poin',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:11)))),
   ]));
  }
    return Scaffold(
     backgroundColor:const Color(0xFF2A1030),
     body:Stack(children:[
      Positioned.fill(child:Image.asset('assets/images/bg_ranking_kitsune.webp',fit:BoxFit.cover)),
      Positioned.fill(child:Container(decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[warnaTab.withOpacity(.82),warnaTab.withOpacity(.38),const Color(0x59FFF1F6),const Color(0xE6FFF7FA)],stops:const [0,.35,.7,1])))),
      SafeArea(child:Column(children:[
     Padding(padding:const EdgeInsets.fromLTRB(6,6,6,8),child:Row(children:[
      IconButton(onPressed:()=>Navigator.pop(context),icon:const Icon(Icons.arrow_back,color:Colors.white)),
      Expanded(child:Center(child:Container(padding:const EdgeInsets.all(3),decoration:BoxDecoration(color:const Color(0x66000000),border:Border.all(color:Colors.white24),borderRadius:BorderRadius.circular(999)),child:Row(mainAxisSize:MainAxisSize.min,children:[tombolUtama('Pesona',0),tombolUtama('Sultan',1)])))),
      IconButton(onPressed:(){cache.remove(kunci);setS((){});},icon:const Icon(Icons.refresh,color:Colors.white)),
      IconButton(onPressed:(){
       showDialog(context:context,builder:(c)=>AlertDialog(
        title:const Text('Aturan Peringkat'),
        content:const Text('Pesona dihitung dari poin gift yang masuk ke host. Gift reguler 70 persen, Lucky Gift 2,5 persen. Bonus cair kalau skor minimal 2x bonus rank-nya. Menang urutannya dari jumlah menang PK. Skor dari total skor PK. Check-in dari jumlah penonton check-in x 100. Bonus kemarin dibayar otomatis setelah 00.00 WIB. Admin dan akun bot tidak ikut peringkat.'),
        actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('Tutup'))],
       ));
      },icon:const Icon(Icons.info_outline,color:Colors.white)),
     ])),
     SingleChildScrollView(scrollDirection:Axis.horizontal,padding:const EdgeInsets.symmetric(horizontal:14),child:Row(children:subTabs)),
     const SizedBox(height:10),
     Expanded(child:FutureBuilder(future:ambil(kunci),builder:(c,snap){
      if(snap.connectionState!=ConnectionState.done){
       return const Center(child:CircularProgressIndicator(color:Colors.white));
      }
      final data=snap.data is Map?snap.data as Map:<String,dynamic>{};
      final daftar=data['daftar'] is List?data['daftar'] as List:[];
      final saya=data['saya'] is Map?data['saya'] as Map:<String,dynamic>{};
      final pool=angka(data['pool']);
      final baris=<Widget>[];
      for(final item in daftar){
       final e=item as Map;
       final rank=angka(e['peringkat']);
       final bonus=angka(e['bonus']);
       final syaratRank=angka(e['syarat']);
       final lolos=e['lolos']==true;
       String tambahan='';
       if(kunci=='menang')tambahan='WIN x${angka(e['tambahan'])}';
       if(kunci=='cekin')tambahan='${angka(e['tambahan'])} check-in';
       baris.add(Padding(padding:const EdgeInsets.symmetric(vertical:9),child:Row(children:[
        SizedBox(width:34,child:Text('$rank',textAlign:TextAlign.center,style:TextStyle(fontWeight:FontWeight.w900,color:rank<=3?const Color(0xFFFF8A00):const Color(0xFF1A1A2E),fontSize:16))),
        Container(decoration:BoxDecoration(shape:BoxShape.circle,border:Border.all(color:rank<=3?const Color(0xFFFFB300):const Color(0xFFFFC2D6),width:2)),child:avatar(e,22)),
        const SizedBox(width:10),
        Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
         Text('${e['nama']??'-'}',maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(fontWeight:FontWeight.w900,color:Color(0xFF1A1A2E))),
         Text('Lv User ${angka(e['level'])}${e['is_host']==true?' - HOST Lv ${angka(e['level_host'])}':''}${tambahan.isEmpty?'':' - $tambahan'}',maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(color:Colors.grey,fontSize:11)),
         Text(labelSkor(kunci,e),style:TextStyle(color:warnaTab,fontWeight:FontWeight.bold,fontSize:12)),
        ])),
        if(!sultan)SizedBox(width:104,child:Column(crossAxisAlignment:CrossAxisAlignment.end,children:[
         Text('${formatRupiah(bonus)} poin',textAlign:TextAlign.right,style:TextStyle(fontWeight:FontWeight.w900,color:lolos?const Color(0xFF159947):Colors.grey)),
         Text(lolos?'Syarat lolos':'Syarat ${formatRupiah(syaratRank)}',textAlign:TextAlign.right,style:TextStyle(fontSize:10,color:lolos?const Color(0xFF159947):Colors.grey)),
        ])),
       ])));
       baris.add(const Divider(height:1,color:Color(0xFFFFE3EE)));
      }
      if(baris.isNotEmpty)baris.removeLast();
      final tingkatChips=<Widget>[];
      if(!sultan){
       for(final t in tingkat(kategori[tabPesona])){
        tingkatChips.add(Container(padding:const EdgeInsets.symmetric(horizontal:10,vertical:6),decoration:BoxDecoration(color:const Color(0xFFFFE3EE),border:Border.all(color:const Color(0xFFFFB3CD)),borderRadius:BorderRadius.circular(999)),child:Text('Rank ${t[1]}: ${formatRupiah(nominal(kategori[tabPesona],t[0] as int))} poin',style:TextStyle(color:warnaTab,fontWeight:FontWeight.bold,fontSize:11))));
       }
      }
      final rankSaya=angka(saya['peringkat']);
      String teksSaya;
      if(rankSaya<=0){
       teksSaya=sultan?'Belum masuk peringkat Sultan':'Belum masuk peringkat hari ini';
      }else if(sultan){
       teksSaya=labelSkor(kunci,saya);
      }else{
       teksSaya='${labelSkor(kunci,saya)} - Bonus ${formatRupiah(angka(saya['bonus']))} poin${saya['lolos']==true?' - Syarat lolos':' - Syarat ${formatRupiah(angka(saya['syarat']))}'}';
      }
      final isiDaftar=<Widget>[
       const Text('Peringkat',style:TextStyle(fontWeight:FontWeight.w900,fontSize:17,color:Color(0xFF1A1A2E))),
       const SizedBox(height:6),
      ];
      if(daftar.isEmpty){
       isiDaftar.add(const Padding(padding:EdgeInsets.symmetric(vertical:18),child:Text('Belum ada yang masuk peringkat. Jadilah yang pertama.',style:TextStyle(color:Colors.grey))));
      }else{
       isiDaftar.addAll(baris);
      }
      final bagianTingkat=sultan?const SizedBox.shrink():Container(
       padding:const EdgeInsets.all(14),
       decoration:BoxDecoration(color:const Color(0xF2FFF7FA),borderRadius:BorderRadius.circular(20),border:Border.all(color:const Color(0xFFFFC2D6)),boxShadow:[BoxShadow(color:Colors.black.withOpacity(.12),blurRadius:10,offset:const Offset(0,3))]),
       child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        const Text('Bonus per Peringkat',style:TextStyle(fontWeight:FontWeight.w900,fontSize:16,color:Color(0xFF1A1A2E))),
        const SizedBox(height:8),
        Wrap(spacing:8,runSpacing:8,children:tingkatChips),
       ]),
      );
      return Column(children:[
       Expanded(child:ListView(padding:const EdgeInsets.fromLTRB(14,2,14,14),children:[
          Container(
           padding:const EdgeInsets.all(16),
           decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[warnaTab.withOpacity(.85),const Color(0xE62A1030)]),borderRadius:BorderRadius.circular(24),border:Border.all(color:const Color(0xFFFFD76A),width:2),boxShadow:[BoxShadow(color:Colors.black.withOpacity(.22),blurRadius:14,offset:const Offset(0,5))]),
           child:Row(children:[
            Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          const Icon(Icons.emoji_events,color:Color(0xFFFFD76A),size:34),
          const SizedBox(height:4),
          Text(sultan?'Ranking Sultan ${namaPeriode[tabSultan]}':'Pool Bonus ${namaKategori[tabPesona]}',style:const TextStyle(color:Color(0xFFFFD76A),fontWeight:FontWeight.w900)),
          Text(sultan?namaPeriode[tabSultan]:formatRupiah(pool),style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:34,shadows:[Shadow(color:Color(0xFFFF8A00),blurRadius:12)])),
          Text(sultan?'Total diamond gift terkirim':'Bonus poin harian - ${data['tanggal']??''}',style:const TextStyle(color:Colors.white70,fontSize:12)),
            if(!sultan)const Text('Dibayar otomatis setelah 00.00 WIB',style:const TextStyle(color:Colors.white70,fontSize:12)),
            ])),
            const SizedBox(width:8),
            Image.asset('assets/images/rubah_ranking.webp',width:92,height:82,fit:BoxFit.contain),
           ]),
          ),
        const SizedBox(height:12),
        Container(
         padding:const EdgeInsets.all(16),
         decoration:BoxDecoration(gradient:const LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[Color(0xB32A1030),Color(0x802A1030)]),borderRadius:BorderRadius.circular(24),border:Border.all(color:const Color(0x99FFD76A)),boxShadow:[BoxShadow(color:Colors.black.withOpacity(.18),blurRadius:12,offset:const Offset(0,4))]),
         child:Row(crossAxisAlignment:CrossAxisAlignment.end,children:[
          podiumItem(daftar,1,34,false),
          podiumItem(daftar,0,45,true),
          podiumItem(daftar,2,34,false),
         ]),
        ),
        const SizedBox(height:12),
        bagianTingkat,
        if(!sultan)const SizedBox(height:12),
        Container(
         padding:const EdgeInsets.all(14),
         decoration:BoxDecoration(color:const Color(0xF2FFF7FA),borderRadius:BorderRadius.circular(20),border:Border.all(color:const Color(0xFFFFC2D6)),boxShadow:[BoxShadow(color:Colors.black.withOpacity(.12),blurRadius:10,offset:const Offset(0,3))]),
         child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:isiDaftar),
        ),
       ])),
         Container(
          width:double.infinity,
          decoration:const BoxDecoration(gradient:LinearGradient(colors:[Color(0xFFFFF1F6),Color(0xFFFFE3EE)]),border:Border(top:BorderSide(color:Color(0xFFFFD76A),width:2))),
        padding:const EdgeInsets.fromLTRB(16,10,16,12),
        child:Row(children:[
         Image.asset('assets/images/rubah_ranking.webp',width:38,height:32,fit:BoxFit.contain),
         const SizedBox(width:10),
         Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text('Peringkat Saya: ${rankSaya>0?rankSaya:'-'}',style:const TextStyle(fontWeight:FontWeight.w900,color:Color(0xFF1A1A2E))),
          Text(teksSaya,maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(color:Colors.grey,fontSize:12)),
         ])),
        ]),
       ),
      ]);
     })),
      ])),
     ]),
    );
 });
}

  Widget halamanSosial(String tabAwal){
const labelTab=['Teman','Favorit','Penggemar','Pengunjung'];
int tab=labelTab.indexOf(tabAwal);if(tab<0)tab=0;
bool muat=false;bool selesai=false;String kata='';
Set<int> favorit={};Set<int> penggemar={};List<int> pengunjung=[];
Map<int,String> waktuKunjung={};Map<int,Map> profil={};
return StatefulBuilder(builder:(context,setS){
Future<void> ambil()async{
final hasil=await Future.wait([
supa('GET','follow_user?pengikut=eq.$userIdKu&select=diikuti'),
supa('GET','follow_user?diikuti=eq.$userIdKu&select=pengikut'),
supa('GET','kunjungan_profil?pemilik=eq.$userIdKu&select=pengunjung,waktu&order=waktu.desc&limit=501'),
]);
Set<int> idsDari(dynamic r,String k)=>r is List?r.map((e)=>((e as Map)[k] as num?)?.toInt()).whereType<int>().toSet():{};
final fav=idsDari(hasil[0],'diikuti');
final gem=idsDari(hasil[1],'pengikut');
final kun=<int>[];final wk=<int,String>{};
if(hasil[2] is List)for(final e in hasil[2] as List){final m=e as Map;final id=(m['pengunjung'] as num?)?.toInt();if(id!=null&&id!=userIdKu&&!kun.contains(id)){kun.add(id);wk[id]='${m['waktu']??''}';}}
final semua=<int>{...fav,...gem,...kun}.toList();
final prof=<int,Map>{};
for(var i=0;i<semua.length;i+=100){
final potong=semua.skip(i).take(100).toList();
final pr=await supa('GET','profil_publik?id=in.(${potong.join(',')})&select=id,nama,foto_profil,level,level_host,is_host,jenis_kelamin');
if(pr is List)for(final e in pr){final m=Map<String,dynamic>.from(e as Map);final id=(m['id'] as num?)?.toInt();if(id!=null)prof[id]=m;}
}
if(!context.mounted)return;
setS((){favorit=fav;penggemar=gem;pengunjung=kun;waktuKunjung=wk;profil=prof;selesai=true;});
if(mounted)setState((){jumlahFavorit=fav.length;jumlahPenggemar=gem.length;jumlahTeman=fav.intersection(gem).length;jumlahPengunjung=kun.length;});
}
if(!muat){muat=true;muatHosts();ambil();}
Future<void> ubahIkut(int id)async{
if(favorit.contains(id)){await supa('DELETE','follow_user?pengikut=eq.$userIdKu&diikuti=eq.$id');if(context.mounted)setS(()=>favorit.remove(id));}
else{await supa('POST','follow_user',{'pengikut':userIdKu,'diikuti':id});if(context.mounted)setS(()=>favorit.add(id));}
if(mounted)setState((){jumlahFavorit=favorit.length;jumlahTeman=favorit.intersection(penggemar).length;});
}
String formatWaktu(String teks){final t=DateTime.tryParse(teks)?.toLocal();if(t==null)return '';String dua(int n)=>n.toString().padLeft(2,'0');final jam='${dua(t.hour)}:${dua(t.minute)}';final kini=DateTime.now();return t.year==kini.year&&t.month==kini.month&&t.day==kini.day?jam:'${dua(t.day)}/${dua(t.month)} $jam';}
Widget pil(IconData ikon,String teks,Color warna)=>Container(padding:const EdgeInsets.symmetric(horizontal:8,vertical:2),decoration:BoxDecoration(color:warna,borderRadius:BorderRadius.circular(12)),child:Row(mainAxisSize:MainAxisSize.min,children:[Icon(ikon,size:12,color:Colors.white),Text(teks,style:const TextStyle(color:Colors.white,fontSize:12,fontWeight:FontWeight.w900))]));
List<int> daftar;
if(tab==0)daftar=favorit.intersection(penggemar).toList();
else if(tab==1)daftar=favorit.toList();
else if(tab==2)daftar=penggemar.toList();
else daftar=List.of(pengunjung);
if(tab!=3)daftar.sort((a,b)=>'${profil[a]?['nama']??''}'.toLowerCase().compareTo('${profil[b]?['nama']??''}'.toLowerCase()));
if(kata.isNotEmpty)daftar=daftar.where((id)=>'$id'.contains(kata)||'${profil[id]?['nama']??''}'.toLowerCase().contains(kata)).toList();
final idKata=int.tryParse(kata);
const kosong=['Belum ada teman.\nSaling ikuti biar jadi teman','Belum mengikuti siapa pun','Belum ada penggemar','Belum ada yang lihat profilmu'];
return Scaffold(backgroundColor:const Color(0xFFFFF7FA),
appBar:AppBar(backgroundColor:const Color(0xFFFFF7FA),elevation:0,iconTheme:const IconThemeData(color:Color(0xFF1A1A2E)),titleSpacing:0,
title:Padding(padding:const EdgeInsets.only(right:16),child:TextField(onChanged:(v)=>setS(()=>kata=v.trim().toLowerCase()),style:const TextStyle(color:Color(0xFF1A1A2E)),decoration:InputDecoration(hintText:'Cari PenggunaID, RuanganID',filled:true,fillColor:const Color(0xFFF1F1F5),prefixIcon:const Icon(Icons.search,color:Colors.grey),border:OutlineInputBorder(borderRadius:BorderRadius.circular(24),borderSide:BorderSide.none),contentPadding:const EdgeInsets.symmetric(vertical:10))))),
body:Column(children:[
Row(children:[for(var i=0;i<4;i++)Expanded(child:InkWell(onTap:()=>setS(()=>tab=i),child:Container(padding:const EdgeInsets.symmetric(vertical:12),decoration:BoxDecoration(border:Border(bottom:BorderSide(color:tab==i?const Color(0xFF1A1A2E):const Color(0xFFE3E3EA),width:tab==i?3:1))),child:Text(labelTab[i],textAlign:TextAlign.center,style:TextStyle(color:tab==i?const Color(0xFF1A1A2E):Colors.grey,fontWeight:tab==i?FontWeight.w900:FontWeight.w600)))))]),
if(selesai&&idKata!=null&&idKata!=userIdKu&&!daftar.contains(idKata))ListTile(leading:const Icon(Icons.search,color:Color(0xFFFF2E7E)),title:Text('Cari ID $idKata',style:const TextStyle(fontWeight:FontWeight.w900,color:Color(0xFF1A1A2E))),onTap:()async{final r=await supa('GET','profil_publik?id=eq.$idKata&select=id&limit=1');if(!context.mounted)return;if(r is List&&r.isNotEmpty){kartuProfilUmum(context,idKata);}else{ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('ID tidak ditemukan')));}}),
Expanded(child:RefreshIndicator(onRefresh:ambil,child:!selesai
?ListView(physics:const AlwaysScrollableScrollPhysics(),children:const [SizedBox(height:220),Center(child:SizedBox(height:22,width:22,child:CircularProgressIndicator(strokeWidth:2,color:Color(0xFFFF2E7E))))])
:daftar.isEmpty
?ListView(physics:const AlwaysScrollableScrollPhysics(),children:[const SizedBox(height:220),Center(child:Text(kosong[tab],textAlign:TextAlign.center,style:const TextStyle(color:Color(0xFF555770))))])
:ListView.builder(physics:const AlwaysScrollableScrollPhysics(),itemCount:daftar.length,itemBuilder:(_,i){
final id=daftar[i];final pr=profil[id]??{};
final namaMentah='${pr['nama']??''}'.trim();final nama=namaMentah.isEmpty?'ID $id':namaMentah;
final foto='${pr['foto_profil']??''}';
final lv=(pr['level'] as num?)?.toInt()??1;
final lvHost=(pr['level_host'] as num?)?.toInt()??1;
final isHost=pr['is_host']==true;
final jk='${pr['jenis_kelamin']??''}'.toLowerCase();
final cewek=jk.contains('perem')||jk.contains('wanita')||jk.contains('cewek')||jk.contains('female')||jk=='p';
final live=hostsServer.any((h)=>h.ownerId==id);
final mutual=favorit.contains(id)&&penggemar.contains(id);
final sayaIkuti=favorit.contains(id);
final waktu=tab==3?formatWaktu(waktuKunjung[id]??''):'';
return Column(children:[
InkWell(onTap:()=>kartuProfilUmum(context,id),child:Padding(padding:const EdgeInsets.symmetric(horizontal:16,vertical:10),child:Row(children:[
Stack(clipBehavior:Clip.none,children:[
CircleAvatar(radius:28,backgroundColor:const Color(0xFFFF5C8A),backgroundImage:foto.startsWith('http')?NetworkImage(foto):null,child:foto.startsWith('http')?null:Text(nama[0].toUpperCase(),style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:20))),
if(live)Positioned(right:0,bottom:2,child:Container(width:12,height:12,decoration:BoxDecoration(color:const Color(0xFFFF2E4D),shape:BoxShape.circle,border:Border.all(color:Colors.white,width:2)))),
]),
const SizedBox(width:12),
Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
Text(nama,maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(color:Color(0xFF1A1A2E),fontSize:16,fontWeight:FontWeight.w900)),
Text('ID: $id${waktu.isEmpty?'':' | $waktu'}',style:const TextStyle(color:Colors.grey,fontSize:13)),
const SizedBox(height:4),
Wrap(spacing:6,runSpacing:4,children:[
pil(cewek?Icons.female:Icons.male,' $lv',cewek?const Color(0xFFFF2E88):const Color(0xFF7C4DFF)),
if(isHost)pil(Icons.bolt,' $lvHost',const Color(0xFF5C8AFF)),
if(isHost)pil(Icons.verified,' HOST',const Color(0xFF22B573)),
]),
])),
if(mutual)const Icon(Icons.swap_horiz,color:Colors.grey)
else if(sayaIkuti)const Icon(Icons.check,color:Colors.grey)
else InkWell(customBorder:const CircleBorder(),onTap:()=>ubahIkut(id),child:Container(padding:const EdgeInsets.all(6),decoration:const BoxDecoration(color:Color(0xFF1A1A2E),shape:BoxShape.circle),child:const Icon(Icons.add,color:Colors.white,size:20))),
]))),
const Divider(height:1,indent:92,color:Color(0xFFF0E6EE)),
]);
}))),
]));
});
}
Widget cariPage(){String kata='';return StatefulBuilder(builder:(context,set)=>Scaffold(backgroundColor:const Color(0xFFFFF7FA),appBar:AppBar(backgroundColor:const Color(0xFFFFF7FA),elevation:0,iconTheme:const IconThemeData(color:Color(0xFF1A1A2E)),title:TextField(autofocus:true,onChanged:(v)=>set(()=>kata=v.toLowerCase()),decoration:InputDecoration(hintText:'Cari host atau judul live...',filled:true,fillColor:Colors.white,prefixIcon:const Icon(Icons.search,color:Color(0xFFFF2E7E)),border:OutlineInputBorder(borderRadius:BorderRadius.circular(24),borderSide:const BorderSide(color:Color(0xFFFFC7DA))),enabledBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(24),borderSide:const BorderSide(color:Color(0xFFFFC7DA)))))),body:Builder(builder:(_){final hasil=hosts.where((h)=>kata.isEmpty||h.name.toLowerCase().contains(kata)||h.title.toLowerCase().contains(kata)).toList();if(hasil.isEmpty)return const Center(child:Text('Host tidak ditemukan'));return ListView(padding:const EdgeInsets.all(12),children:hasil.map((h)=>Card(color:Colors.white,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16)),child:ListTile(onTap:()=>bukaRoom(h,false),leading:avatarHost(h,20),title:Text(h.name,style:const TextStyle(fontWeight:FontWeight.w900)),subtitle:Text(h.title),trailing:Text('● LIVE\n👁 ${h.viewers}',textAlign:TextAlign.right,style:const TextStyle(color:Color(0xFFFF2E7E),fontWeight:FontWeight.bold,fontSize:12))))).toList());})));}
Widget jelajahPage(){
  
  return StatefulBuilder(builder:(context,setS){
    final sekarang=DateTime.now();if(jelajahTerakhir==null||sekarang.difference(jelajahTerakhir!).inSeconds>=10){jelajahTerakhir=sekarang;muatHosts();supa('GET','follow_user?pengikut=eq.$userIdKu&select=diikuti').then((r){
      if(context.mounted)setS((){jelajahSelesai=true;if(r is List)diikutiJelajah=r.map((e)=>((e as Map)['diikuti'] as num).toInt()).toSet();});
    });}
    final daftar=hostsServer.where((h)=>h.ownerId!=null&&diikutiJelajah.contains(h.ownerId)).toList()
      ..sort((a,b)=>b.viewers.compareTo(a.viewers));
    const cols=[[Color(0xFFFF9EC4),Color(0xFFFF5C8A)],[Color(0xFF8EC5FF),Color(0xFF5C8AFF)],[Color(0xFFC49EFF),Color(0xFF8A5CFF)],[Color(0xFFFFC48E),Color(0xFFFF8A3D)]];
    return Scaffold(backgroundColor:const Color(0xFFFFF7FA),
      appBar:AppBar(backgroundColor:const Color(0xFFFFF7FA),elevation:0,
        title:const Text('Jelajah',style:TextStyle(color:Color(0xFF1A1A2E),fontWeight:FontWeight.w900)),
        actions:[IconButton(icon:const Icon(Icons.search,color:Color(0xFF1A1A2E)),onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>cariPage())))]),
      body:RefreshIndicator(onRefresh:()async{await muatHosts();final r=await supa('GET','follow_user?pengikut=eq.$userIdKu&select=diikuti');
          if(context.mounted)setS((){jelajahSelesai=true;if(r is List)diikutiJelajah=r.map((e)=>((e as Map)['diikuti'] as num).toInt()).toSet();});},
        child:daftar.isEmpty
          ?ListView(physics:const AlwaysScrollableScrollPhysics(),children:[const SizedBox(height:220),
              Center(child:!jelajahSelesai?const SizedBox(height:22,width:22,child:CircularProgressIndicator(strokeWidth:2,color:Color(0xFFFF2E7E))):Text(diikutiJelajah.isEmpty?'Belum mengikuti host.\nIkuti host favoritmu, nanti muncul di sini':'Host yang kamu ikuti belum ada yang live',textAlign:TextAlign.center,style:const TextStyle(color:Color(0xFF555770))))])
          :GridView.builder(padding:const EdgeInsets.all(12),
              gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:2,childAspectRatio:0.92,crossAxisSpacing:12,mainAxisSpacing:12),
              itemCount:daftar.length,
              itemBuilder:(_,i){
                final h=daftar[i];
                return InkWell(onTap:()=>bukaRoom(h,false),borderRadius:BorderRadius.circular(20),
                  child:Container(decoration:BoxDecoration(borderRadius:BorderRadius.circular(20),boxShadow:const [BoxShadow(color:Color(0x33FF5C8A),blurRadius:12,offset:Offset(0,4))]),
                    child:ClipRRect(borderRadius:BorderRadius.circular(20),child:Stack(fit:StackFit.expand,children:[
                      if(h.cover!=null&&h.cover!.startsWith('http'))gambarNet(h.cover!,fit:BoxFit.cover,errorBuilder:(_,__,___)=>Container(decoration:BoxDecoration(gradient:LinearGradient(colors:cols[i%cols.length]))))
                      else Container(decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:cols[i%cols.length])),
                        child:Center(child:Text(h.name.isEmpty?'H':h.name[0].toUpperCase(),style:TextStyle(fontSize:72,color:Colors.white.withOpacity(0.85),fontWeight:FontWeight.w900)))),
                      Positioned(top:10,left:10,child:Container(padding:const EdgeInsets.symmetric(horizontal:10,vertical:4),decoration:BoxDecoration(color:const Color(0xFFFF2E7E),borderRadius:BorderRadius.circular(20)),
                        child:const Text('LIVE',style:TextStyle(color:Colors.white,fontSize:11,fontWeight:FontWeight.w900)))),
                      Positioned(top:10,right:10,child:Container(padding:const EdgeInsets.symmetric(horizontal:8,vertical:4),decoration:BoxDecoration(color:Colors.white.withOpacity(0.55),borderRadius:BorderRadius.circular(20)),
                        child:Text('${h.viewers}',style:const TextStyle(fontSize:12,fontWeight:FontWeight.bold)))),
                      Positioned(left:0,right:0,bottom:0,child:Container(padding:const EdgeInsets.all(10),
                        decoration:const BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[Colors.transparent,Colors.white])),
                        child:Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisSize:MainAxisSize.min,children:[
                          Row(children:[avatarHost(h,14),
                            const SizedBox(width:6),Expanded(child:Text(h.name,maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(fontWeight:FontWeight.w900,color:Color(0xFF1A1A2E))))]),
                          const SizedBox(height:3),
                          Text(h.title,maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(color:Color(0xFF555770),fontSize:12)),
                        ]))),
                    ]))));
              })));
  });
}
String _jamPesan(dynamic t){final d=DateTime.tryParse('$t')?.toLocal();if(d==null)return '';String p(int n)=>n.toString().padLeft(2,'0');final kini=DateTime.now();if(d.day==kini.day&&d.month==kini.month&&d.year==kini.year)return '${p(d.hour)}:${p(d.minute)}';return '${p(d.day)}/${p(d.month)}';}
Timer? _timerNotifSistem;
int _notifSistemTerakhir = 0;
int _notifSistemUser = 0;
bool _notifSistemSiap = false;
Future<void> _cekNotifSistemBaru() async {
  if (userIdKu <= 0) return;
  if (_notifSistemUser != userIdKu) {
    _notifSistemUser = userIdKu;
    _notifSistemTerakhir = 0;
    _notifSistemSiap = false;
  }
  try {
    final r = await supa('GET', 'notif_sistem?or=(user_id.is.null,user_id.eq.$userIdKu)&select=id,judul,isi&order=id.desc&limit=1');
    if (r is! List) return;
    if (r.isEmpty) { _notifSistemSiap = true; return; }
    final id = ((r.first as Map)['id'] as num?)?.toInt() ?? 0;
    if (!_notifSistemSiap) {
      _notifSistemTerakhir = id;
      _notifSistemSiap = true;
      return;
    }
    if (id > _notifSistemTerakhir) {
      _notifSistemTerakhir = id;
      cring();final _n=Map.from(r.first as Map);tampilNotifHp('${_n['judul']??'Kitsune Live'}','${_n['isi']??''}',id%100000+1000);
    }
  } catch (_) {}
}

Future<void> tampilNotifHp(String judul,String isi,int id)async{try{await const MethodChannel('kitsune/perangkat').invokeMethod('notifikasi',{'judul':judul,'isi':isi,'id':id});}catch(_){}}
Map<String,int> _kejadianTerakhir={};bool _kejadianSiap=false;int _kejadianUser=0;
Future<void> _cekKejadianBaru()async{
 if(userIdKu<=0)return;
 if(_kejadianUser!=userIdKu){_kejadianUser=userIdKu;_kejadianTerakhir={};_kejadianSiap=false;}
 final ringkas=<String>[];
 Future<void> cek(String kunci,String url,String judul,String Function(Map e) isi,{bool ringkasAwal=false})async{
  try{final r=await supa('GET',url);if(r is! List||r.isEmpty)return;
  final e=Map.from(r.first as Map);final id=((e['id'] as num?)?.toInt())??0;if(id<=0)return;
  final lama=_kejadianTerakhir[kunci]??0;_kejadianTerakhir[kunci]=id;
  if(!_kejadianSiap){if(ringkasAwal)ringkas.add(judul);return;}
  if(id>lama){cring();tampilNotifHp(judul,isi(e),id%100000+5000);}
  }catch(_){}
 }
 await cek('pesan','pesan_pribadi?ke_id=eq.$userIdKu&dibaca=eq.false&select=*&order=id.desc&limit=1','Pesan Baru',(e)=>'Dari ID ${e['dari_id']}: ${e['isi']??e['pesan']??'Ada pesan masuk'}');
 if(sayaAdmin||userIdKu==6666){
  await cek('topup','topup_order?status=eq.menunggu&select=id,user_id,diamond,harga&order=id.desc&limit=1','Top Up Masuk',(e)=>'ID ${e['user_id']} top up ${e['diamond']} diamond, bayar Rp${e['harga']}. Cek Order Top Up.',ringkasAwal:true);
  await cek('host','verifikasi_host?status=eq.menunggu&select=id,user_id,nama&order=id.desc&limit=1','Host Baru Daftar',(e)=>'${e['nama']??'Calon host'} (ID ${e['user_id']}) menunggu persetujuan host.',ringkasAwal:true);
  await cek('agency','agency?status=eq.menunggu&select=id,user_id,nama&order=id.desc&limit=1','Agency Baru Daftar',(e)=>'${e['nama']??'Agency'} (ID ${e['user_id']}) menunggu persetujuan agency.',ringkasAwal:true);
  await cek('tiket','tiket_bantuan?dibaca_admin=eq.false&select=id,user_id&order=id.desc&limit=1','Tiket Bantuan Baru',(e)=>'ID ${e['user_id']} kirim tiket bantuan.',ringkasAwal:true);
 }
 if(!_kejadianSiap){_kejadianSiap=true;if(ringkas.isNotEmpty)tampilNotifHp('Ada yang menunggu di Panel Admin',ringkas.join(', '),999);}
}
void mulaiPantauNotifSistem() {
  _timerNotifSistem?.cancel();
  _cekNotifSistemBaru();
  Permission.notification.request();_cekKejadianBaru();_timerNotifSistem = Timer.periodic(const Duration(seconds: 15), (_) {_cekNotifSistemBaru();_cekKejadianBaru();});
}
Widget _badgePesan(int n)=>n<=0?const SizedBox.shrink():Container(padding:const EdgeInsets.symmetric(horizontal:7,vertical:2),decoration:BoxDecoration(color:const Color(0xFFFF2E7E),borderRadius:BorderRadius.circular(20)),child:Text('$n',style:const TextStyle(color:Colors.white,fontSize:12,fontWeight:FontWeight.w900)));
Future<bool> _konfirmasiHapus(BuildContext c,String teks)async{
  final r=await showDialog<bool>(context:c,builder:(_)=>AlertDialog(
    title:const Text('Hapus pesan?',style:TextStyle(fontWeight:FontWeight.w900)),
    content:Text(teks),
    actions:[
      TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Batal')),
      ElevatedButton(style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFFFF2E7E)),onPressed:()=>Navigator.pop(c,true),child:const Text('Hapus',style:TextStyle(color:Colors.white))),
    ]));
  return r==true;
}
Future<void> _tulisStatusNotif(List<int> ids,bool dibaca,bool dihapus)async{
  if(ids.isEmpty)return;
  await supa('DELETE','notif_status?user_id=eq.$userIdKu&sumber=eq.notif&notif_id=in.(${ids.join(',')})');
  await supa('POST','notif_status',[for(final id in ids){'user_id':userIdKu,'sumber':'notif','notif_id':id,'dibaca':dibaca,'dihapus':dihapus}]);
}
Future<void> _tulisStatusItems(List daftar,bool dibaca,bool dihapus)async{
  for(final sumber in ['notif','sistem']){
    final ids=<int>[for(final e in daftar)if((e['_sumber']??'notif')==sumber&&(e['id'] as num?)!=null)(e['id'] as num).toInt()];
    if(ids.isEmpty)continue;
    await supa('DELETE','notif_status?user_id=eq.$userIdKu&sumber=eq.$sumber&notif_id=in.(${ids.join(',')})');
    await supa('POST','notif_status',[for(final id in ids){'user_id':userIdKu,'sumber':sumber,'notif_id':id,'dibaca':dibaca,'dihapus':dihapus}]);
  }
}
Future<void> _sembunyiChat(List<int> lawan)async{
  if(lawan.isEmpty)return;
  await supa('DELETE','chat_sembunyi?user_id=eq.$userIdKu&lawan_id=in.(${lawan.join(',')})');
  await supa('POST','chat_sembunyi',[for(final id in lawan){'user_id':userIdKu,'lawan_id':id,'sembunyi_sampai':DateTime.now().toUtc().toIso8601String()}]);
}
List<PopupMenuEntry<String>> _isiMenuPesan()=>[
  const PopupMenuItem(value:'baca',child:Row(children:[Icon(Icons.done_all,color:Color(0xFFFF2E7E)),SizedBox(width:10),Text('Baca semuanya')])),
  const PopupMenuItem(value:'pilih',child:Row(children:[Icon(Icons.check_box_outlined,color:Color(0xFFFF2E7E)),SizedBox(width:10),Text('Pilih pesan')])),
  const PopupMenuItem(value:'hapus',child:Row(children:[Icon(Icons.delete_outline,color:Colors.red),SizedBox(width:10),Text('Hapus semua pesan',style:TextStyle(color:Colors.red))])),
];
Widget _tombolMenuPesan()=>Builder(builder:(ctx)=>PopupMenuButton<String>(
  icon:const Icon(Icons.menu,color:Color(0xFF1A1A2E)),
  shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16)),
  itemBuilder:(_)=>_isiMenuPesan(),
  onSelected:(v)async{
    if(v=='pilih'){Navigator.push(ctx,MaterialPageRoute(builder:(_)=>halamanPilihPesan()));return;}
    if(v=='hapus'){
      final ok=await _konfirmasiHapus(ctx,'Semua notifikasi sistem dan semua chat akan dihapus dari akun kamu. Akun lain tidak terpengaruh.');
      if(!ok)return;
    }
    final hasil=await Future.wait([
      supa('GET','notif_sistem?or=(user_id.is.null,user_id.eq.$userIdKu)&select=id&limit=200'),
      supa('GET','pesan_pribadi?or=(dari_id.eq.$userIdKu,ke_id.eq.$userIdKu)&select=dari_id,ke_id&limit=500'),
    ]);
    final idsNotif=<int>[if(hasil[0] is List)for(final e in hasil[0] as List)if(e['id'] is num)(e['id'] as num).toInt()];
    final lawan=<int>{};
    if(hasil[1] is List)for(final e in hasil[1] as List){final d=(e['dari_id'] as num?)?.toInt()??0;final k=(e['ke_id'] as num?)?.toInt()??0;lawan.add(d==userIdKu?k:d);}
    if(v=='baca'){
      await supa('PATCH','pesan_pribadi?ke_id=eq.$userIdKu&dibaca=eq.false',{'dibaca':true});
      await _tulisStatusNotif(idsNotif,true,false);
      if(ctx.mounted)ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(content:Text('Semua pesan sudah dibaca.')));
    }else{
      await _tulisStatusNotif(idsNotif,true,true);
      await _sembunyiChat(lawan.toList());
      if(ctx.mounted)ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(content:Text('Semua pesan dihapus dari akun kamu.')));
    }
  },
));
Widget halamanPilihPesan(){
  List items=[];bool muatAwal=false;bool lagiMuat=false;final terpilih=<String>{};
  return StatefulBuilder(builder:(context,setS){
    Future<void> muat()async{
      final hasil=await Future.wait([
        supa('GET','notif_sistem?or=(user_id.is.null,user_id.eq.$userIdKu)&order=created_at.desc&limit=100'),
        supa('GET','notif_status?user_id=eq.$userIdKu&sumber=eq.notif&dihapus=eq.true&select=notif_id'),
        supa('GET','pesan_pribadi?or=(dari_id.eq.$userIdKu,ke_id.eq.$userIdKu)&order=created_at.desc&limit=300'),
      ]);
      final hapusNotif=<int>{if(hasil[1] is List)for(final e in hasil[1] as List)if(e['notif_id'] is num)(e['notif_id'] as num).toInt()};
      final daftar=[];
      if(hasil[0] is List)for(final e in hasil[0] as List){
        final id=(e['id'] as num?)?.toInt()??0;
        if(hapusNotif.contains(id))continue;
        daftar.add({'kunci':'n$id','jenis':'notif','id':id,'judul':'${e['judul']??'Notifikasi Sistem'}','isi':'${e['isi']??''}','created_at':e['created_at']});
      }
      final sudah=<int>{};
      if(hasil[2] is List)for(final e in hasil[2] as List){
        final d=(e['dari_id'] as num?)?.toInt()??0;final k=(e['ke_id'] as num?)?.toInt()??0;
        final lawan=d==userIdKu?k:d;
        if(sudah.contains(lawan))continue;
        sudah.add(lawan);
        daftar.add({'kunci':'c$lawan','jenis':'chat','id':lawan,'judul':'Chat ID $lawan','isi':'${e['isi']??''}','created_at':e['created_at']});
      }
      if(context.mounted)setS(()=>items=daftar);
    }
    if(!muatAwal){muatAwal=true;lagiMuat=true;muat().whenComplete(()=>lagiMuat=false);}
    return Scaffold(backgroundColor:const Color(0xFFFFF7FA),
      appBar:AppBar(backgroundColor:const Color(0xFFFFF7FA),elevation:0,iconTheme:const IconThemeData(color:Color(0xFF1A1A2E)),title:const Text('Pilih Pesan',style:TextStyle(color:Color(0xFF1A1A2E),fontWeight:FontWeight.w900))),
      body:items.isEmpty?const Center(child:Text('Tidak ada pesan.')):ListView(padding:const EdgeInsets.all(12),children:[
        for(final e in items)Card(color:Colors.white,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16)),child:ListTile(
          onTap:()=>setS(()=>terpilih.contains(e['kunci'])?terpilih.remove(e['kunci']):terpilih.add(e['kunci'])),
          leading:Row(mainAxisSize:MainAxisSize.min,children:[
            Checkbox(value:terpilih.contains(e['kunci']),activeColor:const Color(0xFFFF2E7E),onChanged:(_)=>setS(()=>terpilih.contains(e['kunci'])?terpilih.remove(e['kunci']):terpilih.add(e['kunci']))),
            e['jenis']=='notif'?Image.asset('assets/images/logo_pesan_sistem.webp',width:44,height:44):const CircleAvatar(backgroundColor:Color(0xFF29B6F6),child:Icon(Icons.person,color:Colors.white)),
          ]),
          title:Text('${e['judul']}',style:const TextStyle(fontWeight:FontWeight.w900)),
          subtitle:Text('${e['isi']}',maxLines:1,overflow:TextOverflow.ellipsis),
          trailing:Text(_jamPesan(e['created_at']),style:const TextStyle(color:Colors.black45,fontSize:12)),
        )),
      ]),
      bottomNavigationBar:Container(color:Colors.white,padding:const EdgeInsets.fromLTRB(16,10,16,16),child:Row(children:[
        Expanded(child:OutlinedButton(onPressed:()=>Navigator.pop(context),child:const Text('Batal'))),
        const SizedBox(width:12),
        Expanded(child:ElevatedButton(
          style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFFFF2E7E)),
          onPressed:terpilih.isEmpty?null:()async{
            final idsNotif=<int>[];final lawan=<int>[];
            for(final e in items)if(terpilih.contains(e['kunci'])){
              if(e['jenis']=='notif')idsNotif.add(e['id'] as int);else lawan.add(e['id'] as int);
            }
            await _tulisStatusNotif(idsNotif,true,true);
            await _sembunyiChat(lawan);
            if(context.mounted)Navigator.pop(context);
          },
          child:Text('Hapus (${terpilih.length})',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900)))),
      ])),
    );
  });
}
Widget halamanSistemPesan(List rows){
  final daftar=List.from(rows);bool modePilih=false;final terpilih=<String>{};
  return StatefulBuilder(builder:(context,setS){
    List<int> semuaId()=>daftar.map((e)=>(e['id'] as num?)?.toInt()).whereType<int>().toList();
    return Scaffold(backgroundColor:const Color(0xFFFFF7FA),
      appBar:AppBar(backgroundColor:const Color(0xFFFFF7FA),elevation:0,iconTheme:const IconThemeData(color:Color(0xFF1A1A2E)),
        title:Text(modePilih?'Pilih Pesan':'Notifikasi Sistem',style:const TextStyle(color:Color(0xFF1A1A2E),fontWeight:FontWeight.w900)),
        actions:[PopupMenuButton<String>(
          icon:const Icon(Icons.menu,color:Color(0xFF1A1A2E)),
          shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16)),
          itemBuilder:(_)=>_isiMenuPesan(),
          onSelected:(v)async{
            if(v=='pilih'){setS(()=>modePilih=true);return;}
            if(v=='baca'){
              await _tulisStatusItems(daftar,true,false);
              setS((){for(final e in daftar)e['_dibaca']=true;});
              return;
            }
            final ok=await _konfirmasiHapus(context,'Semua notifikasi sistem akan dihapus dari akun kamu.');
            if(!ok)return;
            await _tulisStatusItems(daftar,true,true);
            setS((){daftar.clear();modePilih=false;terpilih.clear();});
          },
        )]),
      body:daftar.isEmpty?const Center(child:Text('Belum ada notifikasi sistem.')):ListView(padding:const EdgeInsets.all(12),children:[
        for(final e in daftar)Card(color:e['_dibaca']==true?Colors.white:const Color(0xFFF1E6FF),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16),side:const BorderSide(color:Color(0xFF7B1FA2),width:1.5)),child:ListTile(
          onTap:modePilih?()=>setS((){final k='${e['_sumber']??'notif'}:${(e['id'] as num?)?.toInt()??0}';terpilih.contains(k)?terpilih.remove(k):terpilih.add(k);}):()async{await _tulisStatusItems([e],true,false);setS(()=>e['_dibaca']=true);if(context.mounted)await showDialog<void>(context:context,builder:(c)=>AlertDialog(shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(20)),title:Text('${e['judul']??'Notifikasi Sistem'}',style:const TextStyle(fontWeight:FontWeight.w900)),content:Text('${e['isi']??''}',style:const TextStyle(height:1.4)),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('Tutup'))]));},
          leading:Row(mainAxisSize:MainAxisSize.min,children:[
            if(modePilih)Checkbox(value:terpilih.contains('${e['_sumber']??'notif'}:${(e['id'] as num?)?.toInt()??0}'),activeColor:const Color(0xFFFF2E7E),onChanged:(_)=>setS((){final k='${e['_sumber']??'notif'}:${(e['id'] as num?)?.toInt()??0}';terpilih.contains(k)?terpilih.remove(k):terpilih.add(k);})),
            Image.asset('assets/images/logo_pesan_sistem.webp',width:46,height:46),
          ]),
          title:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Container(padding:const EdgeInsets.symmetric(horizontal:7,vertical:2),decoration:BoxDecoration(color:const Color(0xFF7B1FA2),borderRadius:BorderRadius.circular(6)),child:const Text('SISTEM',style:TextStyle(color:Colors.white,fontSize:10,fontWeight:FontWeight.w900,letterSpacing:1))),const SizedBox(height:5),Text('${e['judul']??''}'.trim().isEmpty?'Notifikasi Sistem':'${e['judul']}',style:const TextStyle(color:Color(0xFF1A1A2E),fontSize:16,fontWeight:FontWeight.w900))]),
          subtitle:Text('${e['isi']??''}'.trim().isEmpty?'-':'${e['isi']}',style:const TextStyle(color:Color(0xFF333344),fontSize:14,height:1.35)),
          trailing:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
            Text(_jamPesan(e['created_at']),style:const TextStyle(color:Colors.black45,fontSize:12)),
            if(e['_dibaca']!=true)Container(margin:const EdgeInsets.only(top:4),width:9,height:9,decoration:const BoxDecoration(color:Color(0xFFFF2E7E),shape:BoxShape.circle)),
          ]),
        )),
      ]),
      bottomNavigationBar:modePilih?Container(color:Colors.white,padding:const EdgeInsets.fromLTRB(16,10,16,16),child:Row(children:[
        Expanded(child:OutlinedButton(onPressed:()=>setS((){modePilih=false;terpilih.clear();}),child:const Text('Batal'))),
        const SizedBox(width:12),
        Expanded(child:ElevatedButton(
          style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFFFF2E7E)),
          onPressed:terpilih.isEmpty?null:()async{
            await _tulisStatusItems(daftar.where((e)=>terpilih.contains('${e['_sumber']??'notif'}:${(e['id'] as num?)?.toInt()??0}')).toList(),true,true);
            setS((){daftar.removeWhere((e)=>terpilih.contains('${e['_sumber']??'notif'}:${(e['id'] as num?)?.toInt()??0}'));modePilih=false;terpilih.clear();});
          },
          child:Text('Hapus (${terpilih.length})',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900)))),
      ])):null,
    );
  });
}
Widget isiPesanChat(BuildContext context,Map e,List rows,Future<void> Function() muat){
 final isi='${e['isi']??''}';final dariSaya=(e['dari_id'] as num?)?.toInt()==userIdKu;
 Text teksBiasa(String t)=>Text(t,style:TextStyle(color:dariSaya?Colors.white:const Color(0xFF1A1A2E),fontSize:15));
 if(isi.startsWith('[UNDANG_AGENCY_JAWAB]')){
  try{final d=Map<String,dynamic>.from(jsonDecode(isi.substring(21)) as Map);return teksBiasa(d['jawab']=='setuju'?'Saya setuju join agency ${d['agency_nama']??''}':'Saya menolak undangan agency ${d['agency_nama']??''}');}catch(_){return teksBiasa(isi);}
 }
 if(!isi.startsWith('[UNDANG_AGENCY]'))return teksBiasa(isi);
 Map d={};try{d=Map<String,dynamic>.from(jsonDecode(isi.substring(15)) as Map);}catch(_){return teksBiasa(isi);}
 final jenis='${d['jenis']??'host'}';final namaAgency='${d['agency_nama']??'Agency'}';
 final sudahDijawab=rows.any((x)=>'${x['isi']??''}'.startsWith('[UNDANG_AGENCY_JAWAB]')&&'${x['isi']}'.contains('"undang_id":"${d['undang_id']}"'));
 Future<void> jawab(bool setuju)async{
  if(setuju){
   final cek=await supa('GET','agency_host?host_id=eq.$userIdKu&jenis=eq.$jenis&select=id,agency_id&limit=1');
   if(cek is List&&cek.isNotEmpty){if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Kamu sudah masuk agency')));return;}
   final simpan=await supa('POST','agency_host',{'agency_id':d['agency_id'],'host_id':userIdKu,'whatsapp':'','jenis':jenis});
   if(simpan is Map&&(simpan['message']!=null||simpan['code']!=null)){if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Gagal masuk agency: ${simpan['message']??simpan['code']}')));return;}
  }
  await supa('POST','pesan_pribadi',{'dari_id':userIdKu,'ke_id':(e['dari_id'] as num?)?.toInt(),'isi':'[UNDANG_AGENCY_JAWAB]${jsonEncode({'undang_id':'${d['undang_id']}','jawab':setuju?'setuju':'tolak','agency_nama':namaAgency})}'});
  if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(setuju?'Berhasil masuk agency $namaAgency':'Undangan agency ditolak')));
  await muat();
 }
 return Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisSize:MainAxisSize.min,children:[
  Text('Agency $namaAgency mengundang anda untuk join ke agency nya sebagai ${jenis=='agen'?'Agen':'Host'}',style:TextStyle(color:dariSaya?Colors.white:const Color(0xFF1A1A2E),fontSize:15,fontWeight:FontWeight.w700)),
  const SizedBox(height:8),
  if(dariSaya)Text(sudahDijawab?'Undangan sudah dijawab':'Menunggu jawaban',style:TextStyle(color:dariSaya?Colors.white70:Colors.black45,fontSize:12))
  else if(sudahDijawab)const Text('Sudah dijawab',style:TextStyle(color:Colors.black45,fontSize:12))
  else Row(mainAxisSize:MainAxisSize.min,children:[
   ElevatedButton(style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFF9333EA),foregroundColor:Colors.white),onPressed:()=>jawab(true),child:const Text('Setuju')),
   const SizedBox(width:8),
   OutlinedButton(onPressed:()=>jawab(false),child:const Text('Tolak')),
  ]),
 ]);
}
Widget halamanChatPribadi(int lawanId,String lawanNama){
 final input=TextEditingController();List rows=[];bool muatAwal=false;bool lagiMuat=false;Timer? tmr;
 return StatefulBuilder(builder:(context,setS){
  Future<void> muat()async{final r=await supa('GET','pesan_pribadi?or=(and(dari_id.eq.$userIdKu,ke_id.eq.$lawanId),and(dari_id.eq.$lawanId,ke_id.eq.$userIdKu))&order=created_at.asc&limit=200');if(context.mounted&&r is List&&(r.length!=rows.length||(r.isNotEmpty&&rows.isNotEmpty&&r.last['id']!=rows.last['id'])))setS(()=>rows=r);if(r is List&&r.any((e)=>e['dari_id']!=userIdKu&&e['dibaca']==false))supa('PATCH','pesan_pribadi?dari_id=eq.$lawanId&ke_id=eq.$userIdKu&dibaca=eq.false',{'dibaca':true});}
  if(!muatAwal){muatAwal=true;lagiMuat=true;muat().whenComplete(()=>lagiMuat=false);tmr=Timer.periodic(const Duration(seconds:3),(_){if(!context.mounted){tmr?.cancel();return;}if(!lagiMuat){lagiMuat=true;muat().whenComplete(()=>lagiMuat=false);}});}
  return Scaffold(backgroundColor:const Color(0xFFFFF7FA),appBar:AppBar(backgroundColor:Colors.white,elevation:0,iconTheme:const IconThemeData(color:Color(0xFF1A1A2E)),title:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(lawanNama,style:const TextStyle(color:Color(0xFF1A1A2E),fontWeight:FontWeight.w900,fontSize:17)),Text('ID $lawanId',style:const TextStyle(color:Colors.black45,fontSize:12))])),
  body:Column(children:[Expanded(child:rows.isEmpty?const Center(child:Text('Belum ada pesan. Sapa duluan yuk.')):ListView(padding:const EdgeInsets.all(12),children:[for(final e in rows)Align(alignment:(e['dari_id'] as num?)?.toInt()==userIdKu?Alignment.centerRight:Alignment.centerLeft,child:Container(margin:const EdgeInsets.only(bottom:8),padding:const EdgeInsets.symmetric(horizontal:14,vertical:10),constraints:BoxConstraints(maxWidth:MediaQuery.of(context).size.width*0.75),decoration:BoxDecoration(color:(e['dari_id'] as num?)?.toInt()==userIdKu?const Color(0xFFFF2E7E):Colors.white,borderRadius:BorderRadius.circular(18)),child:Column(crossAxisAlignment:CrossAxisAlignment.end,mainAxisSize:MainAxisSize.min,children:[isiPesanChat(context,e,rows,muat),Text(_jamPesan(e['created_at']),style:TextStyle(color:(e['dari_id'] as num?)?.toInt()==userIdKu?Colors.white70:Colors.black38,fontSize:11))])))])),
  Container(color:Colors.white,padding:const EdgeInsets.fromLTRB(12,8,12,12),child:Row(children:[Expanded(child:TextField(controller:input,decoration:InputDecoration(hintText:'Katakan sesuatu...',filled:true,fillColor:const Color(0xFFFFF0F5),border:OutlineInputBorder(borderRadius:BorderRadius.circular(30),borderSide:BorderSide.none),contentPadding:const EdgeInsets.symmetric(horizontal:16,vertical:10)))),const SizedBox(width:8),CircleAvatar(backgroundColor:const Color(0xFFFF2E7E),child:IconButton(icon:const Icon(Icons.send,color:Colors.white,size:20),onPressed:()async{final isi=input.text.trim();if(isi.isEmpty)return;input.clear();await supa('POST','pesan_pribadi',{'dari_id':userIdKu,'ke_id':lawanId,'isi':isi});muat();}))]))]));
 });
}
Timer? _pesanTimer;BuildContext? _pesanCtx;
Widget halamanOrangAsing(){
 bool muatAwal=false;bool lagiMuat=false;Timer? tmr;
 return StatefulBuilder(builder:(context,setS){
  if(!muatAwal){muatAwal=true;tmr=Timer.periodic(const Duration(seconds:10),(_){if(!context.mounted){tmr?.cancel();return;}setS((){});});}
  return Scaffold(backgroundColor:const Color(0xFFFFF7FA),appBar:AppBar(backgroundColor:const Color(0xFFFFF7FA),elevation:0,iconTheme:const IconThemeData(color:Color(0xFF1A1A2E)),title:const Text('Pesan dari Orang Asing',style:TextStyle(color:Color(0xFF1A1A2E),fontWeight:FontWeight.w900))),
  body:FutureBuilder(future:Future.wait([supa('GET','pesan_pribadi?or=(dari_id.eq.$userIdKu,ke_id.eq.$userIdKu)&order=created_at.desc&limit=300'),supa('GET','follow_user?pengikut=eq.$userIdKu&select=diikuti'),supa('GET','chat_sembunyi?user_id=eq.$userIdKu')]),builder:(c,snap){
   if(!snap.hasData)return const Center(child:CircularProgressIndicator(color:Color(0xFFFF2E7E)));
   final semua=snap.data as List;
   final sembunyiMap=<int,DateTime>{if(semua[2] is List)for(final e in semua[2] as List)if(e['lawan_id'] is num&&(DateTime.tryParse('${e['sembunyi_sampai']}')!=null))(e['lawan_id'] as num).toInt():DateTime.parse('${e['sembunyi_sampai']}')};
   final dm=semua[0] is List?semua[0] as List:[];
   final diikuti=<int>{for(final e in (semua[1] is List?semua[1] as List:[]))if(e['diikuti'] is num)(e['diikuti'] as num).toInt()};
   final percakapan=<int,Map>{};final belum=<int,int>{};
   for(final e in dm){final dari=(e['dari_id'] as num?)?.toInt()??0;final ke=(e['ke_id'] as num?)?.toInt()??0;final lawan=dari==userIdKu?ke:dari;final _sb=sembunyiMap[lawan];if(_sb!=null){final _ct=DateTime.tryParse('${e['created_at']}');if(_ct!=null&&!_ct.isAfter(_sb))continue;}percakapan.putIfAbsent(lawan,()=>e);if(ke==userIdKu&&e['dibaca']!=true)belum[lawan]=(belum[lawan]??0)+1;}
   final asing=percakapan.keys.where((id)=>!diikuti.contains(id)).toList();
   return FutureBuilder(future:asing.isEmpty?Future.value([]):supa('GET','profil_publik?id=in.(${asing.join(',')})&select=id,nama,foto_profil'),builder:(c2,snap2){
    final namaMap=<int,Map>{};if(snap2.data is List)for(final e in snap2.data as List)if(e['id'] is num)namaMap[(e['id'] as num).toInt()]=e;
    String namaDari(int id){final n='${namaMap[id]?['nama']??''}'.trim();return n.isEmpty?'ID $id':n;}
    Widget barisChat(int id){final e=percakapan[id]!;final foto='${namaMap[id]?['foto_profil']??''}';return Card(color:Colors.white,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16)),child:ListTile(onTap:()async{await Navigator.push(c,MaterialPageRoute(builder:(_)=>halamanChatPribadi(id,namaDari(id))));if(c.mounted)setS((){});},leading:CircleAvatar(backgroundColor:const Color(0xFFFF5C8A),backgroundImage:foto.startsWith('http')?NetworkImage(foto):null,child:foto.startsWith('http')?null:const Icon(Icons.person,color:Colors.white)),title:Text(namaDari(id),style:const TextStyle(color:Color(0xFF1A1A2E),fontWeight:FontWeight.w900)),subtitle:Text('${(e['dari_id'] as num?)?.toInt()==userIdKu?'Kamu: ':''}${e['isi']}',style:const TextStyle(color:Colors.black54),maxLines:1,overflow:TextOverflow.ellipsis),trailing:Column(mainAxisAlignment:MainAxisAlignment.center,children:[Text(_jamPesan(e['created_at']),style:const TextStyle(color:Colors.black45,fontSize:12)),_badgePesan(belum[id]??0)])));}
    if(asing.isEmpty)return const Center(child:Text('Belum ada pesan dari orang asing.'));
    return ListView(padding:const EdgeInsets.all(12),children:[for(final id in asing)barisChat(id)]);
   });
  }));
 });
}
Widget pesanPage()=>Scaffold(backgroundColor:const Color(0xFFFFF7FA),appBar:AppBar(backgroundColor:const Color(0xFFFFF7FA),elevation:0,title:const Text('Pesan',style:TextStyle(color:Color(0xFF1A1A2E),fontWeight:FontWeight.w900)),actions:[Builder(builder:(ctx)=>IconButton(icon:const Icon(Icons.edit_square,color:Color(0xFF1A1A2E)),onPressed:(){final idC=TextEditingController();showDialog(context:ctx,builder:(c)=>AlertDialog(title:const Text('Chat akun lain'),content:TextField(controller:idC,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'ID akun tujuan')),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('Batal')),ElevatedButton(onPressed:()async{final id=int.tryParse(idC.text.trim())??0;if(id<=0||id==userIdKu)return;final r=await supa('GET','saldo?id=eq.$id&select=id,nama&limit=1');if(!c.mounted)return;Navigator.pop(c);final nama=(r is List&&r.isNotEmpty&&'${r.first['nama']??''}'.trim().isNotEmpty)?'${r.first['nama']}'.trim():'ID $id';Navigator.push(ctx,MaterialPageRoute(builder:(_)=>halamanChatPribadi(id,nama)));},child:const Text('Chat'))]));})),_tombolMenuPesan()]),
body:StatefulBuilder(builder:(ctxP,setP){if(_pesanCtx!=ctxP){_pesanCtx=ctxP;_pesanTimer?.cancel();_pesanTimer=Timer.periodic(const Duration(seconds:15),(_){if(!ctxP.mounted){_pesanTimer?.cancel();_pesanCtx=null;return;}setP((){});});}return FutureBuilder(future:Future.wait([supa('POST','rpc/ambil_pesan_sistem',{}),supa('GET','notif_sistem?or=(user_id.is.null,user_id.eq.$userIdKu)&order=created_at.desc&limit=100'),supa('GET','pesan_pribadi?or=(dari_id.eq.$userIdKu,ke_id.eq.$userIdKu)&order=created_at.desc&limit=300'),supa('GET','follow_user?pengikut=eq.$userIdKu&select=diikuti'),supa('GET','notif_status?user_id=eq.$userIdKu'),supa('GET','chat_sembunyi?user_id=eq.$userIdKu')]),builder:(c,snap){
 if(!snap.hasData)return const Center(child:CircularProgressIndicator(color:Color(0xFFFF2E7E)));
 final semua=snap.data as List;
 final statusNotif=<String,Map>{if(semua[4] is List)for(final e in semua[4] as List)if(e['notif_id'] is num)'${e['sumber']??'notif'}:${(e['notif_id'] as num).toInt()}':e};
final sistem=[];final kunciSistem=<String>{};
for(final pasangan in [[semua[1],'notif'],[semua[0],'sistem']])for(final e in (pasangan[0] is List?pasangan[0] as List:[])){e['_sumber']=pasangan[1];
  final kunci='${e['_sumber']}|${e['id']}|${e['judul']}|${e['isi']}|${e['created_at']}';
  if(kunciSistem.contains(kunci))continue;
  kunciSistem.add(kunci);
  final idN=(e['id'] as num?)?.toInt();
  final st=idN==null?null:statusNotif['${e['_sumber']}:$idN'];
  if(st!=null&&st['dihapus']==true)continue;
  e['_dibaca']=st!=null&&st['dibaca']==true;
  sistem.add(e);
}
final sembunyiMap=<int,DateTime>{if(semua[5] is List)for(final e in semua[5] as List)if(e['lawan_id'] is num&&(DateTime.tryParse('${e['sembunyi_sampai']}')!=null))(e['lawan_id'] as num).toInt():DateTime.parse('${e['sembunyi_sampai']}')};
 final dm=semua[2] is List?semua[2] as List:[];
 final diikuti=<int>{for(final e in (semua[3] is List?semua[3] as List:[]))if(e['diikuti'] is num)(e['diikuti'] as num).toInt()};
 final percakapan=<int,Map>{};final belum=<int,int>{};
 for(final e in dm){final dari=(e['dari_id'] as num?)?.toInt()??0;final ke=(e['ke_id'] as num?)?.toInt()??0;final lawan=dari==userIdKu?ke:dari;final _sb=sembunyiMap[lawan];if(_sb!=null){final _ct=DateTime.tryParse('${e['created_at']}');if(_ct!=null&&!_ct.isAfter(_sb))continue;}percakapan.putIfAbsent(lawan,()=>e);if(ke==userIdKu&&e['dibaca']!=true)belum[lawan]=(belum[lawan]??0)+1;}
 final asing=percakapan.keys.where((id)=>!diikuti.contains(id)).toList();
 final teman=percakapan.keys.where((id)=>diikuti.contains(id)).toList();
 final belumAsing=asing.fold(0,(a,id)=>a+(belum[id]??0));
 return FutureBuilder(future:percakapan.isEmpty?Future.value([]):supa('GET','profil_publik?id=in.(${percakapan.keys.join(',')})&select=id,nama,foto_profil'),builder:(c2,snap2){
  final namaMap=<int,Map>{};if(snap2.data is List)for(final e in snap2.data as List)if(e['id'] is num)namaMap[(e['id'] as num).toInt()]=e;
  String namaDari(int id){final n='${namaMap[id]?['nama']??''}'.trim();return n.isEmpty?'ID $id':n;}
  Widget barisChat(int id){final e=percakapan[id]!;final foto='${namaMap[id]?['foto_profil']??''}';return Card(color:Colors.white,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16)),child:ListTile(onTap:()async{await Navigator.push(c,MaterialPageRoute(builder:(_)=>halamanChatPribadi(id,namaDari(id))));if(c.mounted)setP((){});},leading:CircleAvatar(backgroundColor:const Color(0xFFFF5C8A),backgroundImage:foto.startsWith('http')?NetworkImage(foto):null,child:foto.startsWith('http')?null:const Icon(Icons.person,color:Colors.white)),title:Text(namaDari(id),style:const TextStyle(color:Color(0xFF1A1A2E),fontWeight:FontWeight.w900)),subtitle:Text('${(e['dari_id'] as num?)?.toInt()==userIdKu?'Kamu: ':''}${e['isi']}',style:const TextStyle(color:Colors.black54),maxLines:1,overflow:TextOverflow.ellipsis),trailing:Column(mainAxisAlignment:MainAxisAlignment.center,children:[Text(_jamPesan(e['created_at']),style:const TextStyle(color:Colors.black45,fontSize:12)),_badgePesan(belum[id]??0)])));}
  return ListView(padding:const EdgeInsets.all(12),children:[
   Card(color:Colors.white,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16)),child:ListTile(onTap:()async{await Navigator.push(c,MaterialPageRoute(builder:(_)=>halamanSistemPesan(sistem)));if(c.mounted)setP((){});},leading:Image.asset('assets/images/logo_pesan_sistem.webp',width:46,height:46),title:const Text('Notifikasi Sistem',style:TextStyle(color:Color(0xFF1A1A2E),fontWeight:FontWeight.w900)),subtitle:Text(sistem.isEmpty?'Topup dan pemberitahuan admin masuk ke sini':'${sistem.first['judul']??''}: ${sistem.first['isi']??''}',style:const TextStyle(color:Colors.black54),maxLines:1,overflow:TextOverflow.ellipsis),trailing:Column(mainAxisAlignment:MainAxisAlignment.center,children:[Text(sistem.isEmpty?'':_jamPesan(sistem.first['created_at']),style:const TextStyle(color:Colors.black45,fontSize:12)),_badgePesan(sistem.where((e)=>e['_dibaca']!=true).length)]))),
   Card(color:Colors.white,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16)),child:ListTile(onTap:()async{await Navigator.push(c,MaterialPageRoute(builder:(_)=>halamanOrangAsing()));if(c.mounted)setP((){});},leading:const CircleAvatar(backgroundColor:Color(0xFF29B6F6),child:Icon(Icons.person_search,color:Colors.white)),title:const Text('Pesan dari Orang Asing',style:TextStyle(color:Color(0xFF1A1A2E),fontWeight:FontWeight.w900)),subtitle:Text(asing.isEmpty?'Pesan dari akun yang belum kamu follow':'${namaDari(asing.first)}: ${percakapan[asing.first]!['isi']}',style:const TextStyle(color:Colors.black54),maxLines:1,overflow:TextOverflow.ellipsis),trailing:Column(mainAxisAlignment:MainAxisAlignment.center,children:[Text(asing.isEmpty?'':_jamPesan(percakapan[asing.first]!['created_at']),style:const TextStyle(color:Colors.black45,fontSize:12)),_badgePesan(belumAsing)]))),
   const Padding(padding:EdgeInsets.fromLTRB(4,14,4,8),child:Text('Chat Teman',style:TextStyle(fontWeight:FontWeight.w900,color:Color(0xFF1A1A2E)))),
   if(teman.isEmpty)const Padding(padding:EdgeInsets.all(4),child:Text('Belum ada chat dari akun yang kamu follow. Tekan ikon pensil di kanan atas buat chat akun mana pun pakai ID-nya.',style:TextStyle(color:Colors.black54))),
   for(final id in teman)barisChat(id),
  ]);
 });
 });}));




Widget pusatHostPage(){bool levelMuat=false;return StatefulBuilder(builder:(context,setS){if(!levelMuat){levelMuat=true;supa('POST','rpc/status_level_host',{'p_id':userIdKu}).then((r){if(r is Map&&context.mounted)setS((){_phExpHost=(r['exp_host'] as num?)?.toInt()??0;_phLevelHost=(r['level_host'] as num?)?.toInt()??1;_phBonusLevel=(r['bonus_tersedia'] as num?)?.toInt()??0;});});}
 if(!_phMuat){_phMuat=true;
  supa('POST','rpc/status_tugas',{}).then((r){if(r is Map&&context.mounted)setS((){_phMenit=(r['menit'] as num?)?.toInt()??0;_phGift=(r['gift'] as num?)?.toInt()??0;_phCekin=(r['cekin'] as num?)?.toInt()??0;_phSudahHost=r['sudah_host']==true;_phHostBaru=r['host_baru']==true;_phSisaHariBaru=(r['sisa_hari'] as num?)?.toInt()??0;_phSisaBonus=(r['sisa_bonus'] as num?)?.toInt()??0;_phBatasBonus=(r['batas_bonus'] as num?)?.toInt()??0;_phTotalBonus=(r['total_bonus'] as num?)?.toInt()??0;final eg=r['earning'];if(eg is Map)_phLevel='${eg['level']??'-'}';});});
  ambilHistoriPoin().then((h){if(context.mounted)setS(()=>_phHistori=h);});
 }
 final kini=DateTime.now();int hariIni=0;final perHari=List<int>.filled(7,0);
 for(final e in _phHistori){final j=(e['jumlah'] as num?)?.toInt()??0;final d=DateTime.tryParse('${e['created_at']}')?.toLocal();if(j<=0||d==null)continue;final selisih=DateTime(kini.year,kini.month,kini.day).difference(DateTime(d.year,d.month,d.day)).inDays;if(selisih==0)hariIni+=j;if(selisih>=0&&selisih<7)perHari[6-selisih]+=j;}
 final maks=perHari.fold(1,(a,b)=>b>a?b:a);const namaHari=['Sen','Sel','Rab','Kam','Jum','Sab','Min'];
 final targetLevelHost=_phLevelHost>=300?_phExpHost:20000*(_phLevelHost+1)*(_phLevelHost+1);final awalLevelHost=_phLevelHost<=1?0:20000*_phLevelHost*_phLevelHost;final kurangLevelHost=targetLevelHost-_phExpHost;final bonusBerikutnya=_phLevelHost<10?10000:_phLevelHost<20?25000:_phLevelHost<50?50000:_phLevelHost<100?100000:_phLevelHost<200?250000:500000;Widget kartu(IconData i,Color c,String label,String nilai)=>Expanded(child:Container(padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:const Color(0xFF1E0B33),borderRadius:BorderRadius.circular(16),border:Border.all(color:Colors.white12)),child:Row(children:[Container(padding:const EdgeInsets.all(8),decoration:BoxDecoration(color:c,borderRadius:BorderRadius.circular(12)),child:Icon(i,color:Colors.white,size:20)),const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(label,style:const TextStyle(color:Colors.white60,fontSize:11)),Text(nilai,style:const TextStyle(color:Colors.white,fontSize:17,fontWeight:FontWeight.w900))]))])));
 return Scaffold(backgroundColor:const Color(0xFF12071F),appBar:AppBar(backgroundColor:const Color(0xFF12071F),elevation:0,iconTheme:const IconThemeData(color:Colors.white),title:const Text('Pusat Host',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w900)),centerTitle:true),
 body:ListView(padding:const EdgeInsets.all(16),children:[
  Container(padding:const EdgeInsets.all(14),decoration:BoxDecoration(color:const Color(0xFF1E0B33),borderRadius:BorderRadius.circular(18),border:Border.all(color:const Color(0xFFFF2E7E).withOpacity(.5))),child:Row(children:[
   CircleAvatar(radius:28,backgroundColor:const Color(0xFF3A1459),backgroundImage:fotoProfil.value.isNotEmpty?NetworkImage(fotoProfil.value):null,child:fotoProfil.value.isEmpty?const Icon(Icons.person,color:Colors.white):null),
   const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Row(mainAxisSize:MainAxisSize.min,children:[Flexible(child:Text(namaProfil.value,maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(color:Colors.white,fontSize:18,fontWeight:FontWeight.w900))),badgePeran()]),
    Text('ID $userIdKu',style:const TextStyle(color:Colors.white54,fontSize:12)),
    const SizedBox(height:6),Row(children:[Chip(label:Text('HOST Lv.$_phLevelHost',style:TextStyle(fontSize:11)),visualDensity:VisualDensity.compact),SizedBox(width:6),Chip(label:Text('Lv User $levelKu',style:TextStyle(fontSize:11)),visualDensity:VisualDensity.compact)])
   ]))])),
  const SizedBox(height:14),
  Container(padding:const EdgeInsets.all(18),decoration:BoxDecoration(borderRadius:BorderRadius.circular(20),gradient:const LinearGradient(colors:[Color(0xFF6A1B9A),Color(0xFFFF2E7E)])),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
   const Text('Pendapatan Hari Ini',style:TextStyle(color:Colors.white70)),
   Text('${formatRupiah(hariIni)} poin',style:const TextStyle(color:Colors.white,fontSize:32,fontWeight:FontWeight.w900)),
   Row(children:[Text('setara Rp${formatRupiah(hariIni~/4)}',style:const TextStyle(color:Colors.white70)),const Spacer(),
   ElevatedButton(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>poinPage())),style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFFFF7A18)),child:const Text('Tarik Poin'))])
  ])),
  const SizedBox(height:14),
Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:const Color(0xFF1E0B33),borderRadius:BorderRadius.circular(18),border:Border.all(color:const Color(0xFFFFC24B).withOpacity(.6))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Row(children:[const Expanded(child:Text('Level Host',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:16))),Text('Lv.$_phLevelHost',style:const TextStyle(color:Color(0xFFFFC24B),fontWeight:FontWeight.w900,fontSize:18))]),const SizedBox(height:6),Text('Total gift masuk ${formatRupiah(_phExpHost)}',style:const TextStyle(color:Colors.white60,fontSize:12)),const SizedBox(height:10),LinearProgressIndicator(value:_phLevelHost>=300?1:((_phExpHost-awalLevelHost)/(targetLevelHost-awalLevelHost)).clamp(0.0,1.0),minHeight:10,borderRadius:BorderRadius.circular(8),backgroundColor:Colors.white12,color:const Color(0xFFFFC24B)),const SizedBox(height:8),Text(_phLevelHost>=300?'Level maksimum tercapai':'Kurang ${formatRupiah(kurangLevelHost)} gift lagi ke Lv.${_phLevelHost+1}, bonus klaim ${formatRupiah(bonusBerikutnya)} poin',style:const TextStyle(color:Colors.white70,fontSize:12)),const SizedBox(height:12),SizedBox(width:double.infinity,height:46,child:ElevatedButton(style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFFFF2E7E)),onPressed:_phBonusLevel>0?()async{final r=await supa('POST','rpc/klaim_bonus_level_host',{'p_id':userIdKu});if(r is Map&&context.mounted){final b=(r['bonus'] as num?)?.toInt()??0;setS((){_phBonusLevel=0;saldoPoin+=b;});ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(b>0?'Bonus level host +${formatRupiah(b)} poin masuk':'Belum ada bonus yang bisa diklaim')));}}:null,child:Text(_phBonusLevel>0?'Klaim Bonus ${formatRupiah(_phBonusLevel)} Poin':'Belum Ada Bonus Klaim',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold))))])),const SizedBox(height:14),
    Row(children:[kartu(Icons.schedule,const Color(0xFFFF2E7E),'Menit Live Hari Ini','$_phMenit menit'),const SizedBox(width:10),kartu(Icons.groups,const Color(0xFF7C4DFF),'Pengikut',formatRupiah(jumlahPenggemar))]),
  const SizedBox(height:10),
  Row(children:[kartu(Icons.card_giftcard,const Color(0xFFFF7A18),'Gift Diterima',formatRupiah(_phGift)),const SizedBox(width:10),kartu(Icons.favorite,const Color(0xFFAB47BC),'Level Host','Lv.$_phLevelHost')]),
  const SizedBox(height:10),
  Row(children:[kartu(Icons.savings,const Color(0xFF00C853),'Sisa Jatah Bonus','${formatRupiah(_phSisaBonus)} Poin'),const SizedBox(width:10),kartu(Icons.payments,const Color(0xFF29B6F6),'Bonus Terpakai','${formatRupiah(_phTotalBonus)} / ${formatRupiah(_phBatasBonus)} Poin')]),
  const SizedBox(height:10),
  Row(children:[kartu(Icons.event_available,const Color(0xFFEC407A),'Check-in Penonton','$_phCekin/10'),const SizedBox(width:10),kartu(Icons.emoji_events,const Color(0xFFFFA000),'Saldo Poin',formatRupiah(saldoPoin))]),
  const SizedBox(height:14),
  Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:const Color(0xFF1E0B33),borderRadius:BorderRadius.circular(18),border:Border.all(color:Colors.white12)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
   const Text('Pendapatan 7 Hari Terakhir',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w900)),
   const SizedBox(height:14),
   Row(crossAxisAlignment:CrossAxisAlignment.end,children:[for(int i=0;i<7;i++)Expanded(child:Column(children:[
     Container(height:14+86*(perHari[i]/maks),margin:const EdgeInsets.symmetric(horizontal:6),decoration:BoxDecoration(borderRadius:BorderRadius.circular(8),gradient:const LinearGradient(begin:Alignment.bottomCenter,end:Alignment.topCenter,colors:[Color(0xFFFF2E7E),Color(0xFFFF7A18)]))),
     const SizedBox(height:6),Text(namaHari[(kini.weekday-7+i)%7],style:const TextStyle(color:Colors.white54,fontSize:11))
   ]))])
  ])),
  const SizedBox(height:14),
  Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:const Color(0xFF1E0B33),borderRadius:BorderRadius.circular(18),border:Border.all(color:const Color(0xFFFF2E7E).withOpacity(.5))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
   Row(children:[const Expanded(child:Text('Target Live 180 Menit',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w900))),Text('$_phMenit/180',style:const TextStyle(color:Color(0xFFFF7A18),fontWeight:FontWeight.w900))]),
   const SizedBox(height:10),LinearProgressIndicator(value:(_phMenit/180).clamp(0,1),minHeight:10,borderRadius:BorderRadius.circular(8),backgroundColor:Colors.white12,color:const Color(0xFFFF2E7E)),
   bannerHostStar(context),const SizedBox(height:10),Row(children:[const Expanded(child:Text('Reward tugas live di Pusat Reward',style:TextStyle(color:Colors.white60,fontSize:12))),
   ElevatedButton(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>pusatRewardPage())),style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFFFF2E7E)),child:const Text('Klaim'))])
  ])),
  const SizedBox(height:16),
  const Text('Riwayat',style:TextStyle(color:Colors.white,fontSize:16,fontWeight:FontWeight.w900)),
  const SizedBox(height:8),
  if(_phHistori.isEmpty)const Text('Belum ada riwayat poin',style:TextStyle(color:Colors.white54)),
  for(final e in _phHistori.take(5))Container(margin:const EdgeInsets.only(bottom:8),padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:const Color(0xFF1E0B33),borderRadius:BorderRadius.circular(14)),child:Row(children:[
   const Icon(Icons.stars,color:Color(0xFFFF7A18)),const SizedBox(width:10),
   Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('${e['kategori']??'Poin'}',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold)),Text(tglHistori('${e['created_at']}'),style:const TextStyle(color:Colors.white54,fontSize:11))])),
   Text('${((e['jumlah'] as num?)??0)>=0?'+':''}${formatRupiah(((e['jumlah'] as num?)??0).toInt())} poin',style:const TextStyle(color:Color(0xFFFF5C9E),fontWeight:FontWeight.w900))
  ])),
 ]));
});
}


static const _faqBantuan = <String,List<List<String>>>{
'Sering Ditanyakan':[
['Tugas siaran saya kok tidak terhitung?','Pastikan kamu live dari akun host yang sudah terverifikasi dan wajahmu terlihat jelas selama siaran. Kalau room dimatikan sistem karena wajah tidak terlihat, durasi berhenti dihitung. Cek lagi progresnya di Pusat Host setelah siaran selesai.'],
['Sudah bayar, diamond-nya belum masuk. Gimana?','Jangan bayar dua kali dulu. Tunggu beberapa menit lalu cek status ordernya, pembayaran kadang butuh waktu buat terverifikasi. Kalau sudah lewat 30 menit belum masuk juga, kirim tiket lewat tombol Tanya Admin, pilih Top up & penarikan, tulis nominal dan jam bayarnya.'],
['Penarikan sudah diajukan, uangnya kapan sampai?','Pengajuan dicek admin satu per satu, jadi tidak selalu cair di jam yang sama. Pastikan nomor DANA atau rekening yang kamu tulis sudah benar. 1 poin nilainya Rp0,25. Penarikan pertama minimal 800.000 poin, berikutnya minimal 400.000 poin.'],
['Poin menunggu konfirmasi itu maksudnya apa?','Itu poin dari gift yang baru masuk dan masih dalam masa pengecekan. Selama masih menunggu, poinnya belum bisa ditarik. Setelah masa ceknya lewat, poin pindah sendiri ke saldo yang bisa ditarik.'],
['Gimana cara gabung ke agensi?','Akunmu harus jadi host terverifikasi dulu. Agency akan cari ID kamu di menu Tambah Host, lalu undangan otomatis masuk ke pesan kamu. Buka pesannya, pilih Setuju kalau mau join, Tolak kalau tidak. Kalau setuju kamu langsung masuk agency itu.'],
['Verifikasi wajah saya gagal terus. Kenapa?','Cari tempat yang cahayanya cukup, hadapkan wajah penuh ke kamera, lepas masker dan kacamata gelap. Jangan pakai foto dari layar HP lain, sistem bisa menolaknya.'],
],
'Kendala Siaran':[
['Penonton bilang gambar saya patah-patah','Biasanya jaringan yang lagi naik turun. Coba pindah ke WiFi atau cari sinyal yang lebih stabil, lalu mulai ulang siarannya. Turunkan juga aplikasi lain yang lagi jalan di belakang.'],
['Suara saya tidak kedengaran penonton','Cek izin mikrofon buat aplikasi ini di pengaturan HP. Kalau pakai headset, coba lepas dulu, kadang mikrofon headset yang bermasalah.'],
['Room saya mati sendiri, kenapa?','Kalau wajah host tidak terlihat, ruangan gelap, atau kamera tertutup selama 7 menit, sistem mematikan room otomatis. Setelah itu ada jeda 30 menit sebelum bisa live lagi. Durasi selama room dimatikan sistem tidak dihitung ke tugas.'],
['Gift dari penonton tidak masuk ke poin saya','Gift biasa dan Lucky Gift bagian hostnya beda, jadi poin yang masuk memang tidak sama dengan nilai gift-nya. Cek rinciannya di Pusat Host. Kalau angkanya terasa selisih jauh, kirim tiket dan tulis jam siaran sama nama pengirim gift-nya.'],
],
'Top Up & Diamond':[
['Cara isi diamond gimana?','Tap ikon diamond di profil, pilih paketnya, lalu bayar lewat QRIS. Diamond juga bisa dibeli lewat reseller resmi Kitsunelive. Hati-hati sama yang mengaku reseller tapi harganya jauh di bawah harga resmi.'],
['Nominal yang saya bayar tidak sama dengan paketnya','Jangan ulangi pembayaran. Simpan bukti bayarnya, lalu kirim tiket kategori Top up & penarikan dan tulis nominal serta jam transaksinya biar admin bisa mencocokkan mutasi.'],
['Diamond saya berkurang sendiri','Cek dulu riwayat gift dan permainanmu, biasanya berkurang dari situ. Jangan pernah kasih akunmu ke orang lain, diamond yang dipakai dari akunmu sendiri tidak bisa dikembalikan.'],
],
'Laporan Pengguna':[
['Perilaku apa saja yang bisa dilaporkan?','Konten vulgar, penipuan, kata kasar dan pelecehan, spam, sampai manipulasi gift. Sebutkan ID akunnya dan ceritakan kejadiannya di tiket biar gampang dicek.'],
['Orang yang saya laporkan tahu tidak kalau saya yang lapor?','Tidak. Nama pelapor tidak ditampilkan ke pihak yang dilaporkan.'],
['Berapa lama laporan saya dicek?','Laporan dicek sesuai urutan masuk. Bukti yang jelas, misalnya ID akun dan jam kejadian, bikin prosesnya jauh lebih cepat.'],
],
'Akun & Keamanan':[
['Saya tidak bisa masuk ke akun','Pastikan kamu masuk pakai akun Google yang sama dengan waktu pertama daftar. Cek juga koneksi internetnya, lalu coba tutup dan buka lagi aplikasinya.'],
['Nama atau data saya tidak bisa diganti','Sebagian data yang sudah terverifikasi memang dikunci demi keamanan. Kalau ada yang salah tulis dan penting, kirim tiket kategori Akun & Keamanan, nanti admin bantu cek.'],
['Kenapa akun saya dibatasi?','Akun bisa dibatasi kalau terdeteksi melanggar aturan, misalnya manipulasi gift, penipuan, atau konten tidak pantas. Kalau merasa tidak melakukan apa-apa, ajukan tiket biar dicek ulang.'],
],
};
static const _detailTiket = <String,List<String>>{
'Tanya-tanya':['Tugas host','Gift & poin','Agensi','VIP & level','Lainnya'],
'Lapor pengguna':['Konten tidak pantas','Penipuan','Kata kasar','Spam','Manipulasi gift','Lainnya'],
'Kasih masukan':['Bug aplikasi','Usul fitur','Wajah & filter','Lainnya'],
'Kerja sama':['Agensi','Reseller diamond','Promosi','Lainnya'],
'Top up & penarikan':['Diamond belum masuk','Penarikan belum sampai','Salah nominal','Poin belum bisa ditarik','Lainnya'],
};
String _teksStatusTiket(String st)=>st=='dibalas'?'Dibalas Admin':st=='selesai'?'Selesai':'Baru';
Color _warnaStatusTiket(String st)=>st=='dibalas'?const Color(0xFF16A34A):st=='selesai'?Colors.grey:const Color(0xFFF59E0B);
String _waktuSingkat(dynamic v){final t='${v??''}'.replaceAll('T',' ');return t.length>=16?t.substring(5,16):t;}
Widget bantuanKitsunePage(){
String kategori='Sering Ditanyakan';
const ikonKategori=<String,IconData>{'Sering Ditanyakan':Icons.whatshot,'Kendala Siaran':Icons.videocam,'Top Up & Diamond':Icons.diamond,'Laporan Pengguna':Icons.shield,'Akun & Keamanan':Icons.person};
return StatefulBuilder(builder:(context,setS)=>Scaffold(
backgroundColor:const Color(0xFFFFF7FA),
appBar:AppBar(backgroundColor:const Color(0xFFFFF7FA),elevation:0,iconTheme:const IconThemeData(color:Color(0xFF1A1A2E)),title:const Text('Bantuan Kitsune',style:TextStyle(color:Color(0xFF1A1A2E),fontWeight:FontWeight.w900))),
body:ListView(padding:const EdgeInsets.all(16),children:[
SingleChildScrollView(scrollDirection:Axis.horizontal,child:Row(children:[
for(final k in _faqBantuan.keys)Padding(padding:const EdgeInsets.only(right:8),child:ChoiceChip(
label:Row(mainAxisSize:MainAxisSize.min,children:[Icon(ikonKategori[k],size:16,color:kategori==k?Colors.white:const Color(0xFF7B2FF7)),const SizedBox(width:6),Text(k)]),
selected:kategori==k,
selectedColor:const Color(0xFF7B2FF7),
labelStyle:TextStyle(color:kategori==k?Colors.white:const Color(0xFF1A1A2E),fontWeight:FontWeight.bold),
backgroundColor:Colors.white,
onSelected:(_)=>setS(()=>kategori=k),
)),
])),
const SizedBox(height:16),
Container(decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(20)),padding:const EdgeInsets.symmetric(vertical:8),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
Padding(padding:const EdgeInsets.fromLTRB(16,12,16,4),child:Text(kategori,style:const TextStyle(fontSize:18,fontWeight:FontWeight.w900,color:Color(0xFF1A1A2E)))),
for(final qa in _faqBantuan[kategori]!)ExpansionTile(
title:Text(qa[0],style:const TextStyle(fontSize:15,color:Color(0xFF1A1A2E))),
children:[Padding(padding:const EdgeInsets.fromLTRB(16,0,16,16),child:Align(alignment:Alignment.centerLeft,child:Text(qa[1],style:const TextStyle(color:Colors.black54,height:1.45))))],
),
])),
const SizedBox(height:16),
const Text('Belum ketemu jawabannya? Tulis saja ke admin, nanti dibalas di tiketmu.',style:TextStyle(color:Colors.black54)),
]),
bottomNavigationBar:SafeArea(child:Padding(padding:const EdgeInsets.fromLTRB(16,8,16,12),child:Row(children:[
Expanded(child:SizedBox(height:52,child:OutlinedButton(
style:OutlinedButton.styleFrom(side:const BorderSide(color:Color(0xFF7B2FF7),width:1.5),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(26))),
onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>daftarTiketBantuanPage())),
child:FutureBuilder<dynamic>(future:supa('GET','tiket_bantuan?user_id=eq.$userIdKu&dibaca_user=eq.false&select=id'),builder:(c,snap){
final n=snap.data is List?(snap.data as List).length:0;
return Text(n>0?'Tiket Saya ($n)':'Tiket Saya',style:const TextStyle(color:Color(0xFF7B2FF7),fontWeight:FontWeight.w900,fontSize:15));
}),
))),
const SizedBox(width:12),
Expanded(child:SizedBox(height:52,child:ElevatedButton(
style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFF7B2FF7),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(26))),
onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>buatTiketBantuanPage())),
child:const Text('Tanya Admin',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:15)),
))),
]))),
));
}
Widget buatTiketBantuanPage(){
String kategori='';
String detail='';
bool proses=false;
String pesan='';
final isiC=TextEditingController();
return StatefulBuilder(builder:(context,setS)=>Scaffold(
backgroundColor:const Color(0xFFFFF7FA),
appBar:AppBar(backgroundColor:const Color(0xFFFFF7FA),elevation:0,iconTheme:const IconThemeData(color:Color(0xFF1A1A2E)),title:const Text('Tanya Admin',style:TextStyle(color:Color(0xFF1A1A2E),fontWeight:FontWeight.w900))),
body:ListView(padding:const EdgeInsets.all(16),children:[
Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(20)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
const Text('Ini soal apa?',style:TextStyle(fontSize:16,fontWeight:FontWeight.w900,color:Color(0xFF1A1A2E))),
const SizedBox(height:12),
Wrap(spacing:8,runSpacing:8,children:[
for(final k in _detailTiket.keys)ChoiceChip(label:Text(k),selected:kategori==k,selectedColor:const Color(0xFF7B2FF7),labelStyle:TextStyle(color:kategori==k?Colors.white:const Color(0xFF1A1A2E),fontWeight:FontWeight.bold),backgroundColor:const Color(0xFFF1F1F4),onSelected:(_)=>setS((){kategori=k;detail='';})),
]),
])),
if(kategori.isNotEmpty)...[
const SizedBox(height:14),
Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(20)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
const Text('Lebih jelasnya yang mana?',style:TextStyle(fontSize:16,fontWeight:FontWeight.w900,color:Color(0xFF1A1A2E))),
const SizedBox(height:12),
Wrap(spacing:8,runSpacing:8,children:[
for(final d in _detailTiket[kategori]!)ChoiceChip(label:Text(d),selected:detail==d,selectedColor:const Color(0xFFFFE3F0),labelStyle:TextStyle(color:detail==d?const Color(0xFFFF2E7E):const Color(0xFF1A1A2E),fontWeight:FontWeight.bold),backgroundColor:const Color(0xFFF1F1F4),onSelected:(_)=>setS(()=>detail=d)),
]),
])),
],
const SizedBox(height:14),
Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(20)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
const Text('Ceritakan masalahmu',style:TextStyle(fontSize:16,fontWeight:FontWeight.w900,color:Color(0xFF1A1A2E))),
const SizedBox(height:8),
TextField(controller:isiC,maxLines:6,maxLength:500,decoration:const InputDecoration(hintText:'Tulis sedetail mungkin ya, misalnya jam kejadian, nominal, atau ID akun yang dilaporkan. Makin jelas, makin cepat admin bisa bantu.',border:InputBorder.none)),
])),
if(pesan.isNotEmpty)Padding(padding:const EdgeInsets.only(top:12),child:Text(pesan,style:const TextStyle(color:Colors.red,fontWeight:FontWeight.bold))),
const SizedBox(height:18),
SizedBox(height:54,child:ElevatedButton(
style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFF7B2FF7),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(27))),
onPressed:proses?null:()async{
final isi=isiC.text.trim();
if(kategori.isEmpty||detail.isEmpty){setS(()=>pesan='Pilih kategori dan detailnya dulu ya.');return;}
if(isi.length<5){setS(()=>pesan='Ceritanya masih terlalu singkat.');return;}
setS((){proses=true;pesan='';});
final r=await supa('POST','tiket_bantuan',{'user_id':userIdKu,'kategori':kategori,'detail':detail});
if(r is! List||r.isEmpty){if(context.mounted)setS((){proses=false;pesan='Gagal membuat tiket. Coba lagi ya.';});return;}
final tiket=Map<String,dynamic>.from(r.first as Map);
await supa('POST','pesan_bantuan',{'tiket_id':tiket['id'],'pengirim_id':userIdKu,'isi':isi});
if(!context.mounted)return;
Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>threadTiketBantuanPage(tiket)));
},
child:Text(proses?'Mengirim...':'Kirim ke Admin',style:const TextStyle(color:Colors.white,fontSize:16,fontWeight:FontWeight.w900)),
)),
]),
));
}
Widget daftarTiketBantuanPage({bool admin=false}){
List rows=[];
Map<int,String> namaUser={};
bool muatAwal=false;bool lagiMuat=false;
bool memuat=false;
return StatefulBuilder(builder:(context,setS){
Future<void> muat()async{
if(memuat)return;
memuat=true;
final r=await supa('GET',admin?'tiket_bantuan?order=dibaca_admin.asc,updated_at.desc&limit=100':'tiket_bantuan?user_id=eq.$userIdKu&order=updated_at.desc&limit=100');
if(r is List){
rows=r;
if(admin&&rows.isNotEmpty){
final ids=rows.map((e)=>(e['user_id'] as num).toInt()).toSet().join(',');
final u=await supa('GET','saldo?id=in.($ids)&select=id,nama');
if(u is List)namaUser={for(final e in u)(e['id'] as num).toInt():'${e['nama']??''}'.trim()};
}
}
memuat=false;
if(context.mounted)setS((){});
}
if(!muatAwal){muatAwal=true;lagiMuat=true;muat().whenComplete(()=>lagiMuat=false);}
return Scaffold(
backgroundColor:const Color(0xFFFFF7FA),
appBar:AppBar(backgroundColor:const Color(0xFFFFF7FA),elevation:0,iconTheme:const IconThemeData(color:Color(0xFF1A1A2E)),title:Text(admin?'Tiket Bantuan':'Tiket Saya',style:const TextStyle(color:Color(0xFF1A1A2E),fontWeight:FontWeight.w900)),actions:[IconButton(icon:const Icon(Icons.refresh,color:Color(0xFF1A1A2E)),onPressed:muat)]),
body:rows.isEmpty?Center(child:Text(admin?'Belum ada tiket masuk.':'Belum ada tiket. Kalau ada kendala, tap Tanya Admin ya.',style:const TextStyle(color:Colors.black54))):ListView(padding:const EdgeInsets.all(16),children:[
for(final t in rows)Card(color:Colors.white,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16)),child:ListTile(
leading:Stack(children:[
const CircleAvatar(backgroundColor:Color(0xFFFFE3F0),child:Icon(Icons.support_agent,color:Color(0xFFFF2E7E))),
if(admin?t['dibaca_admin']!=true:t['dibaca_user']!=true)Positioned(right:0,top:0,child:Container(width:11,height:11,decoration:const BoxDecoration(color:Colors.red,shape:BoxShape.circle))),
]),
title:Text(admin?'${(namaUser[(t['user_id'] as num).toInt()]??'').isEmpty?'ID ${t['user_id']}':namaUser[(t['user_id'] as num).toInt()]} • ${t['kategori']}':'${t['kategori']}',style:const TextStyle(fontWeight:FontWeight.w900,color:Color(0xFF1A1A2E)),maxLines:1,overflow:TextOverflow.ellipsis),
subtitle:Text('${t['detail']} • ${_waktuSingkat(t['updated_at'])}',maxLines:1,overflow:TextOverflow.ellipsis),
trailing:Container(padding:const EdgeInsets.symmetric(horizontal:9,vertical:4),decoration:BoxDecoration(color:_warnaStatusTiket('${t['status']}').withOpacity(0.15),borderRadius:BorderRadius.circular(20)),child:Text(_teksStatusTiket('${t['status']}'),style:TextStyle(color:_warnaStatusTiket('${t['status']}'),fontSize:11,fontWeight:FontWeight.w900))),
onTap:()async{await Navigator.push(context,MaterialPageRoute(builder:(_)=>threadTiketBantuanPage(Map<String,dynamic>.from(t as Map),admin:admin)));muat();},
)),
]),
);
});
}
Widget threadTiketBantuanPage(Map tiket,{bool admin=false}){
final tiketId=(tiket['id'] as num).toInt();
final userTiket=(tiket['user_id'] as num?)?.toInt()??0;
String status='${tiket['status']??'baru'}';
List rows=[];
bool muatAwal=false;bool lagiMuat=false;
Timer? tmr;
final input=TextEditingController();
return StatefulBuilder(builder:(context,setS){
Future<void> muat()async{
final r=await supa('GET','pesan_bantuan?tiket_id=eq.$tiketId&order=created_at.asc&limit=300');
final t=await supa('GET','tiket_bantuan?id=eq.$tiketId&select=status,dibaca_admin,dibaca_user&limit=1');
if(t is List&&t.isNotEmpty){
status='${t.first['status']}';
if(admin&&t.first['dibaca_admin']!=true)supa('PATCH','tiket_bantuan?id=eq.$tiketId',{'dibaca_admin':true});
if(!admin&&t.first['dibaca_user']!=true)supa('PATCH','tiket_bantuan?id=eq.$tiketId',{'dibaca_user':true});
}
if(context.mounted&&r is List)setS(()=>rows=r);
}
Future<void> kirim()async{
final isi=input.text.trim();
if(isi.isEmpty)return;
input.clear();
await supa('POST','pesan_bantuan',{'tiket_id':tiketId,'pengirim_id':userIdKu,'isi':isi});
if(admin&&userTiket>0)await supa('POST','rpc/admin_kirim_pengumuman',{'p_judul':'Balasan dari Admin Kitsune','p_isi':isi,'p_user':userTiket});
muat();
}
if(!muatAwal){muatAwal=true;lagiMuat=true;muat().whenComplete(()=>lagiMuat=false);tmr=Timer.periodic(const Duration(seconds:3),(_){if(!context.mounted){tmr?.cancel();return;}if(!lagiMuat){lagiMuat=true;muat().whenComplete(()=>lagiMuat=false);}});}
return Scaffold(
backgroundColor:const Color(0xFFFFF7FA),
appBar:AppBar(backgroundColor:Colors.white,elevation:0,iconTheme:const IconThemeData(color:Color(0xFF1A1A2E)),
title:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
Text('${tiket['kategori']}',style:const TextStyle(color:Color(0xFF1A1A2E),fontWeight:FontWeight.w900,fontSize:16)),
Text(admin?'${tiket['detail']} • ID $userTiket':'${tiket['detail']} • ${_teksStatusTiket(status)}',style:const TextStyle(color:Colors.black45,fontSize:12)),
]),
actions:[
if(admin)IconButton(
icon:Icon(status=='selesai'?Icons.lock_open:Icons.check_circle,color:status=='selesai'?Colors.grey:const Color(0xFF16A34A)),
tooltip:status=='selesai'?'Buka lagi':'Tandai selesai',
onPressed:()async{
final baru=status=='selesai'?'baru':'selesai';
await supa('PATCH','tiket_bantuan?id=eq.$tiketId',{'status':baru});
if(baru=='selesai'&&userTiket>0)await supa('POST','rpc/admin_kirim_pengumuman',{'p_judul':'Tiket bantuan selesai','p_isi':'Tiket ${tiket['kategori']} kamu sudah ditandai selesai oleh admin. Kalau masih ada kendala, balas saja di tiketnya.','p_user':userTiket});
muat();
}),
]),
body:Column(children:[
if(status=='selesai')Container(width:double.infinity,color:const Color(0xFFE8F5E9),padding:const EdgeInsets.symmetric(horizontal:16,vertical:10),child:const Text('Tiket ini sudah ditandai selesai. Kirim pesan lagi kalau masih perlu dibantu.',style:TextStyle(color:Color(0xFF16A34A),fontSize:13,fontWeight:FontWeight.bold))),
Expanded(child:rows.isEmpty?const Center(child:Text('Memuat pesan...')):ListView(reverse:true,padding:const EdgeInsets.all(12),children:[
for(final e in rows.reversed)Align(
alignment:(e['pengirim_id'] as num?)?.toInt()==userIdKu?Alignment.centerRight:Alignment.centerLeft,
child:Container(margin:const EdgeInsets.only(bottom:8),padding:const EdgeInsets.symmetric(horizontal:14,vertical:10),constraints:BoxConstraints(maxWidth:MediaQuery.of(context).size.width*0.78),decoration:BoxDecoration(color:(e['pengirim_id'] as num?)?.toInt()==userIdKu?const Color(0xFF7B2FF7):Colors.white,borderRadius:BorderRadius.circular(18)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
if((e['pengirim_id'] as num?)?.toInt()==6666&&(e['pengirim_id'] as num?)?.toInt()!=userIdKu)const Text('Admin Kitsune',style:TextStyle(color:Color(0xFFFF2E7E),fontSize:11,fontWeight:FontWeight.w900)),
if(admin&&(e['pengirim_id'] as num?)?.toInt()!=userIdKu)Text('ID ${e['pengirim_id']}',style:const TextStyle(color:Color(0xFF7B2FF7),fontSize:11,fontWeight:FontWeight.w900)),
Text('${e['isi']}',style:TextStyle(color:(e['pengirim_id'] as num?)?.toInt()==userIdKu?Colors.white:const Color(0xFF1A1A2E),fontSize:15)),
Text(_waktuSingkat(e['created_at']),style:TextStyle(color:(e['pengirim_id'] as num?)?.toInt()==userIdKu?Colors.white70:Colors.black38,fontSize:10)),
]))),
])),
Container(color:Colors.white,padding:const EdgeInsets.fromLTRB(12,8,12,12),child:Row(children:[
Expanded(child:TextField(controller:input,maxLength:1000,decoration:InputDecoration(hintText:admin?'Balas sebagai admin...':'Tulis pesan ke admin...',counterText:'',filled:true,fillColor:const Color(0xFFFFF0F5),border:OutlineInputBorder(borderRadius:BorderRadius.circular(30),borderSide:BorderSide.none),contentPadding:const EdgeInsets.symmetric(horizontal:16,vertical:10)),onSubmitted:(_)=>kirim())),
const SizedBox(width:8),
CircleAvatar(backgroundColor:const Color(0xFF7B2FF7),child:IconButton(icon:const Icon(Icons.send,color:Colors.white,size:20),onPressed:kirim)),
])),
]),
);
});
}

Widget halamanFitur(String label)=>Builder(builder:(context){
  Widget isi;
  if(label=='QR Saya'){isi=Center(child:Column(mainAxisSize:MainAxisSize.min,children:[LogoRubah(ukuran:120),const SizedBox(height:16),Text(namaProfil.value,style:const TextStyle(fontSize:17,fontWeight:FontWeight.w900)),Text('ID: $userId',style:const TextStyle(fontSize:18,color:Colors.grey)),const SizedBox(height:12),const Text('Tunjukkan ID ini ke temanmu\nbuat dicari di aplikasi',textAlign:TextAlign.center)]));}
  else if(label=='Pengaturan'){isi=pengaturanKitsune(context,versi:versiApp,userId:userId,keamanan:hpRoot?'ROOT terdeteksi':hpEmulator?'Emulator terdeteksi':'HP asli',onCekUpdate:()=>cekUpdate(manual:true));}
  else if(label=='Tentang Kitsune'){isi=tentangKitsune(versiApp,rangka:false);}
  else if(label=='Privasi'){isi=const Padding(padding:EdgeInsets.all(20),child:Text('Profil, nama, bio, level, dan riwayat gift kamu tersimpan di server Kitsunelive.\n\nDiamond, poin, dan kacang hanya bisa diubah lewat server, bukan dari HP.\n\nChat yang kamu kirim di room bisa dilihat penonton lain di room itu.',style:TextStyle(fontSize:16,height:1.5)));}
  else if(label=='Toko'){return const TokoKitsunePage();}
  else if(label=='Bantuan'){return bantuanKitsunePage();}
  else if(label=='Rekrut Host'){isi=SingleChildScrollView(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
Image.asset('assets/images/banner_rekrut_host.webp',fit:BoxFit.cover,width:double.infinity),
Padding(padding:const EdgeInsets.fromLTRB(20,18,20,8),child:Column(children:[
const Text('Host Sedang Dicari!',textAlign:TextAlign.center,style:TextStyle(fontSize:26,fontWeight:FontWeight.w900,color:Color(0xFFB0307A))),
const SizedBox(height:6),
const Text('Benefit eksklusif untuk host perempuan. Cukup pakai satu HP saja, kamu sudah bisa mulai live dan langsung dapat reward misi.',textAlign:TextAlign.center,style:TextStyle(color:Colors.black54,height:1.4)),
])),
for(var b in [
['Penghasilan dari Gift','Gift biasa: host dapat 70% dari nilai gift, masuk sebagai poin.\nLucky Gift: host dapat 4% dari nilai gift, masuk sebagai poin.\nKirim hadiah senilai 1.000 diamond, host bisa memperoleh sampai 700 poin.\n1 poin = Rp0,25. Poin bisa ditarik jadi uang lewat DANA, OVO, 【entity-GoPay¦canonical_name=GoPay】, atau bank.'],
['Tugas Live Harian','Live 2 jam dengan pendapatan 25.000 poin, dapat bonus 30.000 poin.\nTugas direset setiap hari pukul 00:00 WIB. Reward dicek dan diambil di Pusat Reward, jangan sampai terlewat.'],
['Tugas Check-in Room','Penonton check-in di room kamu memberi poin tambahan.\n5 check-in = 4.000 poin, 10 check-in = 8.000 poin.\nMaksimal 10 check-in per room per hari, 1 penonton hanya bisa check-in di 1 room per hari, dan host tidak bisa check-in di room sendiri.'],
['Peti Kitsune dan Hujan Angpau','Peti muncul setiap 60 menit di room, isinya 1.000 sampai 7.000 poin tergantung gift yang masuk hari itu.\nHujan angpau paket 2.000 turun otomatis setiap 40 menit di semua room host, biar penonton betah dan room makin ramai.'],
['Rank Room per Menit','Host diranking 1 sampai 50 dari poin gift, dihitung ulang setiap 6 menit.\nSelama masuk rank kamu dapat reward diamond per menit. Pukul 00:00 sampai 09:00 reward-nya flat 5 diamond per menit.'],
['Host Baru 7 Hari Pertama','7 hari pertama sejak verifikasi wajah adalah masa perlindungan host baru.\nHost baru yang masuk rank 1 sampai 10 bisa dapat diamond gratis dengan syarat gift tertentu, dan bonusnya dihitung 3x di belakang layar.'],
['Level Host dan Bonus','Naikkan level host kamu sampai level 300. Setiap naik level ada bonus poin yang bisa diklaim di Pusat Host.\nMakin tinggi level, makin besar bonusnya, dan EXP yang dibutuhkan makin besar juga.'],
['Host Star','Host Star adalah tier promosi untuk host terbaik. Syaratnya minimal level host 5, makeup dan cover tampil bagus, dan mencapai target evaluasi harian.\nStatus Host Star bisa dicabut kalau evaluasi turun. Pendaftaran dibuka dari banner Host Star, semua syarat harus hijau dulu baru bisa daftar dan direview admin.'],
['Agency','Agency mengundang host dengan cari ID host di menu Tambah Host, undangan otomatis masuk ke pesan host, host pilih Setuju atau Tolak. Kamu juga bisa daftar jadi agency sendiri dan rekrut host.\nKomisi agency dibayar harian dari total poin host di bawahnya: mulai 4%, naik 7% di pendapatan 5.000.000, dan 12% di 16.000.000, dinilai dari 7 hari terakhir.'],
['Aturan Siaran','Wajah harus terlihat jelas selama live. Kalau wajah tidak terlihat, gelap, atau menunduk selama 7 menit, room dimatikan sistem, ada peringatan di menit ke-5, dan kamu harus menunggu 30 menit sebelum live lagi. Durasi saat room dimatikan sistem tidak dihitung.\n1 akun hanya untuk 1 HP. Akun yang terdeteksi curang, pakai emulator, IP palsu, atau IMEI palsu, poinnya dipotong jadi 5.'],
['Catatan Penting','1. Tugas host hanya untuk pengguna perempuan yang sudah verifikasi wajah. Hanya akun yang lolos verifikasi yang bisa memulai siaran.\n2. Semua hadiah tugas berupa poin. Ambil di Pusat Reward dan jangan sampai terlewat.\n3. Pendapatan tugas dihitung dari gift di room live. Poin dari hadiah platform dan obrolan pribadi tidak dihitung.\n4. Pelanggaran ringan biasanya tidak langsung diblokir, tapi level tugas bisa diturunkan. Pelanggaran berat seperti layar hitam, tidak aktif saat live, atau memakai rekaman ulang bisa kehilangan hadiah tugas dan peringkat hari itu.'],
])
Container(margin:const EdgeInsets.fromLTRB(16,8,16,0),padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:const Color(0xFFFFF0F7),borderRadius:BorderRadius.circular(16),border:Border.all(color:const Color(0xFFF3B8D8))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
Text(b[0],style:const TextStyle(fontSize:16,fontWeight:FontWeight.w900,color:Color(0xFFB0307A))),
const SizedBox(height:8),
Text(b[1],style:const TextStyle(height:1.45,color:Colors.black87)),
])),
const SizedBox(height:24),
]));}
  else if(label=='Kebijakan Host'){isi=const SingleChildScrollView(padding:EdgeInsets.all(20),child:Text('KEBIJAKAN HOST KITSUNE LIVE\n\nDiamond adalah mata uang buat kirim gift dan main game. Poin adalah penghasilan host dari gift, bisa ditarik jadi uang.\n\nNILAI POIN\n1 poin = Rp0,25.\n\nKOMISI GIFT\nLucky Gift: host dapat 4% dari nilai gift, masuk sebagai poin.\nLuxury Gift: host dapat 70% dari nilai gift, masuk sebagai poin.\nContoh: Luxury Gift total 1.000.000 diamond, poin masuk 1.000.000 poin = Rp250.000.\n\nPAKET TOP UP\nRp5.000 = 10.000 diamond\nRp10.000 = 20.500 diamond\nRp20.000 = 70.000 + bonus 1.500 diamond\nRp50.000 = 175.000 + bonus 5.000 diamond\nRp100.000 = 350.000 + bonus 12.000 diamond\nBonus top up pertama +10%, otomatis masuk, hanya 1x per akun.\n\nPENARIKAN\nPenarikan pertama Rp20.000-Rp50.000 kelipatan Rp10.000, tanpa potongan.\nPenarikan berikutnya minimal Rp100.000 kelipatan Rp50.000, potongan 3%. Contoh tarik Rp100.000, uang masuk Rp97.000.\nMaksimal 1x penarikan per hari per akun.\nNama rekening atau e-wallet harus sama dengan nama pemilik akun. Beda nama, penarikan ditolak dan poin dikembalikan.\n\nATURAN HOST\nHost wajib verifikasi wajah sebelum bisa narik.\nDilarang live sambil tidur, layar kosong, atau memutar rekaman. Poin hari itu bisa dibatalkan.\nDilarang minta penonton transfer di luar aplikasi. Akun bisa diblokir dan poin hangus.\nPoin dari gift hasil kecurangan, akun palsu, atau pembayaran yang dibatalkan akan ditarik kembali.\nAkun host tidak aktif live 90 hari, poin yang belum ditarik hangus.\n\nAGENCY\nKomisi agency dihitung dari poin host di bawahnya dan dibayar terpisah oleh Kitsune Live, tidak memotong poin host.',style:TextStyle(fontSize:15,height:1.5)));}
  else if(label=='Keluar'){isi=Center(child:Column(mainAxisSize:MainAxisSize.min,children:[const Text('Keluar dari akun?',style:TextStyle(fontSize:20,fontWeight:FontWeight.bold,color:Color(0xFF3A2438))),const SizedBox(height:20),ElevatedButton(style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFFFF2E7E)),onPressed:()async{await Supabase.instance.client.auth.signOut();if(context.mounted)Navigator.pop(context);},child:const Text('Ya, Keluar',style:TextStyle(color:Colors.white)))]));}
  else if(label=='Hadiah'){isi=pusatRewardPage();}else if(label=='Undang'){isi=halamanUndangHost();}else if(label=='Pusat Host'){return pusatHostPage();}else{isi=Center(child:Text(label));}
  return Scaffold(backgroundColor:const Color(0xFFFFF7FA),appBar:AppBar(backgroundColor:const Color(0xFFFFF7FA),elevation:0,iconTheme:const IconThemeData(color:Color(0xFF1A1A2E)),title:Text(label=='Hadiah'?'Pusat Reward':label,style:const TextStyle(color:Color(0xFF1A1A2E),fontWeight:FontWeight.w900))),body:DefaultTextStyle(style:const TextStyle(color:Color(0xFF1A1A2E)),child:isi));
});



Widget gabungAgencyPage(){
 final kode=TextEditingController();String pesan='';bool proses=false;Map? agencySaya;bool cek=false;Map? hasil;String fotoHasil='';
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
     final ag=r.first as Map;final sld=await supa('GET','profil_publik?id=eq.$k&select=id,nama,foto_profil&limit=1');String ft='';if(sld is List&&sld.isNotEmpty){final m=sld.first as Map;ft=(m['foto']??m['foto_profil']??m['avatar']??m['photo']??'').toString();}if(context.mounted)set((){proses=false;hasil=ag;fotoHasil=ft;pesan='';});
    },style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFFFF2E7E),padding:const EdgeInsets.symmetric(vertical:16),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(14))),child:Text(proses?'Mencari...':'Cari Agency',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900))),
   ],
   if(hasil!=null)Padding(padding:const EdgeInsets.only(top:16),child:GestureDetector(onTap:()async{final ya=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(backgroundColor:const Color(0xFF1E0B33),title:const Text('Konfirmasi Gabung Agency',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w900)),content:Column(mainAxisSize:MainAxisSize.min,children:[CircleAvatar(radius:36,backgroundColor:Colors.purple,backgroundImage:fotoHasil.isNotEmpty?NetworkImage(fotoHasil):null,child:fotoHasil.isEmpty?const Icon(Icons.person,color:Colors.white,size:36):null),const SizedBox(height:12),Text('${hasil!['nama']}',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold,fontSize:17)),Text('ID: ${hasil!['user_id']}',style:const TextStyle(color:Colors.white60)),const SizedBox(height:12),const Text('Yakin mau gabung agency ini? Agency akan dapat komisi dari poin kamu.',textAlign:TextAlign.center,style:TextStyle(color:Colors.white70))]),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Batal',style:TextStyle(color:Colors.white60))),ElevatedButton(style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFFFF2E7E)),onPressed:()=>Navigator.pop(c,true),child:const Text('Konfirmasi',style:TextStyle(color:Colors.white,fontWeight:FontWeight.bold)))]));if(ya!=true||!context.mounted)return;set(()=>proses=true);final ag=hasil!;final simpan=await supa('POST','agency_host',{'agency_id':ag['id'],'host_id':userIdKu,'jenis':'host'});if(simpan is Map&&(simpan['message']!=null||simpan['code']!=null)){if(context.mounted)set((){proses=false;pesan='Gagal gabung: ${simpan['message']??simpan['code']}';});return;}if(context.mounted)set((){proses=false;agencySaya={'agency':ag};hasil=null;pesan='Berhasil gabung agency ${ag['nama']}';});},child:Container(padding:const EdgeInsets.all(14),decoration:BoxDecoration(color:const Color(0xFF1E0B33),borderRadius:BorderRadius.circular(16),border:Border.all(color:const Color(0xFFFF2E7E))),child:Row(children:[CircleAvatar(radius:28,backgroundColor:Colors.purple,backgroundImage:fotoHasil.isNotEmpty?NetworkImage(fotoHasil):null,child:fotoHasil.isEmpty?const Icon(Icons.person,color:Colors.white,size:28):null),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('${hasil!['nama']}',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold,fontSize:16)),Text('ID: ${hasil!['user_id']}',style:const TextStyle(color:Colors.white60))])),const Icon(Icons.chevron_right,color:Colors.white54)])))),if(pesan.isNotEmpty)Padding(padding:const EdgeInsets.only(top:16),child:Text(pesan,textAlign:TextAlign.center,style:const TextStyle(color:Color(0xFFFF7A18),fontWeight:FontWeight.bold))),
   const SizedBox(height:28),
   Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:const Color(0xFF1E0B33),borderRadius:BorderRadius.circular(16)),child:Text('Punya agency sendiri? Kode ID agency kamu adalah ID akun kamu: $userIdKu\nKasih kode itu ke host yang mau gabung, mereka masukin di menu My Agent ini.',style:const TextStyle(color:Colors.white70))),
  ]));
 });
}

Widget menuAgency()=>Column(children:[
if(!(agencyKu!=null&&agencyKu!['status']=='aktif'))ListTile(leading:const Icon(Icons.key,color:Color(0xFFFF7A18)),title:const Text('Gabung Agency'),subtitle:const Text('Host masukin kode ID agency di sini'),trailing:const Icon(Icons.chevron_right),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>gabungAgencyPage()))),
if(!(agencyKu!=null&&agencyKu!['status']=='aktif'))ListTile(leading:const Icon(Icons.groups,color:Color(0xFFFF2E7E)),
title:Text(agencyKu!=null&&agencyKu!['status']=='aktif'?'Kelola Agency':'Daftar Jadi Agency'),
subtitle:Text(agencyKu==null?'Daftar jadi agency, dapat komisi dari host':agencyKu!['status']=='aktif'?'Kelola agency ${agencyKu!['nama']}':agencyKu!['status']=='menunggu'?'Pendaftaran ${agencyKu!['nama']} menunggu persetujuan admin':'Pendaftaran ditolak, ketuk buat daftar lagi'),
trailing:const Icon(Icons.chevron_right),
onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>agencyKu==null||agencyKu!['status']=='ditolak'?daftarAgencyPage():agencyKu!['status']=='aktif'?kelolaAgenPage():statusAgencyPage())).then((_)=>muatId())),

]);
Widget agenSayaPage()=>agencyKu!=null&&agencyKu!['status']=='aktif'?kelolaAgenPage():Scaffold(backgroundColor:const Color(0xFF12071F),appBar:AppBar(backgroundColor:const Color(0xFF12071F),elevation:0,iconTheme:const IconThemeData(color:Colors.white),title:const Text('My Agent',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w900))),body:ListView(padding:const EdgeInsets.all(14),children:[menuAgency()]));
Widget statusAgencyPage()=>Scaffold(backgroundColor:const Color(0xFFFFF7FA),
appBar:AppBar(backgroundColor:const Color(0xFFFFF7FA),elevation:0,iconTheme:const IconThemeData(color:Color(0xFF1A1A2E)),title:const Text('My Agent',style:TextStyle(color:Color(0xFF1A1A2E),fontWeight:FontWeight.w900))),
body:Center(child:Padding(padding:const EdgeInsets.all(28),child:Column(mainAxisSize:MainAxisSize.min,children:[
if((agencyKu?['logo'] as String?)!=null)CircleAvatar(radius:52,backgroundImage:NetworkImage(agencyKu!['logo'])) else LogoRubah(ukuran:90),
const SizedBox(height:18),
Text('${agencyKu?['nama']??''}',style:const TextStyle(fontSize:17,fontWeight:FontWeight.w900)),
const SizedBox(height:8),
const Text('⏳ Menunggu persetujuan admin',style:TextStyle(fontSize:17,fontWeight:FontWeight.bold,color:Color(0xFFFF8A3D))),
const SizedBox(height:12),
const Text('Pendaftaran agency kamu sudah masuk.\nKalau sudah disetujui, menu ini berubah jadi Agen Saya dan kamu bisa masuk Kelola Agen.',textAlign:TextAlign.center,style:TextStyle(color:Colors.grey,height:1.5)),
]))));

Widget orderTopUpPage(){
int segar=0;
return StatefulBuilder(builder:(context,set)=>Scaffold(backgroundColor:const Color(0xFFFFF7FA),
appBar:AppBar(backgroundColor:const Color(0xFFFFF7FA),elevation:0,iconTheme:const IconThemeData(color:Color(0xFF1A1A2E)),title:const Text('Order Top Up',style:TextStyle(color:Color(0xFF1A1A2E),fontWeight:FontWeight.w900))),
body:FutureBuilder(key:ValueKey(segar),future:supa('GET','topup_order?status=eq.menunggu&select=*&order=created_at.desc'),builder:(c,snap){
if(!snap.hasData)return const Center(child:CircularProgressIndicator(color:Color(0xFF9333EA)));
final daftar=snap.data is List?snap.data as List:[];
if(daftar.isEmpty)return const Center(child:Text('Tidak ada order menunggu.'));
return ListView(padding:const EdgeInsets.all(14),children:daftar.map((e)=>Card(color:Colors.white,child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
Text('Rp${formatRupiah(e['nominal'])}  •  QRIS ${e['qris_ke']}',style:const TextStyle(fontSize:19,fontWeight:FontWeight.w900)),
const SizedBox(height:4),
Text('ID ${e['user_id']} • ${formatRupiah(e['diamond'])} Berlian • paket Rp${formatRupiah(e['harga'])}',style:const TextStyle(color:Colors.grey)),
Text('${e['created_at']}'.substring(0,16).replaceAll('T',' '),style:const TextStyle(color:Colors.grey,fontSize:12)),
const SizedBox(height:10),
Row(children:[
Expanded(child:ElevatedButton(style:ElevatedButton.styleFrom(backgroundColor:Colors.green),onPressed:()async{final r=await supa('POST','rpc/setujui_topup',{'p_order_id':e['id']});if(c.mounted)ScaffoldMessenger.of(c).showSnackBar(SnackBar(content:Text('Hasil: $r')));set(()=>segar++);},child:const Text('Setujui',style:TextStyle(color:Colors.white,fontWeight:FontWeight.bold)))),
const SizedBox(width:10),
Expanded(child:ElevatedButton(style:ElevatedButton.styleFrom(backgroundColor:Colors.red),onPressed:()async{final r=await supa('POST','rpc/tolak_topup',{'p_order_id':e['id']});if(c.mounted)ScaffoldMessenger.of(c).showSnackBar(SnackBar(content:Text('Hasil: $r')));set(()=>segar++);},child:const Text('Tolak',style:TextStyle(color:Colors.white,fontWeight:FontWeight.bold)))),
])])))).toList());
})));
}
Widget isiDiamondAdminPage(){final idC=TextEditingController();final jmlC=TextEditingController();bool keR=false;bool proses=false;String pesan='';
return StatefulBuilder(builder:(context,set)=>Scaffold(appBar:AppBar(title:const Text('Isi Diamond')),body:ListView(padding:const EdgeInsets.all(16),children:[
Row(children:[Expanded(child:ChoiceChip(label:const Text('User Biasa'),selected:!keR,onSelected:(_)=>set(()=>keR=false))),const SizedBox(width:10),Expanded(child:ChoiceChip(label:const Text('Agent Reseller'),selected:keR,onSelected:(_)=>set(()=>keR=true)))]),
const SizedBox(height:8),Text(keR?'Masuk ke SALDO STOK reseller (rupiah), akunnya jadi reseller resmi. Deposit reseller baru ketik 300000 atau 2500000.':'Langsung masuk saldo user + notifikasi.'),
const SizedBox(height:16),TextField(controller:idC,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'ID tujuan',border:OutlineInputBorder())),
const SizedBox(height:12),TextField(controller:jmlC,keyboardType:TextInputType.number,decoration:InputDecoration(labelText:keR?'Jumlah saldo stok (Rp)':'Jumlah diamond',border:const OutlineInputBorder())),
const SizedBox(height:16),ElevatedButton(style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFFFF2E7E),padding:const EdgeInsets.symmetric(vertical:16)),onPressed:proses?null:()async{final id=int.tryParse(idC.text.trim());final jml=int.tryParse(jmlC.text.trim());if(id==null||jml==null||jml<=0){set(()=>pesan='ID/jumlah harus angka di atas 0');return;}set((){proses=true;pesan='';});final r=await supa('POST','rpc/admin_isi_diamond',{'p_tujuan':id,'p_jumlah':jml,'p_ke_reseller':keR});if('$r'.startsWith('OK:')){if(context.mounted)showDialog(context:context,barrierDismissible:false,builder:(c)=>AlertDialog(shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(20)),title:const Row(children:[Icon(Icons.check_circle,color:Color(0xFF22B573),size:30),SizedBox(width:10),Text('Transfer Berhasil',style:TextStyle(fontWeight:FontWeight.w900))]),content:Text(keR?'Saldo stok Rp${formatRupiah(jml)} terkirim ke ID $id.':'${formatRupiah(jml)} diamond terkirim ke ID $id.',style:const TextStyle(fontSize:16,height:1.4)),actions:[SizedBox(width:double.infinity,child:ElevatedButton(style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFFFF2E7E),padding:const EdgeInsets.symmetric(vertical:14),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(14))),onPressed:(){Navigator.pop(c);idC.clear();jmlC.clear();set((){proses=false;pesan='';});},child:const Text('Konfirmasi',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:16))))]));}else set((){proses=false;pesan='Gagal: $r';});},child:Text(proses?'Mengisi...':'Isi Sekarang',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold))),
const SizedBox(height:14),Text(pesan,style:const TextStyle(fontWeight:FontWeight.bold)),
])));}
Widget panelResellerPage(){
final idC=TextEditingController();int pilihPaket=0;bool modeCustom=true;final customC=TextEditingController();final paketReseller=[[10000,5000],[20500,10000],[42000,20000],[110000,50000],[230000,100000],[360000,155000],[590000,252000],[1790000,744000],[2990000,1220000],[6100000,2440000],[18400000,7200000],[26000000,10000000]];
int diamondCustom(int n){if(n>=10000000)return n*286~/100;if(n>=7200000)return n*253~/90;if(n>=2440000)return n*11~/4;if(n>=1220000)return n*3289~/1220;if(n>=744000)return n*1969~/744;if(n>=252000)return n*649~/252;if(n>=155000)return n*396~/155;if(n>=100000)return n*253~/100;if(n>=50000)return n*121~/50;if(n>=20000)return n*231~/100;if(n>=10000)return n*451~/200;return n*11~/5;}bool proses=false;String pesan='';Map? tujuan;bool cekTujuan=false;String statusTujuan='';int cekKe=0;
Future<void> cariTujuan(String teks,void Function(void Function()) set)async{
 final id=int.tryParse(teks.trim());final ke=++cekKe;
 if(id==null){set((){tujuan=null;cekTujuan=false;statusTujuan='';});return;}
 set((){cekTujuan=true;statusTujuan='Mencari nama ID $id...';});
 final r=await supa('GET','profil_publik?id=eq.$id&select=id,nama,foto_profil&limit=1');
 if(ke!=cekKe)return;
 if(r is List&&r.isNotEmpty){set((){tujuan=r.first as Map;cekTujuan=false;statusTujuan='';});}
 else{set((){tujuan=null;cekTujuan=false;statusTujuan='ID tidak ditemukan';});}
}
return StatefulBuilder(builder:(context,set)=>Scaffold(
 backgroundColor:const Color(0xFF12071F),
 appBar:AppBar(backgroundColor:const Color(0xFF1E0B33),iconTheme:const IconThemeData(color:Colors.white),title:const Text('Panel Agent Reseller',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w900)),actions:[IconButton(tooltip:'Riwayat Reseller',icon:const Icon(Icons.history,color:Color(0xFFFFC24B)),onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>riwayatResellerPage())))]),
 body:ListView(padding:const EdgeInsets.all(16),children:[
  Container(padding:const EdgeInsets.all(18),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF8E24AA),Color(0xFFFF2E7E)]),borderRadius:BorderRadius.circular(18),border:Border.all(color:const Color(0xFFFFC24B))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('Saldo Stok Reseller',style:TextStyle(color:Colors.white70)),Text('Rp'+formatRupiah(saldoStokResellerKu),style:const TextStyle(color:Colors.white,fontSize:34,fontWeight:FontWeight.w900)),Text('ID kamu $userIdKu',style:const TextStyle(color:Colors.white70))])),
  const SizedBox(height:18),
  const Text('Isi ke User',style:TextStyle(color:Colors.white,fontSize:18,fontWeight:FontWeight.bold)),
  const SizedBox(height:10),
  TextField(controller:idC,onChanged:(v)=>cariTujuan(v,set),keyboardType:TextInputType.number,style:const TextStyle(color:Colors.white),decoration:InputDecoration(labelText:'ID user',labelStyle:const TextStyle(color:Colors.white54),border:const OutlineInputBorder(),suffixIcon:cekTujuan?const Padding(padding:EdgeInsets.all(12),child:SizedBox(width:18,height:18,child:CircularProgressIndicator(strokeWidth:2,color:Color(0xFFFFC24B)))):null)),
  if(tujuan!=null)Padding(padding:const EdgeInsets.only(top:12),child:Container(padding:const EdgeInsets.all(14),decoration:BoxDecoration(color:const Color(0xFF1E0B33),borderRadius:BorderRadius.circular(16),border:Border.all(color:const Color(0xFF22B573))),child:Row(children:[CircleAvatar(radius:24,backgroundColor:Colors.purple,backgroundImage:(tujuan!['foto_profil']??tujuan!['foto']??'').toString().isNotEmpty?NetworkImage((tujuan!['foto_profil']??tujuan!['foto']).toString()):null,child:(tujuan!['foto_profil']??tujuan!['foto']??'').toString().isEmpty?const Icon(Icons.person,color:Colors.white):null),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('${tujuan!['nama']??'Tanpa nama'}',style:const TextStyle(color:Colors.white,fontSize:16,fontWeight:FontWeight.w900)),Text('ID ${tujuan!['id']}',style:const TextStyle(color:Colors.white60))])),const Icon(Icons.check_circle,color:Color(0xFF22B573))]))),
  if(statusTujuan.isNotEmpty)Padding(padding:const EdgeInsets.only(top:10),child:Text(statusTujuan,style:TextStyle(color:statusTujuan=='ID tidak ditemukan'?Colors.redAccent:Colors.white60,fontWeight:FontWeight.bold))),
  const SizedBox(height:12),
  if(modeCustom)TextField(controller:customC,onChanged:(_)=>set((){}),keyboardType:TextInputType.number,style:const TextStyle(color:Colors.white),decoration:InputDecoration(labelText:'Nominal jual (Rp), minimal 5.000 kelipatan 1.000',helperText:'Pembeli dapat ${formatRupiah(diamondCustom(int.tryParse(customC.text.trim())??0))} diamond, saldo stok kepotong Rp${formatRupiah(((int.tryParse(customC.text.trim())??0)*85+99)~/100)}, untung kamu Rp${formatRupiah((int.tryParse(customC.text.trim())??0)*15~/100)}',helperStyle:const TextStyle(color:Color(0xFF7CFFB2)),labelStyle:const TextStyle(color:Colors.white54),border:const OutlineInputBorder())),
  const SizedBox(height:12),Wrap(spacing:8,runSpacing:8,children:[for(final n in [5000,10000,20000,50000,100000])ActionChip(label:Text('Rp'+formatRupiah(n)),backgroundColor:const Color(0xFF1E0B33),labelStyle:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold),onPressed:()=>set(()=>customC.text='$n'))]),const SizedBox(height:16),
  ElevatedButton(style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFFFF2E7E),disabledBackgroundColor:const Color(0xFF3A1459),foregroundColor:Colors.white,disabledForegroundColor:Colors.white54,padding:const EdgeInsets.symmetric(vertical:16)),onPressed:proses||tujuan==null?null:()async{
    final id=int.tryParse(idC.text.trim());final nominal=int.tryParse(customC.text.trim())??0;final jml=modeCustom?diamondCustom(nominal):paketReseller[pilihPaket][0];final hargaStok=modeCustom?(nominal*85+99)~/100:paketReseller[pilihPaket][1]*85~/100;
    if(id==null){set(()=>pesan='ID harus angka');return;}
    if(nominal<5000){set(()=>pesan='Nominal minimal Rp5.000');return;}if(nominal%1000!=0){set(()=>pesan='Nominal harus kelipatan Rp1.000');return;}
    if(id==userIdKu){set(()=>pesan='Tidak bisa isi ke ID sendiri');return;}
    if(saldoStokResellerKu<hargaStok){set(()=>pesan='Saldo stok kurang, butuh Rp'+formatRupiah(hargaStok));return;}
    if(id.toString()!='${tujuan!['id']}'){set(()=>pesan='Nama tujuan belum cocok, cek ID lagi');return;}
    final namaTujuan=(tujuan!['nama']??'').toString();
    set((){proses=true;pesan='';});
    final r=await supa('POST',modeCustom?'rpc/reseller_jual_custom':'rpc/reseller_jual_paket',modeCustom?{'p_tujuan':id,'p_rupiah':nominal}:{'p_tujuan':id,'p_diamond':jml});
    if('$r'.startsWith('OK:'))saldoStokResellerKu=int.tryParse('$r'.split('|').last)??saldoStokResellerKu-hargaStok;stokDiamondKu=saldoStokResellerKu*44~/17;
    if('$r'.startsWith('OK:')){if(context.mounted)showDialog(context:context,barrierDismissible:false,builder:(c)=>AlertDialog(shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(20)),title:const Row(children:[Icon(Icons.check_circle,color:Color(0xFF22B573),size:30),SizedBox(width:10),Text('Transfer Berhasil',style:TextStyle(fontWeight:FontWeight.w900))]),content:Text('${formatRupiah(jml)} diamond terkirim ke $namaTujuan (ID $id).\nSaldo stok kepotong Rp${formatRupiah(hargaStok)}.',style:const TextStyle(fontSize:16,height:1.4)),actions:[SizedBox(width:double.infinity,child:ElevatedButton(style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFFFF2E7E),padding:const EdgeInsets.symmetric(vertical:14),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(14))),onPressed:(){Navigator.pop(c);cekKe++;idC.clear();customC.clear();set((){proses=false;tujuan=null;pesan='';statusTujuan='';pilihPaket=0;modeCustom=true;});},child:const Text('Konfirmasi',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:16))))]));}else set((){proses=false;pesan='Gagal: $r';});
  },child:Text(proses?'Mengisi...':tujuan==null?'Masukkan ID tujuan dulu':'Isi ke User',style:const TextStyle(fontWeight:FontWeight.bold))),
  const SizedBox(height:14),
  Text(pesan,style:const TextStyle(color:Color(0xFFFFC24B),fontWeight:FontWeight.bold)),
 ])));
}
Widget riwayatResellerPage(){
String filter='semua';bool muat=false;List data=[];Map<int,Map> orang={};String pesan='Memuat riwayat...';
return StatefulBuilder(builder:(context,set){
 if(!muat){muat=true;()async{
  final hasil=await Future.wait([supa('GET','reseller_log?dari_id=eq.$userIdKu&order=created_at.desc&limit=100'),supa('GET','reseller_log?ke_id=eq.$userIdKu&order=created_at.desc&limit=100')]);
  var gabung=<String,Map>{};for(final r in hasil){if(r is List)for(final e in r){if(e is Map)gabung['${e['id']}_${e['created_at']}']=e;}}
  if(gabung.isNotEmpty||hasil.any((r)=>r is List)){
   data=gabung.values.toList()..sort((a,b)=>'${b['created_at']}'.compareTo('${a['created_at']}'));final ids=<int>{};
   for(final e in data){if(e is Map){final a=int.tryParse('${e['dari_id']}');final b=int.tryParse('${e['ke_id']}');if(a!=null)ids.add(a);if(b!=null)ids.add(b);}}
   if(ids.isNotEmpty){final q=await supa('GET','saldo?id=in.(${ids.join(",")})&select=id,nama,foto_profil');if(q is List){for(final e in q){if(e is Map){final id=int.tryParse('${e['id']}');if(id!=null)orang[id]=e;}}}}
   if(context.mounted)set(()=>pesan=data.isEmpty?'Belum ada riwayat':'');
  }else if(context.mounted){final gagal=hasil.firstWhere((r)=>r is! List,orElse:()=>null);set(()=>pesan='Gagal memuat riwayat: ${gagal is Map?(gagal['message']??gagal):gagal}');}
 }();}
 final tampil=data.where((e){
  if(e is! Map)return false;
  final masuk='${e['ke_id']}'=='$userIdKu'&&!('${e['dari_id']}'=='$userIdKu'&&'${e['jenis']}'=='reseller_ke_user');
  if(filter=='masuk')return masuk;
  if(filter=='keluar')return !masuk;
  return true;
 }).toList();
 int totalMasukR=0,totalKeluarR=0;
 for(final e in data){if(e is Map){final j=int.tryParse('${e['jumlah']}')??0;final masuk='${e['ke_id']}'=='$userIdKu'&&!('${e['dari_id']}'=='$userIdKu'&&'${e['jenis']}'=='reseller_ke_user');if(masuk)totalMasukR+=j;else if('${e['dari_id']}'=='$userIdKu')totalKeluarR+=j;}}
 return Scaffold(
  backgroundColor:const Color(0xFF12071F),
  appBar:AppBar(backgroundColor:const Color(0xFF1E0B33),iconTheme:const IconThemeData(color:Colors.white),title:const Text('Riwayat Reseller',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w900))),
  body:Column(children:[
   Container(margin:const EdgeInsets.fromLTRB(16,14,16,0),padding:const EdgeInsets.all(14),decoration:BoxDecoration(color:const Color(0xFF1E0B33),borderRadius:BorderRadius.circular(16),border:Border.all(color:const Color(0xFFFFC24B))),child:Row(children:[
    Expanded(child:Column(children:[const Text('Stok Masuk',style:TextStyle(color:Colors.white54,fontSize:11)),Text('+${formatRupiah(totalMasukR)}',style:const TextStyle(color:Color(0xFF22B573),fontSize:16,fontWeight:FontWeight.w900))])),
    Expanded(child:Column(children:[const Text('Keluar ke User',style:TextStyle(color:Colors.white54,fontSize:11)),Text('-${formatRupiah(totalKeluarR)}',style:const TextStyle(color:Color(0xFFFF2E7E),fontSize:16,fontWeight:FontWeight.w900))])),
    Expanded(child:Column(children:[const Text('Saldo Stok',style:TextStyle(color:Colors.white54,fontSize:11)),Text('Rp'+formatRupiah(saldoStokResellerKu),style:const TextStyle(color:Colors.white,fontSize:16,fontWeight:FontWeight.w900))])),
   ])),
   Padding(padding:const EdgeInsets.fromLTRB(16,14,16,8),child:Row(children:[
    for(final f in [['semua','Semua'],['masuk','Masuk'],['keluar','Keluar']])
     Padding(padding:const EdgeInsets.only(right:8),child:ChoiceChip(label:Text(f[1]),selected:filter==f[0],onSelected:(_)=>set(()=>filter=f[0]),selectedColor:const Color(0xFFFF2E7E),backgroundColor:const Color(0xFF1E0B33),labelStyle:TextStyle(color:filter==f[0]?Colors.white:Colors.white70,fontWeight:FontWeight.bold),side:BorderSide.none)),
   ])),
   Expanded(child:tampil.isEmpty?Center(child:Padding(padding:const EdgeInsets.all(24),child:Text(pesan.isNotEmpty?pesan:'Tidak ada data di pilihan ini',textAlign:TextAlign.center,style:const TextStyle(color:Colors.white60,fontWeight:FontWeight.bold)))):ListView.builder(
    padding:const EdgeInsets.fromLTRB(16,6,16,20),itemCount:tampil.length,
    itemBuilder:(_,i){
     final e=tampil[i] as Map;
     final masuk='${e['ke_id']}'=='$userIdKu'&&!('${e['dari_id']}'=='$userIdKu'&&'${e['jenis']}'=='reseller_ke_user');
     final lawanId=int.tryParse('${masuk?e['dari_id']:e['ke_id']}')??0;
     final o=orang[lawanId];
     final nama=(o?['nama']??'ID $lawanId').toString();
     final foto=(o?['foto_profil']??o?['foto']??'').toString();
     final jumlah=int.tryParse('${e['jumlah']}')??0;
     final waktu=DateTime.tryParse('${e['created_at']}')?.toLocal();
     String dua(int n)=>n.toString().padLeft(2,'0');
     final tgl=waktu==null?'':'${dua(waktu.day)}/${dua(waktu.month)}/${waktu.year} ${dua(waktu.hour)}.${dua(waktu.minute)} WIB';
     return Container(margin:const EdgeInsets.only(bottom:10),padding:const EdgeInsets.all(14),decoration:BoxDecoration(color:const Color(0xFF1E0B33),borderRadius:BorderRadius.circular(16),border:Border.all(color:masuk?const Color(0xFF22B573):const Color(0xFFFF2E7E))),child:Row(children:[
      CircleAvatar(radius:23,backgroundColor:Colors.purple,backgroundImage:foto.isNotEmpty?NetworkImage(foto):null,child:foto.isEmpty?const Icon(Icons.person,color:Colors.white):null),
      const SizedBox(width:12),
      Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
       Text(masuk?'Stok masuk dari $nama':'Isi ke $nama',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900)),
       Text('ID $lawanId • $tgl',style:const TextStyle(color:Colors.white54,fontSize:12)),
      ])),
      Text('${masuk?'+':'-'}${formatRupiah(jumlah)}',style:TextStyle(color:masuk?const Color(0xFF22B573):const Color(0xFFFF2E7E),fontSize:16,fontWeight:FontWeight.w900)),
     ]));
    },
   )),
  ]),
 );
});
}

Widget halamanKirimPengumuman(){
 final judulC=TextEditingController();final isiC=TextEditingController();final idC=TextEditingController();bool proses=false;String pesan='';
 return StatefulBuilder(builder:(context,set)=>Scaffold(backgroundColor:const Color(0xFFFFF7FA),appBar:AppBar(backgroundColor:const Color(0xFFFFF7FA),elevation:0,iconTheme:const IconThemeData(color:Color(0xFF1A1A2E)),title:const Text('Kirim Pengumuman',style:TextStyle(color:Color(0xFF1A1A2E),fontWeight:FontWeight.w900))),
 body:ListView(padding:const EdgeInsets.all(16),children:[
  const Text('Pengumuman masuk ke kotak Notifikasi Sistem di halaman Pesan. ID tujuan dikosongkan artinya kirim ke semua akun.',style:TextStyle(color:Colors.black54,height:1.4)),
  const SizedBox(height:16),
  TextField(controller:judulC,decoration:InputDecoration(labelText:'Judul',filled:true,fillColor:Colors.white,border:OutlineInputBorder(borderRadius:BorderRadius.circular(14)))),
  const SizedBox(height:12),
  TextField(controller:isiC,maxLines:5,decoration:InputDecoration(labelText:'Isi pengumuman',filled:true,fillColor:Colors.white,border:OutlineInputBorder(borderRadius:BorderRadius.circular(14)))),
  const SizedBox(height:12),
  TextField(controller:idC,keyboardType:TextInputType.number,decoration:InputDecoration(labelText:'ID tujuan (kosong = semua akun)',filled:true,fillColor:Colors.white,border:OutlineInputBorder(borderRadius:BorderRadius.circular(14)))),
  const SizedBox(height:16),
  ElevatedButton(style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFF7B1FA2),padding:const EdgeInsets.symmetric(vertical:16),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(14))),onPressed:proses?null:()async{
   final judul=judulC.text.trim();final isi=isiC.text.trim();final id=int.tryParse(idC.text.trim());
   if(judul.isEmpty||isi.isEmpty){set(()=>pesan='Judul dan isi wajib diisi');return;}
   if(idC.text.trim().isNotEmpty&&id==null){set(()=>pesan='ID tujuan harus angka');return;}
   set((){proses=true;pesan='';});
   await supa('POST','rpc/admin_kirim_pengumuman',{'p_judul':judul,'p_isi':isi,'p_user':id});
   set((){proses=false;pesan=id==null?'Pengumuman terkirim ke semua akun':'Pengumuman terkirim ke ID $id';});
  },child:Text(proses?'Mengirim...':'Kirim Pengumuman',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold,fontSize:16))),
  const SizedBox(height:14),
  Text(pesan,style:const TextStyle(fontWeight:FontWeight.bold,color:Color(0xFF7B1FA2))),
 ])));
}

Widget rtpGamePage(){
  bool muat=false;double tiger=36,jungle=32,ocean=36;
  bool tigerOn=true,jungleOn=true,oceanOn=true;
  String pesan='';bool sibuk=false;
  return StatefulBuilder(builder:(context,set){
    if(!muat){muat=true;supa('GET','game_panel?id=eq.1&select=peluang_tiger,peluang_jungle,peluang_ocean,tiger_on,jungle_on,ocean_on').then((r){
      if(r is List&&r.isNotEmpty&&context.mounted)set((){
        final d=r[0];
        tiger=(d['peluang_tiger'] as num).toDouble();
        jungle=(d['peluang_jungle'] as num).toDouble();
        ocean=(d['peluang_ocean'] as num).toDouble();
        tigerOn=d['tiger_on']==true;jungleOn=d['jungle_on']==true;oceanOn=d['ocean_on']==true;
      });
    });}
    Widget baris(String nama,IconData ikon,Color warna,double nilai,void Function(double) ubah,bool nyala,void Function(bool) ubahNyala)=>
      Card(color:Colors.white,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16)),
        child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Row(children:[Icon(ikon,color:warna,size:28),const SizedBox(width:10),
            Expanded(child:Text(nama,style:const TextStyle(fontWeight:FontWeight.w900,fontSize:17))),
            Switch(value:nyala,onChanged:(v)=>set(()=>ubahNyala(v)))]),
          Text('RTP sekitar ${(nilai*2.64).round()}%  -  Peluang menang ${nilai.round()}%',
            style:TextStyle(color:warna,fontWeight:FontWeight.w900,fontSize:15)),
          Row(children:[
            IconButton(onPressed:()=>set(()=>ubah((nilai-1).clamp(0,60).toDouble())),
              icon:const Icon(Icons.remove_circle,color:Color(0xFFFF2E7E))),
            Expanded(child:Slider(value:nilai,min:0,max:60,divisions:60,activeColor:warna,
              onChanged:(v)=>set(()=>ubah(v)))),
            IconButton(onPressed:()=>set(()=>ubah((nilai+1).clamp(0,60).toDouble())),
              icon:const Icon(Icons.add_circle,color:Color(0xFF16A34A))),
          ]),
          const Text('Naik 1% peluang = RTP naik sekitar 2,6%',style:TextStyle(color:Colors.grey,fontSize:12)),
        ])));
    return Scaffold(backgroundColor:const Color(0xFFFFF7FA),
      appBar:AppBar(backgroundColor:const Color(0xFFFFF7FA),elevation:0,
        iconTheme:const IconThemeData(color:Color(0xFF1A1A2E)),
        title:const Text('RTP Game',style:TextStyle(color:Color(0xFF1A1A2E),fontWeight:FontWeight.w900))),
      body:ListView(padding:const EdgeInsets.all(16),children:[
        const Text('Atur RTP tiap game sendiri-sendiri. Pencet Simpan, spin berikutnya langsung pakai angka baru.',
          style:TextStyle(color:Colors.grey)),
        const SizedBox(height:14),
        baris('Tiger',Icons.pets,const Color(0xFFFF7A00),tiger,(v)=>tiger=v,tigerOn,(v)=>tigerOn=v),
        baris('Jungle',Icons.forest,const Color(0xFF16A34A),jungle,(v)=>jungle=v,jungleOn,(v)=>jungleOn=v),
        baris('Ocean',Icons.waves,const Color(0xFF0284C7),ocean,(v)=>ocean=v,oceanOn,(v)=>oceanOn=v),
        const SizedBox(height:14),
        ElevatedButton(
          style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFFFF2E7E),padding:const EdgeInsets.symmetric(vertical:14)),
          onPressed:sibuk?null:()async{
            set((){sibuk=true;pesan='';});
            final r=await supa('POST','rpc/ubah_rtp_game',{
              'p_tiger':tiger.round(),'p_jungle':jungle.round(),'p_ocean':ocean.round(),
              'p_tiger_on':tigerOn,'p_jungle_on':jungleOn,'p_ocean_on':oceanOn});
            if(context.mounted){set((){
              sibuk=false;
              pesan=r is Map?'Gagal: ${r['message']??r}':'Tersimpan. Tiger ${tiger.round()}%, Jungle ${jungle.round()}%, Ocean ${ocean.round()}%';
            });ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(pesan),duration:const Duration(seconds:4)));}
          },
          child:Text(sibuk?'Menyimpan...':'Simpan RTP',
            style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:16))),
        if(pesan.isNotEmpty)Padding(padding:const EdgeInsets.only(top:14),
          child:Text(pesan,style:const TextStyle(fontWeight:FontWeight.bold,fontSize:15))),
      ]));
  });
}

Widget panelAdminPage() => Scaffold(
  backgroundColor: const Color(0xFFFFF7FA),
  appBar: AppBar(
    backgroundColor: const Color(0xFFFFF7FA),
    elevation: 0,
    iconTheme: const IconThemeData(color: Color(0xFF1A1A2E)),
    title: const Text('Panel Admin',
        style: TextStyle(color: Color(0xFF1A1A2E), fontWeight: FontWeight.w900)),
  ),
  body: Builder(builder: (context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      Card(color:Colors.white,child:ListTile(textColor:const Color(0xFF1A1A2E),iconColor:const Color(0xFF1A1A2E),leading:const Icon(Icons.casino,color:Color(0xFFFF2E7E)),title:const Text('RTP Game'),subtitle:const Text('Naik turunkan RTP Tiger, Jungle, Ocean'),trailing:const Icon(Icons.chevron_right),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>rtpGamePage())))),
      Card(color: Colors.white, child: ListTile(textColor:const Color(0xFF1A1A2E),iconColor:const Color(0xFF1A1A2E),
        leading: const Icon(Icons.verified, color: Color(0xFF9333EA)),
        title: const Text('Persetujuan Agency'),
        subtitle: const Text('Setujui atau tolak pendaftar agency'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => persetujuanAgencyPage())),
      )),
Card(color:Colors.white,child:ListTile(textColor:const Color(0xFF1A1A2E),iconColor:const Color(0xFF1A1A2E),leading:logoBerlian(28),title:const Text('Isi Diamond'),subtitle:const Text('Pilih User Biasa atau Agent Reseller'),trailing:const Icon(Icons.chevron_right),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>isiDiamondAdminPage())))),
      Card(color: Colors.white, child: ListTile(textColor:const Color(0xFF1A1A2E),iconColor:const Color(0xFF1A1A2E),
        leading: const Icon(Icons.qr_code_2, color: Color(0xFFFF2E7E)),
        title: const Text('Order Top Up'),
        subtitle: const Text('Cocokkan mutasi QRIS, setujui diamond masuk'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => orderTopUpPage())),
      )),
      Card(color: Colors.white, child: ListTile(textColor:const Color(0xFF1A1A2E),iconColor:const Color(0xFF1A1A2E),
        leading: const Icon(Icons.verified_user, color: Color(0xFF16A34A)),
        title: const Text('Persetujuan Host'),
        subtitle: const Text('Periksa selfie pendaftar host'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => persetujuanHostPage())),
      )),
    Card(color:Colors.white,child:ListTile(textColor:const Color(0xFF1A1A2E),iconColor:const Color(0xFF1A1A2E),leading:const Icon(Icons.campaign,color:Color(0xFF7B1FA2)),title:const Text('Kirim Pengumuman'),subtitle:const Text('Masuk ke Notifikasi Sistem semua akun atau ID tertentu'),trailing:const Icon(Icons.chevron_right),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>halamanKirimPengumuman())))),
Card(color:Colors.white,child:ListTile(textColor:const Color(0xFF1A1A2E),iconColor:const Color(0xFF1A1A2E),leading:const Icon(Icons.emoji_events,color:Color(0xFFFFB300)),title:const Text('Set Jackpot'),subtitle:const Text('Kasih jackpot ke ID user tertentu'),trailing:const Icon(Icons.chevron_right),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>setJackpotPage())))),
      Card(color:Colors.white,child:ListTile(textColor:const Color(0xFF1A1A2E),iconColor:const Color(0xFF1A1A2E),leading:const Icon(Icons.support_agent,color:Color(0xFF16A34A)),title:const Text('Tiket Bantuan'),subtitle:FutureBuilder<dynamic>(future:supa('GET','tiket_bantuan?dibaca_admin=eq.false&select=id'),builder:(c,snap){final n=snap.data is List?(snap.data as List).length:0;return Text(n>0?'$n tiket belum dibaca':'Balas pertanyaan dan keluhan user');}),trailing:const Icon(Icons.chevron_right),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>daftarTiketBantuanPage(admin:true))))),
],
  )),
);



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

Widget editAgencyAdminPage(Map e){
  final nama=TextEditingController(text:'${e['nama']??''}');
  final idTarget=(e['user_id'] as num).toInt();
  String? logoLokal;String? logoUrl=e['logo'] as String?;String? profilUrl;bool proses=false;
  return StatefulBuilder(builder:(context,set)=>Scaffold(backgroundColor:const Color(0xFFFFF7FA),
  appBar:AppBar(backgroundColor:const Color(0xFFFFF7FA),elevation:0,iconTheme:const IconThemeData(color:Color(0xFF1A1A2E)),title:Text('Edit Agency ID $idTarget',style:const TextStyle(color:Color(0xFF1A1A2E),fontWeight:FontWeight.w900))),
  body:ListView(padding:const EdgeInsets.all(20),children:[
    Center(child:InkWell(onTap:()async{
      final x=await ImagePicker().pickImage(source:ImageSource.gallery,imageQuality:85,maxWidth:720);
      if(x==null)return;
      set(()=>logoLokal=x.path);
      final url=await unggahFotoServer(x.path,'logo',idTarget);
      final url2=await unggahFotoServer(x.path,'profil',idTarget);
      if(!context.mounted)return;
      set((){if(url!=null)logoUrl=url;profilUrl=url2;});
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(url!=null&&url2!=null?'Logo + foto profil tersimpan di server':'Upload gambar gagal, coba lagi')));
    },child:Container(width:150,height:150,decoration:BoxDecoration(shape:BoxShape.circle,color:Colors.white,border:Border.all(color:const Color(0xFFFF5C8A),width:3),image:logoLokal!=null?DecorationImage(image:FileImage(File(logoLokal!)),fit:BoxFit.cover):logoUrl!=null?DecorationImage(image:NetworkImage(logoUrl!),fit:BoxFit.cover):null),child:logoLokal==null&&logoUrl==null?const Icon(Icons.image,size:48,color:Colors.grey):null))),
    const SizedBox(height:12),
    const Text('Ketuk gambar buat ganti logo agency + foto profil sekaligus',textAlign:TextAlign.center,style:TextStyle(color:Colors.grey)),
    const SizedBox(height:24),
    TextField(controller:nama,decoration:const InputDecoration(labelText:'Nama agency',border:OutlineInputBorder())),
    const SizedBox(height:24),
    ElevatedButton(style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFF9333EA),padding:const EdgeInsets.symmetric(vertical:16),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16))),onPressed:proses?null:()async{
      if(nama.text.trim().length<3){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Nama agency minimal 3 huruf')));return;}
      set(()=>proses=true);final hasilSimpan=await supa('PATCH','agency?id=eq.${e['id']}',{'nama':nama.text.trim(),'logo':logoUrl});if(hasilSimpan is! List||hasilSimpan.isEmpty){if(!context.mounted)return;set(()=>proses=false);ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Gagal simpan nama: $hasilSimpan')));return;}
      if(profilUrl!=null)await supa('PATCH','profil_publik?id=eq.$idTarget',{'foto_profil':profilUrl});
      if(!context.mounted)return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Agency tersimpan')));
      Navigator.pop(context);
    },child:Text(proses?'Menyimpan...':'Simpan',style:const TextStyle(color:Colors.white,fontSize:17,fontWeight:FontWeight.bold))),
  ])));
}
Widget persetujuanAgencyPage(){
  int segar=0;
  return StatefulBuilder(builder:(context,set)=>Scaffold(backgroundColor:const Color(0xFFFFF7FA),
  appBar:AppBar(backgroundColor:const Color(0xFFFFF7FA),elevation:0,iconTheme:const IconThemeData(color:Color(0xFF1A1A2E)),title:const Text('Persetujuan Agency',style:TextStyle(color:Color(0xFF1A1A2E),fontWeight:FontWeight.w900))),
  body:FutureBuilder(key:ValueKey(segar),future:supa('GET','agency?select=*&order=created_at.desc'),builder:(c,snap){
    if(!snap.hasData)return const Center(child:CircularProgressIndicator(color:Color(0xFF9333EA)));
    final daftar=snap.data is List?snap.data as List:[];
    if(daftar.isEmpty)return const Center(child:Text('Belum ada yang daftar agency'));
    return ListView(padding:const EdgeInsets.all(14),children:daftar.map((e){
      final status='${e['status']}';
      return Card(color:Colors.white,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16)),child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Row(children:[
          CircleAvatar(radius:26,backgroundColor:const Color(0xFFFFE3EE),backgroundImage:(e['logo'] as String?)!=null?NetworkImage(e['logo']):null,child:(e['logo'] as String?)==null?const Text('🦊'):null),
          const SizedBox(width:12),
          Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text('${e['nama']}',style:const TextStyle(color:Color(0xFF1A1A2E),fontWeight:FontWeight.w900,fontSize:16)),
            Text('ID ${e['user_id']} • WA ${e['whatsapp']}',style:const TextStyle(color:Colors.grey,fontSize:12)),
          ])),
          Container(padding:const EdgeInsets.symmetric(horizontal:10,vertical:4),decoration:BoxDecoration(color:status=='aktif'?const Color(0xFFD9F7E3):status=='menunggu'?const Color(0xFFFFF0D6):const Color(0xFFFFE0E0),borderRadius:BorderRadius.circular(12)),child:Text(status,style:TextStyle(fontWeight:FontWeight.bold,color:status=='aktif'?Colors.green:status=='menunggu'?Colors.orange:Colors.red))),
        ]),
        if(status=='menunggu')Padding(padding:const EdgeInsets.only(top:14),child:Row(children:[
          Expanded(child:ElevatedButton(style:ElevatedButton.styleFrom(backgroundColor:Colors.green),onPressed:()async{await supa('PATCH','agency?id=eq.${e['id']}',{'status':'aktif'});set(()=>segar++);},child:const Text('✅ Setujui',style:TextStyle(color:Colors.white,fontWeight:FontWeight.bold)))),
          const SizedBox(width:10),
          Expanded(child:ElevatedButton(style:ElevatedButton.styleFrom(backgroundColor:Colors.red),onPressed:()async{await supa('PATCH','agency?id=eq.${e['id']}',{'status':'ditolak'});set(()=>segar++);},child:const Text('❌ Tolak',style:TextStyle(color:Colors.white,fontWeight:FontWeight.bold)))),
        ])),
        if(status!='menunggu')Padding(padding:const EdgeInsets.only(top:10),child:TextButton(onPressed:()async{await supa('PATCH','agency?id=eq.${e['id']}',{'status':status=='aktif'?'ditolak':'aktif'});set(()=>segar++);},child:Text(status=='aktif'?'Cabut agency ini':'Aktifkan lagi'))),
        Padding(padding:const EdgeInsets.only(top:6),child:SizedBox(width:double.infinity,child:ElevatedButton(style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFF9333EA),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(12))),onPressed:()async{await Navigator.push(context,MaterialPageRoute(builder:(_)=>editAgencyAdminPage(e)));set(()=>segar++);},child:const Text('Edit Nama & Logo',style:TextStyle(color:Colors.white,fontWeight:FontWeight.bold))))),
      ])));
    }).toList());
  })));
}

Widget persetujuanHostPage() {
  int segar = 0;

  Future<String?> urlFoto(String? path) async {
    if (path == null || path.isEmpty) return null;
    try {
      return await Supabase.instance.client.storage
          .from('verifikasi-wajah').createSignedUrl(path, 3600);
    } catch (e) {
      debugPrint('Gagal membuka foto: $e');
      return null;
    }
  }

  Widget foto(String judul, String? path) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(judul, style: const TextStyle(fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      if (path == null || path.isEmpty)
        const Text('Foto belum tersedia')
      else
        FutureBuilder<String?>(
          future: urlFoto(path),
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const SizedBox(height: 100,
                child: Center(child: CircularProgressIndicator()));
            }
            if (snap.data == null) return const Text('Foto gagal dibuka');
            return ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: gambarNet(snap.data!, height: 190,
                width: double.infinity, fit: BoxFit.contain,
                errorBuilder: (_, __, ___) =>
                  const Text('Gagal memuat foto')),
            );
          },
        ),
    ]);
  }

  return StatefulBuilder(builder: (context, set) => Scaffold(
    backgroundColor: const Color(0xFFFFF7FA),
    appBar: AppBar(
      backgroundColor: const Color(0xFFFFF7FA),
      elevation: 0,
      iconTheme: const IconThemeData(color: Color(0xFF1A1A2E)),
      title: const Text('Persetujuan Host',
        style: TextStyle(color: Color(0xFF1A1A2E),
          fontWeight: FontWeight.w900)),
    ),
    body: FutureBuilder(
      key: ValueKey(segar),
      future: supa('GET',
        'verifikasi_host?select=id,user_id,status,nama,wa,foto_path&status=eq.menunggu&order=created_at.desc'),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.data == null) {
          return const Center(child: Text('Gagal memuat pengajuan host'));
        }
        final daftar = snap.data is List ? snap.data as List : [];
        if (daftar.isEmpty) {
          return const Center(child: Text('Belum ada pengajuan host'));
        }
        return ListView(
          padding: const EdgeInsets.all(14),
          children: daftar.map<Widget>((e) {
            final userId = e['user_id'];
            return Card(
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${e['nama'] ?? '-'}',
                      style: const TextStyle(fontSize: 18,
                        fontWeight: FontWeight.w900)),
                    Text('ID User: $userId'),
                    Text('WhatsApp: ${e['wa'] ?? '-'}'),
                    const SizedBox(height: 14),
                    foto('Foto selfie', e['foto_path'] as String?),
                    const SizedBox(height: 14),
                    
                    const SizedBox(height: 16),
                    Row(children: [
                      Expanded(child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white),
                        onPressed: () async {
                          final r = await supa('POST',
                            'rpc/proses_verifikasi_host', {
                              'p_user_id': userId,
                              'p_status': 'disetujui',
                              'p_alasan': null,
                            });
                          if (!context.mounted) return;
                          if (r == true) {
                            set(() => segar++);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Host disetujui')));
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Gagal menyetujui host')));
                          }
                        },
                        child: const Text('Setujui'))),
                      const SizedBox(width: 10),
                      Expanded(child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white),
                        onPressed: () async {
                          final alasan = await showDialog<String>(
                            context: context,
                            builder: (d) {
                              final c = TextEditingController();
                              return AlertDialog(
                                title: const Text('Alasan penolakan'),
                                content: TextField(controller: c,
                                  maxLines: 3,
                                  decoration: const InputDecoration(
                                    hintText: 'Masukkan alasan penolakan')),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(d),
                                    child: const Text('Batal')),
                                  TextButton(
                                    onPressed: () => Navigator.pop(d,
                                      c.text.trim().isEmpty
                                        ? 'Dokumen perlu diperiksa kembali'
                                        : c.text.trim()),
                                    child: const Text('Tolak')),
                                ],
                              );
                            });
                          if (alasan == null) return;
                          final r = await supa('POST',
                            'rpc/proses_verifikasi_host', {
                              'p_user_id': userId,
                              'p_status': 'ditolak',
                              'p_alasan': alasan,
                            });
                          if (!context.mounted) return;
                          if (r == true) {
                            set(() => segar++);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Pengajuan ditolak')));
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Gagal menolak pengajuan')));
                          }
                        },
                        child: const Text('Tolak'))),
                    ]),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    ),
  ));
}

Widget daftarAgencyPage(){
  if(!sayaHost){
    final menunggu=statusHostKu=='menunggu';
    return Scaffold(backgroundColor:const Color(0xFFFFF7FA),appBar:AppBar(backgroundColor:const Color(0xFFFFF7FA),elevation:0,iconTheme:const IconThemeData(color:Color(0xFF1A1A2E)),title:const Text('My Agent',style:TextStyle(color:Color(0xFF1A1A2E),fontWeight:FontWeight.w900))),body:Padding(padding:const EdgeInsets.all(20),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      const SizedBox(height:40),
      const Icon(Icons.verified_user,color:Color(0xFF9333EA),size:72),
      const SizedBox(height:16),
      const Text('Wajib Verifikasi Wajah Dulu',textAlign:TextAlign.center,style:TextStyle(fontSize:20,fontWeight:FontWeight.w900)),
      const SizedBox(height:10),
      Text(menunggu?'Verifikasi wajah kamu lagi menunggu persetujuan admin. Daftar agency baru bisa dibuka setelah disetujui, sama seperti mulai live.':'Daftar agency hanya bisa dibuka setelah verifikasi wajah kamu disetujui admin, sama seperti mulai live.',textAlign:TextAlign.center,style:const TextStyle(color:Colors.grey,height:1.4)),
      const SizedBox(height:24),
      SizedBox(height:54,child:ElevatedButton(style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFF9333EA),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16))),onPressed:()async{await Navigator.push(context,MaterialPageRoute(builder:(_)=>VerifikasiIdentitasPage()));await muatId();if(!context.mounted)return;if(sayaHost){Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>daftarAgencyPage()));}else{ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(statusHostKu=='menunggu'?'Verifikasi masih menunggu persetujuan admin':'Verifikasi wajah belum disetujui')));}},child:Text(menunggu?'Lihat Status Verifikasi':'Verifikasi Wajah Dulu',style:const TextStyle(color:Colors.white,fontSize:17,fontWeight:FontWeight.bold)))),
      const SizedBox(height:10),
      TextButton(onPressed:()async{await muatId();if(!context.mounted)return;if(sayaHost){Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>daftarAgencyPage()));}else{ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(statusHostKu=='menunggu'?'Verifikasi masih menunggu persetujuan admin':'Verifikasi wajah belum disetujui')));}},child:const Text('Sudah Disetujui? Cek Lagi')),
    ])));
  }
  final nama=TextEditingController();final wa=TextEditingController();
  String? logoLokal;String? logoUrl;bool proses=false;
  return StatefulBuilder(builder:(context,set)=>Scaffold(backgroundColor:const Color(0xFFFFF7FA),
  appBar:AppBar(backgroundColor:const Color(0xFFFFF7FA),elevation:0,iconTheme:const IconThemeData(color:Color(0xFF1A1A2E)),title:const Text('My Agent',style:TextStyle(color:Color(0xFF1A1A2E),fontWeight:FontWeight.w900))),
  body:ListView(padding:const EdgeInsets.all(20),children:[
    const Text('🤝 Daftar Jadi Agency',style:TextStyle(fontSize:17,fontWeight:FontWeight.w900)),
    const SizedBox(height:8),
    const Text('Rekrut host, bantu mereka live, dapat komisi 4% sampai 12% dari poin host kamu, tergantung total poin host 7 hari terakhir.',style:TextStyle(color:Colors.grey)),
    const SizedBox(height:28),
    Center(child:InkWell(onTap:()async{
      final x=await ImagePicker().pickImage(source:ImageSource.gallery,imageQuality:80,maxWidth:512);
      if(x!=null){set(()=>logoLokal=x.path);final url=await unggahFotoServer(x.path,'logo');set(()=>logoUrl=url);
        if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(url!=null?'Logo tersimpan di server':'Logo gagal naik ke server')));}
    },child:Container(width:120,height:120,decoration:BoxDecoration(shape:BoxShape.circle,color:Colors.white,border:Border.all(color:const Color(0xFFFF5C8A),width:3),image:logoLokal==null?null:DecorationImage(image:FileImage(File(logoLokal!)),fit:BoxFit.cover)),child:logoLokal==null?const Column(mainAxisAlignment:MainAxisAlignment.center,children:[Icon(Icons.add_photo_alternate,color:Color(0xFFFF2E7E),size:36),Text('Logo Agency',style:TextStyle(fontSize:12,fontWeight:FontWeight.bold))]):null))),
    const SizedBox(height:24),
    TextField(controller:nama,decoration:InputDecoration(labelText:'Nama Agency',hintText:'Contoh: KitsuneTopUp',filled:true,fillColor:Colors.white,border:OutlineInputBorder(borderRadius:BorderRadius.circular(16)))),
    const SizedBox(height:16),
    TextField(controller:wa,keyboardType:TextInputType.phone,decoration:InputDecoration(labelText:'Nomor WhatsApp',hintText:'08xxxxxxxxxx',filled:true,fillColor:Colors.white,border:OutlineInputBorder(borderRadius:BorderRadius.circular(16)))),
    const SizedBox(height:28),
    SizedBox(height:54,child:ElevatedButton(style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFF9333EA),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16))),onPressed:proses?null:()async{
      final nomor=wa.text.replaceAll(RegExp(r'[^0-9]'),'');
      String? salah;
      if(logoUrl==null)salah='Pilih logo agency dulu, tunggu sampai tersimpan di server.';
      else if(nama.text.trim().length<3)salah='Nama agency minimal 3 huruf.';
      else if(nomor.length<9||nomor.length>15)salah='Nomor WhatsApp tidak valid.';
      if(salah!=null){ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(salah)));return;}
      final authId=Supabase.instance.client.auth.currentUser?.id;
      if(!sayaAdmin){final verifikasi=await supa('GET','verifikasi_host?auth_id=eq.$authId&status=eq.disetujui&select=id');if(verifikasi is! List||verifikasi.isEmpty){if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Wajib verifikasi wajah disetujui dulu sebelum daftar agency')));return;}}
      set(()=>proses=true);
      final r=await supa('POST','agency',{'user_id':userIdKu,'nama':nama.text.trim(),'whatsapp':nomor,'logo':logoUrl,'status':'menunggu','komisi':4});
      if(r is List&&r.isNotEmpty){agencyKu=r[0];
        if(context.mounted)Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>statusAgencyPage()));
      }else{set(()=>proses=false);
        if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Gagal daftar, cek tabel agency di server')));}
    },child:Text(proses?'Mendaftar...':'Daftar Jadi Agency',style:const TextStyle(color:Colors.white,fontSize:17,fontWeight:FontWeight.bold)))),
  ])));
}
Widget kelolaAgenPage(){
  final a=agencyKu!;
  Widget menu(IconData i,String t,[String sub=''])=>ListTile(leading:Icon(i,color:const Color(0xFF555770)),title:Text(t,style:const TextStyle(color:Color(0xFF1A1A2E),fontWeight:FontWeight.w600)),subtitle:sub.isEmpty?null:Text(sub,style:const TextStyle(color:Colors.grey,fontSize:12)),trailing:const Icon(Icons.chevron_right,color:Colors.grey),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>t=='Gabung Agency'?gabungAgencyPage():subAgencyPage(t))));
  return Scaffold(backgroundColor:Colors.white,
  appBar:AppBar(backgroundColor:Colors.white,elevation:0,iconTheme:const IconThemeData(color:Color(0xFF1A1A2E)),title:const Text('My Agent',style:TextStyle(color:Color(0xFF1A1A2E),fontWeight:FontWeight.w900)),actions:[const Padding(padding:EdgeInsets.only(right:14),child:Center(child:Text('🏆\nAgen',textAlign:TextAlign.center,style:TextStyle(fontSize:11,fontWeight:FontWeight.bold))))]),
  body:ListView(padding:const EdgeInsets.all(14),children:[
    Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(borderRadius:BorderRadius.circular(18),gradient:const LinearGradient(colors:[Color(0xFFB388FF),Color(0xFF7B2FF7),Color(0xFF5E17EB)])),
    child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(children:[
        CircleAvatar(radius:30,backgroundColor:Colors.white,backgroundImage:(a['logo'] as String?)!=null?NetworkImage(a['logo']):null,child:(a['logo'] as String?)==null?LogoRubah(ukuran:44):null),
        const SizedBox(width:12),
        Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text('${a['nama']}',style:const TextStyle(color:Colors.white,fontSize:19,fontWeight:FontWeight.w900)),
          Text('Komisi ${a['tier_persen']??a['komisi']??4}%',style:const TextStyle(color:Colors.white70)),
          Text('Kode ID Agency: $userIdKu',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold)),
          Text('WA: ${a['whatsapp']}',style:const TextStyle(color:Colors.white70,fontSize:12)),
        ])),
        Container(padding:const EdgeInsets.symmetric(horizontal:10,vertical:4),decoration:BoxDecoration(color:const Color(0xFFFFC93D),borderRadius:BorderRadius.circular(12)),child:const Text('B',style:TextStyle(fontWeight:FontWeight.w900))),
      ]),
      const SizedBox(height:18),
      Row(children:[
        Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('Komisi hari ini',style:TextStyle(color:Colors.white70)),FutureBuilder<Map>(future:dataAgencyCache(),builder:(c,snap){var d=snap.data;var v=d==null||d['error']!=null?0:((d['komisiHari'] as int)>0?d['komisiHari']:d['estHari']);return Text(d==null?'...':formatRupiah(v),style:const TextStyle(color:Colors.white,fontSize:22,fontWeight:FontWeight.w900));})])),
        Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('Total komisi',style:TextStyle(color:Colors.white70)),FutureBuilder<Map>(future:dataAgencyCache(),builder:(c,snap){var d=snap.data;var v=d==null||d['error']!=null?0:((d['komisiTotal'] as int)>0?d['komisiTotal']:d['estTotal']);return Text(d==null?'...':formatRupiah(v),style:const TextStyle(color:Colors.white,fontSize:22,fontWeight:FontWeight.w900));})])),
        Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Row(children:[const Text('Poin ',style:TextStyle(color:Colors.white70)),InkWell(onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>poinPage())),child:Container(padding:const EdgeInsets.symmetric(horizontal:8,vertical:2),decoration:BoxDecoration(color:const Color(0xFFFF2E7E),borderRadius:BorderRadius.circular(10)),child:const Text('Tarik Tunai >',style:TextStyle(color:Colors.white,fontSize:11,fontWeight:FontWeight.bold))))]),Text(formatRupiah(saldoPoin),style:const TextStyle(color:Colors.white,fontSize:22,fontWeight:FontWeight.w900))])),
      ]),
    ])),
    const SizedBox(height:20),
    const Text('Manajemen',style:TextStyle(color:Colors.grey,fontSize:16)),

    menu(Icons.list,'Daftar Anchor','Host di bawah agency ini dan pendapatannya'),
    menu(Icons.person_add,'Tambah Host','Cari ID host, kirim undangan ke pesannya'),
    menu(Icons.groups,'Agen Saya','Struktur agency, agen di bawahmu, cara naik komisi'),
    menu(Icons.group_add,'Tambah Agen','Cari ID agen, kirim undangan ke pesannya'),
    const SizedBox(height:16),
    const Text('Alat Penghasilan',style:TextStyle(color:Colors.grey,fontSize:16)),
    menu(Icons.swap_horiz,'Perdagangan Berlian','Jual diamond lewat Reseller Agent resmi'),
    menu(Icons.card_giftcard,'Hadiah','Bonus dan hadiah platform buat agency'),
    menu(Icons.emoji_events,'Peringkat Pendapatan Host Agen','Host paling besar pendapatannya'),
  ]));
}
Future<Map>? _futAgency;DateTime? _waktuAgency;
Future<Map> dataAgencyCache(){if(_futAgency==null||_waktuAgency==null||DateTime.now().difference(_waktuAgency!).inSeconds>10){_waktuAgency=DateTime.now();_futAgency=dataAgencyLengkap();}return _futAgency!;}
Future<Map> dataAgencyLengkap()async{
 var persen=int.tryParse('${agencyKu?['tier_persen']??agencyKu?['komisi']??4}')??4;
 var r=await supa('GET','agency_host?select=*&order=created_at.desc&limit=1000');
 if(r is! List)return {'error':'Gagal ambil daftar host: ${r is Map?(r['message']??r):r}','persen':persen,'hosts':[]};
 var rows=r.where((e)=>e is Map&&('${e['agency_id']}'=='${agencyKu?['id']}'||'${e['agency_id']}'=='$userIdKu')).toList();
 var seen=<String>{};var daftar=[];
 for(var e in rows){var k='${e['host_id']}_${e['jenis']??'host'}';if(seen.add(k))daftar.add(e);}
 var ids=<int>{};for(var e in daftar){var id=int.tryParse('${e['host_id']}');if(id!=null)ids.add(id);}
 Map<int,Map> profil={};
 if(ids.isNotEmpty){var pr=await supa('GET','profil_publik?id=in.(${ids.join(',')})&select=id,nama,foto_profil,level,level_host,is_host');if(pr is List)for(var e in pr){var id=int.tryParse('${e['id']}');if(id!=null)profil[id]=e as Map;}}
 var semuaId={...ids,userIdKu};var hist=[];
 var h=await supa('GET','histori_poin?user_id=in.(${semuaId.join(',')})&select=user_id,kategori,jumlah,created_at&order=created_at.desc&limit=10000');
 if(h is List)hist=h;
 var now=DateTime.now();var hariIni=DateTime(now.year,now.month,now.day);
 var tujuh=hariIni.subtract(const Duration(days:6));var tigaPuluh=hariIni.subtract(const Duration(days:29));
 int jumlahUntuk(int uid,List<String> kat,DateTime? dari){int t=0;for(var e in hist){if(int.tryParse('${e['user_id']}')!=uid)continue;if(!kat.contains('${e['kategori']}'))continue;var j=(e['jumlah'] as num?)?.toInt()??0;if(j<=0)continue;var d=DateTime.tryParse('${e['created_at']}')?.toLocal();if(dari!=null&&(d==null||d.isBefore(dari)))continue;t+=j;}return t;}
 var hosts=[];int totHari=0,tot7=0,tot30=0,totSemua=0;
 for(var e in daftar){var id=int.tryParse('${e['host_id']}')??0;
  var ha=jumlahUntuk(id,['Live','Pesta'],hariIni);var mi=jumlahUntuk(id,['Live','Pesta'],tujuh);
  var bu=jumlahUntuk(id,['Live','Pesta'],tigaPuluh);var se=jumlahUntuk(id,['Live','Pesta'],null);
  if((e['jenis']??'host')=='host'){totHari+=ha;tot7+=mi;tot30+=bu;totSemua+=se;}
  hosts.add({...e,'profil':profil[id],'hari':ha,'minggu':mi,'bulan':bu,'total':se});}
 int komHari=jumlahUntuk(userIdKu,['Komisi'],hariIni);int kom7=jumlahUntuk(userIdKu,['Komisi'],tujuh);
 int kom30=jumlahUntuk(userIdKu,['Komisi'],tigaPuluh);int komTotal=jumlahUntuk(userIdKu,['Komisi'],null);
 return {'persen':persen,'hosts':hosts,'jumlahHost':hosts.where((e)=>(e['jenis']??'host')=='host').length,'jumlahAgen':hosts.where((e)=>e['jenis']=='agen').length,
 'pendHari':totHari,'pend7':tot7,'pend30':tot30,'pendTotal':totSemua,
 'komisiHari':komHari,'komisi7':kom7,'komisi30':kom30,'komisiTotal':komTotal,
 'estHari':totHari*persen~/100,'est7':tot7*persen~/100,'est30':tot30*persen~/100,'estTotal':totSemua*persen~/100};
}
Widget kotakAngkaAgency(String label,int nilai)=>Expanded(child:Column(children:[Text(label,style:const TextStyle(color:Colors.grey,fontSize:11)),const SizedBox(height:2),Text(formatRupiah(nilai),style:const TextStyle(fontWeight:FontWeight.w900,color:Color(0xFF1A1A2E)))]));
Widget kartuRingkasanAgency(Map d){
 var persen=d['persen'] as int;var pend7=d['pend7'] as int;
 int komH=((d['komisiHari'] as int)>0?d['komisiHari']:d['estHari']) as int;
 int kom7=((d['komisi7'] as int)>0?d['komisi7']:d['est7']) as int;
 int kom30=((d['komisi30'] as int)>0?d['komisi30']:d['est30']) as int;
 var estimasi=(d['komisiTotal'] as int)==0&&(d['est30'] as int)>0;
 var target=persen>=12?'Tier komisi tertinggi 12%':persen<7?'Naik ke 7% kalau pendapatan host 7 hari tembus 5.000.000, kurang ${formatRupiah(5000000-pend7>0?5000000-pend7:0)} lagi':'Naik ke 12% kalau pendapatan host 7 hari tembus 16.000.000, kurang ${formatRupiah(16000000-pend7>0?16000000-pend7:0)} lagi';
 return Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(borderRadius:BorderRadius.circular(18),gradient:const LinearGradient(colors:[Color(0xFFB388FF),Color(0xFF7B2FF7),Color(0xFF5E17EB)])),
 child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
  Text('Komisi Agency $persen% - ${d['jumlahHost']} Host',style:const TextStyle(color:Colors.white,fontSize:17,fontWeight:FontWeight.w900)),
  const SizedBox(height:8),
  Text('Pendapatan host: hari ini ${formatRupiah(d['pendHari'])} - 7 hari ${formatRupiah(d['pend7'])} - 30 hari ${formatRupiah(d['pend30'])} - total ${formatRupiah(d['pendTotal'])}',style:const TextStyle(color:Colors.white70)),
  const SizedBox(height:4),
  Text('${estimasi?'Estimasi komisi':'Komisi masuk'}: hari ini ${formatRupiah(komH)} - 7 hari ${formatRupiah(kom7)} - 30 hari ${formatRupiah(kom30)} poin',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold)),
  const SizedBox(height:4),
  Text(target,style:const TextStyle(color:Colors.white70,fontSize:12)),
  const SizedBox(height:10),
  Text('Struktur agency: Agency di atas, di bawahnya ada ${d['jumlahHost']} Host dan ${d['jumlahAgen']??0} Agen. Host yang live dan dapat gift, dari pendapatan host itulah komisi agency dihitung. Agen bantu cari dan bina host.',style:const TextStyle(color:Colors.white,fontSize:12,height:1.45)),
  const SizedBox(height:6),
  const Text('Cara naik komisi: mulai 4%. Naik 7% kalau total pendapatan host 7 hari terakhir tembus 5.000.000 poin. Naik 12% kalau tembus 16.000.000 poin. Komisi dibayar harian ke poin agency, tidak memotong poin host. Tier naik langsung begitu tembus, turunnya bertahap satu tingkat.',style:TextStyle(color:Colors.white70,fontSize:12,height:1.45)),
 ]));
}
Widget kartuHostAgency(Map e,int persen){
 var profil=e['profil'] as Map?;var foto='${profil?['foto_profil']??''}';
 var nama='${profil?['nama']??''}';if(nama.isEmpty||nama=='null')nama='Host ${e['host_id']}';
 int hari=e['hari'] as int;int minggu=e['minggu'] as int;int bulan=e['bulan'] as int;int total=e['total'] as int;
 return Card(color:Colors.white,margin:const EdgeInsets.only(bottom:12),child:Padding(padding:const EdgeInsets.all(14),
 child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
  Row(children:[
   CircleAvatar(radius:26,backgroundColor:const Color(0xFFFF5C8A),backgroundImage:foto.isNotEmpty&&foto!='null'?NetworkImage(foto):null,child:foto.isEmpty||foto=='null'?LogoRubah(ukuran:34):null),
   const SizedBox(width:12),
   Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Text(nama,style:const TextStyle(fontSize:16,fontWeight:FontWeight.w900,color:Color(0xFF1A1A2E))),
    Text('ID ${e['host_id']} - Lv Host ${profil?['level_host']??1} - WA ${e['whatsapp']??'-'}',style:const TextStyle(color:Colors.grey,fontSize:12)),
    if(e['created_at']!=null)Text('Masuk ${tglHistori('${e['created_at']}')}',style:const TextStyle(color:Colors.grey,fontSize:12)),
   ])),
   Container(padding:const EdgeInsets.symmetric(horizontal:10,vertical:4),decoration:BoxDecoration(color:const Color(0xFFF3E8FF),borderRadius:BorderRadius.circular(12)),child:Text('${e['jenis']??'host'}'.toUpperCase(),style:const TextStyle(color:Color(0xFF9333EA),fontWeight:FontWeight.w900,fontSize:11))),
  ]),
  const SizedBox(height:14),
  Row(children:[kotakAngkaAgency('Hari Ini',hari),kotakAngkaAgency('Mingguan',minggu),kotakAngkaAgency('Bulanan',bulan),kotakAngkaAgency('Total',total)]),
  const SizedBox(height:10),
  Text('Komisi agency dari host ini ($persen%): hari ini ${formatRupiah(hari*persen~/100)} - 7 hari ${formatRupiah(minggu*persen~/100)} - 30 hari ${formatRupiah(bulan*persen~/100)} poin',style:const TextStyle(color:Color(0xFF9333EA),fontSize:12,fontWeight:FontWeight.bold)),
 ])));
}
Widget subAgencyPage(String judul){
 int tab=0;final idC=TextEditingController();Map? hasilCari;bool prosesCari=false;bool prosesUndang=false;
 return Scaffold(backgroundColor:const Color(0xFFFFF7FA),
 appBar:AppBar(backgroundColor:const Color(0xFFFFF7FA),elevation:0,iconTheme:const IconThemeData(color:Color(0xFF1A1A2E)),title:Text(judul,style:const TextStyle(color:Color(0xFF1A1A2E),fontWeight:FontWeight.w900))),
 body:StatefulBuilder(builder:(context,set){
  if(judul=='Tambah Host'||judul=='Tambah Agen'){
   final jenis=judul=='Tambah Host'?'host':'agen';
   void pesan(String t){if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(t)));}
   return Padding(padding:const EdgeInsets.all(20),child:ListView(children:[
    Text(judul=='Tambah Host'?'Masukkan ID host, cari namanya, lalu kirim undangan. Undangan otomatis masuk ke pesan host, host pilih Setuju atau Tolak. Kalau setuju, host langsung masuk agency ini.':'Masukkan ID agen, cari namanya, lalu kirim undangan. Undangan otomatis masuk ke pesan agen, agen pilih Setuju atau Tolak. Kalau setuju, agen langsung masuk agency ini.',style:const TextStyle(color:Colors.grey,height:1.5)),
    const SizedBox(height:18),
    TextField(controller:idC,keyboardType:TextInputType.number,onChanged:(_){if(hasilCari!=null)set(()=>hasilCari=null);},decoration:InputDecoration(labelText:judul=='Tambah Host'?'ID Host':'ID Agen',hintText:'Contoh: 775663',filled:true,fillColor:Colors.white,border:OutlineInputBorder(borderRadius:BorderRadius.circular(16)))),
    const SizedBox(height:14),
    SizedBox(width:double.infinity,height:52,child:OutlinedButton(style:OutlinedButton.styleFrom(foregroundColor:const Color(0xFF9333EA),side:const BorderSide(color:Color(0xFF9333EA)),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16))),onPressed:prosesCari?null:()async{
     final id=int.tryParse(idC.text.trim())??0;
     if(id==0){pesan('ID wajib angka');return;}
     if(id==userIdKu){pesan('Tidak bisa undang diri sendiri');return;}
     set(()=>prosesCari=true);
     final cek=await supa('GET','profil_publik?id=eq.$id&select=id,nama,foto_profil,level,level_host,is_host&limit=1');
     if(!context.mounted)return;
     set(()=>prosesCari=false);
     if(cek is! List||cek.isEmpty){set(()=>hasilCari=null);pesan('ID $id tidak ditemukan');return;}
     set(()=>hasilCari=Map<String,dynamic>.from(cek.first as Map));
    },child:Text(prosesCari?'Mencari...':'Cari Nama',style:const TextStyle(fontWeight:FontWeight.bold,fontSize:16)))),
    if(hasilCari!=null)...[
     const SizedBox(height:18),
     Card(color:Colors.white,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(18)),child:Padding(padding:const EdgeInsets.all(16),child:Row(children:[
      CircleAvatar(radius:28,backgroundColor:const Color(0xFFFF5C8A),backgroundImage:'${hasilCari!['foto_profil']??''}'.isNotEmpty&&'${hasilCari!['foto_profil']}'!='null'?NetworkImage('${hasilCari!['foto_profil']}'):null,child:'${hasilCari!['foto_profil']??''}'.isEmpty||'${hasilCari!['foto_profil']}'=='null'?LogoRubah(ukuran:36):null),
      const SizedBox(width:12),
      Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
       Text('${hasilCari!['nama']??'Pengguna'}',style:const TextStyle(fontSize:17,fontWeight:FontWeight.w900,color:Color(0xFF1A1A2E))),
       Text('ID ${hasilCari!['id']} - Lv User ${hasilCari!['level']??1} - Lv Host ${hasilCari!['level_host']??1}',style:const TextStyle(color:Colors.grey,fontSize:12)),
       Text(hasilCari!['is_host']==true?'Host terverifikasi':'Belum host terverifikasi',style:TextStyle(color:hasilCari!['is_host']==true?Colors.green:Colors.orange,fontSize:12,fontWeight:FontWeight.bold)),
      ])),
     ]))),
     const SizedBox(height:14),
     SizedBox(width:double.infinity,height:52,child:ElevatedButton(style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFF9333EA),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16))),onPressed:prosesUndang?null:()async{
      final id=int.tryParse('${hasilCari!['id']}')??0;final nama='${hasilCari!['nama']??'Pengguna'}';
      set(()=>prosesUndang=true);
      final sudah=await supa('GET','agency_host?host_id=eq.$id&jenis=eq.$jenis&select=id,agency_id&limit=1');
      if(!context.mounted)return;
      if(sudah is List&&sudah.isNotEmpty){set(()=>prosesUndang=false);pesan('$nama sudah masuk agency');return;}
      final undangId='${DateTime.now().millisecondsSinceEpoch}_${userIdKu}_$id';
      final kirim=await supa('POST','pesan_pribadi',{'dari_id':userIdKu,'ke_id':id,'isi':'[UNDANG_AGENCY]${jsonEncode({'undang_id':undangId,'agency_id':agencyKu?['id'],'agency_user_id':userIdKu,'agency_nama':'${agencyKu?['nama']??'Agency'}','jenis':jenis})}','dibaca':false});
      if(!context.mounted)return;
      set(()=>prosesUndang=false);
      if(kirim is Map&&(kirim['message']!=null||kirim['code']!=null)){pesan('Gagal kirim undangan: ${kirim['message']??kirim['code']}');return;}
      pesan('Undangan terkirim ke $nama, otomatis masuk ke pesannya');
      Navigator.pop(context);
     },child:Text(prosesUndang?'Mengirim...':'Kirim Undangan ke ${hasilCari!['nama']??'Pengguna'}',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold,fontSize:16)))),
    ],
   ]));
  }
  return FutureBuilder<Map>(future:dataAgencyCache(),builder:(c,snap){
   if(!snap.hasData)return const Center(child:CircularProgressIndicator(color:Color(0xFF9333EA)));
   var d=snap.data!;
   if(d['error']!=null)return Center(child:Padding(padding:const EdgeInsets.all(24),child:Column(mainAxisSize:MainAxisSize.min,children:[Text('${d['error']}',textAlign:TextAlign.center),const SizedBox(height:14),ElevatedButton(onPressed:(){_futAgency=null;set((){});},child:const Text('Coba Lagi'))])));
   var hosts=(d['hosts'] as List).cast<Map>();var persen=d['persen'] as int;
   var daftarHost=hosts.where((e)=>(e['jenis']??'host')=='host').toList();var daftarAgen=hosts.where((e)=>e['jenis']=='agen').toList();
   if(judul=='Daftar Anchor'){
    return ListView(padding:const EdgeInsets.all(14),children:[
     kartuRingkasanAgency(d),const SizedBox(height:14),
     if(daftarHost.isEmpty)const Padding(padding:EdgeInsets.only(top:40),child:Center(child:Text('Belum ada host di agency ini.\nTambah lewat menu Tambah Host, atau kasih Kode ID Agency ke host buat gabung sendiri.',textAlign:TextAlign.center))),
     ...daftarHost.map((e)=>kartuHostAgency(e,persen)),
    ]);
   }
   if(judul=='Peringkat Pendapatan Host Agen'){
    var kunci=['hari','minggu','bulan'][tab];
    var urut=[...daftarHost]..sort((a,b)=>(b[kunci] as int).compareTo(a[kunci] as int));
    return ListView(padding:const EdgeInsets.all(14),children:[
     kartuRingkasanAgency(d),const SizedBox(height:14),
     Row(children:[for(var i=0;i<3;i++)Expanded(child:Padding(padding:EdgeInsets.only(right:i<2?8:0),child:ElevatedButton(style:ElevatedButton.styleFrom(backgroundColor:tab==i?const Color(0xFF9333EA):Colors.white,foregroundColor:tab==i?Colors.white:const Color(0xFF1A1A2E)),onPressed:()=>set(()=>tab=i),child:Text(['Hari Ini','Mingguan','Bulanan'][i]))))]),
     const SizedBox(height:14),
     if(urut.isEmpty)const Center(child:Text('Belum ada host di agency ini.')),
     for(var i=0;i<urut.length;i++)Card(color:Colors.white,margin:const EdgeInsets.only(bottom:10),child:ListTile(
      leading:CircleAvatar(backgroundColor:i==0?const Color(0xFFFFC93D):const Color(0xFFF3E8FF),child:Text('${i+1}',style:const TextStyle(fontWeight:FontWeight.w900,color:Color(0xFF1A1A2E)))),
      title:Text('${(urut[i]['profil'] as Map?)?['nama']??'Host ${urut[i]['host_id']}'}',style:const TextStyle(fontWeight:FontWeight.w900)),
      subtitle:Text('ID ${urut[i]['host_id']} - Total ${formatRupiah(urut[i]['total'])} poin'),
      trailing:Text(formatRupiah(urut[i][kunci]),style:const TextStyle(fontSize:16,fontWeight:FontWeight.w900,color:Color(0xFF9333EA))),
     )),
    ]);
   }
   return ListView(padding:const EdgeInsets.all(14),children:[
    kartuRingkasanAgency(d),const SizedBox(height:14),
    Card(color:Colors.white,child:Padding(padding:const EdgeInsets.all(16),child:Text(
     judul=='Agen Saya'?'Agency kamu: ${agencyKu?['nama']}\nKode ID Agency: $userIdKu\nKomisi saat ini $persen%\nWhatsApp ${agencyKu?['whatsapp']}\n\nSTRUKTUR AGENCY\nAgency (kamu) di paling atas.\nDi bawahmu ada ${d['jumlahHost']} Host dan ${d['jumlahAgen']??0} Agen.\nHost: yang live, dapat gift, pendapatannya jadi dasar komisi agency.\nAgen: bantu cari dan bina host di bawah agency ini.\n\nCARA NAIK KOMISI\nMulai 4% dari total pendapatan host.\nNaik 7% kalau pendapatan host 7 hari terakhir tembus 5.000.000 poin.\nNaik 12% kalau tembus 16.000.000 poin.\nPendapatan host 7 hari sekarang: ${formatRupiah(d['pend7'])} poin.\nPendapatan host 30 hari: ${formatRupiah(d['pend30'])} poin.\nKomisi dibayar harian ke poin agency, tidak memotong poin host.'
     :judul=='Perdagangan Berlian'?'PERDAGANGAN BERLIAN\n\nIni beda dengan komisi agency. Di sini agency yang jadi Reseller Agent bisa jual diamond ke user.\n\nSyarat jadi Reseller Agent: deposit mulai Rp300.000 ke admin, atau Rp2.500.000 untuk stok besar.\nUntung reseller 15% dari penjualan.\nHarga jual ke user wajib ikut harga resmi, dilarang potong harga.\nDiamond diisi manual oleh admin setelah pembayaran terkonfirmasi.\n\nMau daftar reseller, hubungi admin lewat WhatsApp.'
     :'HADIAH AGENCY\n\nIni beda dengan komisi harian. Hadiah adalah bonus tambahan dari platform buat agency, misalnya bonus event atau pencapaian target.\n\nHadiah masuk ke poin agency dan bisa dicek di menu Poin, kategori Hadiah Platform.\nKomisi harian cek di kategori Komisi.',
     style:const TextStyle(fontSize:15,height:1.5,color:Color(0xFF1A1A2E))))),
   if(judul=='Agen Saya')...[
    const SizedBox(height:16),
    const Text('Agen di bawah agency ini',style:TextStyle(fontSize:16,fontWeight:FontWeight.w900,color:Color(0xFF1A1A2E))),
    const SizedBox(height:10),
    if(daftarAgen.isEmpty)const Text('Belum ada agen. Tambah lewat menu Tambah Agen, cari ID-nya lalu kirim undangan.',style:TextStyle(color:Colors.grey,height:1.45)),
    ...daftarAgen.map((e)=>kartuHostAgency(e,persen)),
   ],
   ]);
  });
 }));
}
Future<List> ambilHistoriPoin()async{var r=await supa('GET','histori_poin?user_id=eq.$userIdKu&select=*&order=created_at.desc&limit=300');return r is List?r:[];}
String tglHistori(String s){var d=DateTime.tryParse(s)?.toLocal();if(d==null)return s;String dua(int n)=>n.toString().padLeft(2,'0');return '${dua(d.day)}/${dua(d.month)}/${d.year} ${dua(d.hour)}:${dua(d.minute)}:${dua(d.second)}';}
Widget poinPage()=>Builder(builder:(context)=>Scaffold(backgroundColor:const Color(0xFFFFF7FA),appBar:AppBar(backgroundColor:const Color(0xFFFFF7FA),elevation:0,iconTheme:const IconThemeData(color:Color(0xFF1A1A2E)),title:const Text('Poin',style:TextStyle(color:Color(0xFF1A1A2E),fontWeight:FontWeight.w900)),actions:[IconButton(icon:const Icon(Icons.receipt_long),onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>detailPoinPage('Semua'))))]),body:FutureBuilder<List>(future:ambilHistoriPoin(),builder:(c,snap){
var histori=snap.data??[];
int totalKategori(String k)=>histori.where((e)=>e['kategori']==k&&(e['jumlah'] as num)>0).fold(0,(a,e)=>a+(e['jumlah'] as num).toInt());
var totalMasuk=histori.where((e)=>(e['jumlah'] as num)>0).fold(0,(a,e)=>a+(e['jumlah'] as num).toInt());
return ListView(padding:const EdgeInsets.all(16),children:[
Container(padding:const EdgeInsets.all(20),decoration:BoxDecoration(borderRadius:BorderRadius.circular(20),gradient:const LinearGradient(colors:[Color(0xFFFF2E7E),Color(0xFFFF7A18)])),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
const Text('Poin tersisa',style:TextStyle(color:Colors.white70)),
Text(formatRupiah(saldoPoin),style:const TextStyle(color:Colors.white,fontSize:36,fontWeight:FontWeight.w900)),
const SizedBox(height:14),
Row(children:[Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('Total masuk',style:TextStyle(color:Colors.white70)),Text(formatRupiah(totalMasuk),style:const TextStyle(color:Colors.white,fontSize:19,fontWeight:FontWeight.w900))])),
Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('Setara rupiah',style:TextStyle(color:Colors.white70)),Text('Rp${formatRupiah(saldoPoin~/4)}',style:const TextStyle(color:Colors.white,fontSize:19,fontWeight:FontWeight.w900))]))])])),
const SizedBox(height:22),
const Row(children:[Expanded(child:Text('Tugas harian',style:TextStyle(fontSize:21,fontWeight:FontWeight.w900,color:Color(0xFF1A1A2E)))),Text('30 Hari Terakhir',style:TextStyle(color:Colors.black54))]),
const SizedBox(height:8),
for(var k in ['Live','Pesta','Komisi','Transfer Poin','Hadiah Platform'])
ListTile(contentPadding:EdgeInsets.zero,title:Text(k,style:const TextStyle(fontSize:17,color:Color(0xFF1A1A2E))),trailing:Row(mainAxisSize:MainAxisSize.min,children:[Text(formatRupiah(totalKategori(k)),style:const TextStyle(fontSize:17,fontWeight:FontWeight.bold)),const Icon(Icons.chevron_right,color:Colors.black38)]),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>detailPoinPage(k)))),
const SizedBox(height:20),
Builder(builder:(c)=>ElevatedButton(onPressed:()=>showModalBottomSheet(context:c,builder:(_)=>Padding(padding:const EdgeInsets.all(16),child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('Pilih metode penarikan',style:TextStyle(fontSize:18,fontWeight:FontWeight.bold)),const SizedBox(height:8),opsiTarik('DANA',Icons.account_balance_wallet,Colors.blue),opsiTarik('OVO',Icons.account_balance_wallet,Colors.purple),opsiTarik('GoPay',Icons.account_balance_wallet,Colors.green),opsiTarik('Rekening Bank',Icons.account_balance,Colors.orange)]))),style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFFFF2E7E),padding:const EdgeInsets.symmetric(vertical:16),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(30))),child:const Text('Tarik Sekarang',style:TextStyle(color:Colors.white,fontSize:17,fontWeight:FontWeight.w900)))),
const SizedBox(height:12),
Builder(builder:(c)=>OutlinedButton(onPressed:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>TukarPoinPage(saldo:saldoPoin))),style:OutlinedButton.styleFrom(foregroundColor:const Color(0xFFFF7A18),side:const BorderSide(color:Color(0xFFFF7A18)),padding:const EdgeInsets.symmetric(vertical:16),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(30))),child:const Text('Tukar Poin ke Berlian',style:TextStyle(fontSize:17,fontWeight:FontWeight.w900)))),
]);}))); 
Widget detailPoinPage(String awal){String filter=awal;const pilihan=['Semua','Live','Pesta','Komisi','Transfer Poin','Hadiah Platform','Tarik','Lainnya','Pendapatan > 5.000'];
return StatefulBuilder(builder:(context,setS)=>Scaffold(backgroundColor:const Color(0xFFFFF7FA),appBar:AppBar(backgroundColor:const Color(0xFFFFF7FA),elevation:0,iconTheme:const IconThemeData(color:Color(0xFF1A1A2E)),title:const Text('Detail Poin',style:TextStyle(color:Color(0xFF1A1A2E),fontWeight:FontWeight.w900))),body:Column(children:[
SizedBox(height:52,child:ListView(scrollDirection:Axis.horizontal,padding:const EdgeInsets.symmetric(horizontal:12,vertical:8),children:[
for(var p in pilihan)Padding(padding:const EdgeInsets.only(right:8),child:GestureDetector(onTap:()=>setS(()=>filter=p),child:Container(padding:const EdgeInsets.symmetric(horizontal:16,vertical:8),decoration:BoxDecoration(color:filter==p?const Color(0xFF1A1A2E):Colors.white,borderRadius:BorderRadius.circular(30),border:Border.all(color:Colors.black26)),child:Text(p,style:TextStyle(color:filter==p?Colors.white:Colors.black87,fontWeight:FontWeight.bold)))))])),
Expanded(child:FutureBuilder<List>(future:ambilHistoriPoin(),builder:(c,snap){
if(snap.connectionState!=ConnectionState.done)return const Center(child:CircularProgressIndicator(color:Color(0xFFFF2E7E)));
var semua=snap.data??[];
var tampil=semua.where((e)=>filter=='Semua'?true:filter=='Pendapatan > 5.000'?(e['jumlah'] as num)>5000:e['kategori']==filter).toList();
if(tampil.isEmpty)return const Center(child:Text('Belum ada catatan',style:TextStyle(color:Colors.black54,fontSize:16)));
return ListView(padding:const EdgeInsets.all(16),children:[
for(var e in tampil)Padding(padding:const EdgeInsets.only(bottom:18),child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
Text('${e['keterangan']}',style:const TextStyle(fontSize:16,color:Color(0xFF1A1A2E))),
Text('${e['kategori']}',style:const TextStyle(color:Colors.black45)),
Text(tglHistori('${e['created_at']}'),style:const TextStyle(color:Colors.black45))])),
Column(crossAxisAlignment:CrossAxisAlignment.end,children:[
Text('${(e['jumlah'] as num)>0?'+':''}${formatRupiah((e['jumlah'] as num).toInt())}',style:TextStyle(fontSize:17,fontWeight:FontWeight.w900,color:(e['jumlah'] as num)>0?const Color(0xFF7B1FA2):const Color(0xFFFF2E7E))),
Text(formatRupiah((e['saldo_akhir'] as num).toInt()),style:const TextStyle(color:Colors.black45))])])),
const Center(child:Text('Tidak ada catatan lagi',style:TextStyle(color:Colors.black45)))]);
}))])));}

Widget stat(String angka,String label)=>Column(children:[Text(angka,style:const TextStyle(fontSize:18,fontWeight:FontWeight.bold)),Text(label,style:const TextStyle(color:Colors.white60))]);
Widget menuItem(IconData icon,String label,Color warna)=>Builder(builder:(context)=>InkWell(onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>halamanFitur(label))),child:Column(mainAxisSize:MainAxisSize.min,children:[
CircleAvatar(radius:26,backgroundColor:warna,child:Icon(icon,color:Colors.white)),const SizedBox(height:6),Text(label,style:const TextStyle(fontSize:12))])));
// ===== TEMA PROFIL (dipindah dari main satunya, fungsi asli tetap) =====
Widget profilFox(String asset,{double? h})=>GambarHidup(asset,h:h);
BoxDecoration profilBox()=>BoxDecoration(color:const Color(0xFF1E0B33),borderRadius:BorderRadius.circular(16),border:Border.all(color:const Color(0xFF8B3DFF).withOpacity(0.5)));
Widget profilBadge(String t,Color c,[String? ikon])=>Container(padding:const EdgeInsets.symmetric(horizontal:8,vertical:3),decoration:BoxDecoration(color:c.withOpacity(0.25),borderRadius:BorderRadius.circular(8),border:Border.all(color:c)),child:Row(mainAxisSize:MainAxisSize.min,children:[if(ikon!=null)...[IkonGambar(ikon,ukuran:16,cadangan:Icons.star,warna:c),const SizedBox(width:4)],Text(t,style:TextStyle(color:c,fontWeight:FontWeight.bold,fontSize:12))]));
Widget profilStat(BuildContext context,IconData i,String n,String l)=>Expanded(child:GestureDetector(onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>['Teman','Favorit','Penggemar','Pengunjung'].contains(l)?halamanSosial(l):halamanFitur(l))),child:Column(children:[IkonGambar(ikonProfil(l),ukuran:26,cadangan:i,warna:warnaIkon(l)),Text(n,style:const TextStyle(fontWeight:FontWeight.bold,fontSize:16)),Text(l,style:const TextStyle(color:Colors.white60,fontSize:12))])));
Widget profilBanner(BuildContext context,String asset,String title,String sub,String desc,String btn,VoidCallback tap)=>GestureDetector(onTap:tap,child:ClipRRect(borderRadius:BorderRadius.circular(16),child:Stack(children:[profilFox(asset,h:110),Container(height:110,decoration:const BoxDecoration(gradient:LinearGradient(colors:[Colors.black87,Colors.transparent]))),Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(fontSize:17,fontWeight:FontWeight.w900,color:Color(0xFFFFC24B))),if(sub.isNotEmpty)Text(sub,style:const TextStyle(fontWeight:FontWeight.bold)),Text(desc,style:const TextStyle(fontSize:12)),const SizedBox(height:6),Container(padding:const EdgeInsets.symmetric(horizontal:12,vertical:5),decoration:BoxDecoration(color:const Color(0xFFFF7A18),borderRadius:BorderRadius.circular(20)),child:Text(btn,style:const TextStyle(fontWeight:FontWeight.bold,fontSize:12)))]))])));
Widget profilSaldo(IconData i,String l,String n,VoidCallback tap)=>GestureDetector(onTap:tap,child:Container(padding:const EdgeInsets.all(12),decoration:profilBox(),child:Row(children:[l=='Berlian'?logoBerlian(42):IkonGambar(ikonProfil(l),ukuran:42),const SizedBox(width:8),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(l,style:const TextStyle(color:Colors.white70,fontSize:12)),FittedBox(fit:BoxFit.scaleDown,alignment:Alignment.centerLeft,child:Text(n,maxLines:1,softWrap:false,style:const TextStyle(fontSize:20,fontWeight:FontWeight.bold)))])),Container(width:34,height:34,decoration:BoxDecoration(shape:BoxShape.circle,border:Border.all(color:const Color(0xFFFFC24B))),child:const Icon(Icons.add,color:Color(0xFFFFC24B)))])));
Widget profilMenu(BuildContext context,IconData i,String l)=>Expanded(child:GestureDetector(onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>l=='Game'?gameHubPage():halamanFitur(l))),child:Column(children:[Container(width:54,height:54,decoration:BoxDecoration(shape:BoxShape.circle,color:Colors.transparent,border:Border.all(color:const Color(0xFFFFC24B),width:1.2)),child:Center(child:IkonGambar(ikonProfil(l),ukuran:40,cadangan:i))),const SizedBox(height:5),Text(l,style:const TextStyle(fontSize:12))])));
Widget profilItem(BuildContext context,IconData i,String l,String r)=>InkWell(onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>l=='Edit Profil'?EditProfilPage():l=='Level'?levelPage():l=='Verifikasi'?VerifikasiIdentitasPage():l=='My Agent'?agenSayaPage():l=='Dekorku'?const TokoKitsunePage(dekor:true):l=='Toko'?const TokoKitsunePage():halamanFitur(l))),child:SizedBox(height:58,child:Padding(padding:const EdgeInsets.symmetric(horizontal:16),child:Row(children:[SizedBox(width:34,child:Center(child:IkonGambar(ikonProfil(l),ukuran:30,cadangan:i))),const SizedBox(width:12),Expanded(child:Text(l,style:const TextStyle(color:Colors.white,fontSize:15),maxLines:1,overflow:TextOverflow.ellipsis)),if(r.isNotEmpty)Text(r,style:const TextStyle(color:Colors.white54,fontSize:12)),const Icon(Icons.chevron_right,color:Colors.white38)]))));
Widget gameHubPage()=>gameHubRoomPage();

int totalExpLevel(int lv){
  if(lv<=1)return 0;
  if(lv<=10)return (122*pow(lv,2.69)).round();
  return (59753*pow(lv/10,3.6)).round();
}
String assetLevel(int lv)=>lv>=250?'assets/images/level_hitam_emas.webp'
  :lv>=200?'assets/images/level_merah.webp'
  :lv>=100?'assets/images/level_biru.webp'
  :lv>=50?'assets/images/level_emas.webp'
  :lv>=10?'assets/images/level_perak.webp'
  :'assets/images/level_perunggu.webp';
String namaTierLevel(int lv)=>lv>=300?'Hitam Emas Legendaris'
  :lv>=280?'Hitam Ungu':lv>=250?'Ungu Gelap':lv>=200?'Merah Api'
  :lv>=150?'Merah Muda Kristal':lv>=100?'Biru Kristal':lv>=50?'Emas'
  :lv>=10?'Perak':'Perunggu';
int ekorLevel(int lv)=>lv>=300?9:lv>=280?8:lv>=250?7:lv>=200?6
  :lv>=150?5:lv>=100?4:lv>=50?3:lv>=10?2:1;
Color warnaLevel(int lv)=>HSLColor.fromAHSL(1,(lv*1.2)%360,0.78,0.56).toColor();


bool peranAdminKu=false;
bool peranHostKu=false;
Widget badgePeran({bool? admin,bool? host}){
  final a=admin??peranAdminKu;
  final h=host??peranHostKu;
  if(!a&&!h)return const SizedBox.shrink();
  return Container(
    margin:const EdgeInsets.only(left:6),
    padding:const EdgeInsets.symmetric(horizontal:9,vertical:2),
    decoration:BoxDecoration(
      gradient:LinearGradient(colors:a
        ?const [Color(0xFF7A0C0C),Color(0xFFE53935),Color(0xFFFFC24B)]
        :const [Color(0xFF2A0A5E),Color(0xFF6A1BFF),Color(0xFF00B8FF)]),
      borderRadius:const BorderRadius.only(
        topLeft:Radius.circular(3),topRight:Radius.circular(10),
        bottomLeft:Radius.circular(10),bottomRight:Radius.circular(3)),
      border:Border.all(color:a?const Color(0xFFFFD76A):const Color(0xFFB388FF),width:1),
      boxShadow:const [BoxShadow(color:Colors.black45,blurRadius:4)],
    ),
    child:Text(a?'SUPER ADMIN':'HOST',
      style:const TextStyle(color:Colors.white,fontSize:10,
        fontWeight:FontWeight.w900,fontStyle:FontStyle.italic,letterSpacing:0.5)),
  );
}

Widget levelPage()=>Scaffold(backgroundColor:const Color(0xFF12071F),appBar:AppBar(backgroundColor:const Color(0xFF1E0B33),title:Text('Banner Level Lv.$levelKu/300')),body:ListView.builder(padding:const EdgeInsets.all(14),itemCount:300,itemBuilder:(_,i){final lv=i+1;final c=[0xFF12071F,warnaLevel(lv).value,warnaLevel(lv).value];
final t=namaTierLevel(lv);final e=ekorLevel(lv);return Container(margin:const EdgeInsets.only(bottom:14),padding:const EdgeInsets.all(3),decoration:BoxDecoration(borderRadius:BorderRadius.circular(22),gradient:LinearGradient(colors:[Color(c[2]),Color(c[1]),Color(c[2])]),boxShadow:[BoxShadow(color:Color(c[1]),blurRadius:14)]),child:Container(padding:const EdgeInsets.all(14),decoration:BoxDecoration(borderRadius:BorderRadius.circular(19),gradient:LinearGradient(colors:[Color(c[0]),Color(c[1])])),child:Row(children:[Container(width:58,height:58,decoration:BoxDecoration(shape:BoxShape.circle,gradient:RadialGradient(colors:[Color(c[2]),Color(c[0])]),border:Border.all(color:Color(c[2]),width:2)),child:ClipOval(child:Image.asset(assetLevel(lv),fit:BoxFit.cover))),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('Lv.$lv',style:TextStyle(fontSize:17,fontWeight:FontWeight.w900,color:Color(c[2]))),Text('$t - $e Ekor',style:const TextStyle(color:Colors.white70,fontSize:12))])),Text('${formatRupiah(totalExpLevel(lv))} EXP',style:TextStyle(color:Color(c[2]),fontWeight:FontWeight.w900))])));
}));

Widget halamanProfilKu(){
 return StatefulBuilder(builder:(context,setLocal){
  return Scaffold(backgroundColor:Colors.white,body:FutureBuilder<dynamic>(
   future:supa('GET','saldo?id=eq.$userIdKu&select=bio,foto_profil,foto_galeri&limit=1'),
   builder:(context,snap){
    String bio=bioProfil;
    String foto=fotoProfil.value;
    List<String> galeri=[];
    if(snap.data is List&&(snap.data as List).isNotEmpty){
      final m=(snap.data as List).first as Map;
      if((m['bio']??'').toString().isNotEmpty)bio=m['bio'].toString();
      if((m['foto_profil']??'').toString().startsWith('http'))foto=m['foto_profil'].toString();
      final g=m['foto_galeri'];
      if(g is List)galeri=g.map((e)=>e.toString()).where((e)=>e.startsWith('http')).take(6).toList();
    }
    if(foto.startsWith('http')){galeri.remove(foto);galeri.insert(0,foto);}
    if(galeri.length>6)galeri=galeri.sublist(0,6);
    Future<void> bukaEdit() async{
      await Navigator.push(context,MaterialPageRoute(builder:(_)=>EditProfilPage()));
      if(mounted)setLocal((){});
    }
    return ListView(padding:EdgeInsets.zero,children:[
     Stack(clipBehavior:Clip.none,children:[
      Container(height:300,width:double.infinity,decoration:BoxDecoration(image:DecorationImage(image:(foto.startsWith('http')?NetworkImage(foto):AssetImage('assets/kitsune_banner.webp')) as ImageProvider,fit:BoxFit.cover))),
      Container(height:300,decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[Colors.black38,Colors.transparent,Colors.black26]))),
      SafeArea(child:Padding(padding:EdgeInsets.symmetric(horizontal:8),child:Row(children:[
        IconButton(onPressed:()=>Navigator.pop(context),icon:Icon(Icons.arrow_back,color:Colors.white,size:28)),
        Spacer(),
        IconButton(onPressed:()=>bukaEdit(),icon:Icon(Icons.edit,color:Colors.white,size:24)),
      ]))),
      Positioned(right:16,top:118,child:Column(crossAxisAlignment:CrossAxisAlignment.end,children:[
        ElevatedButton.icon(
          onPressed:(){
            if(peranHostKu||userIdKu==6666){
              Navigator.push(context,MaterialPageRoute(builder:(_)=>halamanFitur('Ruang Saya')));
            }else{
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Ruang muncul setelah kamu jadi host')));
            }
          },
          style:ElevatedButton.styleFrom(backgroundColor:Color(0xFFFF7A18),foregroundColor:Colors.white,shape:StadiumBorder(),padding:EdgeInsets.symmetric(horizontal:16,vertical:8)),
          icon:Icon(Icons.home,size:18),
          label:Text('Ruang',style:TextStyle(fontWeight:FontWeight.bold)),
        ),
        SizedBox(height:8),
        Row(mainAxisSize:MainAxisSize.min,children:[
          Container(width:10,height:10,decoration:BoxDecoration(color:Color(0xFF22E6A1),shape:BoxShape.circle)),
          SizedBox(width:6),
          Text('Daring',style:TextStyle(color:Colors.white,fontWeight:FontWeight.bold,shadows:[Shadow(color:Colors.black54,blurRadius:4)])),
        ]),
      ])),
      Positioned(left:16,bottom:-46,child:Container(
        width:96,height:96,
        decoration:BoxDecoration(shape:BoxShape.circle,color:Color(0xFFFF5C8A),border:Border.all(color:Colors.white,width:4),image:foto.startsWith('http')?DecorationImage(image:NetworkImage(foto),fit:BoxFit.cover):null),
        child:foto.startsWith('http')?null:Center(child:Icon(Icons.person,color:Colors.white,size:46)),
      )),
     ]),
     SizedBox(height:56),
     Padding(padding:EdgeInsets.symmetric(horizontal:16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(children:[
        Flexible(child:ValueListenableBuilder<String>(valueListenable:namaProfil,builder:(_,v,__)=>Text(v,style:TextStyle(fontSize:26,fontWeight:FontWeight.w900,color:Color(0xFF1A1A2E)),overflow:TextOverflow.ellipsis))),
        badgePeran(),
      ]),
      SizedBox(height:10),
      Wrap(spacing:8,runSpacing:8,children:[
        profilBadge('Lv User $levelKu',Color(0xFF8B3DFF),'assets/images/ikon_level.webp'),
        if(peranHostKu||userIdKu==6666)FutureBuilder<int>(future:ambilLevelHost(userIdKu),builder:(_,st)=>profilBadge('Lv Host ${st.data??1}',Color(0xFFFF4FA3))),
        Container(padding:EdgeInsets.symmetric(horizontal:8,vertical:3),decoration:BoxDecoration(color:Colors.black,borderRadius:BorderRadius.circular(8)),child:Text('ID: ${userIdKu!=0?userIdKu:userId}',style:TextStyle(color:Colors.white,fontSize:12,fontWeight:FontWeight.bold))),
      ]),
      SizedBox(height:18),
      Row(children:[
        Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text('$jumlahFavorit',style:TextStyle(fontSize:20,fontWeight:FontWeight.w900,color:Color(0xFF1A1A2E))),
          Text('Mengikuti',style:TextStyle(color:Colors.black54)),
        ]),
        SizedBox(width:36),
        Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text('$jumlahPenggemar',style:TextStyle(fontSize:20,fontWeight:FontWeight.w900,color:Color(0xFF1A1A2E))),
          Text('Penggemar',style:TextStyle(color:Colors.black54)),
        ]),
      ]),
      if(bio.trim().isNotEmpty)...[
        SizedBox(height:16),
        Text(bio,style:TextStyle(fontSize:15,color:Color(0xFF333344),height:1.35)),
      ],
      SizedBox(height:20),
      GridView.builder(
        shrinkWrap:true,
        physics:NeverScrollableScrollPhysics(),
        gridDelegate:SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:3,crossAxisSpacing:10,mainAxisSpacing:10),
        itemCount:galeri.length<6?galeri.length+1:6,
        itemBuilder:(_,i){
          if(i>=galeri.length)return InkWell(onTap:()=>bukaEdit(),child:Container(decoration:BoxDecoration(color:Color(0xFFF1F1F5),borderRadius:BorderRadius.circular(14)),child:Icon(Icons.add,color:Colors.grey,size:34)));
          return InkWell(
            onTap:()=>showDialog(context:context,builder:(c)=>Dialog(insetPadding:EdgeInsets.all(16),child:gambarNet(galeri[i],fit:BoxFit.contain))),
            child:Container(decoration:BoxDecoration(borderRadius:BorderRadius.circular(14),image:DecorationImage(image:NetworkImage(galeri[i]),fit:BoxFit.cover))),
          );
        },
      ),
      SizedBox(height:24),
     ])),
    ]);
   },
  ));
 });
}

Widget profilePage(BuildContext context)=>Scaffold(backgroundColor:const Color(0xFF12071F),body:RefreshIndicator(onRefresh:refreshSaldo,child:ListView(physics:const AlwaysScrollableScrollPhysics(),padding:EdgeInsets.zero,children:[
Stack(children:[SizedBox(height:170,child:profilFox('assets/kitsune_banner.webp',h:170)),Container(height:170,color:Colors.black.withOpacity(0.35)),SafeArea(child:Padding(padding:const EdgeInsets.all(14),child:Column(children:[
Row(mainAxisAlignment:MainAxisAlignment.end,children:[IconButton(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>halamanFitur('QR Saya'))),icon:const Icon(Icons.qr_code_scanner)),IconButton(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>halamanFitur('Pengaturan'))),icon:const Icon(Icons.settings))]),
Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
InkWell(onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>halamanProfilKu())),child:ValueListenableBuilder<String>(valueListenable:fotoProfil,builder:(_,f,__)=>SizedBox(width:104,height:104,child:Stack(alignment:Alignment.center,children:[Container(width:vipLevel()>0?74:86,height:vipLevel()>0?74:86,decoration:BoxDecoration(shape:BoxShape.circle,border:Border.all(color:const Color(0xFFFFC24B),width:3),gradient:const LinearGradient(colors:[Color(0xFF7B2FF7),Color(0xFFFF7A18)])),child:f.startsWith('http')?ClipOval(child:gambarNet(f,width:74,height:74,fit:BoxFit.cover,errorBuilder:(_,__,___)=>const Center(child:LogoRubah(ukuran:62)))):const Center(child:LogoRubah(ukuran:62))),if(vipLevel()>0)IgnorePointer(child:Image.asset('assets/images/avatar_vip${vipLevel()}_kitsune.webp',width:104,height:104,fit:BoxFit.contain))])))),
const SizedBox(width:12),
Expanded(child:InkWell(onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>halamanProfilKu())),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
Row(children:[Flexible(child:ValueListenableBuilder<String>(valueListenable:namaProfil,builder:(_,v,__)=>Text(v,style:const TextStyle(fontSize:22,fontWeight:FontWeight.w900,fontStyle:FontStyle.italic),overflow:TextOverflow.ellipsis))),const SizedBox(width:6),const Icon(Icons.verified,color:Color(0xFFFF4FA3),size:20)]),
InkWell(onTap:null,child:Container(padding:const EdgeInsets.symmetric(horizontal:10,vertical:3),decoration:BoxDecoration(color:Colors.black45,borderRadius:BorderRadius.circular(20),border:Border.all(color:const Color(0xFF8B3DFF))),child:Text(userId==0?'ID: membuat...':'ID: $userId'))),
]))),
OutlinedButton(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>EditProfilPage())),style:OutlinedButton.styleFrom(foregroundColor:Colors.white),child:const Text('Edit Profil')),
]),
const SizedBox(height:8),
Align(alignment:Alignment.centerLeft,child:FittedBox(fit:BoxFit.scaleDown,alignment:Alignment.centerLeft,child:Row(children:[profilBadge('Lv User $levelKu',const Color(0xFF8B3DFF),'assets/images/ikon_level.webp'),const SizedBox(width:8),if(peranHostKu||userIdKu==6666)...[FutureBuilder<int>(future:ambilLevelHost(userIdKu),initialData:cacheLevelHost[userIdKu]??1,builder:(_,sn)=>profilBadge('HOST Lv.${sn.data??1}',const Color(0xFFFF2E7E),'assets/images/ikon_pusat_host.webp')),const SizedBox(width:8)],profilBadge('VIP ${vipLevel()}',const Color(0xFFFFC24B),'assets/images/ikon_vip.webp'),if(agencyKu!=null&&agencyKu!['status']=='aktif')...[const SizedBox(width:8),profilBadge('Owner Agency',const Color(0xFFFF2E7E),'assets/images/ikon_agen.webp')]]))),
])))]),
Padding(padding:const EdgeInsets.all(12),child:Column(children:[
const VipBanner(),const SizedBox(height:12),
Row(children:[profilStat(context,Icons.people,'$jumlahTeman','Teman'),profilStat(context,Icons.favorite,'$jumlahFavorit','Favorit'),profilStat(context,Icons.star,'$jumlahPenggemar','Penggemar'),profilStat(context,Icons.remove_red_eye,'${jumlahPengunjung>500?'500+':jumlahPengunjung}','Pengunjung')]),
const SizedBox(height:12),
InkWell(onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>halamanFitur('Rekrut Host'))),child:ClipRRect(borderRadius:BorderRadius.circular(14),child:Image.asset('assets/images/banner_rekrut_host.webp',fit:BoxFit.cover,width:double.infinity))),
const SizedBox(height:12),
Row(children:[Expanded(child:profilSaldo(Icons.diamond,'Berlian',formatRupiah(diamond),topUp)),const SizedBox(width:10),Expanded(child:profilSaldo(Icons.monetization_on,'Poin',formatRupiah(saldoPoin),()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>poinPage()))))]),
const SizedBox(height:12),
profilBanner(context,'assets/kitsune_agency.webp','REKRUT AGENSI','','Ajak host favoritmu & raih komisi hingga 12%','Gabung Sekarang',()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>halamanFitur('Rekrut Host')))),
const SizedBox(height:12),
const SizedBox(height:8),menuAgency(),const SizedBox(height:12),
if(sayaAdmin)
  Card(
    color: Colors.white,
    child: ListTile(
      leading: const Icon(Icons.admin_panel_settings, color: Colors.deepPurple),
      title: const Text('Dashboard Admin',
          style: TextStyle(fontWeight: FontWeight.bold)),
      subtitle: const Text('Persetujuan agency, host, pengguna dan diamond', style: TextStyle(color: Colors.black54)),
      trailing: const Icon(Icons.chevron_right),
      onTap: () {
        Navigator.push(context, MaterialPageRoute(
          builder: (_) => AdminDashboard(
              onAgencyTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => panelAdminPage(),
                  ),
                );
              },
            ),
        ));
      },
    ),
  ),

if(!sayaReseller)Card(color:Colors.white,child:ListTile(leading:const Icon(Icons.storefront,color:Color(0xFFFF2E7E)),title:const Text('Jadi Agent Reseller',style:TextStyle(fontWeight:FontWeight.bold)),subtitle:const Text('Deposit mulai Rp300.000 ke admin, panel reseller langsung muncul',style:TextStyle(color:Colors.black54)),trailing:const Icon(Icons.chevron_right),onTap:()=>showDialog(context:context,builder:(_)=>Dialog(backgroundColor:const Color(0xFF1D1038),insetPadding:const EdgeInsets.all(14),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(24)),child:SingleChildScrollView(padding:const EdgeInsets.all(16),child:Column(mainAxisSize:MainAxisSize.min,children:[
const Text('Jadi Agent Reseller',style:TextStyle(color:Colors.white,fontSize:22,fontWeight:FontWeight.bold)),
const SizedBox(height:8),
Container(padding:const EdgeInsets.symmetric(horizontal:12,vertical:6),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFFB91C1C),Color(0xFFF59E0B)]),borderRadius:BorderRadius.circular(20)),child:const Text('KUOTA TERBATAS: HANYA 6 RESELLER',style:TextStyle(color:Colors.white,fontWeight:FontWeight.bold,fontSize:12))),
const SizedBox(height:12),
Container(width:double.infinity,padding:const EdgeInsets.all(14),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFFFF2E7E),Color(0xFFFF7A18)]),borderRadius:BorderRadius.circular(18)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
const Center(child:Text('KEUNTUNGAN RESELLER',style:TextStyle(color:Colors.white,fontSize:17,fontWeight:FontWeight.bold))),
const SizedBox(height:10),
for(var t in ['Untung 15% dari setiap penjualan, pembeli dapat diamond 10% lebih banyak dari topup aplikasi','Panel Reseller otomatis muncul di profil','Mulai deposit Rp300.000, saldo stok langsung diisi admin','WAJIB jual sesuai harga user, dilarang banting harga','Deposit sekali di atas Rp10.000.000 kebuka mode Custom nominal bebas'])
Padding(padding:const EdgeInsets.only(bottom:7),child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[const Icon(Icons.check_circle,color:Colors.white,size:18),const SizedBox(width:8),Expanded(child:Text(t,style:const TextStyle(color:Colors.white,fontSize:13)))])),
])),
const SizedBox(height:12),
const Text('HARGA DIAMOND',style:TextStyle(color:Colors.white,fontWeight:FontWeight.bold)),
const SizedBox(height:6),
Table(border:TableBorder.all(color:Colors.white24),children:[
const TableRow(children:[Padding(padding:EdgeInsets.all(7),child:Text('Diamond',style:TextStyle(color:Colors.white,fontWeight:FontWeight.bold,fontSize:12))),Padding(padding:EdgeInsets.all(7),child:Text('Harga User',style:TextStyle(color:Colors.white,fontWeight:FontWeight.bold,fontSize:12))),Padding(padding:EdgeInsets.all(7),child:Text('Harga Reseller',style:TextStyle(color:Colors.greenAccent,fontWeight:FontWeight.bold,fontSize:12)))]),
for(var r in [['10.000','Rp5.000','Rp4.250'],['20.500','Rp10.000','Rp8.500'],['42.000','Rp20.000','Rp17.000'],['110.000','Rp50.000','Rp42.500'],['230.000','Rp100.000','Rp85.000'],['360.000','Rp155.000','Rp131.750'],['590.000','Rp252.000','Rp214.200'],['1.790.000','Rp744.000','Rp632.400'],['2.990.000','Rp1.220.000','Rp1.037.000'],['6.100.000','Rp2.440.000','Rp2.074.000'],['18.400.000','Rp7.200.000','Rp6.120.000'],['26.000.000','Rp10.000.000','Rp8.500.000']])
TableRow(children:[Padding(padding:const EdgeInsets.all(7),child:Text(r[0],style:const TextStyle(color:Colors.white,fontSize:12))),Padding(padding:const EdgeInsets.all(7),child:Text(r[1],style:const TextStyle(color:Colors.white54,fontSize:12,decoration:TextDecoration.lineThrough))),Padding(padding:const EdgeInsets.all(7),child:Text(r[2],style:const TextStyle(color:Colors.greenAccent,fontWeight:FontWeight.bold,fontSize:12)))]),
]),
const SizedBox(height:12),
Container(width:double.infinity,padding:const EdgeInsets.all(14),decoration:BoxDecoration(color:const Color(0xFF2A1650),borderRadius:BorderRadius.circular(18),border:Border.all(color:const Color(0xFFFF2E7E))),child:const Column(children:[
Text('DEPOSIT RESELLER',style:TextStyle(color:Colors.pinkAccent,fontWeight:FontWeight.bold,fontSize:12)),
Text('Mulai Rp300.000',style:TextStyle(color:Colors.white,fontSize:30,fontWeight:FontWeight.bold)),
Text('pilih deposit Rp300.000 atau Rp2.500.000, langsung jadi saldo stok',style:TextStyle(color:Colors.white70,fontSize:12)),
Text('deposit 300rb nilai jual Rp352.941 untung Rp52.941, deposit 2,5jt nilai jual Rp2.941.176 untung Rp441.176',style:TextStyle(color:Colors.greenAccent,fontSize:12,fontWeight:FontWeight.bold)),
])),
const SizedBox(height:14),
SizedBox(width:double.infinity,height:50,child:ElevatedButton(style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFFFF2E7E),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(25))),onPressed:()=>launchUrl(Uri.parse('https://wa.me/6282379846686?text=Halo admin, saya mau jadi Agent Reseller. ID saya: $userIdKu'),mode:LaunchMode.externalApplication),child:const Text('Hubungi Admin WA 082379846686',style:TextStyle(color:Colors.white,fontWeight:FontWeight.bold)))),
const SizedBox(height:8),
Text('Sebutkan ID kamu: $userIdKu',style:const TextStyle(color:Colors.white70,fontSize:12)),
Align(alignment:Alignment.centerRight,child:TextButton(onPressed:()=>Navigator.pop(context),child:const Text('Tutup',style:TextStyle(color:Colors.orange)))),
])))))),const SizedBox(height:12),
if(sayaReseller)InkWell(onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>panelResellerPage())),borderRadius:BorderRadius.circular(18),child:Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF3B0764),Color(0xFF8E24AA),Color(0xFFFF2E7E)]),borderRadius:BorderRadius.circular(18),border:Border.all(color:const Color(0xFFFFC24B),width:1.2),boxShadow:[BoxShadow(color:const Color(0xFFFF2E7E).withOpacity(.35),blurRadius:14,offset:const Offset(0,6))]),child:Row(children:[Container(padding:const EdgeInsets.all(10),decoration:const BoxDecoration(color:Colors.white24,shape:BoxShape.circle),child:logoBerlian(28)),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('Stok Diamond Reseller',style:TextStyle(color:Colors.white70,fontSize:12,fontWeight:FontWeight.bold)),Text('${formatRupiah(stokDiamondKu)} diamond',style:const TextStyle(color:Colors.white,fontSize:24,fontWeight:FontWeight.w900)),const Text('Ketuk untuk isi ke user',style:TextStyle(color:Colors.white70,fontSize:12))])),const Column(children:[Text('Isi ke User',style:TextStyle(color:Color(0xFFFFC24B),fontWeight:FontWeight.w900)),Icon(Icons.chevron_right,color:Colors.white)])]))),const SizedBox(height:12),
Container(padding:const EdgeInsets.symmetric(vertical:14),decoration:profilBox(),child:Column(children:[
Row(children:[profilMenu(context,Icons.card_giftcard,'Hadiah'),profilMenu(context,Icons.emoji_events,'Peringkat'),profilMenu(context,Icons.mail,'Undang'),profilMenu(context,Icons.sports_esports,'Game')]),
const SizedBox(height:16),
Row(children:[profilMenu(context,Icons.shopping_bag,'Toko'),profilMenu(context,Icons.shield,'Guardian'),profilMenu(context,Icons.groups,'Klub'),profilMenu(context,Icons.local_fire_department,'Event')]),
])),
const SizedBox(height:12),
Container(decoration:profilBox(),child:Column(children:[
profilItem(context,Icons.workspace_premium,'Level','Lv.$levelKu'),
profilItem(context,Icons.chair,'Dekorku','Koleksi dan VIP'),
profilItem(context,Icons.groups,'My Agent','Komisi 4% sampai 12%'),

if(sayaHost||userIdKu==6666)profilItem(context,Icons.mic,'Pusat Host','Lihat Statistik'),if(!sayaHost&&userIdKu!=6666)profilItem(context,Icons.verified_user,'Verifikasi',statusHostKu=='menunggu'?'Menunggu persetujuan':'Daftar jadi Host'),
profilItem(context,Icons.storefront,'Toko',''),
      profilItem(context,Icons.help,'Bantuan',''),
profilItem(context,Icons.policy,'Kebijakan Host',''),
profilItem(context,Icons.settings,'Pengaturan',''),
profilItem(context,Icons.language,'Bahasa','Indonesia'),
profilItem(context,Icons.notifications,'Notifikasi',''),
profilItem(context,Icons.lock,'Privasi',''),
])),
const SizedBox(height:24),
])),
])));
@override Widget build(BuildContext context){
final pages=[homePage(),jelajahPage(),homePage(),pesanPage(),profilePage(context)];
return Scaffold(body:AnimatedSwitcher(duration:const Duration(milliseconds:350),transitionBuilder:(c,a)=>FadeTransition(opacity:a,child:SlideTransition(position:Tween(begin:const Offset(0,0.04),end:Offset.zero).animate(a),child:c)),child:KeyedSubtree(key:ValueKey(tab),child:pages[tab])),bottomNavigationBar:BottomNavigationBar(showSelectedLabels:false,showUnselectedLabels:false,iconSize:24,
currentIndex:tab,type:BottomNavigationBarType.fixed,backgroundColor:Colors.white,
selectedItemColor:const Color(0xFFFF2E7E),unselectedItemColor:const Color(0xFF9A9AB0),
onTap:(i)async{if(i==2&&!sayaHost){await muatId();if(!mounted)return;}if(i==2&&!sayaHost){Navigator.push(context,MaterialPageRoute(builder:(_)=>DaftarHostPage()));}else if(i==2){Navigator.push(context,MaterialPageRoute(builder:(_)=>PersiapanPage(onMulaiParty:(judul,kursi,audio){Navigator.pop(context);bukaParty(judul,kursi,audio);},onMulai:(cover,judul,efek){efekSaya=efek;Navigator.pop(context);bukaRoom(Host(namaProfil.value.isNotEmpty?namaProfil.value:'Host$userIdKu',0,judul,cover:cover,fotoProfil:fotoProfil.value,ownerId:userIdKu,namaTampil:namaProfil.value),true);})));}else{setState(()=>tab=i);}},
items:[
BottomNavigationBarItem(icon:Opacity(opacity:.45,child:Image.asset('assets/images/icon_home.webp',width:30,height:30)),activeIcon:Image.asset('assets/images/icon_home.webp',width:34,height:34),label:'Home'),
BottomNavigationBarItem(icon:Opacity(opacity:.45,child:Image.asset('assets/images/icon_jelajah.webp',width:30,height:30)),activeIcon:Image.asset('assets/images/icon_jelajah.webp',width:34,height:34),label:'Jelajah'),
BottomNavigationBarItem(icon:Image.asset('assets/images/icon_live.webp',width:46,height:46),activeIcon:Image.asset('assets/images/icon_live.webp',width:50,height:50),label:'GO LIVE'),
BottomNavigationBarItem(icon:Opacity(opacity:.45,child:Image.asset('assets/images/icon_pesan.webp',width:30,height:30)),activeIcon:Image.asset('assets/images/icon_pesan.webp',width:34,height:34),label:'Pesan'),
BottomNavigationBarItem(icon:Opacity(opacity:.45,child:Image.asset('assets/images/icon_profil.webp',width:30,height:30)),activeIcon:Image.asset('assets/images/icon_profil.webp',width:34,height:34),label:'Profil')]));
}
@override
void dispose() {
  if (_topupChannel != null) {
    Supabase.instance.client.removeChannel(_topupChannel);
    _topupChannel = null;
  }
  super.dispose();
}
}


int angkaStar(dynamic v)=>v is num?v.toInt():(int.tryParse('${v??''}')??0);
bool boolStar(dynamic v)=>v==true||v=='true';
String teksStar(dynamic v)=>v?.toString()??'';
Map<String,dynamic>? mapStar(dynamic r){if(r is Map)return Map<String,dynamic>.from(r);if(r is List&&r.isNotEmpty&&r.first is Map)return Map<String,dynamic>.from(r.first as Map);return null;}

Widget bannerHostStar(BuildContext context)=>GestureDetector(
  onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const HostStarPage())),
  child:Container(
    height:92,width:double.infinity,padding:const EdgeInsets.all(14),
    decoration:BoxDecoration(borderRadius:BorderRadius.circular(14),gradient:const LinearGradient(colors:[Color(0xFF3B0A6D),Color(0xFFFF2E7E),Color(0xFFFFB800)])),
    child:const Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisAlignment:MainAxisAlignment.center,children:[
      Text('INGIN JADI HOST STAR?',style:TextStyle(color:Colors.white,fontSize:18,fontWeight:FontWeight.w900)),
      SizedBox(height:4),
      Text('Live siang 1 jam + malam 2 jam, dapat Rp25.000 per hari',style:TextStyle(color:Colors.white,fontSize:12,fontWeight:FontWeight.bold)),
      Text('Klik untuk lihat syarat',style:TextStyle(color:Colors.white70,fontSize:11)),
    ]),
  ),
);

Widget hostStarRewardCard()=>const HostStarRewardCard();

class HostStarRewardCard extends StatefulWidget{
  const HostStarRewardCard({super.key});
  @override State<HostStarRewardCard> createState()=>_HostStarRewardCardState();
}

class _HostStarRewardCardState extends State<HostStarRewardCard>{
  Map<String,dynamic>? d;
  bool proses=false;

  @override void initState(){super.initState();muat();}

  Future<void> muat()async{
    try{
      final r=await supa('POST','rpc/syarat_host_star',{});
      if(!mounted)return;
      setState(()=>d=mapStar(r));
    }catch(_){}
  }

  Future<void> klaim(String sesi)async{
    if(proses)return;
    setState(()=>proses=true);
    try{
      final r=mapStar(await supa('POST','rpc/klaim_host_star',{'p_sesi':sesi}));
      if(!mounted)return;
      final pesan=teksStar(r?['pesan']);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(pesan.isEmpty?'Claim diproses':pesan)));
      await muat();
    }catch(e){
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Gagal claim: $e')));
    }finally{
      if(mounted)setState(()=>proses=false);
    }
  }

  Widget baris(String judul,String sub,int menit,int target,String hadiah,bool sudah,String sesi){
    final cukup=menit>=target;
    return Padding(
      padding:const EdgeInsets.only(top:12),
      child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Row(children:[
          Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text(judul,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900)),
            Text('$sub - $menit/$target menit - $hadiah',style:const TextStyle(color:Colors.white70,fontSize:12)),
          ])),
          ElevatedButton(
            onPressed:(!sudah&&cukup&&!proses)?()=>klaim(sesi):null,
            style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFFFF2E7E),foregroundColor:Colors.white),
            child:Text(sudah?'Sudah Claim':cukup?'Claim':'Belum Cukup'),
          ),
        ]),
        const SizedBox(height:6),
        LinearProgressIndicator(value:target==0?0:(menit/target).clamp(0.0,1.0),minHeight:7,backgroundColor:Colors.white24,color:const Color(0xFFFFC24B)),
      ]),
    );
  }

  @override Widget build(BuildContext context){
    if(d==null||!boolStar(d?['is_host_star']))return const SizedBox.shrink();
    return Container(
      margin:const EdgeInsets.only(bottom:12),padding:const EdgeInsets.all(14),
      decoration:BoxDecoration(borderRadius:BorderRadius.circular(16),gradient:const LinearGradient(colors:[Color(0xFF3B0A6D),Color(0xFFB5179E)])),
      child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        const Text('HOST STAR',style:TextStyle(color:Colors.white,fontSize:17,fontWeight:FontWeight.w900)),
        const Text('Bonus harian total Rp25.000. Sesi siang dan malam tidak bisa saling menambal.',style:TextStyle(color:Colors.white70,fontSize:12)),
        const SizedBox(height:4),
        const Text('Target evaluasi: gift masuk rata-rata 150.000 diamond per hari, dinilai tiap 7 hari.',style:TextStyle(color:Color(0xFFFFD76A),fontSize:12,fontWeight:FontWeight.bold)),
        baris('Live Siang','Sebelum 18.00 WIB',angkaStar(d?['menit_siang']),60,'30.000 poin',boolStar(d?['klaim_siang']),'siang'),
        baris('Live Malam','Mulai 18.00 WIB',angkaStar(d?['menit_malam']),120,'70.000 poin',boolStar(d?['klaim_malam']),'malam'),
      ]),
    );
  }
}

class HostStarPage extends StatefulWidget{
  const HostStarPage({super.key});
  @override State<HostStarPage> createState()=>_HostStarPageState();
}

class _HostStarPageState extends State<HostStarPage>{
  Map<String,dynamic>? d;
  bool muat=true;
  bool proses=false;
  bool setujuJadwal=false;
  bool setujuMakeupCover=false;
  bool setujuEksklusif=false;

  @override void initState(){super.initState();muatData();}

  Future<void> muatData()async{
    if(mounted)setState(()=>muat=true);
    try{
      final r=await supa('POST','rpc/syarat_host_star',{});
      if(!mounted)return;
      setState((){d=mapStar(r);muat=false;});
    }catch(_){
      if(mounted)setState(()=>muat=false);
    }
  }

  Future<void> daftar()async{
    if(proses)return;
    setState(()=>proses=true);
    try{
      final r=mapStar(await supa('POST','rpc/daftar_host_star',{
        'p_setuju_jadwal':setujuJadwal,
        'p_setuju_makeup_cover':setujuMakeupCover,
        'p_setuju_eksklusif':setujuEksklusif,
      }));
      if(!mounted)return;
      final pesan=teksStar(r?['pesan']);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(pesan.isEmpty?'Pengajuan diproses':pesan)));
      await muatData();
    }catch(e){
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Gagal daftar: $e')));
    }finally{
      if(mounted)setState(()=>proses=false);
    }
  }

  Widget barisSyarat(String judul,String nilai,bool lolos)=>Padding(
    padding:const EdgeInsets.symmetric(vertical:7),
    child:Row(children:[
      Icon(lolos?Icons.check_circle:Icons.radio_button_unchecked,color:lolos?Colors.greenAccent:Colors.white38,size:22),
      const SizedBox(width:10),
      Expanded(child:Text(judul,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold))),
      Text(nilai,style:TextStyle(color:lolos?Colors.greenAccent:Colors.white60,fontWeight:FontWeight.w900)),
    ]),
  );

  Widget persetujuan(String judul,bool nilai,ValueChanged<bool?> ubah)=>CheckboxListTile(
    value:nilai,onChanged:ubah,contentPadding:EdgeInsets.zero,
    activeColor:const Color(0xFFFF2E7E),checkColor:Colors.white,
    controlAffinity:ListTileControlAffinity.leading,
    title:Text(judul,style:const TextStyle(color:Colors.white,fontSize:13)),
  );

  @override Widget build(BuildContext context){
    final star=boolStar(d?['is_host_star']);
    final semua=boolStar(d?['semua_lolos']);
    final status=teksStar(d?['pengajuan_status']);
    final alasan=teksStar(d?['pengajuan_alasan']);
    final bisaDaftar=semua&&setujuJadwal&&setujuMakeupCover&&setujuEksklusif&&!star&&status!='menunggu';

    return Scaffold(
      backgroundColor:const Color(0xFF12071F),
      appBar:AppBar(backgroundColor:const Color(0xFF12071F),elevation:0,iconTheme:const IconThemeData(color:Colors.white),title:const Text('Host Star',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w900)),centerTitle:true),
      body:muat
        ? const Center(child:CircularProgressIndicator(color:Color(0xFFFF2E7E)))
        : d==null
          ? Center(child:Column(mainAxisSize:MainAxisSize.min,children:[
              const Text('Gagal memuat syarat Host Star',style:TextStyle(color:Colors.white)),
              const SizedBox(height:12),
              ElevatedButton(onPressed:muatData,child:const Text('Coba Lagi')),
            ]))
          : ListView(padding:const EdgeInsets.all(16),children:[
              Container(
                padding:const EdgeInsets.all(16),
                decoration:BoxDecoration(borderRadius:BorderRadius.circular(16),gradient:const LinearGradient(colors:[Color(0xFF3B0A6D),Color(0xFFFF2E7E),Color(0xFFFFB800)])),
                child:const Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                  Text('HOST STAR',style:TextStyle(color:Colors.white,fontSize:22,fontWeight:FontWeight.w900)),
                  SizedBox(height:6),
                  Text('Siang live 60 menit sebelum 18.00 WIB: claim 30.000 poin',style:TextStyle(color:Colors.white,fontWeight:FontWeight.bold)),
                  Text('Malam live 120 menit mulai 18.00 WIB: claim 70.000 poin',style:TextStyle(color:Colors.white,fontWeight:FontWeight.bold)),
                  Text('Total Rp25.000 per hari, tanpa syarat gift.',style:TextStyle(color:Colors.white70,fontSize:12)),
                ]),
              ),
              const SizedBox(height:16),
              Container(
                padding:const EdgeInsets.all(14),
                decoration:BoxDecoration(color:const Color(0xFF1E0B33),borderRadius:BorderRadius.circular(16),border:Border.all(color:const Color(0xFFFFC24B))),
                child:const Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                  Text('Target Evaluasi Host Star',style:TextStyle(color:Color(0xFFFFD76A),fontSize:16,fontWeight:FontWeight.w900)),
                  SizedBox(height:8),
                  Text('• Live siang 60 menit sebelum 18.00 WIB\n• Live malam 120 menit mulai 18.00 WIB\n• Target gift masuk rata-rata 150.000 diamond per hari\n• Makeup rapi, cover bagus, penampilan sesuai standar\n• Dilarang live di aplikasi lain\n• Dilarang gift palsu atau muter diamond\n• Masa percobaan 14 hari, evaluasi tiap 7 hari\n• Satu hari sepi tidak langsung dicabut, yang dinilai rata-rata 7 hari\n• Di bawah 100.000 diamond per hari, sering bolong jadwal, atau penampilan menurun bisa kena peringatan sampai dicabut',style:TextStyle(color:Colors.white70,fontSize:12,height:1.45)),
                ]),
              ),
              const SizedBox(height:16),
              if(star)Container(
                padding:const EdgeInsets.all(14),
                decoration:BoxDecoration(color:const Color(0xFF123D2A),borderRadius:BorderRadius.circular(14)),
                child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                  const Text('Kamu sudah jadi Host Star',style:TextStyle(color:Colors.greenAccent,fontWeight:FontWeight.w900,fontSize:16)),
                  const Text('Tugas siang dan malam otomatis muncul di Pusat Reward.',style:TextStyle(color:Colors.white70,fontSize:12)),
                  const SizedBox(height:10),
                  ElevatedButton(onPressed:(){final m=ScaffoldMessenger.of(context);Navigator.pop(context);m.showSnackBar(const SnackBar(content:Text('Tugas Host Star ada di menu Hadiah')));},style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFFFF2E7E),foregroundColor:Colors.white),child:const Text('Buka Pusat Reward')),
                ]),
              ),
              if(status=='menunggu')Container(
                padding:const EdgeInsets.all(14),
                decoration:BoxDecoration(color:const Color(0xFF3A2A00),borderRadius:BorderRadius.circular(14)),
                child:const Text('Pengajuan kamu sedang diperiksa admin. Admin juga memeriksa penampilan, makeup, dan cover live.',style:TextStyle(color:Color(0xFFFFD76A),fontWeight:FontWeight.bold)),
              ),
              if(status=='ditolak'&&!star)Container(
                padding:const EdgeInsets.all(14),
                decoration:BoxDecoration(color:const Color(0xFF4A1020),borderRadius:BorderRadius.circular(14)),
                child:Text('Pengajuan sebelumnya ditolak: $alasan',style:const TextStyle(color:Color(0xFFFFB3C6),fontWeight:FontWeight.bold)),
              ),
              const SizedBox(height:18),
              const Text('Syarat Wajib',style:TextStyle(color:Colors.white,fontSize:16,fontWeight:FontWeight.w900)),
              const SizedBox(height:8),
              Container(
                padding:const EdgeInsets.symmetric(horizontal:14,vertical:8),
                decoration:BoxDecoration(color:const Color(0xFF1E0B33),borderRadius:BorderRadius.circular(16)),
                child:Column(children:[
                  barisSyarat('Verifikasi host disetujui',boolStar(d?['terverifikasi'])?'Lolos':'Belum',boolStar(d?['terverifikasi'])),
                  barisSyarat('Level Host minimal Lv.5','Lv.${angkaStar(d?['level_host'])}/5',angkaStar(d?['level_host'])>=5),
                  barisSyarat('Akun host minimal 7 hari','${angkaStar(d?['akun_hari'])}/7 hari',angkaStar(d?['akun_hari'])>=7),
                  barisSyarat('Total live minimal 20 jam','${(angkaStar(d?['total_menit'])/60).toStringAsFixed(1)}/20 jam',angkaStar(d?['total_menit'])>=1200),
                  barisSyarat('Live 5 hari dalam 7 hari terakhir','${angkaStar(d?['hari_live_7'])}/5 hari',angkaStar(d?['hari_live_7'])>=5),
                  barisSyarat('Check-in penonton minimal 50','${angkaStar(d?['checkin_total'])}/50',angkaStar(d?['checkin_total'])>=50),
                  barisSyarat('Follower minimal 100','${angkaStar(d?['follower'])}/100',angkaStar(d?['follower'])>=100),
                ]),
              ),
              const SizedBox(height:18),
              const Text('Persetujuan',style:TextStyle(color:Colors.white,fontSize:16,fontWeight:FontWeight.w900)),
              const SizedBox(height:8),
              Container(
                padding:const EdgeInsets.symmetric(horizontal:14,vertical:8),
                decoration:BoxDecoration(color:const Color(0xFF1E0B33),borderRadius:BorderRadius.circular(16)),
                child:Column(children:[
                  persetujuan('Saya bersedia live siang 60 menit sebelum 18.00 WIB dan malam 120 menit mulai 18.00 WIB.',setujuJadwal,(v)=>setState(()=>setujuJadwal=v??false)),
                  persetujuan('Saya bersedia tampil makeup rapi, cover live bagus, dan penampilan sesuai standar Host Star.',setujuMakeupCover,(v)=>setState(()=>setujuMakeupCover=v??false)),
                  persetujuan('Saya bersedia live eksklusif di Kitsune Live selama menjadi Host Star.',setujuEksklusif,(v)=>setState(()=>setujuEksklusif=v??false)),
                ]),
              ),
              const SizedBox(height:18),
              ElevatedButton(
                onPressed:(bisaDaftar&&!proses)?daftar:null,
                style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFFFF2E7E),foregroundColor:Colors.white,padding:const EdgeInsets.symmetric(vertical:15)),
                child:Text(proses?'Mengirim...':star?'Sudah Jadi Host Star':status=='menunggu'?'Menunggu Pemeriksaan Admin':'Daftar Host Star',style:const TextStyle(fontWeight:FontWeight.w900)),
              ),
              if(!semua&&!star)const Padding(
                padding:EdgeInsets.only(top:10),
                child:Text('Tombol daftar aktif setelah semua syarat centang hijau dan semua persetujuan dicentang.',style:TextStyle(color:Colors.white54,fontSize:12),textAlign:TextAlign.center),
              ),
              if(userIdKu==6666)Padding(
                padding:const EdgeInsets.only(top:14),
                child:OutlinedButton(
                  onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const AdminHostStarPage())),
                  style:OutlinedButton.styleFrom(foregroundColor:Colors.white,side:const BorderSide(color:Color(0xFFFF2E7E)),padding:const EdgeInsets.symmetric(vertical:14)),
                  child:const Text('Panel Admin Host Star',style:TextStyle(fontWeight:FontWeight.w900)),
                ),
              ),
            ]),
    );
  }
}

String formatStar(int v)=>v.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'),(m)=>'.');

class AdminHostStarPage extends StatefulWidget{
  const AdminHostStarPage({super.key});
  @override State<AdminHostStarPage> createState()=>_AdminHostStarPageState();
}

class _AdminHostStarPageState extends State<AdminHostStarPage>{
  List pengajuan=[];List aktif=[];bool muat=true;bool proses=false;
  @override void initState(){super.initState();muatData();}

  Future<void> muatData()async{
    if(mounted)setState(()=>muat=true);
    try{
      final r1=mapStar(await supa('POST','rpc/admin_pengajuan_host_star',{}));
      final r2=mapStar(await supa('POST','rpc/admin_daftar_host_star',{}));
      if(!mounted)return;
      setState((){
        pengajuan=r1?['ok']==true?List.from(r1?['data']??[]):[];
        aktif=r2?['ok']==true?List.from(r2?['data']??[]):[];
        muat=false;
      });
      if(r2?['ok']!=true)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(teksStar(r2?['pesan']))));
    }catch(e){
      if(mounted){setState(()=>muat=false);ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Gagal memuat Host Star: $e')));}
    }
  }

  Future<void> putuskan(Map<String,dynamic> item,bool terima,[String? alasan])async{
    if(proses)return;setState(()=>proses=true);
    try{
      final r=mapStar(await supa('POST','rpc/admin_putuskan_host_star',{'p_id':angkaStar(item['id']),'p_terima':terima,'p_alasan':alasan}));
      if(!mounted)return;
      final pesan=teksStar(r?['pesan']);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(pesan.isEmpty?'Keputusan disimpan':pesan)));
      await muatData();
    }catch(e){
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Gagal menyimpan keputusan: $e')));
    }finally{if(mounted)setState(()=>proses=false);}
  }

  Future<void> tolak(Map<String,dynamic> item)async{
    final kontrol=TextEditingController(text:'Penampilan, makeup, atau cover live belum sesuai standar Host Star.');
    final alasan=await showDialog<String>(context:context,builder:(ctx)=>AlertDialog(
      title:const Text('Tolak Host Star'),
      content:TextField(controller:kontrol,maxLines:3,decoration:const InputDecoration(labelText:'Alasan penolakan',border:OutlineInputBorder())),
      actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Batal')),ElevatedButton(onPressed:()=>Navigator.pop(ctx,kontrol.text.trim()),child:const Text('Tolak'))],
    ));
    if(alasan==null)return;
    await putuskan(item,false,alasan.isEmpty?'Penampilan, makeup, atau cover live belum sesuai standar Host Star.':alasan);
  }

  Future<void> cabut(Map<String,dynamic> item)async{
    final nama=teksStar(item['nama']).isEmpty?'Host':teksStar(item['nama']);
    final yakin=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(
      title:const Text('Cabut Host Star'),
      content:Text('$nama ID ${angkaStar(item['user_id'])} akan dicabut dari Host Star. Tugas reward Host Star langsung hilang dan dia tidak bisa claim lagi.'),
      actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Batal')),ElevatedButton(onPressed:()=>Navigator.pop(ctx,true),style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFFFF2E7E),foregroundColor:Colors.white),child:const Text('Cabut'))],
    ));
    if(yakin!=true||proses)return;setState(()=>proses=true);
    try{
      final r=mapStar(await supa('POST','rpc/admin_cabut_host_star',{'p_user_id':angkaStar(item['user_id'])}));
      if(!mounted)return;
      final pesan=teksStar(r?['pesan']);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(pesan.isEmpty?'Host Star dicabut':pesan)));
      await muatData();
    }catch(e){
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Gagal mencabut Host Star: $e')));
    }finally{if(mounted)setState(()=>proses=false);}
  }

  Widget kepala(Map<String,dynamic> item){
    final foto=teksStar(item['foto_profil']);
    return Row(children:[
      CircleAvatar(radius:26,backgroundColor:Colors.purple,backgroundImage:foto.startsWith('http')?NetworkImage(foto):null,child:foto.startsWith('http')?null:const Icon(Icons.person,color:Colors.white)),
      const SizedBox(width:12),
      Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(teksStar(item['nama']).isEmpty?'Host':teksStar(item['nama']),style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:16)),
        Text('ID ${angkaStar(item['user_id'])} - HOST Lv.${angkaStar(item['level_host'])}',style:const TextStyle(color:Colors.white60,fontSize:12)),
      ])),
    ]);
  }

  Widget coverHost(Map<String,dynamic> item){
    final cover=teksStar(item['cover']);
    if(!cover.startsWith('http'))return const SizedBox.shrink();
    return Padding(padding:const EdgeInsets.only(top:12),child:ClipRRect(borderRadius:BorderRadius.circular(12),child:gambarNet(cover,height:160,width:double.infinity,fit:BoxFit.cover,errorBuilder:(_,__,___)=>const SizedBox.shrink())));
  }

  Widget kartuPengajuan(Map<String,dynamic> item)=>Container(
    margin:const EdgeInsets.only(bottom:14),padding:const EdgeInsets.all(14),
    decoration:BoxDecoration(color:const Color(0xFF1E0B33),borderRadius:BorderRadius.circular(16)),
    child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      kepala(item),coverHost(item),const SizedBox(height:12),
      Text('Total live ${(angkaStar(item['total_menit'])/60).toStringAsFixed(1)} jam - Check-in ${angkaStar(item['checkin_total'])} - Follower ${angkaStar(item['follower'])}',style:const TextStyle(color:Colors.white70,fontSize:12)),
      const SizedBox(height:12),
      Row(children:[
        Expanded(child:OutlinedButton(onPressed:proses?null:()=>tolak(item),style:OutlinedButton.styleFrom(foregroundColor:const Color(0xFFFF8FAB),side:const BorderSide(color:Color(0xFFFF2E7E))),child:const Text('Tolak'))),
        const SizedBox(width:10),
        Expanded(child:ElevatedButton(onPressed:proses?null:()=>putuskan(item,true),style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFF00A86B),foregroundColor:Colors.white),child:const Text('Terima'))),
      ]),
    ]),
  );

  Widget kartuAktif(Map<String,dynamic> item){
    final rata=angkaStar(item['rata_gift_7']);final hariEval=angkaStar(item['hari_evaluasi']);
    final status=rata>=150000?'Aman':rata>=100000?'Peringatan':'Di Bawah Target';
    final warna=rata>=150000?Colors.greenAccent:rata>=100000?const Color(0xFFFFD76A):const Color(0xFFFF8FAB);
    return Container(
      margin:const EdgeInsets.only(bottom:14),padding:const EdgeInsets.all(14),
      decoration:BoxDecoration(color:const Color(0xFF1E0B33),borderRadius:BorderRadius.circular(16),border:Border.all(color:warna)),
      child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        kepala(item),coverHost(item),const SizedBox(height:12),
        Text('Status evaluasi: $status${hariEval<7?' - masa percobaan':''}',style:TextStyle(color:warna,fontWeight:FontWeight.w900)),
        const SizedBox(height:6),
        Text('Hari ini siang ${angkaStar(item['menit_siang'])}/60 menit, claim ${boolStar(item['klaim_siang'])?'sudah':'belum'}',style:const TextStyle(color:Colors.white70,fontSize:12)),
        Text('Hari ini malam ${angkaStar(item['menit_malam'])}/120 menit, claim ${boolStar(item['klaim_malam'])?'sudah':'belum'}',style:const TextStyle(color:Colors.white70,fontSize:12)),
        Text('Gift hari ini ${formatStar(angkaStar(item['gift_hari_ini']))} diamond',style:const TextStyle(color:Colors.white70,fontSize:12)),
        Text('Gift 7 hari ${formatStar(angkaStar(item['gift_7_hari']))} diamond, rata-rata ${formatStar(rata)}/hari dari $hariEval hari evaluasi',style:const TextStyle(color:Colors.white70,fontSize:12)),
        Text('Live 7 hari: ${angkaStar(item['hari_live_7'])} hari, ${angkaStar(item['menit_7'])} menit, claim siang ${angkaStar(item['klaim_siang_7'])}x, claim malam ${angkaStar(item['klaim_malam_7'])}x',style:const TextStyle(color:Colors.white70,fontSize:12)),
        Text('Check-in ${angkaStar(item['checkin_total'])} - Follower ${angkaStar(item['follower'])}',style:const TextStyle(color:Colors.white70,fontSize:12)),
        const SizedBox(height:12),
        SizedBox(width:double.infinity,child:OutlinedButton(onPressed:proses?null:()=>cabut(item),style:OutlinedButton.styleFrom(foregroundColor:const Color(0xFFFF8FAB),side:const BorderSide(color:Color(0xFFFF2E7E)),padding:const EdgeInsets.symmetric(vertical:13)),child:const Text('Cabut Host Star',style:TextStyle(fontWeight:FontWeight.w900)))),
      ]),
    );
  }

  @override Widget build(BuildContext context)=>Scaffold(
    backgroundColor:const Color(0xFF12071F),
    appBar:AppBar(backgroundColor:const Color(0xFF12071F),elevation:0,iconTheme:const IconThemeData(color:Colors.white),title:const Text('Panel Host Star',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w900)),centerTitle:true),
    body:muat?const Center(child:CircularProgressIndicator(color:Color(0xFFFF2E7E))):ListView(padding:const EdgeInsets.all(14),children:[
      const Text('Pengajuan Masuk',style:TextStyle(color:Colors.white,fontSize:17,fontWeight:FontWeight.w900)),
      const SizedBox(height:10),
      if(pengajuan.isEmpty)const Padding(padding:EdgeInsets.only(bottom:14),child:Text('Belum ada pengajuan Host Star',style:TextStyle(color:Colors.white60))),
      ...pengajuan.map((e)=>kartuPengajuan(Map<String,dynamic>.from(e as Map))),
      const SizedBox(height:8),
      const Text('Host Star Aktif',style:TextStyle(color:Colors.white,fontSize:17,fontWeight:FontWeight.w900)),
      const SizedBox(height:10),
      if(aktif.isEmpty)const Text('Belum ada Host Star aktif',style:TextStyle(color:Colors.white60)),
      ...aktif.map((e)=>kartuAktif(Map<String,dynamic>.from(e as Map))),
    ]),
  );
}

class BannerGeser extends StatefulWidget{final VoidCallback onTap;const BannerGeser({super.key,required this.onTap});@override State<BannerGeser> createState()=>_BannerGeserState();}
class _BannerGeserState extends State<BannerGeser>{
  static const daftarBanner=['assets/images/banner_join_host.webp','assets/kitsune_banner.webp','assets/images/banner_host_star.webp'];
  final _c=PageController();int _i=0;Timer? _t;
  @override void initState(){super.initState();_t=Timer.periodic(const Duration(seconds:3),(_){if(!mounted||!_c.hasClients)return;_c.animateToPage((_i+1)%daftarBanner.length,duration:const Duration(milliseconds:450),curve:Curves.easeOut);});}
  @override void dispose(){_t?.cancel();_c.dispose();super.dispose();}
  @override Widget build(BuildContext context)=>Column(children:[
    SizedBox(height:118,child:PageView.builder(controller:_c,itemCount:daftarBanner.length,onPageChanged:(i)=>setState(()=>_i=i),itemBuilder:(_,i)=>Padding(padding:const EdgeInsets.symmetric(horizontal:8),child:InkWell(onTap:i==2?()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const HostStarPage())):widget.onTap,child:ClipRRect(borderRadius:BorderRadius.circular(14),child:i==2?Image.asset('assets/images/banner_host_star.webp',width:double.infinity,height:118,fit:BoxFit.cover,errorBuilder:(_,__,___)=>Container(width:double.infinity,padding:const EdgeInsets.symmetric(horizontal:14),decoration:const BoxDecoration(gradient:LinearGradient(colors:[Color(0xFF3B0A6D),Color(0xFFFF2E7E),Color(0xFFFFB800)])),child:const Column(mainAxisAlignment:MainAxisAlignment.center,crossAxisAlignment:CrossAxisAlignment.start,children:[Text('INGIN JADI HOST STAR?',style:TextStyle(color:Colors.white,fontSize:20,fontWeight:FontWeight.w900)),Text('Live siang 1 jam + malam 2 jam, dapat Rp25.000 per hari',style:TextStyle(color:Colors.white,fontSize:12,fontWeight:FontWeight.bold)),Text('Klik untuk lihat syarat',style:TextStyle(color:Colors.white70,fontSize:11))]))):i==1?Image.asset('assets/images/banner_diamond_termurah.webp',width:double.infinity,height:118,fit:BoxFit.cover):Image.asset(daftarBanner[i],width:double.infinity,fit:BoxFit.cover,errorBuilder:(_,__,___)=>Container(color:const Color(0xFFFFD6E4)))))))),
    const SizedBox(height:5),
    Row(mainAxisAlignment:MainAxisAlignment.center,children:List.generate(daftarBanner.length,(i)=>Container(width:_i==i?14:6,height:6,margin:const EdgeInsets.symmetric(horizontal:2),decoration:BoxDecoration(color:_i==i?const Color(0xFFFF2E7E):const Color(0xFFFFC2D6),borderRadius:BorderRadius.circular(3))))),
  ]);
}
String gambarGift(String n){if(n=='Lucky Lonceng')return 'assets/images/lucky_lonceng.webp';if(n=='Lucky Lentera')return 'assets/images/lucky_lentera.webp';if(n=='Lucky Kipas')return 'assets/images/lucky_kipas.webp';if(n=='Lucky Bola Api')return 'assets/images/lucky_bola_api.webp';if(n=='Lucky Cincin')return 'assets/images/lucky_cincin.webp';if(n=='Lucky Tas')return 'assets/images/lucky_tas.webp';if(n=='Lucky Keranjang')return 'assets/images/lucky_keranjang.webp';if(n=='Lucky Rubah')return 'assets/images/lucky_rubah.webp';if(n=='Kitsune Lentera')return 'assets/images/gift_lentera.webp';if(n=='Kitsune Bola Api')return 'assets/images/gift_bola_api.webp';if(n=='Kitsune Sakura')return 'assets/images/gift_sakura.webp';if(n=='Kitsune Bulan')return 'assets/images/gift_bulan.webp';if(n=='Kitsune Torii')return 'assets/images/gift_torii.webp';if(n=='Kitsune Berlian')return 'assets/images/logo_gift_kitsune_berlian.webp';if(n=='Angpau Kitsune')return 'assets/images/gift_angpau_kitsune.webp';const _peta={'Kantong Hoki Rubah':'assets/images/gift_kantong_hoki_rubah.webp','Hujan Sakura':'assets/images/gift_hujan_sakura.webp','Ekor Sakura':'assets/images/gift_ekor_sakura.webp','Bintang Ekor':'assets/images/gift_bintang_ekor.webp','Bulan Kitsune':'assets/images/gift_bulan_kitsune.webp','Lentera Kitsune':'assets/images/gift_lentera_kitsune.webp','Permata Ekor':'assets/images/gift_permata_ekor.webp','Lonceng Rubah':'assets/images/gift_lonceng_rubah.webp','Cermin Rubah':'assets/images/gift_cermin_rubah.webp','Topeng Rubah':'assets/images/gift_topeng_rubah.webp','Sembilan Ekor':'assets/images/gift_sembilan_ekor.webp','Payung Sakura':'assets/images/gift_payung_sakura.webp','Gelang Lonceng':'assets/images/gift_gelang_lonceng.webp','Rubah Emas':'assets/images/gift_rubah_emas.webp','Peti Rubah':'assets/images/gift_peti_rubah.webp','Kipas Sakura':'assets/images/gift_kipas_sakura.webp','Kipas Sembilan Ekor':'assets/images/gift_kipas_sembilan_ekor.webp','Api Rubah':'assets/images/gift_api_rubah.webp','Mahkota Rubah':'assets/images/gift_mahkota_rubah.webp','Torii Sakura':'assets/images/gift_torii_sakura.webp','Keranjang Sakura':'assets/images/gift_keranjang_sakura.webp','Berlian Ekor':'assets/images/gift_berlian_ekor.webp','Angpau Kitsune':'assets/images/gift_angpau_kitsune.webp'};if(_peta.containsKey(n))return _peta[n]!;return 'assets/gift/'+n.split(' ')[0].toLowerCase().replaceAll('kitsune','istana')+'.webp';}
String formatAngka(int n){final t=n.toString();final b=StringBuffer();for(int i=0;i<t.length;i++){if(i>0&&(t.length-i)%3==0)b.write('.');b.write(t[i]);}return b.toString();}

final Map<int,Map<String,String>> _cacheItemDipakai={};
final Map<int,String> _cacheGelembung={};
final ValueNotifier<int> versiItemDipakai=ValueNotifier<int>(0);
String urlItemToko(String kode,String ext)=>'https://live.kitsunelive.my.id/toko/$kode.$ext';
Future<Map<String,String>> itemDipakaiUser(int id)async{
 if(_cacheItemDipakai.containsKey(id))return _cacheItemDipakai[id]!;
 final hasil=<String,String>{};
 try{
  final r=await supa('GET','koleksi_user?user_id=eq.$id&dipakai=eq.true&select=item_kode,berakhir');
  if(r is List){for(final e in r){if(e is Map){final kode='${e['item_kode']??''}';if(kode.isEmpty)continue;final akhir=DateTime.tryParse('${e['berakhir']??''}');if(akhir!=null&&akhir.isBefore(DateTime.now()))continue;final k=kode.toLowerCase();hasil[k.contains('bingkai')||k.contains('frame')?'bingkai':k.contains('skin')?'skin':k.contains('gelembung')||k.contains('bubble')?'gelembung':k.contains('kendaraan')||k.contains('vehicle')?'kendaraan':k.contains('tema')||k.contains('theme')?'tema':k.split('_').first]=kode;}}}
 }catch(_){}
 if(hasil.isNotEmpty)_cacheItemDipakai[id]=hasil;return hasil;
}
Future<void> muatGelembungCache(int id)async{
 if(_cacheGelembung.containsKey(id))return;
 _cacheGelembung[id]='';
 final m=await itemDipakaiUser(id);
 _cacheGelembung[id]=m['gelembung']??'';
 versiItemDipakai.value++;
}
Color warnaMasukLevel(int lv)=>HSLColor.fromAHSL(1,(lv*1.2)%360,0.78,0.56).toColor();
Color warnaMasukLevelGelap(int lv)=>HSLColor.fromAHSL(1,(lv*1.2)%360,0.82,0.42).toColor();
Widget overlayKendaraan(String kode,String nama,{bool penuh=false,int tingkat=0})=>_KendaraanMasuk(kode:kode,nama:nama,penuh:penuh,tingkat:tingkat);
class _KendaraanMasuk extends StatefulWidget{final String kode;final String nama;final bool penuh;final int tingkat;const _KendaraanMasuk({required this.kode,required this.nama,this.penuh=false,this.tingkat=0});@override State<_KendaraanMasuk> createState()=>_KendaraanMasukState();}
class _KendaraanMasukState extends State<_KendaraanMasuk>{
VideoPlayerController? _c;
@override void initState(){super.initState();_siapkan();}
Future<void> _siapkan()async{
 final c=VideoPlayerController.networkUrl(Uri.parse(urlItemToko(widget.kode,'mp4')));_c=c;
 try{await c.initialize().timeout(const Duration(milliseconds:1500));await c.setLooping(false);await c.setVolume(1);if(mounted)await c.play();}catch(_){}
}
@override void dispose(){_c?.dispose();super.dispose();}
@override Widget build(BuildContext context){
 return IgnorePointer(child:RepaintBoundary(child:Align(alignment:Alignment.topCenter,child:SizedBox(height:widget.penuh?double.infinity:250,width:double.infinity,child:Stack(clipBehavior:Clip.none,children:[
  Positioned(top:widget.penuh?MediaQuery.of(context).size.height/2-110:4,left:0,right:0,child:TweenAnimationBuilder<double>(tween:Tween<double>(begin:0,end:1),duration:const Duration(milliseconds:4200),curve:Curves.easeInOutCubic,builder:(_,v,child)=>Transform.translate(offset:Offset(-430+860*v,-(1-(2*v-1).abs())*16),child:child),child:Center(child:gambarNet(urlItemToko(widget.kode,'webp'),width:320,fit:BoxFit.contain,errorBuilder:(_,__,___)=>const SizedBox())))),
  Positioned(left:8,bottom:widget.penuh?188:8,child:TweenAnimationBuilder<double>(tween:Tween<double>(begin:0,end:1),duration:const Duration(milliseconds:480),curve:Curves.easeOutCubic,builder:(_,v,child)=>Transform.translate(offset:Offset(-280*(1-v),0),child:Opacity(opacity:v,child:child)),child:Container(constraints:const BoxConstraints(maxWidth:235),padding:const EdgeInsets.fromLTRB(4,3,12,3),decoration:BoxDecoration(gradient:LinearGradient(colors:[warnaMasukLevel(widget.tingkat),warnaMasukLevelGelap(widget.tingkat)]),borderRadius:BorderRadius.circular(999)),child:Row(mainAxisSize:MainAxisSize.min,children:[CircleAvatar(radius:11,backgroundColor:const Color(0xFFFF2E7E),child:Text(widget.nama.isEmpty?'?':widget.nama[0].toUpperCase(),style:const TextStyle(color:Colors.white,fontSize:11,fontWeight:FontWeight.w900))),const SizedBox(width:6),if(widget.tingkat>0)Padding(padding:const EdgeInsets.only(right:5),child:Row(mainAxisSize:MainAxisSize.min,children:[const Icon(Icons.star,size:13,color:Color(0xFFFFD76A)),Text('${widget.tingkat}',style:const TextStyle(color:Colors.white,fontSize:12,fontWeight:FontWeight.w900))])),Flexible(child:Text.rich(TextSpan(children:[TextSpan(text:widget.nama,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900)),const TextSpan(text:' bergabung',style:TextStyle(color:Colors.white70,fontWeight:FontWeight.w600))]),maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(fontSize:12)))])))),
 ])))));
}
}
Widget bubbleChat(String e){
 if(e.startsWith('\u0001ANGPAU|')||e.startsWith('\u0001GIFT|'))return bubbleChatAsli(e);
 final m=RegExp(r'\[ID(\d+)\]').firstMatch(e);
 if(m==null)return bubbleChatAsli(e);
 final id=int.parse(m.group(1)!);
 return ValueListenableBuilder<int>(valueListenable:versiItemDipakai,builder:(_,__,___){
  final kode=_cacheGelembung[id]??'';
  if(!_cacheGelembung.containsKey(id))muatGelembungCache(id);
  final asli=bubbleChatAsli(e);
  if(kode.isEmpty)return asli;
  return Stack(children:[asli,Positioned.fill(child:IgnorePointer(child:Opacity(opacity:0.55,child:gambarNet(urlItemToko(kode,'webp'),fit:BoxFit.fill,errorBuilder:(_,__,___)=>const SizedBox()))))]);
 });
}

Widget bubbleChatAsli(String e){if(e.startsWith('\u0001ANGPAU|')){try{final d=Map<String,dynamic>.from(jsonDecode(e.substring(8)) as Map);return Container(margin:const EdgeInsets.symmetric(vertical:2),padding:const EdgeInsets.symmetric(horizontal:8,vertical:5),decoration:BoxDecoration(color:const Color(0x8C1E0A3C),borderRadius:BorderRadius.circular(16),border:Border.all(color:const Color(0x66FF2E88))),child:Row(mainAxisSize:MainAxisSize.min,children:[ClipRRect(borderRadius:BorderRadius.circular(5),child:SizedBox(width:24,height:30,child:Transform.scale(scale:1.22,child:Image.asset('assets/images/gift_angpau_kitsune.webp',fit:BoxFit.cover)))),const SizedBox(width:6),Flexible(child:RichText(text:TextSpan(children:[TextSpan(text:'${d['pengirim']} telah mengirim Angpau Global ${formatAngka((d['paket'] as num?)?.toInt()??150000)} diamond. ',style:const TextStyle(color:Colors.white,fontSize:13)),const TextSpan(text:'masuk ke room',style:TextStyle(color:Color(0xFFFF2E88),fontSize:13,fontWeight:FontWeight.w900,decoration:TextDecoration.underline))])))]));}catch(_){}}if(e.startsWith('\u0001GIFT|')){try{final d=Map<String,dynamic>.from(jsonDecode(e.substring(6)) as Map);final giftMentah=d['gift']?.toString()??'';final giftBersih=giftMentah.replaceAll(RegExp(r' x\d+$'),'').split(' ').skip(1).join(' ');final qty=RegExp(r'x(\d+)$').firstMatch(giftMentah)?.group(1)??'1';return Container(margin:const EdgeInsets.symmetric(vertical:2),padding:const EdgeInsets.symmetric(horizontal:8,vertical:4),decoration:BoxDecoration(color:const Color(0x8C1E0A3C),borderRadius:BorderRadius.circular(16),border:Border.all(color:const Color(0x66FFC24B))),child:Row(mainAxisSize:MainAxisSize.min,children:[Container(margin:const EdgeInsets.only(right:6),padding:const EdgeInsets.symmetric(horizontal:6,vertical:1),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF6A1BFF),Color(0xFFFF2E9A)]),borderRadius:BorderRadius.circular(8)),child:Text('Lv.${d['lv']??0}',style:const TextStyle(color:Colors.white,fontSize:10,fontWeight:FontWeight.bold))),Flexible(child:Text('${d['nama']} Dikirim ke ${d['host']}',style:const TextStyle(color:Colors.white,fontSize:13))),const SizedBox(width:4),Image.asset(gambarGift(giftBersih),width:26,height:26,errorBuilder:(_,__,___)=>const SizedBox(width:26)),Flexible(child:Text(' $giftBersih x$qty${d['win']??''}',style:const TextStyle(color:Color(0xFFFFD76A),fontSize:13,fontWeight:FontWeight.bold)))]));}catch(_){}}if(e.startsWith('Selamat datang di ruang'))return Container(margin:const EdgeInsets.symmetric(vertical:4),padding:const EdgeInsets.symmetric(horizontal:6),child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[const LogoRubah(ukuran:24),const SizedBox(width:6),Expanded(child:Text(e,style:const TextStyle(color:Color(0xFF35E0D4),fontSize:13,height:1.35)))]));final m=RegExp(r'\[Lv\.(\d+)\]').firstMatch(e);final lv=m!=null?int.parse(m.group(1)!):(e.startsWith('Kamu:')?levelKu:0);final mv=RegExp(r'\[VIP(\d+)\]').firstMatch(e);final vip=mv!=null?int.parse(mv.group(1)!):(e.startsWith('Kamu:')?vipLevel():0);final teks=e.replaceAll(RegExp(r'\[(Lv\.|VIP|ID)\d+\] ?'),'');if(vip>0)return Container(margin:const EdgeInsets.symmetric(vertical:2),width:(120+teks.replaceAll('[SUPER ADMIN] ','').length*5.5).clamp(165,275).toDouble(),padding:const EdgeInsets.fromLTRB(8,6,12,6),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0x992A0A4A),Color(0x994A148C)]),borderRadius:BorderRadius.circular(18),border:Border.all(color:const Color(0x4DFFC24B))),child:Row(mainAxisSize:MainAxisSize.min,children:[ClipOval(child:Image.asset('assets/images/avatar_vip${vip}_kitsune.webp',width:24,height:24,fit:BoxFit.cover,errorBuilder:(_,__,___)=>const SizedBox(width:24,height:24))),const SizedBox(width:5),Container(margin:const EdgeInsets.only(right:5),padding:const EdgeInsets.symmetric(horizontal:6,vertical:1),decoration:BoxDecoration(color:Colors.black54,borderRadius:BorderRadius.circular(20)),child:Text('VIP$vip',style:const TextStyle(color:Color(0xFFFFD76A),fontSize:10,fontWeight:FontWeight.w900))),Flexible(child:Text(teks.replaceAll('[SUPER ADMIN] ',''),style:const TextStyle(color:Colors.white,fontSize:12,fontWeight:FontWeight.bold,shadows:[Shadow(color:Colors.black,blurRadius:5)])))]));if(lv<20)return Container(margin:const EdgeInsets.symmetric(vertical:2),padding:const EdgeInsets.symmetric(horizontal:8,vertical:4),decoration:BoxDecoration(color:const Color(0x8C1E0A3C),borderRadius:BorderRadius.circular(16),border:Border.all(color:const Color(0x66FFC24B))),child:Row(mainAxisSize:MainAxisSize.min,children:[if(lv>0)Container(margin:const EdgeInsets.only(right:6),padding:const EdgeInsets.symmetric(horizontal:6,vertical:1),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF6A1BFF),Color(0xFFFF2E9A)]),borderRadius:BorderRadius.circular(8)),child:Text('Lv.$lv',style:const TextStyle(color:Colors.white,fontSize:10,fontWeight:FontWeight.bold))),Flexible(child:Text(teks,style:const TextStyle(color:Colors.white,fontSize:13,shadows:[Shadow(color:Color(0x99000000),blurRadius:4)])))]));if(teks.length>(lv>=250?26:34))return Container(margin:const EdgeInsets.symmetric(vertical:2),constraints:const BoxConstraints(maxWidth:285),padding:const EdgeInsets.symmetric(horizontal:8,vertical:5),decoration:BoxDecoration(color:const Color(0x8C1E0A3C),borderRadius:BorderRadius.circular(16),border:Border.all(color:const Color(0x4DFFC24B))),child:Row(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:[Container(margin:const EdgeInsets.only(top:1,right:6),padding:const EdgeInsets.symmetric(horizontal:6,vertical:1),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF6A1BFF),Color(0xFFFF2E9A)]),borderRadius:BorderRadius.circular(8)),child:Text('Lv.$lv',style:const TextStyle(color:Colors.white,fontSize:10,fontWeight:FontWeight.bold))),Flexible(child:Text(teks,style:const TextStyle(color:Colors.white,fontSize:13,shadows:[Shadow(color:Color(0x99000000),blurRadius:4)])))]));const tops=[0.030,0.125,0.215,0.305,0.395,0.485,0.575,0.665,0.755,0.845];final idx=lv>=250?9:lv>=200?8:lv>=150?7:lv>=125?6:lv>=100?5:lv>=90?4:lv>=75?3:lv>=50?2:lv>=35?1:0;final h=idx==9?36.0:30.0;const w=205.0;const imgH=w*2048/1152;
return Container(margin:const EdgeInsets.symmetric(vertical:3),width:w,height:h,child:ClipRRect(borderRadius:BorderRadius.circular(14),child:Stack(children:[Positioned(left:0,right:0,top:-tops[idx]*imgH,height:imgH,child:Image.asset('assets/bubble.webp',fit:BoxFit.fill)),Positioned(left:24,right:idx==9?54:22,top:0,bottom:0,child:Row(children:[Container(padding:const EdgeInsets.symmetric(horizontal:6,vertical:1),decoration:BoxDecoration(color:Colors.black54,borderRadius:BorderRadius.circular(20)),child:Text('Lv.$lv',style:const TextStyle(color:Colors.white,fontSize:10,fontWeight:FontWeight.w900))),const SizedBox(width:5),Expanded(child:Text(teks,maxLines:2,overflow:TextOverflow.ellipsis,style:const TextStyle(color:Colors.white,fontSize:12,fontWeight:FontWeight.bold,shadows:[Shadow(color:Colors.black,blurRadius:5)])))]))])));}
Widget videoSamaHost(lk.VideoTrack track,bool balik){
 return Transform(alignment:Alignment.center,transform:Matrix4.diagonal3Values(balik?-1.0:1.0,1,1),child:lk.VideoTrackRenderer(track,fit:lk.VideoViewFit.cover));
}

Future<void> kartuProfilUmum(BuildContext context,int id,{VoidCallback? onGift})async{if(id!=userIdKu&&userIdKu!=0)supa('POST','rpc/catat_kunjungan',{'p_pemilik':id,'p_pengunjung':userIdKu});
final p=await supa('GET','profil_publik?id=eq.$id&select=id,nama,foto_profil,level,level_host,is_host');
Map profil={};
if(p is List&&p.isNotEmpty)profil=Map<String,dynamic>.from(p.first as Map);
if(!context.mounted)return;
final namaMentah='${profil['nama']??''}'.trim();
final nama=namaMentah.isEmpty?'ID $id':namaMentah;
final foto='${profil['foto_profil']??''}';
final lv=(profil['level'] as num?)?.toInt()??1;
final lvHost=(profil['level_host'] as num?)?.toInt()??1;
final isHost=profil['is_host']==true;
final fPenggemar=await supa('GET','follow_user?diikuti=eq.$id&select=pengikut');
var penggemar=fPenggemar is List?fPenggemar.length:0;
final fIkut=await supa('GET','follow_user?pengikut=eq.$userIdKu&diikuti=eq.$id&select=diikuti');
var diikutiSaya=fIkut is List&&fIkut.isNotEmpty;
final itemKu=await itemDipakaiUser(id);final skinKode=itemKu['skin']??'';final bingkaiKode=itemKu['bingkai']??'';
if(!context.mounted)return;
showModalBottomSheet(context:context,backgroundColor:Colors.transparent,builder:(c)=>StatefulBuilder(builder:(c,setSheet){
Future<void> ubahIkut()async{
if(id==userIdKu)return;
if(diikutiSaya){await supa('DELETE','follow_user?pengikut=eq.$userIdKu&diikuti=eq.$id');diikutiSaya=false;if(penggemar>0)penggemar--;}
else{await supa('POST','follow_user',{'pengikut':userIdKu,'diikuti':id});diikutiSaya=true;penggemar++;}
if(c.mounted)setSheet((){});
}
Future<void> salinId()async{
await Clipboard.setData(ClipboardData(text:'$id'));
if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('ID tersalin')));
}
void menuLain(){
showModalBottomSheet(context:c,builder:(d)=>SafeArea(child:Column(mainAxisSize:MainAxisSize.min,children:[
ListTile(leading:const Icon(Icons.copy),title:const Text('Salin ID'),onTap:(){Navigator.pop(d);salinId();}),
if(id!=userIdKu)ListTile(leading:Icon(diikutiSaya?Icons.person_remove:Icons.person_add),title:Text(diikutiSaya?'Berhenti Mengikuti':'Ikuti'),onTap:(){Navigator.pop(d);ubahIkut();}),
])));
}
Widget lingkaran(IconData ikon,VoidCallback? aksi)=>Material(color:const Color(0xFFF1F1F4),shape:const CircleBorder(),child:InkWell(customBorder:const CircleBorder(),onTap:aksi,child:SizedBox(width:52,height:52,child:Icon(ikon,color:aksi==null?Colors.black26:Colors.black87,size:24))));
Widget pil(String teks,Color warna,IconData ikon)=>Container(padding:const EdgeInsets.symmetric(horizontal:10,vertical:4),decoration:BoxDecoration(color:warna,borderRadius:BorderRadius.circular(20)),child:Row(mainAxisSize:MainAxisSize.min,children:[Icon(ikon,size:13,color:Colors.white),const SizedBox(width:4),Text(teks,style:const TextStyle(color:Colors.white,fontSize:12,fontWeight:FontWeight.w900))]));
return Container(
decoration:BoxDecoration(borderRadius:const BorderRadius.vertical(top:Radius.circular(28)),gradient:skinKode.isEmpty?const LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[Color(0xFFFFE3F0),Color(0xFFFFFFFF)]):null,image:skinKode.isEmpty?null:DecorationImage(image:NetworkImage(urlItemToko(skinKode,'jpg')),fit:BoxFit.cover,colorFilter:ColorFilter.mode(Colors.white.withOpacity(0.45),BlendMode.srcATop))),
padding:const EdgeInsets.fromLTRB(20,18,20,24),
child:Column(mainAxisSize:MainAxisSize.min,children:[
Center(child:Stack(alignment:Alignment.center,children:[Container(padding:const EdgeInsets.all(4),decoration:BoxDecoration(shape:BoxShape.circle,color:Colors.white,border:Border.all(color:const Color(0xFFFFC24B),width:3)),child:CircleAvatar(radius:42,backgroundColor:const Color(0xFFFF5C8A),backgroundImage:foto.startsWith('http')?NetworkImage(foto):null,child:foto.startsWith('http')?null:Text(nama[0].toUpperCase(),style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold,fontSize:34)))),if(bingkaiKode.isNotEmpty)IgnorePointer(child:gambarNet(urlItemToko(bingkaiKode,'webp'),width:120,height:120,fit:BoxFit.contain,errorBuilder:(_,__,___)=>const SizedBox()))])),
const SizedBox(height:10),
Text(nama,textAlign:TextAlign.center,maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(color:Color(0xFF1A1A2E),fontSize:22,fontWeight:FontWeight.w900)),
Row(mainAxisAlignment:MainAxisAlignment.center,children:[
Text('ID: $id',style:const TextStyle(color:Colors.black45,fontSize:13,fontWeight:FontWeight.bold)),
IconButton(icon:const Icon(Icons.copy,size:16,color:Colors.black45),padding:const EdgeInsets.all(4),constraints:const BoxConstraints(),onPressed:salinId),
]),
const SizedBox(height:6),
Wrap(alignment:WrapAlignment.center,spacing:8,children:[
pil('Lv User $lv',const Color(0xFFFF2E7E),Icons.star),
if(isHost)pil('HOST Lv.$lvHost',const Color(0xFF5C8AFF),Icons.bolt),
if(isHost)pil('HOST',const Color(0xFF22B573),Icons.verified),
]),
const SizedBox(height:16),
Container(width:double.infinity,padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(16)),child:Row(children:[
Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
const Text('Fans',style:TextStyle(color:Color(0xFF1A1A2E),fontSize:16,fontWeight:FontWeight.w900)),
Text('Klub Penggemar • $penggemar',style:const TextStyle(color:Colors.black45,fontSize:13)),
])),
Material(color:const Color(0xFFFFE3F0),shape:const CircleBorder(),child:InkWell(customBorder:const CircleBorder(),onTap:id==userIdKu?null:()=>ubahIkut(),child:SizedBox(width:44,height:44,child:Icon(diikutiSaya?Icons.favorite:Icons.favorite_border,color:const Color(0xFFFF2E7E))))),
])),
const SizedBox(height:18),
Row(children:[
lingkaran(diikutiSaya?Icons.person_remove:Icons.person_add,id==userIdKu?null:()=>ubahIkut()),
const SizedBox(width:10),
lingkaran(Icons.chat_bubble,id==userIdKu?null:(){Navigator.pop(c);Navigator.push(context,MaterialPageRoute(builder:(_)=>halamanChatPribadiTop(id,nama)));}),
const SizedBox(width:10),
lingkaran(Icons.more_horiz,menuLain),
const SizedBox(width:12),
Expanded(child:SizedBox(height:52,child:OutlinedButton(
style:OutlinedButton.styleFrom(side:const BorderSide(color:Color(0xFF7C3AED),width:1.5),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(26))),
onPressed:onGift==null?null:(){Navigator.pop(c);onGift();},
child:const Row(mainAxisAlignment:MainAxisAlignment.center,children:[Icon(Icons.card_giftcard,color:Color(0xFF7C3AED)),SizedBox(width:8),Text('Kirim Hadiah',style:TextStyle(color:Color(0xFF7C3AED),fontSize:16,fontWeight:FontWeight.w900))]),
))),
]),
]));
}));
}

Widget halamanChatPribadiTop(int lawanId,String lawanNama){final input=TextEditingController();List rows=[];bool muatAwal=false;bool lagiMuat=false;Timer? tmr;return StatefulBuilder(builder:(context,setS){Future<void> muat()async{final r=await supa('GET','pesan_pribadi?or=(and(dari_id.eq.$userIdKu,ke_id.eq.$lawanId),and(dari_id.eq.$lawanId,ke_id.eq.$userIdKu))&order=created_at.asc&limit=200');if(context.mounted&&r is List&&(r.length!=rows.length||(r.isNotEmpty&&rows.isNotEmpty&&r.last['id']!=rows.last['id'])))setS(()=>rows=r);if(r is List&&r.any((e)=>e['dari_id']!=userIdKu&&e['dibaca']==false))supa('PATCH','pesan_pribadi?dari_id=eq.$lawanId&ke_id=eq.$userIdKu&dibaca=eq.false',{'dibaca':true});}if(!muatAwal){muatAwal=true;lagiMuat=true;muat().whenComplete(()=>lagiMuat=false);tmr=Timer.periodic(const Duration(seconds:3),(_){if(!context.mounted){tmr?.cancel();return;}if(!lagiMuat){lagiMuat=true;muat().whenComplete(()=>lagiMuat=false);}});}return Scaffold(backgroundColor:const Color(0xFFFFF7FA),appBar:AppBar(backgroundColor:Colors.white,elevation:0,iconTheme:const IconThemeData(color:Color(0xFF1A1A2E)),title:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(lawanNama,style:const TextStyle(color:Color(0xFF1A1A2E),fontWeight:FontWeight.w900,fontSize:17)),Text('ID $lawanId',style:const TextStyle(color:Colors.black45,fontSize:12))])),body:Column(children:[Expanded(child:rows.isEmpty?const Center(child:Text('Belum ada pesan. Sapa duluan yuk.')):ListView(padding:const EdgeInsets.all(12),children:[for(final e in rows)Align(alignment:(e['dari_id'] as num?)?.toInt()==userIdKu?Alignment.centerRight:Alignment.centerLeft,child:Container(margin:const EdgeInsets.only(bottom:8),padding:const EdgeInsets.symmetric(horizontal:14,vertical:10),constraints:BoxConstraints(maxWidth:MediaQuery.of(context).size.width*0.75),decoration:BoxDecoration(color:(e['dari_id'] as num?)?.toInt()==userIdKu?const Color(0xFFFF2E7E):Colors.white,borderRadius:BorderRadius.circular(18)),child:Text('${e['isi']}',style:TextStyle(color:(e['dari_id'] as num?)?.toInt()==userIdKu?Colors.white:const Color(0xFF1A1A2E),fontSize:15))))])),Container(color:Colors.white,padding:const EdgeInsets.fromLTRB(12,8,12,12),child:Row(children:[Expanded(child:TextField(controller:input,decoration:InputDecoration(hintText:'Tulis pesan...',filled:true,fillColor:const Color(0xFFFFF0F5),border:OutlineInputBorder(borderRadius:BorderRadius.circular(30),borderSide:BorderSide.none),contentPadding:const EdgeInsets.symmetric(horizontal:16,vertical:10)))),const SizedBox(width:8),CircleAvatar(backgroundColor:const Color(0xFFFF2E7E),child:IconButton(icon:const Icon(Icons.send,color:Colors.white,size:20),onPressed:()async{final isi=input.text.trim();if(isi.isEmpty)return;input.clear();await supa('POST','pesan_pribadi',{'dari_id':userIdKu,'ke_id':lawanId,'isi':isi});muat();}))]))]));});}

class LiveRoom extends StatefulWidget{final Host host;final int diamond;final bool isHost;const LiveRoom({super.key,required this.host,required this.diamond,this.isHost=false});@override State<LiveRoom> createState()=>_LiveRoomState();}
class _LiveRoomState extends State<LiveRoom>{
Future<void> _hostPergi()async{if(!widget.isHost)return;try{await lkRoom?.localParticipant?.setCameraEnabled(false);await lkRoom?.localParticipant?.setMicrophoneEnabled(false);}catch(_){}}
Future<void> _hostBalik()async{if(!widget.isHost||lkRoom==null)return;try{await lkRoom?.localParticipant?.setCameraEnabled(true,cameraCaptureOptions:await OrbitBeauty.cameraOptions(OrbitBeautySettings.of(OrbitBeautyProfile.fairSoft).copyWith(temperature:bSuhu,blemish:bTitik,darkFactor:bGelap,blurRadius:bBlur,lipShade:OrbitMakeupShade.berry,blushShade:OrbitMakeupShade.softPink,smooth:beautyHalus*0.35*bCapSmooth,whiten:beautyCerah*1.12*bCapCerah,rosy:beautyMerah*bKaliMerah>1?1:beautyMerah*bKaliMerah,thinFace:beautyTirus*6*bKaliTirus,sharpen:beautyTajam*1.09*bKaliTajam,glow:beautyCerah*bKaliGlow,eyeBrighten:beautyHalus*bKaliMata,lipTint:beautyMerah*bKaliBibir>1?1:beautyMerah*bKaliBibir,lipGloss:beautyMerah*bKaliLipGloss>1?1:beautyMerah*bKaliLipGloss,eyeDefine:beautyHalus*bKaliEyeDefine,contour:beautyHalus*bKaliContour,highlight:beautyCerah*bKaliHighlight,contrast:beautyHalus*0.6*bKaliKontras,vibrance:beautyCerah*bKaliVibrance,lowLight:beautyCerah*bKaliLowLight),base:lk.CameraCaptureOptions(params:lk.VideoParameters(dimensions:lk.VideoDimensions(720,1280),encoding:lk.VideoEncoding(maxBitrate:br720,maxFramerate:25)))));_cekVideoTerkirim();await lkRoom?.localParticipant?.setMicrophoneEnabled(micOn);final pub=lkRoom?.localParticipant?.videoTrackPublications;if(pub!=null&&pub.isNotEmpty&&mounted)setState(()=>lkTrack=pub.first.track);}catch(_){}}bool kameraFallback=false;int cekKameraKe=0;Future<void> _cekVideoTerkirim()async{if(!widget.isHost||kameraFallback)return;final cek=++cekKameraKe;await Future.delayed(const Duration(seconds:12));if(!mounted||cek!=cekKameraKe||lkRoom==null)return;try{final pub=lkRoom!.localParticipant?.videoTrackPublications;final track=(pub!=null&&pub.isNotEmpty)?pub.first.track:null;num bytes=0;if(track is lk.LocalVideoTrack){final stats=await track.getSenderStats();for(final st in stats){bytes+=(((st as dynamic).bytesSent??0) as num);}}if(bytes>0)return;kameraFallback=true;await lkRoom?.localParticipant?.setCameraEnabled(false);await Future.delayed(const Duration(milliseconds:500));await lkRoom?.localParticipant?.setCameraEnabled(true,cameraCaptureOptions:const lk.CameraCaptureOptions(params:lk.VideoParameters(dimensions:lk.VideoDimensions(540,960),encoding:lk.VideoEncoding(maxBitrate:1200000,maxFramerate:20))));final pub2=lkRoom?.localParticipant?.videoTrackPublications;if(pub2!=null&&pub2.isNotEmpty&&mounted)setState(()=>lkTrack=pub2.first.track);if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Kamera disesuaikan otomatis supaya video terkirim')));}catch(_){}}

late int diamond=widget.diamond;void popupTopUp(){Navigator.push(context,MaterialPageRoute(builder:(_)=>halamanTopUpUmum(diamond)));}
int totalCashbackCombo=0;
int giftMasuk=0;int giftAnimKe=0;int giftAnimAntre=0;DateTime? giftAnimMulai;int botPenonton=50;Timer? timerBot;List<String> namaBot=[];List<String> fotoBot=[];int levelUser=levelKu;int expUser=expKu;List? giftPilih;int jumlahGift=1;List? comboGift;int comboHarga=0;int comboHitung=0;double comboSisa=0;Timer? comboTimer;final comboSisaVN=ValueNotifier<double>(15);final comboHitungVN=ValueNotifier<int>(0);int luckyBannerSeq=0;void Function(void Function())? panelSet;String? giftAnim;Timer? giftTimer;int jackpotSuper=0;int jackpotKe=0;String jackpotKunci='';DateTime? jackpotTerakhir;String jackpotNama='';String jackpotFoto='';Timer? jackpotTimer;void tampilJackpot(int nilai,[String? nama,String? foto,bool paksa=false]){if(!paksa&&nilai<50000)return;final kunci='$nilai|${nama??namaProfil.value}';final sekarang=DateTime.now();if(kunci==jackpotKunci&&jackpotTerakhir!=null&&sekarang.difference(jackpotTerakhir!).inMilliseconds<2500)return;jackpotKunci=kunci;jackpotTerakhir=sekarang;jackpotTimer?.cancel();setState((){jackpotKe++;jackpotSuper=nilai;jackpotNama=(nama==null||nama.isEmpty)?namaProfil.value:nama;jackpotFoto=foto??fotoProfil.value;});suaraJackpot();jackpotTimer=Timer(const Duration(seconds:5),(){if(mounted)setState(()=>jackpotSuper=0);});}int luckyKali=0;int luckyCombo=0;int luckyTime=0;bool eventTampil=true;int luckyHarga=0;String? luckyBanner;String luckyNama='';String luckyFoto='';List rankHost=[];Map rankSaya={};String sesiRank='';int hitungUlangDetik=0;DateTime? rankTerakhir;DateTime? terakhirGift;
static const String _giftEventPrefix='__KITLIVE_GIFT__:';
RealtimeChannel? _giftChannel;RealtimeChannel? _globalChannel;Map<String,dynamic>? bannerGlobal;int bannerGlobalSeq=0;Timer? timerBannerGlobal;
String _giftSenderName='Kamu';
final chat=<String>['Selamat datang! Dilarang konten vulgar, kekerasan, anak di bawah umur, dan cashback uang tunai. Admin memantau 24 jam.'];
final input=TextEditingController();
bool joined=false;bool micOn=true;bool cerminOn=false;double bHalus=beautyHalus;double bCerah=beautyCerah;double bMerah=beautyMerah;double bTajam=beautyTajam;double bTirus=beautyTirus;lk.Room? lkRoom;List<Map<String,dynamic>> permintaanMic=[];Set<int> tamuMicIds={};Map<int,Map<String,dynamic>> tamuMicInfo={};bool mintaMic=false;bool micNyala=false;bool micTamuMode=false;bool hostMenunggu=false;late final AppLifecycleListener pantauHidup=AppLifecycleListener(onHide:()=>_hostPergi(),onPause:()=>_hostPergi(),onResume:()=>_hostBalik());lk.VideoTrack? lkTrack;lk.EventsListener<lk.RoomEvent>? lkListener;
String get kunciRoom=>widget.host.ownerId!=null?'Host${widget.host.ownerId}':widget.host.name;String status='Menyambungkan ke server live...';String? masukBanner;int masukId=0;String masukNama="";int masukLevel=1;bool masukHost=false;int tabChat=0;
List<String> get chatTampil=>chat.where((e)=>tabChat==0?true:tabChat==1?!e.contains('"global":true')&&(e.startsWith('\u0001ANGPAU|')||e.startsWith('Selamat datang')||!e.contains(': ')):e.contains(': ')).toList();Timer? timerMasuk;Timer? timerPeti;Timer? timerHadir;int jmlPenonton=0;List<String> penontonIds=[];Map<int,Map> profilPenonton={};int jumlahCekin=0;bool sudahCekin=false;int jumlahPeti=0;int sisaPetiDetik=300;Timer? timerPetiKu;
Map<String,dynamic>? sesiAngpau;Timer? timerAngpau;Timer? timerHujanPao;Timer? timerGerakAngpau;final frameAngpauVN=ValueNotifier<int>(0);DateTime? gerakAngpauTerakhir;double sisaSpawnAngpau=0;String tandaPillAngpau='';int sisaTungguAngpau=0;bool hujanAngpau=false;bool suaraAngpau=true;int comboAngpau=0;DateTime? tapAngpauTerakhir;Set<int> globalAngpauDilihat={};List<Map<String,dynamic>> amplopAngpau=[];List<Map<String,dynamic>> melayangAngpau=[];int idAmplopAngpau=0;int putaranPollAngpau=0;final acakAngpau=Random();final pemainAngpau=List.generate(6,(_){final p=AudioPlayer();p.setPlayerMode(PlayerMode.lowLatency);p.setReleaseMode(ReleaseMode.stop);return p;});int pemainAngpauKe=0;final kunciLayar=GlobalKey();Timer? timerWajah;DateTime? wajahHilangSejak;Timer? timerSuara;DateTime? suaraHilangSejak;bool popupSuaraTampil=false;DateTime? popupSuaraTerakhir;bool peringatan5=false;bool popupWajahTampil=false;bool roomDimatikan=false;int menitSesi=0;bool sedangCekWajah=false;FaceDetector? detektorWajah;

String kendaraanKode='';String kendaraanNama='';bool kendaraanTampil=false;Timer? timerKendaraan;int kendaraanKe=0;int kendaraanTingkat=0;List<List<Object>> kendaraanAntrean=[];bool kendaraanSibuk=false;Set<int> kursiDikenal={};DateTime waktuMasukParty=DateTime.now();Set<int> penontonDikenal={};DateTime waktuMasukRoom=DateTime.now();
Future<void> tampilKendaraan(int id,String nama,{int tingkat=0})async{
 kendaraanAntrean.add(<Object>[id,nama,tingkat]);
 if(kendaraanSibuk)return;
 kendaraanSibuk=true;
 while(kendaraanAntrean.isNotEmpty&&mounted){
  final a=kendaraanAntrean.removeAt(0);
  var m=await itemDipakaiUser(a[0] as int);
  var k=m['kendaraan']??'';
  if(k.isEmpty){_cacheItemDipakai.remove(a[0] as int);m=await itemDipakaiUser(a[0] as int);k=m['kendaraan']??'';}
  if(k.isEmpty||!mounted)continue;
  timerKendaraan?.cancel();
  setState((){kendaraanKode=k;kendaraanNama=a[1] as String;kendaraanTingkat=a[2] as int;kendaraanTampil=true;kendaraanKe++;});
  await Future.delayed(const Duration(milliseconds:4400));
  if(mounted)setState(()=>kendaraanTampil=false);
  await Future.delayed(const Duration(milliseconds:160));
 }
 kendaraanSibuk=false;
}

void cekKendaraanPenonton(){final sekarang=<int>{};for(final pid in penontonAsli){sekarang.add((pid as num).toInt());}if(DateTime.now().difference(waktuMasukRoom).inSeconds<8){penontonDikenal=sekarang;return;}final baru=sekarang.difference(penontonDikenal);penontonDikenal=sekarang;for(final id in baru){if(id==userIdKu||id<=0)continue;()async{final cacheProfil=profilPenonton[id];final p=cacheProfil==null?await supa('GET','profil_publik?id=eq.$id&select=nama,level'):[cacheProfil];var nama='ID $id';var tingkat=0;if(p is List&&p.isNotEmpty){if('${p.first['nama']??''}'.trim().isNotEmpty)nama='${p.first['nama']}'.trim();tingkat=int.tryParse('${p.first['level']??0}')??0;}await tampilKendaraan(id,nama,tingkat:tingkat);}();}}
void _terapkanVolumeLive(double v){for(final room in [lkRoom,pkRoom]){if(room==null)continue;for(final peserta in room.remoteParticipants.values){for(final pub in peserta.audioTrackPublications){final tr=pub.track;if(tr!=null){try{rtc.Helper.setVolume(v,tr.mediaStreamTrack);}catch(_){}}}}}}
@override void initState(){super.initState();aturVolumeLiveAktif=_terapkanVolumeLive;muatVolume();if(!widget.isHost&&userIdKu!=6666)Future.delayed(const Duration(milliseconds:150),(){if(mounted)tampilKendaraan(userIdKu,namaProfil.value,tingkat:levelKu);});if(!widget.host.isTestRoom){initLiveKit();}else status='ROOM TES GIFT';mulaiHadir();mulaiBot();mulaiAngpau();if(widget.isHost&&!widget.host.isTestRoom){menitSesi=1;supa('POST','rpc/catat_menit_live',{});timerPeti=Timer.periodic(const Duration(minutes:1),(_){if(mounted){menitSesi++;supa('POST','rpc/catat_menit_live',{});}});timerWajah=Timer.periodic(const Duration(seconds:15),(_)=>cekWajah());}muatCekin();mulaiPantauanPK();mulaiBonusPermenit();_sambungRealtimeGift();}


int? pkMatchId;int? pkLawanId;String pkMode='';int pkSkorSaya=0;int pkSkorLawan=0;bool pkHukuman=false;int pkHukumanSisa=0;Timer? pkHukumanTimer;bool pkSayaMenang=false;bool pkHukumanLewat=false;int pkSkorBekuSaya=0;int pkSkorBekuLawan=0;String pkPesanAkhir='';
int pkGiftAwal=0;DateTime? pkMulai;Timer? pkTimer;Timer? pkPoll;
lk.Room? pkRoom;lk.VideoTrack? pkTrack;lk.EventsListener<lk.RoomEvent>? pkListener;
bool pkUndanganTampil=false;

int get pkHostId=>widget.isHost?userIdKu:(widget.host.ownerId??0); int get pkSisaDetik{if(pkMulai==null)return 300;final d=300-DateTime.now().difference(pkMulai!).inSeconds;return d<0?0:(d>300?300:d);} String get pkSisaTeks{final d=pkSisaDetik;return '${(d~/60).toString().padLeft(2,'0')}:${(d%60).toString().padLeft(2,'0')}';}

void mulaiPantauanPK(){
  pkPoll?.cancel();
  pkPoll=Timer.periodic(const Duration(seconds:4),(_){cekStatusPK();if(widget.isHost)cekUndanganPK();});
  cekStatusPK();
}

Future<void> cekStatusPK()async{
  if(pkHostId==0)return;
  final r=await supa('POST','rpc/status_pk',{'p_host':pkHostId});
  if(!mounted||r is! Map)return;
  if(r['status']=='berjalan'){
    final mid=(r['match_id'] as num).toInt();
    final lawan=(r['lawan'] as num).toInt();
    if(pkMatchId!=mid){mulaiPK(mid,lawan,'${r['mode']}');}
    final a=(r['host_a'] as num).toInt();
    if(mounted)setState((){
      pkSkorLawan=((a==pkHostId?r['skor_b']:r['skor_a']) as num?)?.toInt()??0;
    });
  }else if(pkMatchId!=null){
    akhiriPK('PK selesai');
  }
}

Future<void> cekUndanganPK()async{
  if(pkUndanganTampil||pkMatchId!=null)return;
  final r=await supa('GET','pk_undangan?ke_host=eq.$userIdKu&status=eq.menunggu&order=dibuat_pada.desc&limit=1');
  if(!mounted||r is! List||r.isEmpty)return;
  pkUndanganTampil=true;
  final u=r.first;
  showDialog(context:context,barrierDismissible:false,builder:(c)=>AlertDialog(
    title:const Text('Undangan PK'),
    content:Text('${u['nama_pengundang']??'Host'} mengajak kamu PK 5 menit. Terima?'),
    actions:[
      TextButton(onPressed:()async{Navigator.pop(c);pkUndanganTampil=false;
        await supa('POST','rpc/jawab_pk',{'p_undangan':u['id'],'p_terima':false});},
        child:const Text('Tolak')),
      ElevatedButton(onPressed:()async{Navigator.pop(c);pkUndanganTampil=false;
        final hasil=await supa('POST','rpc/jawab_pk',{'p_undangan':u['id'],'p_terima':true});if(hasil is Map&&hasil['ok']==false){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('${hasil['pesan']??'Undangan PK gagal'}')));return;}cekStatusPK();},
        child:const Text('Terima')),
    ]));
}

Future<void> mulaiPK(int matchId,int lawan,String mode)async{
  pkMatchId=matchId;pkLawanId=lawan;pkMode=mode;
  pkSkorSaya=0;pkSkorLawan=0;pkGiftAwal=giftMasuk;pkMulai=null;pkHukuman=false;pkHukumanSisa=0;pkHukumanLewat=false;pkHukumanTimer?.cancel();
  if(mounted)setState((){});
  try{
    final c=HttpClient();c.connectionTimeout=const Duration(seconds:8);
    final req=await c.getUrl(Uri.parse('https://live.kitsunelive.my.id/token?room=kitsune-Host$lawan&identity=${userIdKu}pk&name=${Uri.encodeComponent(namaProfil.value)}&host=0'));
      req.headers.set('apikey',supaKey);req.headers.set('Authorization','Bearer ${Supabase.instance.client.auth.currentSession?.accessToken??supaKey}');
    final resp=await req.close();
    final txt=await resp.transform(utf8.decoder).join().timeout(const Duration(seconds:8));
    final data=jsonDecode(txt);
    final token=data['token']?.toString()??'';
    final url=data['url']?.toString()??data['wsUrl']?.toString()??'';
    if(token.isNotEmpty&&url.isNotEmpty){
      final room=lk.Room(roomOptions:const lk.RoomOptions(adaptiveStream:false,dynacast:false));pkRoom=room;
      pkListener=room.createListener()..on<lk.ParticipantDisconnectedEvent>((e){if(e.participant.identity=='$pkLawanId')cekLawanKeluarPK();})
        ..on<lk.TrackSubscribedEvent>((e){if(e.track is lk.VideoTrack)e.publication.setVideoQuality(lk.VideoQuality.HIGH);if(e.track is lk.AudioTrack){try{rtc.Helper.setVolume(volumeLive,e.track.mediaStreamTrack);}catch(_){}}if(e.track is lk.AudioTrack&&widget.isHost&&mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(duration:const Duration(seconds:10),content:Text('Audio tamu tersambung: ${e.participant.name}')));if(e.track is lk.VideoTrack&&mounted)setState((){pkTrack=e.track as lk.VideoTrack;if(pkMulai==null){pkMulai=DateTime.now();pkGiftAwal=giftMasuk;pkSkorSaya=0;}});});
      await room.connect(url,token);if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(duration:const Duration(seconds:8),content:Text('PK nyambung room lawan, peserta: ${room.remoteParticipants.length}'))); }else if(mounted){ScaffoldMessenger.of(context).showSnackBar(SnackBar(duration:const Duration(seconds:10),content:Text('PK gagal, server token: ${data['error']??'token kosong'}')));} }catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(duration:const Duration(seconds:10),content:Text('PK gagal nyambung: $e')));}
  pkTimer?.cancel();
  int detik=0;
  pkTimer=Timer.periodic(const Duration(seconds:1),(_)async{
    if(!mounted||pkMatchId==null)return;
    detik++;
    if(pkTrack==null&&detik>=20){akhiriPK('Lawan tidak terhubung, PK dibatalkan');return;}
    final skor=giftMasuk-pkGiftAwal;
    if(mounted)setState(()=>pkSkorSaya=skor<0?0:skor);
    if(detik%5==0&&widget.isHost){
      await supa('POST','rpc/update_skor_pk',{'p_match':pkMatchId,'p_host':userIdKu,'p_skor':pkSkorSaya});
    }
    if(pkMulai!=null&&DateTime.now().difference(pkMulai!).inSeconds>=300){
      if(widget.isHost){
        final r=await supa('POST','rpc/selesai_pk',{'p_match':pkMatchId});
        if(r is Map&&r['ok']==false){pkMulai=DateTime.now().subtract(const Duration(seconds:240));if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('${r['pesan']??'PK belum bisa diakhiri'}')));return;}
        if(r is Map&&mounted){
          final menang=(r['pemenang'] as num?)?.toInt()??0;
          akhiriPK(menang==0?'PK seri':(menang==userIdKu?'Kamu menang PK':'Kamu kalah PK'));
          return;
        }
      }
      akhiriPK('PK selesai');
    }
  });
}

int get pkFlexSaya{final t=pkSkorSaya+pkSkorLawan;if(t<=0)return 50;final f=(pkSkorSaya*100/t).round();return f<8?8:(f>92?92:f);}
int get pkFlexLawan=>100-pkFlexSaya;
String get pkWaktuLabel{
  if(pkHukuman)return 'Hukuman 00:${pkHukumanSisa.toString().padLeft(2,'0')}';
  final d=pkSisaDetik;
  return 'PK ${(d~/60).toString().padLeft(2,'0')}:${(d%60).toString().padLeft(2,'0')}';
}
void mulaiHukumanPK(String pesan){
  pkSayaMenang=pkSkorSaya>pkSkorLawan;
  pkPesanAkhir=pesan=='PK selesai'?(pkSayaMenang?'Kamu menang PK':'Kamu kalah PK'):pesan;
  pkSkorBekuSaya=pkSkorSaya;pkSkorBekuLawan=pkSkorLawan;
  pkTimer?.cancel();
  if(!mounted)return;
  setState((){pkHukuman=true;pkHukumanSisa=60;});
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(pkSayaMenang?'MENANG! Lawan terima hukuman 1 menit':'KALAH! Terima hukuman 1 menit'),duration:const Duration(seconds:3)));
  pkHukumanTimer?.cancel();
  pkHukumanTimer=Timer.periodic(const Duration(seconds:1),(t){
    if(!mounted){t.cancel();return;}
    if(pkHukumanSisa<=1){
      t.cancel();
      pkSkorSaya=pkSkorBekuSaya;pkSkorLawan=pkSkorBekuLawan;
      pkHukumanLewat=true;
      akhiriPK(pkPesanAkhir);
    }else{
      setState((){pkHukumanSisa--;pkSkorSaya=pkSkorBekuSaya;pkSkorLawan=pkSkorBekuLawan;});
    }
  });
}
void cekLawanKeluarPK(){final mid=pkMatchId;if(!widget.isHost||mid==null||pkHukuman)return;()async{final r=await supa('POST','rpc/status_pk',{'p_host':userIdKu});if(!mounted||pkMatchId!=mid||pkHukuman)return;if(r is Map&&r['status']=='berjalan'&&(r['match_id'] as num?)?.toInt()==mid){await supa('POST','rpc/selesai_pk',{'p_match':mid});if(mounted&&pkMatchId==mid&&!pkHukuman)akhiriPK('Lawan keluar, PK berakhir');}else if(r is Map&&r['status']=='kosong'){akhiriPK(pkSisaDetik>15?'PK berakhir':'PK selesai');}}();}
void akhiriPK(String pesan){
  if(pkHukumanLewat){pkHukumanLewat=false;}
  else if(pkHukuman){if(pesan=='PK selesai')return;}
  else if((pesan=='Kamu menang PK'||pesan=='Kamu kalah PK'||(pesan=='PK selesai'&&pkSisaDetik<=15))&&pkSkorSaya!=pkSkorLawan){mulaiHukumanPK(pesan);return;}
  pkHukumanTimer?.cancel();pkHukuman=false;pkHukumanSisa=0;
  pkTimer?.cancel();pkListener?.dispose();pkRoom?.disconnect();
  pkRoom=null;pkTrack=null;pkMatchId=null;pkLawanId=null;pkMulai=null;
  if(mounted){setState(()=>{});
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(pesan)));}
}

Future<void> cariPKAcak()async{
  final r=await supa('POST','rpc/cari_pk_acak',{'p_host':userIdKu,'p_nama':namaProfil.value});
  if(!mounted)return;
  if(r is Map&&r['status']=='dapat'){cekStatusPK();}
  else if(r is Map&&r['status']=='gagal'){
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('${r['pesan']??'PK gagal'}')));
  }
  else{
    showDialog(context:context,builder:(c)=>AlertDialog(
      title:const Text('Mencari Lawan PK'),
      content:const Text('Menunggu host lain yang juga mencari PK acak. Kamu tetap bisa live seperti biasa.'),
      actions:[
        TextButton(onPressed:()async{Navigator.pop(c);
          await supa('POST','rpc/batal_antri_pk',{'p_host':userIdKu});},
          child:const Text('Batalkan')),
        ElevatedButton(onPressed:()=>Navigator.pop(c),child:const Text('Tunggu')),
      ]));
  }
}

Future<void> menuPKTeman()async{
  final r=await supa('GET','hosts?select=nama,nama_tampil,owner_id,last_seen&is_live=eq.true&last_seen=gte.${DateTime.now().toUtc().subtract(const Duration(minutes:5)).toIso8601String()}&owner_id=neq.$userIdKu&order=created_at.desc&limit=30');
  if(!mounted)return;
  final daftar=(r is List)?r:[];
  showModalBottomSheet(context:context,builder:(c)=>Container(
    padding:const EdgeInsets.all(16),
    child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:[
      const Text('Undang PK Teman',style:TextStyle(fontSize:17,fontWeight:FontWeight.bold)),
      const SizedBox(height:8),
      if(daftar.isEmpty)const Text('Belum ada host lain yang sedang live.'),
      for(final h in daftar)
        ListTile(
          leading:const CircleAvatar(child:Icon(Icons.person)),
          title:Text(((){final n='${h['nama_tampil']??h['nama']??''}'.trim();return (n.isEmpty||n=='null')?'Host ID ${h['owner_id']}':n;})()),
          subtitle:Text('ID ${h['owner_id']}'),
          trailing:ElevatedButton(onPressed:()async{
            Navigator.pop(c);
            final hasil=await supa('POST','rpc/undang_pk',{'p_dari':userIdKu,'p_ke':h['owner_id'],'p_nama':namaProfil.value});
            if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content:Text(hasil is Map&&hasil['ok']==true?'Undangan PK terkirim':'${hasil is Map?hasil['pesan']:'Undangan gagal'}')));
          },child:const Text('Undang')),
        ),
    ])));
}

void menuPK(){
  if(pkMatchId!=null){
    showDialog(context:context,builder:(c)=>AlertDialog(
      title:const Text('PK Berlangsung'),
      content:Text('Skor kamu ${formatRupiah(pkSkorSaya)}, lawan ${formatRupiah(pkSkorLawan)}.'),
      actions:[
        TextButton(onPressed:()=>Navigator.pop(c),child:const Text('Tutup')),
        ElevatedButton(onPressed:()async{Navigator.pop(c);
          final r=await supa('POST','rpc/selesai_pk',{'p_match':pkMatchId});
          if(r is Map&&r['ok']==false){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('${r['pesan']??'PK tidak bisa diakhiri'}')));return;}
          akhiriPK('PK diakhiri');},
          child:const Text('Akhiri PK')),
      ]));
    return;
  }
  showModalBottomSheet(context:context,builder:(c)=>Container(
    padding:const EdgeInsets.all(16),
    child:Column(mainAxisSize:MainAxisSize.min,children:[
      const Text('Mulai PK 5 Menit',style:TextStyle(fontSize:17,fontWeight:FontWeight.bold)),
      const SizedBox(height:12),
      ListTile(leading:const Icon(Icons.shuffle,color:Color(0xFFC2185B)),
        title:const Text('PK Acak'),
        subtitle:const Text('Sistem carikan lawan, dihitung untuk tugas reward'),
        onTap:(){Navigator.pop(c);cariPKAcak();}),
      ListTile(leading:const Icon(Icons.group,color:Color(0xFFC2185B)),
        title:const Text('PK Teman'),
        subtitle:const Text('Undang host yang sedang live'),
        onTap:(){Navigator.pop(c);menuPKTeman();}),
    ])));
}


Timer? timerBonusMenit;
void mulaiBonusPermenit(){
  if(!widget.isHost)return;
  timerBonusMenit?.cancel();
  timerBonusMenit=Timer.periodic(const Duration(seconds:60),(_)async{
    final r=await supa('POST','rpc/klaim_bonus_permenit',{'p_host':userIdKu});
    if(r is Map&&mounted)setState((){if(r['saldo_diamond']!=null)diamond=(r['saldo_diamond'] as num).toInt();rankSaya={...rankSaya,'rank':r['rank']??rankSaya['rank'],'rate':r['diamond']??0,'poin_gift':r['poin_gift']??rankSaya['poin_gift'],'menit_sesi':r['menit_sesi']??rankSaya['menit_sesi'],'sisa_menit':r['sisa_menit']??rankSaya['sisa_menit'],'sudah_masuk':((rankSaya['sudah_masuk'] as num?)?.toInt()??0)+((r['diamond'] as num?)?.toInt()??0)};sesiRank='${r['sesi']??sesiRank}';});
  });
}

Future<void> initLiveKit()async{
  try{
    if(widget.isHost){final izin=await [Permission.camera,Permission.microphone].request();
      if(izin[Permission.camera]!=PermissionStatus.granted||izin[Permission.microphone]!=PermissionStatus.granted){
        if(mounted)setState(()=>status='Izin kamera/mic ditolak, aktifkan di Pengaturan HP');return;}}
    final c=HttpClient();c.connectionTimeout=const Duration(seconds:8);
    final r=await c.getUrl(Uri.parse('https://live.kitsunelive.my.id/token?room=${Uri.encodeComponent(widget.host.ownerId!=null?'kitsune-Host${widget.host.ownerId}':'kitsune-${widget.host.name}')}&identity=$userIdKu&name=${Uri.encodeComponent(namaProfil.value)}&host=${widget.isHost?1:0}'));
    r.headers.set('apikey',supaKey);
    final sesi=Supabase.instance.client.auth.currentSession?.accessToken??supaKey;
    r.headers.set('Authorization','Bearer $sesi');
    r.headers.set('content-type','application/json');
    final resp=await r.close().timeout(const Duration(seconds:8));
    final txt=await resp.transform(utf8.decoder).join().timeout(const Duration(seconds:8));c.close();
    final data=jsonDecode(txt) as Map;
    final token=data['token']?.toString()??'';
    final url=data['url']?.toString()??'';
    if(token.isEmpty||url.isEmpty){if(mounted)setState(()=>status='Gagal ambil token LiveKit ${resp.statusCode}: $txt');return;}
    pantauHidup;final room=lk.Room(roomOptions:lk.RoomOptions(adaptiveStream:true,dynacast:true,defaultVideoPublishOptions:lk.VideoPublishOptions(simulcast:true,videoCodec:'h264',videoEncoding:lk.VideoEncoding(maxBitrate:br720,maxFramerate:25),videoSimulcastLayers:[lk.VideoParameters(dimensions:lk.VideoDimensions(720,1280),encoding:lk.VideoEncoding(maxBitrate:br720,maxFramerate:25)),lk.VideoParameters(dimensions:lk.VideoDimensions(540,960),encoding:lk.VideoEncoding(maxBitrate:br540,maxFramerate:25)),lk.VideoParameters(dimensions:lk.VideoDimensions(360,640),encoding:lk.VideoEncoding(maxBitrate:br360,maxFramerate:20)),lk.VideoParameters(dimensions:lk.VideoDimensions(180,320),encoding:lk.VideoEncoding(maxBitrate:br180,maxFramerate:12))])));lkRoom=room;
    lkListener=room.createListener()
      ..on<lk.TrackSubscribedEvent>((e){if(e.track is lk.VideoTrack)e.publication.setVideoQuality(lk.VideoQuality.HIGH);if(e.track is lk.AudioTrack){try{rtc.Helper.setVolume(volumeLive,e.track.mediaStreamTrack);}catch(_){}}if(e.track is lk.AudioTrack&&widget.isHost&&mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(duration:const Duration(seconds:10),content:Text('Audio tamu tersambung: ${e.participant.name}')));if(e.track is lk.VideoTrack&&mounted)setState((){lkTrack=e.track as lk.VideoTrack;joined=true;status='Host tersambung';hostMenunggu=false;});})
      ..on<lk.ParticipantConnectedEvent>((e){if(!tamuMicIds.contains(int.tryParse(e.participant.identity)))tampilMasuk(e.participant.identity,e.participant.name);if(widget.isHost&&tamuMicInfo.isNotEmpty){Future.delayed(const Duration(seconds:1),(){_kirimDataRoom({'t':'mic_daftar','id':userIdKu,'daftar':tamuMicInfo.values.toList()});});}})
      ..on<lk.TrackMutedEvent>((e){if(!widget.isHost&&e.publication.source==lk.TrackSource.camera&&mounted)setState(()=>hostMenunggu=true);})
      ..on<lk.TrackUnmutedEvent>((e){if(!widget.isHost&&e.publication.source==lk.TrackSource.camera&&mounted)setState(()=>hostMenunggu=false);})
      ..on<lk.ParticipantDisconnectedEvent>((e){if(e.participant.identity=='${pkLawanId}pk')cekLawanKeluarPK();final idKeluar=int.tryParse(e.participant.identity)??0;final tadiNaikMic=idKeluar>0&&(tamuMicIds.contains(idKeluar)||tamuMicInfo.containsKey(idKeluar)||permintaanMic.any((x)=>x['id'].toString()==idKeluar.toString()));if(mounted)setState((){if(idKeluar>0){permintaanMic.removeWhere((x)=>x['id'].toString()==idKeluar.toString());tamuMicIds.remove(idKeluar);tamuMicInfo.remove(idKeluar);}if(!widget.isHost&&(widget.host.ownerId==null||e.participant.identity==widget.host.ownerId.toString())){lkTrack=null;hostMenunggu=true;status='Host keluar, menunggu lagi...';}});if(widget.isHost&&tadiNaikMic)_kirimDataRoom({'t':'mic_turun','id':idKeluar});})
      ..on<lk.DataReceivedEvent>((e){_terimaDataRoom(e.data);})..on<lk.ActiveSpeakersChangedEvent>((e){if(mounted)setState((){bicaraIds=e.speakers.map((p)=>p.identity).toSet();});});
    await room.connect(url,token);try{await lk.Hardware.instance.setSpeakerphoneOn(true);aturJalurVolumeLive(true);}catch(_){}
    if(widget.isHost){
      await room.localParticipant?.setCameraEnabled(true,cameraCaptureOptions:await OrbitBeauty.cameraOptions(OrbitBeautySettings.of(OrbitBeautyProfile.fairSoft).copyWith(temperature:bSuhu,blemish:bTitik,darkFactor:bGelap,blurRadius:bBlur,lipShade:OrbitMakeupShade.berry,blushShade:OrbitMakeupShade.softPink,smooth:beautyHalus*0.35*bCapSmooth,whiten:beautyCerah*1.12*bCapCerah,rosy:beautyMerah*bKaliMerah>1?1:beautyMerah*bKaliMerah,thinFace:beautyTirus*6*bKaliTirus,sharpen:beautyTajam*1.09*bKaliTajam,glow:beautyCerah*bKaliGlow,eyeBrighten:beautyHalus*bKaliMata,lipTint:beautyMerah*bKaliBibir>1?1:beautyMerah*bKaliBibir,lipGloss:beautyMerah*bKaliLipGloss>1?1:beautyMerah*bKaliLipGloss,eyeDefine:beautyHalus*bKaliEyeDefine,contour:beautyHalus*bKaliContour,highlight:beautyCerah*bKaliHighlight,contrast:beautyHalus*0.6*bKaliKontras,vibrance:beautyCerah*bKaliVibrance,lowLight:beautyCerah*bKaliLowLight),base:lk.CameraCaptureOptions(params:lk.VideoParameters(dimensions:lk.VideoDimensions(720,1280),encoding:lk.VideoEncoding(maxBitrate:br720,maxFramerate:25)))));
      _cekVideoTerkirim();await room.localParticipant?.setMicrophoneEnabled(true,audioCaptureOptions:opsiMicLive);
      final pub=room.localParticipant?.videoTrackPublications;
      if(pub!=null&&pub.isNotEmpty&&mounted)setState(()=>lkTrack=pub.first.track);
    }
    if(mounted)setState((){joined=true;status=widget.isHost?'Kamu LIVE sekarang':'Tersambung, menunggu host...';});if(widget.isHost){Permission.notification.request();const MethodChannel('kitsune/perangkat').invokeMethod('mulaiLiveService').catchError((_)=>null);}else{const MethodChannel('kitsune/perangkat').invokeMethod('aturPiP',true).catchError((_)=>null);}
  }catch(err){if(mounted&&!joined){setState((){lkTrack=null;status='Gagal sambung server live, coba lagi...';});Future.delayed(const Duration(seconds:5),(){if(mounted&&!joined)initLiveKit();});}}
}
Future<void> muatRankHost({bool paksa=false})async{
if(!paksa&&rankTerakhir!=null&&DateTime.now().difference(rankTerakhir!).inSeconds<30)return;
rankTerakhir=DateTime.now();
final r=await supa('POST','rpc/rank_room_host',{'p_host':widget.host.ownerId??userIdKu});
if(r is! Map||!mounted)return;
setState((){rankHost=(r['daftar'] as List?)??[];rankSaya=(r['saya'] as Map?)??{};sesiRank='${r['sesi']??''}';hitungUlangDetik=(r['hitung_ulang_detik'] as num?)?.toInt()??0;});
}
Future<void> bukaRankHost()async{
await muatRankHost(paksa:true);
if(!mounted)return;
final rankNo=(rankSaya['rank'] as num?)?.toInt()??0;
final rate=(rankSaya['rate'] as num?)?.toInt()??0;
final poin=(rankSaya['poin_gift'] as num?)?.toInt()??0;
final menit=(rankSaya['menit_sesi'] as num?)?.toInt()??0;
final sudah=(rankSaya['sudah_masuk'] as num?)?.toInt()??0;
String fmtDetik(int d)=>'${(d~/60).toString().padLeft(2,'0')}:${(d%60).toString().padLeft(2,'0')}';
showModalBottomSheet(context:context,isScrollControlled:true,backgroundColor:const Color(0xFF1E0B33),shape:const RoundedRectangleBorder(borderRadius:BorderRadius.vertical(top:Radius.circular(24))),builder:(c)=>SizedBox(height:MediaQuery.of(c).size.height*.86,child:Padding(padding:const EdgeInsets.fromLTRB(16,16,16,8),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
const Text('EVENT Rank Room Host Harian',style:TextStyle(color:Colors.white,fontSize:20,fontWeight:FontWeight.w900)),
Text('Poin gift 6 menit terakhir - Hitung ulang berikutnya ${fmtDetik(hitungUlangDetik)}',style:const TextStyle(color:Colors.white70,fontSize:12)),
const SizedBox(height:10),
Container(padding:const EdgeInsets.all(12),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF4A0E8F),Color(0xFF1A0A2E)]),borderRadius:BorderRadius.circular(16),border:Border.all(color:const Color(0xFFFFC24B))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
Row(children:[const Text('POSISI ROOM INI',style:TextStyle(color:Color(0xFFFFD76A),fontWeight:FontWeight.w900)),const Spacer(),Text(rankNo>0?'Rank #$rankNo':'Belum masuk Top 50',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900))]),
const SizedBox(height:6),
Text('Rate Sekarang: $rate diamond/menit',style:const TextStyle(color:Colors.white,fontSize:16,fontWeight:FontWeight.w900)),
Text('${formatRupiah(poin)} poin gift - Sudah masuk sesi ini ${formatRupiah(sudah)} diamond - Menit dibayar $menit/240',style:const TextStyle(color:Colors.white70,fontSize:12)),
])),
const SizedBox(height:10),
const Text('00.00-09.00 semua rank 5/menit - 09.00-18.00 Rank 1-10/11-20/21-50: 50/25/10 - 18.00-00.00: 100/50/20. Jam normal hanya Top 50, maks 4 jam per sesi.',style:TextStyle(color:Colors.white70,fontSize:11)),
const SizedBox(height:10),
const Text('RANK 1-50',style:TextStyle(color:Color(0xFFFFD76A),fontWeight:FontWeight.w900)),
const SizedBox(height:8),
Expanded(child:rankHost.isEmpty?const Center(child:Text('Belum ada host masuk rank periode ini',style:TextStyle(color:Colors.white54))):ListView.builder(itemCount:rankHost.length,itemBuilder:(c,i){
final e=rankHost[i] as Map;
final posisi=(e['posisi'] as num?)?.toInt()??i+1;
final rank=(e['rank'] as num?)?.toInt()??posisi;
final poinHost=(e['poin_gift'] as num?)?.toInt()??0;
final rateHost=(e['rate'] as num?)?.toInt()??0;
final foto='${e['foto']??''}';
return Container(margin:const EdgeInsets.only(bottom:8),padding:const EdgeInsets.all(10),decoration:BoxDecoration(color:const Color(0xFF2A1245),borderRadius:BorderRadius.circular(14),border:Border.all(color:rank==1?const Color(0xFFFFC24B):rank==2?Colors.grey.shade300:rank==3?const Color(0xFFCD7F32):Colors.white12)),child:Row(children:[
SizedBox(width:38,child:Text('#$posisi',style:TextStyle(color:rank==1?const Color(0xFFFFD76A):Colors.white,fontSize:16,fontWeight:FontWeight.w900))),
CircleAvatar(radius:20,backgroundColor:Colors.purple,foregroundImage:foto.startsWith('http')?NetworkImage(foto):null,child:const Icon(Icons.person,color:Colors.white)),
const SizedBox(width:10),
Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
Text('${e['nama']??'Host'}',maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold)),
Text('ID ${e['host_id']} - ${formatRupiah(poinHost)} poin gift',style:const TextStyle(color:Colors.white54,fontSize:11)),
])),
Column(crossAxisAlignment:CrossAxisAlignment.end,children:[
Text('$rateHost/menit',style:const TextStyle(color:Color(0xFFFFD76A),fontWeight:FontWeight.w900)),
const Text('diamond',style:TextStyle(color:Colors.white54,fontSize:10)),
]),
]));
})),
]))));
}


Future<void> muatPeti()async{final pid=await ambilPerangkatId();final r=await supa('POST','rpc/status_peti',{'p_perangkat':pid??''});if(r is Map&&mounted)setState(()=>jumlahPeti=(r['jumlah'] as num?)?.toInt()??0);}
Future<void> mulaiPetiKu()async{if(widget.host.ownerId==null)return;await muatPeti();if(!mounted||jumlahPeti>=7)return;final pid=await ambilPerangkatId();final r=await supa('POST','rpc/mulai_peti',{'p_host':widget.host.ownerId,'p_perangkat':pid??''});if(mounted)setState(()=>sisaPetiDetik=300);timerPetiKu?.cancel();timerPetiKu=Timer.periodic(const Duration(seconds:1),(_){if(!mounted){timerPetiKu?.cancel();return;}if(sisaPetiDetik>0)setState(()=>sisaPetiDetik--);else timerPetiKu?.cancel();});}
Future<void> bukaPetiKu()async{final pid=await ambilPerangkatId();final r=await supa('POST','rpc/buka_peti',{'p_host':widget.host.ownerId,'p_perangkat':pid??''});if(!mounted)return;if(r is Map&&r['ok']==true){final d=(r['diamond'] as num).toInt();setState((){diamond+=d;jumlahPeti=(r['jumlah'] as num).toInt();sisaPetiDetik=300;});showDialog(context:context,builder:(_)=>AlertDialog(shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(24)),title:const Text('Peti Terbuka'),content:Column(mainAxisSize:MainAxisSize.min,children:[Image.asset('assets/images/logo_peti_kitsune.webp',width:96,height:96),const SizedBox(height:8),Text('+$d diamond',style:const TextStyle(fontSize:28,fontWeight:FontWeight.w900)),Text('Peti hari ini $jumlahPeti/7',style:const TextStyle(color:Colors.black54))]),actions:[TextButton(onPressed:()=>Navigator.pop(context),child:const Text('Ambil'))]));mulaiPetiKu();}else{ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(r is Map?'${r['pesan']}':'Peti gagal dibuka, coba lagi')));mulaiPetiKu();}}
Widget tombolCekinPeti(){if(sudahCekin&&jumlahPeti>=7)return const SizedBox.shrink();final siap=sudahCekin&&sisaPetiDetik<=0;final mm=(sisaPetiDetik~/60).toString().padLeft(2,'0');final ss=(sisaPetiDetik%60).toString().padLeft(2,'0');return Padding(padding:const EdgeInsets.fromLTRB(8,4,8,2),child:Align(alignment:Alignment.centerLeft,child:GestureDetector(onTap:!sudahCekin?(jumlahCekin>=10?null:cekinRoom):(siap?bukaPetiKu:null),child:Column(mainAxisSize:MainAxisSize.min,children:[Image.asset(sudahCekin?'assets/images/logo_peti_kitsune.webp':'assets/images/logo_kalender_kitsune.webp',width:40,height:40),Container(padding:const EdgeInsets.symmetric(horizontal:6,vertical:1),decoration:BoxDecoration(color:Colors.black54,borderRadius:BorderRadius.circular(999)),child:Text(!sudahCekin?(jumlahCekin>=10?'Penuh':'Check-in $jumlahCekin/10'):(siap?'Buka Peti':'$mm:$ss'),style:TextStyle(color:siap?const Color(0xFFFFD76A):Colors.white,fontSize:10,fontWeight:FontWeight.w900)))]))));}
Future<void> muatCekin()async{if(widget.host.ownerId==null)return;if(widget.isHost){if(mounted)setState(()=>sudahCekin=true);mulaiPetiKu();return;}final pid=await ambilPerangkatId();final r=await supa('POST','rpc/status_cekin',{'p_host':widget.host.ownerId,'p_perangkat':pid??''});if(r is Map&&mounted)setState((){jumlahCekin=(r['jumlah'] as num?)?.toInt()??0;sudahCekin=r['sudah']==true;});if(sudahCekin)mulaiPetiKu();else muatPeti();}
Future<void> cekinRoom()async{final pid=await ambilPerangkatId();final r=await supa('POST','rpc/cekin_room',{'p_host':widget.host.ownerId,'p_perangkat':pid??''});if(!mounted)return;if(r is Map&&r['ok']==true){final d=(r['diamond'] as num).toInt();setState((){sudahCekin=true;jumlahCekin=(r['jumlah'] as num).toInt();diamond+=d;});mulaiPetiKu();showDialog(context:context,builder:(_)=>AlertDialog(shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(24)),title:const Text('Check-in Berhasil'),content:Column(mainAxisSize:MainAxisSize.min,children:[logoBerlian(64),const SizedBox(height:10),Text('+$d diamond',style:const TextStyle(fontSize:28,fontWeight:FontWeight.w900))]),actions:[TextButton(onPressed:()=>Navigator.pop(context),child:const Text('Ambil'))]));}else{ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(r is Map?'${r['pesan']}':'Check-in gagal, coba lagi')));muatCekin();}}

Future<void> cekSuara()async{
if(!mounted||!widget.isHost||roomDimatikan)return;
final lp=lkRoom?.localParticipant;
if(lp==null){suaraHilangSejak=DateTime.now();return;}
if(micOn&&!lp.isMicrophoneEnabled()){suaraHilangSejak=DateTime.now();return;}
final adaSuara=micOn&&lp.isMicrophoneEnabled()&&(lp.isSpeaking||lp.audioLevel>0.005||bicaraIds.contains('$userIdKu'));
if(adaSuara){suaraHilangSejak=DateTime.now();if(popupSuaraTampil&&mounted){popupSuaraTampil=false;Navigator.of(context,rootNavigator:true).pop();}return;}
suaraHilangSejak??=DateTime.now();
final hilang=DateTime.now().difference(suaraHilangSejak!);
if(hilang>=const Duration(minutes:5)){await turunkanHost(alasan:'host tidak ada suara / mic dimute',pesan:'Room telah dimatikan karena 5 menit tidak ada suara bicara host.');return;}
if(hilang>=const Duration(seconds:60)&&!popupSuaraTampil&&(popupSuaraTerakhir==null||DateTime.now().difference(popupSuaraTerakhir!)>=const Duration(minutes:4))){
popupSuaraTampil=true;popupSuaraTerakhir=DateTime.now();
showDialog(context:context,builder:(c)=>AlertDialog(title:const Text('Suara Tidak Ada'),content:const Text('Suara tidak ada, jangan dimute.\n\nBicara lagi sekarang. Kalau 5 menit tidak ada suara bicara, room akan ditutup sistem.'),actions:[TextButton(onPressed:()async{micOn=true;try{await lkRoom?.localParticipant?.setMicrophoneEnabled(true,audioCaptureOptions:opsiMicLive);}catch(_){}if(mounted)setState((){});if(c.mounted)Navigator.pop(c);},child:const Text('Nyalakan Mic')),ElevatedButton(onPressed:()=>Navigator.pop(c),child:const Text('Oke'))])).then((_){popupSuaraTampil=false;});
}
}
Future<void> cekWajah()async{
 if(!mounted||!widget.isHost||roomDimatikan||sedangCekWajah||lkTrack==null)return;
 sedangCekWajah=true;
 try{
  final ctx=kunciLayar.currentContext;if(ctx==null)return;
  final batas=ctx.findRenderObject() as RenderRepaintBoundary;
  final gambar=await batas.toImage(pixelRatio:0.3);
  final png=await gambar.toByteData(format:ui.ImageByteFormat.png);
  if(png==null)return;
  final bytes=png.buffer.asUint8List();
  double terang=255;
  final mentah=await gambar.toByteData(format:ui.ImageByteFormat.rawRgba);
  if(mentah!=null){final d=mentah.buffer.asUint8List();int total=0,n=0;
   for(int i=0;i+2<d.length;i+=400){total+=(d[i]+d[i+1]+d[i+2])~/3;n++;}
   if(n>0)terang=total/n;}
  bool kelihatan=false;String alasanWajah='wajah tidak kelihatan / room gelap';
  if(terang>=18){
   final dir=await getTemporaryDirectory();
   final berkas=File('${dir.path}/cek_wajah.png');
   await berkas.writeAsBytes(bytes,flush:true);
   detektorWajah??=FaceDetector(options:FaceDetectorOptions(performanceMode:FaceDetectorMode.fast,minFaceSize:0.08));
   final wajah=await detektorWajah!.processImage(InputImage.fromFilePath(berkas.path));
   bool adaWajah=wajah.any((w)=>(w.headEulerAngleX??0)>-25);kelihatan=wajah.any((w){final b=w.boundingBox;final lebar=b.width/gambar.width;final tinggi=b.height/gambar.height;final cx=b.center.dx/gambar.width;final cy=b.center.dy/gambar.height;return (w.headEulerAngleX??0)>-25&&lebar>=.16&&lebar<=.82&&tinggi>=.12&&tinggi<=.72&&cx>=.18&&cx<=.82&&cy>=.15&&cy<=.68&&b.left>=-gambar.width*.03&&b.right<=gambar.width*1.03&&b.top>=-gambar.height*.03&&b.bottom<=gambar.height*.98;});if(!kelihatan&&adaWajah)alasanWajah='wajah terlalu dekat / kepotong';
  }
  if(kelihatan){wajahHilangSejak=null;peringatan5=false;if(popupWajahTampil&&mounted){popupWajahTampil=false;Navigator.of(context,rootNavigator:true).pop();}return;}
  wajahHilangSejak??=DateTime.now();
  final hilang=DateTime.now().difference(wajahHilangSejak!);
  if(hilang>=const Duration(minutes:12)){await turunkanHost();return;}
  if(hilang>=const Duration(minutes:5)&&!peringatan5){
   peringatan5=true;
   supa('POST','rpc/peringatan_wajah',{'p_alasan':alasanWajah});
   if(mounted&&!popupWajahTampil){popupWajahTampil=true;showDialog(context:context,barrierDismissible:false,builder:(c)=>AlertDialog(title:const Text('Peringatan Sistem'),content:Text(alasanWajah=='wajah terlalu dekat / kepotong'?'Wajahmu terlalu dekat / kepotong sudah 5 menit.\n\nJauhkan HP dan tampilkan wajah penuh, lalu klik Konfirmasi. Jika 7 menit tidak ada klik, room akan dimatikan sistem.':'Wajah tidak kelihatan / ruangan gelap sudah 5 menit.\n\nKlik Konfirmasi jika kamu masih live dan tampilkan wajahmu. Jika 7 menit tidak ada klik, room akan dimatikan sistem.'),actions:[ElevatedButton(onPressed:(){popupWajahTampil=false;wajahHilangSejak=null;peringatan5=false;Navigator.pop(c);},child:const Text('Konfirmasi'))])).then((_){popupWajahTampil=false;});}
  }
 }catch(_){}finally{sedangCekWajah=false;}
}
Future<void> turunkanHost({String alasan='host tidak kelihatan / room gelap',String pesan='Room telah dimatikan karena peringatan wajah tidak kelihatan / room gelap tidak dikonfirmasi selama 7 menit.'})async{
 if(roomDimatikan)return;roomDimatikan=true;if(popupWajahTampil&&mounted){popupWajahTampil=false;Navigator.of(context,rootNavigator:true).pop();}if(popupSuaraTampil&&mounted){popupSuaraTampil=false;Navigator.of(context,rootNavigator:true).pop();}
 timerBot?.cancel();timerPeti?.cancel();timerWajah?.cancel();timerSuara?.cancel();
 final rRoboh=await supa('POST','rpc/matikan_room_sistem',{'p_menit':menitSesi,'p_alasan':alasan});final jRoboh=(rRoboh is Map)?((rRoboh['jumlah_roboh'] as num?)?.toInt()??0):0;final hangusRoboh=(rRoboh is Map)&&rRoboh['bonus_baru_hangus']==true;
 if(!mounted)return;
 await showDialog(context:context,barrierDismissible:false,builder:(_)=>AlertDialog(title:const Text('Room Dimatikan Sistem'),content:Text('$pesan\n\n${hangusRoboh?'Bonus Host Baru 7 hari hangus permanen karena room sudah 2x dirobohkan sistem. Kamu sekarang Host Reguler.\n\n':jRoboh==1?'Ini roboh ke-1. Satu kali lagi dirobohkan sistem, bonus Host Baru 7 hari hangus permanen.\n\n':''}Kamu bisa live kembali 30 menit kemudian. Durasi sesi ini tidak dihitung.'),actions:[TextButton(onPressed:()=>Navigator.pop(context),child:const Text('OK'))]));
 if(mounted)Navigator.pop(context);
}

void mulaiBot(){
  final acak=Random();
  const awal=['dimas','putri','agus','rendra','sari','budi','rina','fajar','dewi','yoga',
    'nisa','eko','tania','rizki','maya','dedi','lia','hendra','sinta','bayu','ayu','galih',
    'fitri','andi','wulan','irfan','dina','rehan','sekar','taufik'];
  const akhir=['saja','aja','nih','dong','banget','selalu','terus','lagi','dulu','kok'];
  namaBot=List.generate(70,(i){
    final n=awal[acak.nextInt(awal.length)];
    switch(acak.nextInt(4)){
      case 0: return '${n}_${acak.nextInt(90)+10}';
      case 1: return '$n${n.substring(n.length-1)*2}';
      case 2: return '$n.${akhir[acak.nextInt(akhir.length)]}';
      default: return '$n${acak.nextInt(900)+100}';
    }
  });
  fotoBot=[
    'assets/images/level_perunggu.webp','assets/images/level_perak.webp',
    'assets/images/level_emas.webp','assets/images/level_biru.webp',
    'assets/images/level_merah.webp','assets/images/level_hitam_emas.webp',
  ]..shuffle(acak);
  botPenonton=50;
  timerBot?.cancel();
  timerBot=Timer.periodic(const Duration(minutes:5),(_){
    if(!mounted)return;
    final gerak=acak.nextInt(9)-4;
    setState(()=>botPenonton=(botPenonton+gerak).clamp(38,62));
  });
}
Future<void> mulaiHadir()async{if(!widget.isHost){await supa('DELETE','kehadiran?id=eq.$userIdKu');if(userIdKu!=6666)await supa('POST','kehadiran',{'id':'$userIdKu','host':kunciRoom});}hitungHadir();muatRankHost();if(widget.isHost&&liveIdAktif!=null)supa('PATCH','hosts?id=eq.$liveIdAktif',{'last_seen':DateTime.now().toUtc().toIso8601String()});timerHadir=Timer.periodic(Duration(seconds:widget.isHost?5:10),(_){hitungHadir();muatRankHost();if(widget.isHost&&liveIdAktif!=null&&++hbCountKu%2==0)supa('PATCH','hosts?id=eq.$liveIdAktif',{'last_seen':DateTime.now().toUtc().toIso8601String()});});}
Future<void> hitungHadir()async{final r=await supa('GET','kehadiran?host=eq.${Uri.encodeComponent(kunciRoom)}&select=id');if(r is List&&mounted){r.removeWhere((e)=>'${e['id']}'=='6666');final berubahPenonton=r.length!=jmlPenonton;setState((){jmlPenonton=r.length;penontonIds=r.map((e)=>'${e['id']}').toList();});muatProfilPenonton();cekKendaraanPenonton();if(berubahPenonton&&widget.isHost&&liveIdAktif!=null)supa('PATCH','hosts?id=eq.$liveIdAktif',{'penonton':r.length});}}

List<int> get penontonAsli{final ids=penontonIds.map((e)=>int.tryParse(e)??0).where((e)=>e>0).toSet().toList();ids.sort((a,b)=>(a==userIdKu?1:0).compareTo(b==userIdKu?1:0));return ids;}

Future<void> tampilMasuk(String identity,String namaLK)async{final id=int.tryParse(identity.replaceAll(RegExp(r'[^0-9]'),''))??0;if(id==6666)return;if(id>0&&id!=userIdKu&&!profilPenonton.containsKey(id)){final p=await supa('GET','profil_publik?id=eq.$id&select=id,nama,foto_profil,level,level_host,is_host');if(p is List&&p.isNotEmpty&&mounted)setState(()=>profilPenonton[id]=p.first);}if(!mounted)return;setState((){masukId=id;masukHost=!widget.isHost;masukNama=id>0?namaPenonton(id):(namaLK.isNotEmpty?namaLK:'Penonton');if(masukNama.startsWith('ID ')&&namaLK.isNotEmpty)masukNama=namaLK;masukLevel=(profilPenonton[id]?['level'] as num?)?.toInt()??1;masukBanner=masukNama;});timerMasuk?.cancel();timerMasuk=Timer(const Duration(seconds:4),(){if(mounted)setState(()=>masukBanner=null);});if(id>0&&id!=userIdKu){penontonDikenal.add(id);tampilKendaraan(id,masukNama,tingkat:masukLevel);}}
Future<void> muatProfilPenonton()async{final belum=penontonIds.map((e)=>int.tryParse(e)??0).where((id)=>id>0&&!profilPenonton.containsKey(id)).toSet().toList();if(belum.isEmpty)return;final p=await supa('GET','profil_publik?id=in.(${belum.join(',')})&select=id,nama,foto_profil,level,level_host,is_host');if(p is List&&mounted)setState(()=>profilPenonton={...profilPenonton,for(final id in belum)id:{'id':id},for(final e in p)if(e['id'] is num)(e['id'] as num).toInt():e as Map});}
String namaPenonton(int id){final n='${profilPenonton[id]?['nama']??''}'.trim();return n.isEmpty?'ID $id':n;}
Widget avatarAsli(int id,double radius){final f='${profilPenonton[id]?['foto_profil']??''}';return CircleAvatar(radius:radius,backgroundColor:const Color(0xFFFF5C8A),backgroundImage:f.isNotEmpty?NetworkImage(f):null,child:f.isEmpty?Text(namaPenonton(id)[0].toUpperCase(),style:TextStyle(color:Colors.white,fontWeight:FontWeight.bold,fontSize:radius*0.9)):null);}
Widget avatarBaris(int i,double radius){final asli=penontonAsli;if(i<asli.length)return GestureDetector(onTap:()=>kartuProfil(asli[i]),child:avatarAsli(asli[i],radius));return CircleAvatar(radius:radius,backgroundColor:Colors.purple,backgroundImage:fotoBot.isEmpty?null:AssetImage(fotoBot[(i-asli.length)%fotoBot.length]));}

Widget panelPenontonKontribusi(){
 int tab=0;int periode=0;final cache=<int,Future<List>>{};
 Future<List> muatKontribusi(int per)async{
  final hostId=widget.host.ownerId??userIdKu;
  final hari=per==0?1:per==1?7:30;
  final awal=DateTime.now().toUtc().subtract(Duration(days:hari)).toIso8601String();
  final r=await supa('GET','kontribusi_gift?ke_id=eq.$hostId&created_at=gte.$awal&select=dari_id,jumlah&limit=5000');
  final total=<int,int>{};
  if(r is List)for(final e in r){final id=((e['dari_id'] as num?)?.toInt())??0;if(id>0)total[id]=(total[id]??0)+(((e['jumlah'] as num?)?.toInt())??0);}
  final ids=total.keys.toList()..sort((a,b)=>total[b]!.compareTo(total[a]!));
  final profil=<int,Map>{};
  if(ids.isNotEmpty){final pr=await supa('GET','profil_publik?id=in.(${ids.take(100).join(',')})&select=id,nama,foto_profil,level,level_host');if(pr is List)for(final e in pr)profil[((e['id'] as num).toInt())]=Map.from(e);}
  return [for(final id in ids.take(100)){'id':id,'total':total[id],'nama':profil[id]?['nama']??'ID $id','foto':profil[id]?['foto_profil']??'','level':profil[id]?['level']??1,'level_host':profil[id]?['level_host']??0}];
 }
 Widget lencana(String teks,Color warna)=>Container(padding:const EdgeInsets.symmetric(horizontal:8,vertical:2),decoration:BoxDecoration(color:warna,borderRadius:BorderRadius.circular(20)),child:Text(teks,style:const TextStyle(color:Colors.white,fontSize:11,fontWeight:FontWeight.w900)));
 Widget barisPenonton(String nama,String foto,int level,int levelHost,VoidCallback? tap)=>ListTile(onTap:tap,leading:CircleAvatar(radius:24,backgroundColor:const Color(0xFFFFE3EE),backgroundImage:foto.isNotEmpty?NetworkImage(foto):null,child:foto.isEmpty?const Icon(Icons.person,color:Color(0xFFFF2E7E)):null),title:Text(nama,maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(color:Color(0xFF1A1A2E),fontWeight:FontWeight.w800,fontSize:16)),subtitle:Padding(padding:const EdgeInsets.only(top:4),child:Row(children:[lencana('Lv $level',const Color(0xFFFF2E7E)),if(levelHost>0)...[const SizedBox(width:6),lencana('Host $levelHost',const Color(0xFF3B82F6))]])));
 return StatefulBuilder(builder:(context,setS){
  final asli=penontonAsli;
  Widget isiPenonton()=>ListView.builder(itemCount:asli.length+botPenonton,itemBuilder:(_,i){
   if(i<asli.length){final id=asli[i];final pr=profilPenonton[id]??{};return barisPenonton(namaPenonton(id),'${pr['foto_profil']??''}',((pr['level'] as num?)?.toInt())??1,((pr['level_host'] as num?)?.toInt())??0,(){Navigator.pop(context);kartuProfil(id);});}
   final b=i-asli.length;return barisPenonton(namaBot.isEmpty?'Penonton':namaBot[b%namaBot.length],'',b%35+3,b%9,null);
  });
  Widget podium(Map e,int rank,Color warna,double tinggi)=>Expanded(child:Column(mainAxisAlignment:MainAxisAlignment.end,children:[
   Icon(Icons.emoji_events,color:rank==1?const Color(0xFFFFB300):rank==2?const Color(0xFF9E9E9E):const Color(0xFFCD7F32),size:rank==1?30:24),
   CircleAvatar(radius:rank==1?34:28,backgroundColor:const Color(0xFFFFE3EE),backgroundImage:'${e['foto']}'.isNotEmpty?NetworkImage('${e['foto']}'):null,child:'${e['foto']}'.isEmpty?const Icon(Icons.person,color:Color(0xFFFF2E7E)):null),
   const SizedBox(height:6),
   Container(height:tinggi,width:double.infinity,padding:const EdgeInsets.all(8),decoration:BoxDecoration(color:warna,borderRadius:const BorderRadius.vertical(top:Radius.circular(16))),child:Column(children:[
    Text('${e['nama']}',maxLines:1,overflow:TextOverflow.ellipsis,textAlign:TextAlign.center,style:const TextStyle(fontWeight:FontWeight.w900,color:Color(0xFF1A1A2E))),
    const SizedBox(height:4),lencana('Lv ${e['level']}',const Color(0xFF3B82F6)),
    const SizedBox(height:4),Text(formatRupiah(e['total'] as int),style:const TextStyle(fontWeight:FontWeight.w900,color:Color(0xFF7B1FA2))),
   ])),
  ]));
  Widget isiKontribusi()=>Column(children:[
   Padding(padding:const EdgeInsets.fromLTRB(16,4,16,8),child:Container(padding:const EdgeInsets.all(4),decoration:BoxDecoration(color:const Color(0xFFF1F1F4),borderRadius:BorderRadius.circular(30)),child:Row(children:[
    for(int i=0;i<3;i++)Expanded(child:GestureDetector(onTap:()=>setS(()=>periode=i),child:Container(padding:const EdgeInsets.symmetric(vertical:9),decoration:BoxDecoration(color:periode==i?Colors.white:Colors.transparent,borderRadius:BorderRadius.circular(30)),child:Text(['Harian','7 hari terakhir','Bulanan'][i],textAlign:TextAlign.center,style:TextStyle(fontWeight:periode==i?FontWeight.w900:FontWeight.w600,color:periode==i?const Color(0xFF1A1A2E):Colors.black45))))),
   ]))),
   Expanded(child:FutureBuilder<List>(future:cache.putIfAbsent(periode,()=>muatKontribusi(periode)),builder:(c,snap){
    if(!snap.hasData)return const Center(child:CircularProgressIndicator(color:Color(0xFFFF2E7E)));
    final daftar=snap.data!;
    if(daftar.isEmpty)return const Center(child:Text('Belum ada kontribusi. Kirim gift, jadi peringkat 1.',style:TextStyle(color:Colors.black54)));
    final sayaIdx=daftar.indexWhere((e)=>e['id']==userIdKu);
    final sayaTotal=sayaIdx>=0?daftar[sayaIdx]['total'] as int:0;
    return Column(children:[
     if(daftar.length>=3)Padding(padding:const EdgeInsets.fromLTRB(16,8,16,0),child:SizedBox(height:190,child:Row(crossAxisAlignment:CrossAxisAlignment.end,children:[
      podium(daftar[1],2,const Color(0xFFD9F2F2),92),const SizedBox(width:8),
      podium(daftar[0],1,const Color(0xFFFFF0C2),112),const SizedBox(width:8),
      podium(daftar[2],3,const Color(0xFFFFE3C2),82),
     ]))),
     Expanded(child:ListView.builder(itemCount:daftar.length<3?daftar.length:daftar.length-3,itemBuilder:(_,i){
      final idx=daftar.length<3?i:i+3;final e=daftar[idx];
      return ListTile(leading:Row(mainAxisSize:MainAxisSize.min,children:[SizedBox(width:28,child:Text('${idx+1}',style:const TextStyle(fontWeight:FontWeight.w900,color:Colors.black54))),CircleAvatar(radius:22,backgroundColor:const Color(0xFFFFE3EE),backgroundImage:'${e['foto']}'.isNotEmpty?NetworkImage('${e['foto']}'):null,child:'${e['foto']}'.isEmpty?const Icon(Icons.person,color:Color(0xFFFF2E7E)):null)]),
       title:Text('${e['nama']}',maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(color:Color(0xFF1A1A2E),fontWeight:FontWeight.w800)),
       subtitle:Padding(padding:const EdgeInsets.only(top:3),child:Row(children:[lencana('Lv ${e['level']}',const Color(0xFFFF2E7E))])) ,
       trailing:Text(formatRupiah(e['total'] as int),style:const TextStyle(fontWeight:FontWeight.w900,color:Color(0xFF7B1FA2),fontSize:15)),
       onTap:(){Navigator.pop(context);kartuProfil(e['id'] as int);});
     })),
     Container(padding:const EdgeInsets.fromLTRB(16,10,16,16),decoration:const BoxDecoration(border:Border(top:BorderSide(color:Color(0xFFEEEEEE)))),child:Row(children:[
      Text(sayaIdx>=0?'${sayaIdx+1}':'100+',style:const TextStyle(fontWeight:FontWeight.w900,color:Colors.black54)),
      const SizedBox(width:10),
      CircleAvatar(radius:22,backgroundColor:const Color(0xFFFFE3EE),backgroundImage:fotoProfil.value.isNotEmpty?NetworkImage(fotoProfil.value):null,child:fotoProfil.value.isEmpty?const Icon(Icons.person,color:Color(0xFFFF2E7E)):null),
      const SizedBox(width:10),
      Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
       Text(namaProfil.value.isEmpty?'Kamu':namaProfil.value,maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(fontWeight:FontWeight.w900,color:Color(0xFF1A1A2E))),
       Text(sayaTotal>0?'Kontribusi ${formatRupiah(sayaTotal)}':'Kirim gift, masuk peringkat',style:const TextStyle(color:Colors.black45,fontSize:12)),
      ])),
      Text(formatRupiah(sayaTotal),style:const TextStyle(fontWeight:FontWeight.w900,color:Color(0xFF7B1FA2))),
      const SizedBox(width:10),
      ElevatedButton(style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFF9333EA),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(24))),onPressed:(){Navigator.pop(context);panelGift();},child:const Text('Kirim',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w900))),
     ])),
    ]);
   })),
  ]);
  return Container(height:MediaQuery.of(context).size.height*0.74,decoration:const BoxDecoration(color:Colors.white,borderRadius:BorderRadius.vertical(top:Radius.circular(24))),child:Column(children:[
   Padding(padding:const EdgeInsets.fromLTRB(20,18,20,6),child:Row(children:[
    GestureDetector(onTap:()=>setS(()=>tab=0),child:Text('Penonton online (${botPenonton+jmlPenonton})',style:TextStyle(fontSize:17,fontWeight:tab==0?FontWeight.w900:FontWeight.w600,color:tab==0?const Color(0xFF1A1A2E):Colors.black38))),
    const SizedBox(width:22),
    GestureDetector(onTap:()=>setS(()=>tab=1),child:Text('Kontribusi',style:TextStyle(fontSize:17,fontWeight:tab==1?FontWeight.w900:FontWeight.w600,color:tab==1?const Color(0xFF1A1A2E):Colors.black38))),
   ])),
   Expanded(child:tab==0?isiPenonton():isiKontribusi()),
  ]));
 });
}

Widget halamanChatRoom(int lawanId,String lawanNama){final input=TextEditingController();List rows=[];bool muatAwal=false;bool lagiMuat=false;Timer? tmr;return StatefulBuilder(builder:(context,setS){Future<void> muat()async{final r=await supa('GET','pesan_pribadi?or=(and(dari_id.eq.$userIdKu,ke_id.eq.$lawanId),and(dari_id.eq.$lawanId,ke_id.eq.$userIdKu))&order=created_at.asc&limit=200');if(context.mounted&&r is List&&(r.length!=rows.length||(r.isNotEmpty&&rows.isNotEmpty&&r.last['id']!=rows.last['id'])))setS(()=>rows=r);if(r is List&&r.any((e)=>e['dari_id']!=userIdKu&&e['dibaca']==false))supa('PATCH','pesan_pribadi?dari_id=eq.$lawanId&ke_id=eq.$userIdKu&dibaca=eq.false',{'dibaca':true});}if(!muatAwal){muatAwal=true;lagiMuat=true;muat().whenComplete(()=>lagiMuat=false);tmr=Timer.periodic(const Duration(seconds:3),(_){if(!context.mounted){tmr?.cancel();return;}if(!lagiMuat){lagiMuat=true;muat().whenComplete(()=>lagiMuat=false);}});}return Scaffold(backgroundColor:const Color(0xFFFFF7FA),appBar:AppBar(backgroundColor:Colors.white,elevation:0,iconTheme:const IconThemeData(color:Color(0xFF1A1A2E)),title:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(lawanNama,style:const TextStyle(color:Color(0xFF1A1A2E),fontWeight:FontWeight.w900,fontSize:17)),Text('ID $lawanId',style:const TextStyle(color:Colors.black45,fontSize:12))])),body:Column(children:[Expanded(child:rows.isEmpty?const Center(child:Text('Belum ada pesan. Sapa duluan yuk.')):ListView(padding:const EdgeInsets.all(12),children:[for(final e in rows)Align(alignment:(e['dari_id'] as num?)?.toInt()==userIdKu?Alignment.centerRight:Alignment.centerLeft,child:Container(margin:const EdgeInsets.only(bottom:8),padding:const EdgeInsets.symmetric(horizontal:14,vertical:10),constraints:BoxConstraints(maxWidth:MediaQuery.of(context).size.width*0.75),decoration:BoxDecoration(color:(e['dari_id'] as num?)?.toInt()==userIdKu?const Color(0xFFFF2E7E):Colors.white,borderRadius:BorderRadius.circular(18)),child:Text('${e['isi']}',style:TextStyle(color:(e['dari_id'] as num?)?.toInt()==userIdKu?Colors.white:const Color(0xFF1A1A2E),fontSize:15))))])),Container(color:Colors.white,padding:const EdgeInsets.fromLTRB(12,8,12,12),child:Row(children:[Expanded(child:TextField(controller:input,decoration:InputDecoration(hintText:'Tulis pesan...',filled:true,fillColor:const Color(0xFFFFF0F5),border:OutlineInputBorder(borderRadius:BorderRadius.circular(30),borderSide:BorderSide.none),contentPadding:const EdgeInsets.symmetric(horizontal:16,vertical:10)))),const SizedBox(width:8),CircleAvatar(backgroundColor:const Color(0xFFFF2E7E),child:IconButton(icon:const Icon(Icons.send,color:Colors.white,size:20),onPressed:()async{final isi=input.text.trim();if(isi.isEmpty)return;input.clear();await supa('POST','pesan_pribadi',{'dari_id':userIdKu,'ke_id':lawanId,'isi':isi});muat();}))]))]));});}
Future<void> kartuProfil(int id)=>kartuProfilUmum(context,id,onGift:panelGift);

@override void dispose(){if(aturVolumeLiveAktif==_terapkanVolumeLive)aturVolumeLiveAktif=null;aturJalurVolumeLive(false);pantauHidup.dispose();if(widget.isHost){const MethodChannel('kitsune/perangkat').invokeMethod('berhentiLiveService').catchError((_)=>null);}else{const MethodChannel('kitsune/perangkat').invokeMethod('aturPiP',false).catchError((_)=>null);}timerAngpau?.cancel();timerGerakAngpau?.cancel();frameAngpauVN.dispose();timerPeti?.cancel();timerPetiKu?.cancel();timerWajah?.cancel();timerSuara?.cancel();detektorWajah?.close();comboTimer?.cancel();timerHadir?.cancel();timerBonusMenit?.cancel();if(_giftChannel!=null){Supabase.instance.client.removeChannel(_giftChannel!);_giftChannel=null;}timerBannerGlobal?.cancel();if(_globalChannel!=null){Supabase.instance.client.removeChannel(_globalChannel!);_globalChannel=null;}if(!widget.isHost)supa('DELETE','kehadiran?id=eq.$userIdKu');if(widget.isHost&&liveIdAktif!=null)supa('PATCH','hosts?id=eq.$liveIdAktif',{'is_live':false});timerMasuk?.cancel();if(widget.isHost){if(pkMatchId!=null)supa('POST','rpc/selesai_pk',{'p_match':pkMatchId});supa('POST','rpc/batal_antri_pk',{'p_host':userIdKu});}pkTimer?.cancel();pkPoll?.cancel();pkListener?.dispose();pkRoom?.disconnect();lkListener?.dispose();lkRoom?.disconnect();input.dispose();super.dispose();}
Widget videoArea(){
if(widget.host.isTestRoom){
return const Center(
child:Column(
mainAxisSize:MainAxisSize.min,
children:[
Icon(Icons.card_giftcard,color:Color(0xFFFFC24B),size:58),
SizedBox(height:12),
Text('ROOM TES GIFT',style:TextStyle(color:Color(0xFFFFC24B),fontSize:20,fontWeight:FontWeight.bold)),
SizedBox(height:6),
Text('Room pengujian hadiah dan chat.\nTidak ada siaran video.',textAlign:TextAlign.center,style:TextStyle(color:Colors.white70)),
],
),
);
}
if(lkTrack==null)return Center(child:(status.contains('gagal')||status.contains('keluar'))?Text(status,textAlign:TextAlign.center,style:const TextStyle(color:Colors.white70)):Column(mainAxisSize:MainAxisSize.min,children:[CircularProgressIndicator(color:Color(0xFFFF2E88)),SizedBox(height:16),Text('KITSUNE LIVE',style:TextStyle(color:Colors.white,fontSize:22,fontWeight:FontWeight.w900,letterSpacing:4))]));if(!widget.isHost&&hostMenunggu)return Container(color:Colors.black,child:const Center(child:Text('Mohon menunggu host kembali',style:TextStyle(color:Colors.white70,fontSize:15))));if(pkMatchId!=null)return Container(color:const Color(0xFF22083F),child:Column(children:[SizedBox(height:MediaQuery.of(context).size.height*0.215+28),SizedBox(height:MediaQuery.of(context).size.height*0.395,child:Stack(alignment:Alignment.center,children:[Row(crossAxisAlignment:CrossAxisAlignment.stretch,children:[Expanded(child:(pkHukuman&&!pkSayaMenang)?ColorFiltered(colorFilter:const ColorFilter.matrix(<double>[0.2126,0.7152,0.0722,0,0,0.2126,0.7152,0.0722,0,0,0.2126,0.7152,0.0722,0,0,0,0,0,1,0]),child:videoSamaHost(lkTrack!,!widget.isHost||cerminOn)):videoSamaHost(lkTrack!,!widget.isHost||cerminOn)),Expanded(child:pkTrack==null?Container(color:const Color(0xFF2E1152),child:const Center(child:Text('Menunggu lawan...',style:TextStyle(color:Colors.white70,fontWeight:FontWeight.bold)))):(pkHukuman&&pkSayaMenang)?ColorFiltered(colorFilter:const ColorFilter.matrix(<double>[0.2126,0.7152,0.0722,0,0,0.2126,0.7152,0.0722,0,0,0.2126,0.7152,0.0722,0,0,0,0,0,1,0]),child:videoSamaHost(pkTrack!,true)):videoSamaHost(pkTrack!,true))]),IgnorePointer(child:Image.asset('assets/images/logo_pk_kitsune.webp',height:110))]))]));return RepaintBoundary(key:kunciLayar,child:SizedBox.expand(child:videoSamaHost(lkTrack!,!widget.isHost||cerminOn)));
}

void tambahExp(int n){expKu+=n;levelKu=levelDariExpKu(expKu);levelUser=levelKu;expUser=expKu;
    Future.microtask((){if(mounted)setState((){});panelSet?.call((){});});}
  int? giftTargetId;String giftTargetNama='';int? get hostIdUntukGift => giftTargetId??widget.host.ownerId;

void _tambahChat(String s){if(!mounted)return;setState((){chat.add(s);if(chat.length>80)chat.removeRange(0,chat.length-80);});}
Future<void> _kirimDataRoom(Map<String,dynamic> payload)async{try{await lkRoom?.localParticipant?.publishData(utf8.encode(jsonEncode(payload)),reliable:true);}catch(e){debugPrint('KIRIM DATA ROOM GAGAL: $e');}}

Future<void> tekanGabungMic()async{if(tamuMicIds.contains(userIdKu)){await toggleMicKursi();return;}
 if(micNyala){
  try{await lkRoom?.localParticipant?.setMicrophoneEnabled(false);}catch(_){}
  await _kirimDataRoom({'t':'mic_turun','id':userIdKu});
  if(mounted){setState((){micNyala=false;mintaMic=false;tamuMicIds.remove(userIdKu);tamuMicInfo.remove(userIdKu);});ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Kamu turun dari mic')));}
  return;
 }
 if(mintaMic){
final batal=await showDialog<bool>(context:context,builder:(c)=>Dialog(shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(24)),child:Padding(padding:const EdgeInsets.fromLTRB(24,26,24,18),child:Column(mainAxisSize:MainAxisSize.min,children:[
const Text('Menunggu di antrean mic',textAlign:TextAlign.center,style:TextStyle(fontSize:19,fontWeight:FontWeight.w800,color:Color(0xFF1A1A2E))),
const SizedBox(height:8),
const Text('Mohon tunggu persetujuan host',textAlign:TextAlign.center,style:TextStyle(fontSize:14,color:Color(0xFF888888))),
const SizedBox(height:22),
SizedBox(width:double.infinity,height:50,child:ElevatedButton(style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFF7C4DFF),foregroundColor:Colors.white,elevation:0,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(14))),onPressed:()=>Navigator.pop(c,true),child:const Text('Batalkan Permintaan Mic',style:TextStyle(fontSize:16,fontWeight:FontWeight.w700)))),
TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Tetap Menunggu',style:TextStyle(fontSize:15,color:Color(0xFF888888)))),
]))));
if(batal==true){await _kirimDataRoom({'t':'mic_batal','id':userIdKu});if(mounted)setState(()=>mintaMic=false);}
return;
}
 final izin=await Permission.microphone.request();
 if(izin!=PermissionStatus.granted){
  if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Izin mic ditolak, aktifkan di Pengaturan HP')));
  return;
 }
 await _kirimDataRoom({'t':'mic_minta','id':userIdKu,'nama':namaProfil.value,'foto':fotoProfil.value,'level':levelKu});
 if(mounted){setState(()=>mintaMic=true);showDialog(context:context,builder:(c)=>Dialog(shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(24)),child:Padding(padding:const EdgeInsets.fromLTRB(24,26,24,24),child:Column(mainAxisSize:MainAxisSize.min,children:[
const Text('Permintaan mic terkirim',textAlign:TextAlign.center,style:TextStyle(fontSize:19,fontWeight:FontWeight.w800,color:Color(0xFF1A1A2E))),
const SizedBox(height:8),
const Text('Permintaan mic terkirim. Tunggu persetujuan host.',textAlign:TextAlign.center,style:TextStyle(fontSize:14,color:Color(0xFF888888))),
const SizedBox(height:22),
SizedBox(width:double.infinity,height:50,child:ElevatedButton(style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFF7C4DFF),foregroundColor:Colors.white,elevation:0,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(14))),onPressed:()=>Navigator.pop(c),child:const Text('OK',style:TextStyle(fontSize:16,fontWeight:FontWeight.w700)))),
]))));}
}
Future<void> _nyalakanMicTamu()async{
  try{
    final izin=await Permission.microphone.request();
    if(izin!=PermissionStatus.granted){if(mounted)setState(()=>mintaMic=false);return;}
    if(mounted)setState((){mintaMic=false;tamuMicIds.add(userIdKu);tamuMicInfo[userIdKu]={'id':userIdKu,'nama':namaProfil.value,'foto':fotoProfil.value,'level':levelKu,'gift':tamuMicInfo[userIdKu]?['gift']??0};});
    try{
      if(lkRoom?.localParticipant?.permissions?.canPublish!=true)throw Exception('belum ada izin publish');
      await lkRoom?.localParticipant?.setMicrophoneEnabled(true,audioCaptureOptions:opsiMicLive).timeout(const Duration(seconds:5));
      if((lkRoom?.localParticipant?.audioTrackPublications.length??0)==0)throw Exception('audio tidak terpublish');
    }catch(_){
      final c=HttpClient();c.connectionTimeout=const Duration(seconds:8);
      final r=await c.getUrl(Uri.parse('https://live.kitsunelive.my.id/token?room=${Uri.encodeComponent(widget.host.ownerId!=null?'kitsune-Host${widget.host.ownerId}':'kitsune-${widget.host.name}')}&identity=$userIdKu&name=${Uri.encodeComponent(namaProfil.value)}&mic=1'));
      r.headers.set('apikey',supaKey);
      final sesi=Supabase.instance.client.auth.currentSession?.accessToken??supaKey;
      r.headers.set('Authorization','Bearer $sesi');
      r.headers.set('content-type','application/json');
      final resp=await r.close().timeout(const Duration(seconds:8));
      final txt=await resp.transform(utf8.decoder).join().timeout(const Duration(seconds:8));c.close();
      final data=jsonDecode(txt) as Map;
      final token=data['token']?.toString()??'';
      final url=data['url']?.toString()??'';
      if(token.isEmpty||url.isEmpty)throw Exception('token kosong ${resp.statusCode}');
      final lama=lkRoom;
      final room=lk.Room(roomOptions:const lk.RoomOptions(adaptiveStream:true,dynacast:true));
      lkRoom=room;
      lkListener=room.createListener()
        ..on<lk.TrackSubscribedEvent>((e){if(e.track is lk.VideoTrack)e.publication.setVideoQuality(lk.VideoQuality.HIGH);if(e.track is lk.AudioTrack){try{rtc.Helper.setVolume(volumeLive,e.track.mediaStreamTrack);}catch(_){}}if(e.track is lk.AudioTrack&&widget.isHost&&mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(duration:const Duration(seconds:10),content:Text('Audio tamu tersambung: ${e.participant.name}')));if(e.track is lk.VideoTrack&&mounted)setState((){lkTrack=e.track as lk.VideoTrack;joined=true;status='Host tersambung';hostMenunggu=false;});})
        ..on<lk.ParticipantConnectedEvent>((e){if(!tamuMicIds.contains(int.tryParse(e.participant.identity)))tampilMasuk(e.participant.identity,e.participant.name);})
        ..on<lk.TrackMutedEvent>((e){if(!widget.isHost&&e.publication.source==lk.TrackSource.camera&&mounted)setState(()=>hostMenunggu=true);})
        ..on<lk.TrackUnmutedEvent>((e){if(!widget.isHost&&e.publication.source==lk.TrackSource.camera&&mounted)setState(()=>hostMenunggu=false);})
        ..on<lk.ParticipantDisconnectedEvent>((e){if(e.participant.identity=='${pkLawanId}pk')cekLawanKeluarPK();final idKeluar=int.tryParse(e.participant.identity)??0;final tadiNaikMic=idKeluar>0&&(tamuMicIds.contains(idKeluar)||tamuMicInfo.containsKey(idKeluar)||permintaanMic.any((x)=>x['id'].toString()==idKeluar.toString()));if(mounted)setState((){if(idKeluar>0){permintaanMic.removeWhere((x)=>x['id'].toString()==idKeluar.toString());tamuMicIds.remove(idKeluar);tamuMicInfo.remove(idKeluar);}if(!widget.isHost&&(widget.host.ownerId==null||e.participant.identity==widget.host.ownerId.toString())){lkTrack=null;hostMenunggu=true;status='Host keluar, menunggu lagi...';}});if(widget.isHost&&tadiNaikMic)_kirimDataRoom({'t':'mic_turun','id':idKeluar});})
        ..on<lk.DataReceivedEvent>((e){_terimaDataRoom(e.data);})..on<lk.ActiveSpeakersChangedEvent>((e){if(mounted)setState((){bicaraIds=e.speakers.map((p)=>p.identity).toSet();});});
      await lama?.disconnect();
      await room.connect(url,token).timeout(const Duration(seconds:10));
      await room.localParticipant?.setMicrophoneEnabled(true,audioCaptureOptions:opsiMicLive).timeout(const Duration(seconds:8));
    }
    if(mounted)setState((){micNyala=true;mintaMic=false;micTamuMode=true;joined=true;hostMenunggu=false;tamuMicIds.add(userIdKu);tamuMicInfo[userIdKu]={'id':userIdKu,'nama':namaProfil.value,'foto':fotoProfil.value,'level':levelKu,'gift':tamuMicInfo[userIdKu]?['gift']??0};});
    try{for(final pub in lkRoom?.localParticipant?.audioTrackPublications??[]){await pub.unmute();}}catch(_){}
    await _kirimDataRoom({'t':'mic_naik','id':userIdKu,'nama':namaProfil.value,'foto':fotoProfil.value,'level':levelKu});
    try{await lk.Hardware.instance.setSpeakerphoneOn(true);aturJalurVolumeLive(true);}catch(_){}if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(duration:const Duration(seconds:15),content:Text('Mic nyala | publish ${lkRoom?.localParticipant?.permissions?.canPublish} | sumber ${lkRoom?.localParticipant?.permissions?.canPublishSources} | audio ${lkRoom?.localParticipant?.audioTrackPublications.length} | room ${lkRoom?.name}')));
  }catch(e){
    debugPrint('NYALAKAN MIC TAMU GAGAL: $e');
    if(mounted){setState(()=>mintaMic=false);ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Gagal nyalakan mic: $e',maxLines:3,overflow:TextOverflow.ellipsis)));}
  }
}

Set<String> bicaraIds={};
Future<void> toggleMicKursi()async{
 if(!tamuMicIds.contains(userIdKu))return;
 final nyala=!micNyala;
 try{await lkRoom?.localParticipant?.setMicrophoneEnabled(nyala);}catch(_){}
 if(mounted)setState((){micNyala=nyala;if(tamuMicInfo[userIdKu]!=null)tamuMicInfo[userIdKu]!['mic']=nyala;});
 await _kirimDataRoom({'t':'mic_status','id':userIdKu,'mic':nyala});
}
Future<void> turunMicKursi()async{
 try{await lkRoom?.localParticipant?.setMicrophoneEnabled(false);}catch(_){}
 await _kirimDataRoom({'t':'mic_turun','id':userIdKu});
 if(mounted){setState((){micNyala=false;mintaMic=false;tamuMicIds.remove(userIdKu);tamuMicInfo.remove(userIdKu);});ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Kamu turun dari mic')));}
}
Widget kursiMic(Map e){
 final foto='${e['foto']??''}';
 final gift=(e['gift'] as num?)?.toInt()??0;
 return GestureDetector(onTap:()=>panelGift(targetId:int.tryParse('${e['id']}')??0,targetNama:'${e['nama']??'Pengguna'}'),onLongPress:(!widget.isHost&&int.tryParse('${e['id']}')==userIdKu)?turunMicKursi:null,child:Container(width:88,margin:const EdgeInsets.only(bottom:8),padding:const EdgeInsets.fromLTRB(6,4,6,6),decoration:BoxDecoration(color:bicaraIds.contains('${e['id']}')?const Color(0x66FF4D8D):Colors.black.withOpacity(.55),borderRadius:BorderRadius.circular(14),border:Border.all(color:bicaraIds.contains('${e['id']}')?const Color(0xFFFF4D8D):Colors.white24,width:bicaraIds.contains('${e['id']}')?2.5:1),boxShadow:bicaraIds.contains('${e['id']}')?const [BoxShadow(color:Color(0xAAFF4D8D),blurRadius:14,spreadRadius:2)]:null),child:Column(mainAxisSize:MainAxisSize.min,children:[
  Row(mainAxisAlignment:MainAxisAlignment.end,children:[const Icon(Icons.card_giftcard,color:Color(0xFFFFC24B),size:12),const SizedBox(width:2),Text(formatRupiah(gift),style:const TextStyle(color:Colors.white,fontSize:10,fontWeight:FontWeight.bold))]),
  CircleAvatar(radius:24,backgroundColor:const Color(0xFF3A1459),backgroundImage:foto.isNotEmpty?NetworkImage(foto):null,child:foto.isEmpty?const Icon(Icons.person,color:Colors.white):null),
  const SizedBox(height:4),
  Row(mainAxisAlignment:MainAxisAlignment.center,children:[GestureDetector(onTap:(!widget.isHost&&int.tryParse('${e['id']}')==userIdKu)?toggleMicKursi:null,child:Container(padding:const EdgeInsets.all(3),decoration:BoxDecoration(color:(int.tryParse('${e['id']}')==userIdKu?micNyala:e['mic']!=false)?const Color(0xFFFF2E7E):Colors.black54,shape:BoxShape.circle),child:Icon((int.tryParse('${e['id']}')==userIdKu?micNyala:e['mic']!=false)?Icons.mic:Icons.mic_off,color:Colors.white,size:13))),const SizedBox(width:2),Flexible(child:Text('${e['nama']??'Pengguna'}',maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(color:Colors.white,fontSize:11,fontWeight:FontWeight.bold)))]),
 ])));
}
void bukaPermintaanMic(){
 showModalBottomSheet(context:context,backgroundColor:Colors.white,shape:const RoundedRectangleBorder(borderRadius:BorderRadius.vertical(top:Radius.circular(24))),builder:(c){
  return StatefulBuilder(builder:(c2,setSheet){
   Widget avatarMic(Map e){
    final foto='${e['foto']??''}';
    return CircleAvatar(backgroundColor:const Color(0xFF3A1459),backgroundImage:foto.isNotEmpty?NetworkImage(foto):null,child:foto.isEmpty?const Icon(Icons.person,color:Colors.white):null);
   }
   final isi=<Widget>[
    const Row(children:[Icon(Icons.link,color:Color(0xFFFF2E7E)),SizedBox(width:8),Text('Permintaan Gabung Mic',style:TextStyle(fontWeight:FontWeight.w900,fontSize:18,color:Color(0xFF1A1A2E)))]),
    const SizedBox(height:10),
   ];
   if(permintaanMic.isEmpty&&tamuMicInfo.isEmpty){
    isi.add(const Padding(padding:EdgeInsets.symmetric(vertical:16),child:Text('Belum ada yang minta gabung mic',style:TextStyle(color:Colors.grey))));
   }
   for(final e in List<Map<String,dynamic>>.from(permintaanMic)){
    final id=int.tryParse('${e['id']}')??0;
    isi.add(ListTile(
     contentPadding:EdgeInsets.zero,
     leading:avatarMic(e),
     title:Text('${e['nama']??'Pengguna'}',maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(fontWeight:FontWeight.bold)),
     subtitle:Text('Lv User ${e['level']??1} - ID $id'),
     trailing:Row(mainAxisSize:MainAxisSize.min,children:[
      TextButton(onPressed:()async{
       setState(()=>permintaanMic.removeWhere((x)=>x['id'].toString()==id.toString()));
       setSheet((){});
       await _kirimDataRoom({'t':'mic_tolak','id':userIdKu,'ke':id});
      },child:const Text('Tolak',style:TextStyle(color:Colors.red))),
      ElevatedButton(style:ElevatedButton.styleFrom(padding:const EdgeInsets.symmetric(horizontal:12),visualDensity:VisualDensity.compact),onPressed:()async{
       setState((){permintaanMic.removeWhere((x)=>x['id'].toString()==id.toString());tamuMicIds.add(id);tamuMicInfo[id]=e;});
       setSheet((){});
       await _kirimDataRoom({'t':'mic_terima','id':userIdKu,'ke':id});
      },child:const Text('Terima')),
     ]),
    ));
   }
   if(tamuMicInfo.isNotEmpty){
    isi.add(const Padding(padding:EdgeInsets.only(top:14,bottom:4),child:Text('Sedang naik mic',style:TextStyle(fontWeight:FontWeight.w900,color:Color(0xFF1A1A2E)))));
    for(final e in tamuMicInfo.values.toList()){
     final id=int.tryParse('${e['id']}')??0;
     isi.add(ListTile(
      contentPadding:EdgeInsets.zero,
      leading:avatarMic(e),
      title:Text('${e['nama']??'Pengguna'}',maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(fontWeight:FontWeight.bold)),
      subtitle:Text('Lv User ${e['level']??1} - ID $id'),
      trailing:TextButton(onPressed:()async{
       setState((){tamuMicIds.remove(id);tamuMicInfo.remove(id);});
       setSheet((){});
       await _kirimDataRoom({'t':'mic_turun_host','id':userIdKu,'ke':id});
      },child:const Text('Turunkan',style:TextStyle(color:Colors.red))),
     ));
    }
   }
   return SafeArea(child:Padding(padding:const EdgeInsets.fromLTRB(16,16,16,24),child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:isi)));
  });
 });
}
void _terimaDataRoom(List<int> bytes){if(!mounted)return;try{final _p=jsonDecode(utf8.decode(bytes));if(_p is Map&&_p['t']=='jackpot_anim'){final _nilai=(_p['nilai'] as num?)?.toInt()??0;if(_nilai>0)tampilJackpot(_nilai,_p['nama']?.toString()??'',_p['foto']?.toString()??'',true);return;}}catch(_){}
try{
final payload=Map<String,dynamic>.from(jsonDecode(utf8.decode(bytes)) as Map);
if(payload['id']?.toString()==userIdKu.toString())return;
if(payload['t']=='chat'){_tambahChat('[ID${payload['id']??0}]${payload['nama']??'Pengguna'}: ${payload['pesan']??''}');return;}

final _t=payload['t']?.toString()??'';
if(_t=='mic_minta'){
 if(widget.isHost){
  final id=int.tryParse('${payload['id']}')??0;
  if(id>0&&!tamuMicIds.contains(id)&&!permintaanMic.any((e)=>e['id'].toString()==id.toString())){
   setState(()=>permintaanMic.add({'id':id,'nama':payload['nama']??'Pengguna','foto':payload['foto']??'','level':payload['level']??1}));
  }
 }
 return;
}
if(_t=='mic_batal'||_t=='mic_turun'){
 final id=int.tryParse('${payload['id']}')??0;
 if(mounted)setState((){permintaanMic.removeWhere((e)=>e['id'].toString()==id.toString());tamuMicIds.remove(id);tamuMicInfo.remove(id);});
 return;
}
if(_t=='mic_status'){final id=int.tryParse('${payload['id']}')??0;if(id>0&&mounted&&tamuMicInfo.containsKey(id))setState(()=>tamuMicInfo[id]!['mic']=payload['mic']==true);return;}
if(_t=='mic_naik'){
 final id=int.tryParse('${payload['id']}')??0;
 if(id>0&&mounted)setState((){tamuMicIds.add(id);tamuMicInfo[id]={'id':id,'nama':payload['nama']??'Pengguna','foto':payload['foto']??'','level':payload['level']??1,'gift':tamuMicInfo[id]?['gift']??0};});
 return;
}
if(_t=='mic_daftar'){
 final daftar=payload['daftar'];
 if(daftar is List&&mounted)setState((){final saya=tamuMicInfo[userIdKu];tamuMicIds.clear();tamuMicInfo.clear();for(final x in daftar){if(x is Map){final id=int.tryParse('${x['id']}')??0;if(id>0){tamuMicIds.add(id);tamuMicInfo[id]=Map<String,dynamic>.from(x);}}}if(saya!=null&&!tamuMicInfo.containsKey(userIdKu)){tamuMicIds.add(userIdKu);tamuMicInfo[userIdKu]=saya;}});
 return;
}
if(_t=='mic_terima'){
 if(payload['ke']?.toString()==userIdKu.toString())_nyalakanMicTamu();
 return;
}
if(_t=='mic_tolak'){
 if(payload['ke']?.toString()==userIdKu.toString()&&mounted){setState(()=>mintaMic=false);ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Permintaan gabung mic ditolak host')));}
 return;
}
if(_t=='mic_turun_host'){
 final id=int.tryParse('${payload['ke']}')??0;
 if(mounted)setState((){tamuMicIds.remove(id);tamuMicInfo.remove(id);});
 if(payload['ke']?.toString()==userIdKu.toString()){
  lkRoom?.localParticipant?.setMicrophoneEnabled(false);
  if(mounted){setState((){micNyala=false;mintaMic=false;});ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Host menurunkan kamu dari mic')));}
 }
 return;
}
if(payload['t']!='gift')return;
final data=Map<String,dynamic>.from(payload['data'] as Map);
final namaGift=data['gift_name']?.toString()??'Gift';
final pengirim=data['sender_name']?.toString()??'Pengguna';
final jenis=data['kind']?.toString()??'normal';
final harga=(data['price'] as num?)?.toInt()??0;
 final _targetId=int.tryParse('${data['target_id']}')??0;
 if(tamuMicInfo.containsKey(_targetId)&&mounted)setState((){tamuMicInfo[_targetId]!['gift']=((tamuMicInfo[_targetId]!['gift'] as num?)?.toInt()??0)+harga;});
final cashback=(data['cashback'] as num?)?.toInt()??0;
final jackpot=(data['jackpot'] as num?)?.toInt()??0;
final tingkat=data['tier']?.toString()??'';
final pemenang=data['winner']?.toString()??'-';
final nilaiMenang=jackpot>0?jackpot:cashback;
_tambahChat(entriGiftChat(pengirim,(data['level'] as num?)?.toInt()??0,data['host']?.toString()??(widget.host.namaTampil??widget.host.name),namaGift,cashback,jackpot,tingkat));

final anim=jenis=='lucky'?null:namaGift;
final banner=jenis=='lucky'?(jackpot>0?'$tingkat JACKPOT +$jackpot • ID PEMENANG $pemenang':cashback>0?'WIN ◆ x$cashback':'Lucky $harga • $pengirim'):null;
if(nilaiMenang>0)cring();
if(jackpot>0)tampilJackpot(jackpot,pengirim,data['sender_photo']?.toString()??'',true);else if(cashback>=100000)tampilJackpot(cashback,pengirim,data['sender_photo']?.toString()??'');
setState((){
_giftSenderName=pengirim;
if(anim!=null&&!giftLucky(anim))mintaAnimGift(anim);else giftAnim=null;
if(jenis=='lucky'){
if(nilaiMenang>0)luckyWin=nilaiMenang;
luckyHarga=harga;
luckyKali++;
final jml=int.tryParse(RegExp(r'x(\d+)$').firstMatch(namaGift)?.group(1)??'50')??50;
luckyCombo+=jml;
luckyTime=(harga~/jml)>0?cashback~/(harga~/jml):0;
luckyNama=pengirim;
luckyFoto=data['sender_photo']?.toString()??'';
luckyBanner=banner;
}
});
Future.delayed(const Duration(seconds:7),(){if(mounted&&luckyBanner==banner&&banner!=null)setState(()=>luckyBanner=null);});
}catch(e){debugPrint('DATA ROOM PARSE ERROR: $e');}
}
void _sambungRealtimeGift(){
  _globalChannel=Supabase.instance.client.channel('gift-global-$userIdKu').onPostgresChanges(event:PostgresChangeEvent.insert,schema:'public',table:'chat_room',filter:PostgresChangeFilter(type:PostgresChangeFilterType.eq,column:'nama',value:'[GIFT_EVENT]'),callback:(payload){
    if(!mounted)return;
    final row=payload.newRecord;
    if(row['room']?.toString()==kunciRoom)return;
    final pesan=row['pesan']?.toString()??'';
    if(!pesan.startsWith(_giftEventPrefix))return;
    try{
      final data=Map<String,dynamic>.from(jsonDecode(pesan.substring(_giftEventPrefix.length)) as Map);
      final cashback=(data['cashback'] as num?)?.toInt()??0;
      final jackpot=(data['jackpot'] as num?)?.toInt()??0;
      final win=jackpot>0?jackpot:cashback;
      if(win<20000)return;_tambahChat(entriGiftChat(data['sender_name']?.toString()??'Pengguna',(data['level'] as num?)?.toInt()??0,data['host']?.toString()??'',data['gift_name']?.toString()??'Gift',cashback,jackpot,data['tier']?.toString()??'',global:true));final seq=++bannerGlobalSeq;
      setState(()=>bannerGlobal={'nama':data['sender_name']?.toString()??'Pengguna','foto':data['sender_photo']?.toString()??'','gift':data['gift_name']?.toString()??'Gift','win':win});
      timerBannerGlobal?.cancel();
      timerBannerGlobal=Timer(const Duration(seconds:4),(){if(mounted&&bannerGlobalSeq==seq)setState(()=>bannerGlobal=null);});
    }catch(_){}
  }).subscribe();

}

String entriGiftChat(String pengirim,int lv,String host,String gift,int cashback,int jackpot,String tier,{bool global=false}){final win=jackpot>0?' \u2022 ${tier.isEmpty?'JACKPOT':tier} memenangkan ${formatAngka(jackpot)} Berlian':cashback>0?' dan memenangkan ${formatAngka(cashback)} Berlian':'';return '\u0001GIFT|${jsonEncode({'lv':lv,'nama':pengirim,'host':host,'gift':gift,'win':win,'global':global})}';}
Future<void> _kirimEventGift({
  required String namaGift,
  required int harga,
  required String jenis,
  int cashback=0,
  int jackpot=0,
  String tier='',
  String winner='-',
})async{
  final data={
    'kind':jenis,
    'gift_name':namaGift,
    'sender_name':namaProfil.value,'sender_photo':fotoProfil.value,'level':levelKu,'host':giftTargetNama.isNotEmpty?giftTargetNama:(widget.host.namaTampil??widget.host.name),'target_id':giftTargetId??widget.host.ownerId??0,'target_name':giftTargetNama,
    'price':harga,
    'cashback':cashback,
    'jackpot':jackpot,
    'tier':tier,
    'winner':winner,
  };
  _tambahChat(entriGiftChat(namaProfil.value,levelKu,giftTargetNama.isNotEmpty?giftTargetNama:(widget.host.namaTampil??widget.host.name),namaGift,cashback,jackpot,tier));
    await _kirimDataRoom({'t':'gift','id':userIdKu,'data':data});if(jackpot>0||cashback>=100000)await _kirimDataRoom({'t':'jackpot_anim','id':userIdKu,'nilai':jackpot>0?jackpot:cashback,'nama':namaProfil.value,'foto':fotoProfil.value});
if((jackpot>0?jackpot:cashback)>=20000)await supa('POST','chat_room',{'room':kunciRoom,'pengirim':userIdKu,'nama':'[GIFT_EVENT]','pesan':'$_giftEventPrefix${jsonEncode(data)}'});
}Widget expBar()=>Row(children:[Text('Lv.$levelUser',style:const TextStyle(color:Colors.amber,fontWeight:FontWeight.bold)),const SizedBox(width:8),Expanded(child:ClipRRect(borderRadius:BorderRadius.circular(8),child:LinearProgressIndicator(value:progresExpKu(),minHeight:10,backgroundColor:Colors.white24,color:Colors.amber)))]);void menuKotak(){showModalBottomSheet(context:context,backgroundColor:Colors.white,shape:const RoundedRectangleBorder(borderRadius:BorderRadius.vertical(top:Radius.circular(24))),builder:(c)=>StatefulBuilder(builder:(c,setSheet){
Widget item(IconData i,Color w,String l,VoidCallback f,{bool aktif=false,String? gambar})=>GestureDetector(onTap:f,child:SizedBox(width:72,child:Column(children:[Container(width:60,height:60,decoration:BoxDecoration(color:aktif?const Color(0xFFFFE4EC):const Color(0xFFF3F4F6),shape:BoxShape.circle),child:gambar!=null?ClipOval(child:Image.asset(gambar,width:60,height:60,fit:BoxFit.cover,errorBuilder:(_,__,___)=>Icon(i,color:aktif?const Color(0xFFFF2E88):w,size:28))):Icon(i,color:aktif?const Color(0xFFFF2E88):w,size:28)),const SizedBox(height:6),Text(l,textAlign:TextAlign.center,style:TextStyle(color:aktif?const Color(0xFFFF2E88):const Color(0xFF555555),fontSize:12,fontWeight:aktif?FontWeight.bold:FontWeight.normal))])));
Widget judul(String t)=>Padding(padding:const EdgeInsets.only(top:18,bottom:12),child:Text(t,style:const TextStyle(color:Color(0xFF1A1A2E),fontSize:18,fontWeight:FontWeight.bold)));
return Padding(padding:const EdgeInsets.fromLTRB(20,10,20,24),child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:[
Center(child:Container(width:42,height:4,decoration:BoxDecoration(color:Colors.black12,borderRadius:BorderRadius.circular(4)))),
const SizedBox(height:14),
const Row(mainAxisAlignment:MainAxisAlignment.spaceAround,children:[Text('Pengingat Live',style:TextStyle(color:Color(0xFF888888),fontSize:13)),Text('Klub Penggemar',style:TextStyle(color:Color(0xFF888888),fontSize:13)),Text('Data Siaran',style:TextStyle(color:Color(0xFF888888),fontSize:13))]),
judul('Pusat Fitur'),
Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[item(Icons.emoji_events,const Color(0xFFFFB300),'Peringkat',(){Navigator.pop(c);setState(()=>eventTampil=true);bukaRankHost();},gambar:'assets/images/ikon_peringkat.webp'),item(Icons.sports_mma,const Color(0xFFFF2E88),'PK',(){Navigator.pop(c);menuPK();},gambar:'assets/images/logo_pk_kitsune.webp'),item(Icons.card_giftcard,const Color(0xFFFF5C8A),'Reward',(){Navigator.pop(c);Navigator.push(context,MaterialPageRoute(builder:(_)=>pusatRewardPage()));}),const SizedBox(width:72)]),
judul('Alat Dasar'),
Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[item(Icons.mail_outline,const Color(0xFF333333),'Pesan',(){Navigator.pop(c);ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Pesan masuk ada di menu chat')));}),item(Icons.cameraswitch,const Color(0xFF333333),'Kamera',()async{if(!widget.isHost){Navigator.pop(c);ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Kamera hanya untuk host')));return;}try{final pub=lkRoom?.localParticipant?.videoTrackPublications;final tr=(pub!=null&&pub.isNotEmpty)?pub.first.track:lkTrack;if(tr!=null)await rtc.Helper.switchCamera(tr.mediaStreamTrack);}catch(_){}if(c.mounted)Navigator.pop(c);}),item(Icons.auto_fix_high,const Color(0xFF333333),'Percantik',(){Navigator.pop(c);menuBeauty();}),item(Icons.flip,const Color(0xFF333333),'Cermin',(){if(!widget.isHost){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Cermin hanya untuk host')));return;}setState(()=>cerminOn=!cerminOn);Navigator.pop(c);},aktif:cerminOn)]),
const SizedBox(height:16),
Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[item(Icons.share,const Color(0xFF333333),'Bagikan',(){Navigator.pop(c);ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Tautan room disalin')));}),item(Icons.auto_awesome,const Color(0xFF333333),'Efek & Pesan',(){setState(()=>efekSaya=(efekSaya+1)%5);Navigator.pop(c);}),item(micOn?Icons.mic:Icons.mic_off,const Color(0xFF333333),'Mic',()async{micOn=!micOn;await lkRoom?.localParticipant?.setMicrophoneEnabled(micOn);setSheet((){});setState((){});},aktif:micOn),item(Icons.volume_up,const Color(0xFF333333),'Suara',(){Navigator.pop(c);tampilPengaturanSuara(context);})]),
]));}));}
Widget kotak(IconData i,String l,VoidCallback f)=>GestureDetector(onTap:f,child:Column(children:[
Container(width:64,height:64,decoration:BoxDecoration(color:Colors.white12,borderRadius:BorderRadius.circular(18)),
child:Icon(i,color:Colors.white,size:30)),
const SizedBox(height:6),Text(l,style:const TextStyle(color:Colors.white,fontSize:12))]));
Widget sliderBeauty(String label,double nilai,ValueChanged<double> onUbah)=>Row(children:[SizedBox(width:90,child:Text(label,style:const TextStyle(color:Colors.white))),Expanded(child:Slider(value:nilai,min:0,max:1,activeColor:const Color(0xFFEC407A),onChanged:onUbah)),SizedBox(width:32,child:Text('${(nilai*100).round()}',style:const TextStyle(color:Colors.white)))]);
void terapkanBeauty(){
  beautyHalus=bHalus;beautyCerah=bCerah;beautyMerah=bMerah;beautyTajam=bTajam;beautyTirus=bTirus;
  final t=lkTrack;
  if(t!=null){
    OrbitBeauty.of(t as dynamic)?.setSettings(
      OrbitBeautySettings.of(OrbitBeautyProfile.fairSoft)
        .copyWith(temperature:bSuhu,blemish:bTitik,darkFactor:bGelap,blurRadius:bBlur,lipShade:OrbitMakeupShade.berry,blushShade:OrbitMakeupShade.softPink,smooth:bHalus*0.35*bCapSmooth,whiten:bCerah*1.12*bCapCerah,rosy:bMerah*bKaliMerah>1?1:bMerah*bKaliMerah,thinFace:bTirus*6*bKaliTirus,sharpen:bTajam*1.09*bKaliTajam,glow:bCerah*bKaliGlow,eyeBrighten:bHalus*bKaliMata,lipTint:bMerah*bKaliBibir>1?1:bMerah*bKaliBibir,lipGloss:bMerah*bKaliLipGloss>1?1:bMerah*bKaliLipGloss,eyeDefine:bHalus*bKaliEyeDefine,contour:bHalus*bKaliContour,highlight:bCerah*bKaliHighlight,contrast:bHalus*0.6*bKaliKontras,vibrance:bCerah*bKaliVibrance,lowLight:bCerah*bKaliLowLight));
  }
}
void menuBeauty(){showModalBottomSheet(context:context,backgroundColor:const Color(0xFF1B1B22),
builder:(c)=>StatefulBuilder(builder:(c,setSheet)=>Padding(padding:const EdgeInsets.all(20),
child:Column(mainAxisSize:MainAxisSize.min,children:[
sliderBeauty('Smooth',bHalus,(v){setSheet(()=>bHalus=v);terapkanBeauty();}),
sliderBeauty('Brighten',bCerah,(v){setSheet(()=>bCerah=v);terapkanBeauty();}),
sliderBeauty('Sharpen',bTajam,(v){setSheet(()=>bTajam=v);terapkanBeauty();}),
sliderBeauty('Slim Face',bTirus,(v){setSheet(()=>bTirus=v);terapkanBeauty();})]))));}

void mulaiAnimGift(String nama){if(['Kitsune','Mahkota','Berlian','Kitsune Bola Api','Kitsune Sakura','Kitsune Bulan','Kitsune Torii'].any((e)=>nama==e||nama.startsWith(e+' ')))return;if(nama.contains('Kitsune Berlian'))PaintingBinding.instance.imageCache.evict(AssetImage('assets/gift_animations/gift_kitsune_transparan.webp',bundle:rootBundle));if(nama.contains('Lentera'))PaintingBinding.instance.imageCache.evict(AssetImage('assets/gift_animations/gift_lentera.webp',bundle:rootBundle));giftAnimKe++;giftAnimMulai=DateTime.now();giftAnim=nama;if(nama.contains('Mobil'))bunyiMobil();jadwalGift(nama);}
void mintaAnimGift(String nama){final mulai=giftAnimMulai;final jalan=mulai==null?99999:DateTime.now().difference(mulai).inMilliseconds;if(giftAnim!=nama||jalan>9000)mulaiAnimGift(nama);else giftAnimAntre=1;}
void jadwalGift(String nama,[int detik=8]){giftTimer?.cancel();final int ms=nama.contains('Mobil')?detik*1000:nama.contains('Kitsune Berlian')?10066:4000;giftTimer=Timer(Duration(milliseconds:ms),(){if(!mounted||giftAnim!=nama)return;if(giftAnimAntre>0){giftAnimAntre=0;setState(()=>mulaiAnimGift(nama));return;}setState(()=>giftAnim=null);});}
bool giftLucky(String n)=>['Kantong Hoki Rubah','Hujan Sakura','Ekor Sakura','Permata Ekor','Lonceng Rubah','Cermin Rubah','Topeng Rubah','Sembilan Ekor','Payung Sakura','Gelang Lonceng','Rubah Emas','Peti Rubah','Kipas Sakura','Kipas Sembilan Ekor','Api Rubah','Mahkota Rubah','Torii Sakura','Keranjang Sakura','Berlian Ekor','Lentera Kitsune','Bulan Kitsune'].any((e)=>n.contains(e))||n.contains('Lucky')||n.contains('✦ Bintang Ekor');

void mulaiCombo(){comboTimer?.cancel();comboSisa=15;comboSisaVN.value=15;comboTimer=Timer.periodic(const Duration(milliseconds:100),(_){if(!mounted){comboTimer?.cancel();return;}comboSisa-=0.1;comboSisaVN.value=comboSisa;if(comboSisa<=0){comboTimer?.cancel();setState(()=>comboGift=null);}});}

Widget logoAngpau(double w,double h)=>ClipRRect(borderRadius:BorderRadius.circular(8),child:SizedBox(width:w,height:h,child:Transform.scale(scale:1.22,child:Image.asset('assets/images/gift_angpau_kitsune.webp',fit:BoxFit.cover,errorBuilder:(_,__,___)=>const ColoredBox(color:Color(0xFFB5172E))))));
void panelAngpauDariGift(BuildContext c){Navigator.pop(c);Future.delayed(const Duration(milliseconds:250),(){if(mounted)panelAngpau();});}
Future<void> bunyiAngpau()async{if(!suaraAngpau)return;try{final nada=[1.0,1.122,1.26,1.498,1.682,2.0];final p=pemainAngpau[pemainAngpauKe++%pemainAngpau.length];await p.stop();await p.setVolume(.55);await p.setPlaybackRate(nada[comboAngpau.clamp(0,5).toInt()]);await p.play(AssetSource('cring.mp3'));}catch(_){}}
void mulaiAngpau(){timerAngpau?.cancel();timerGerakAngpau?.cancel();timerHujanPao?.cancel();gerakAngpauTerakhir=null;pollAngpau();if(widget.isHost){supa('POST','rpc/hujan_pao_sistem',{'p_host':userIdKu});timerHujanPao=Timer.periodic(const Duration(minutes:40),(_){if(!mounted){timerHujanPao?.cancel();return;}supa('POST','rpc/hujan_pao_sistem',{'p_host':userIdKu});});}timerAngpau=Timer.periodic(const Duration(milliseconds:200),(_){if(!mounted){timerAngpau?.cancel();return;}putaranPollAngpau++;if(putaranPollAngpau%10==0)pollAngpau();tickAngpau();});timerGerakAngpau=Timer.periodic(const Duration(milliseconds:16),(_)=>gerakAngpau());}
Future<void> pollAngpau()async{try{final r=await supa('POST','rpc/daftar_angpau',{'p_host':widget.host.ownerId??0});if(!mounted||r is! Map)return;final aktif=r['aktif'];if(aktif is Map){sesiAngpau=Map<String,dynamic>.from(aktif);}else if(sesiAngpau!=null&&((sesiAngpau!['pool_sisa'] as num?)?.toInt()??0)<=0){sesiAngpau=null;}final global=r['global'];if(global is List){for(final g in global){if(g is Map){final id=(g['id'] as num).toInt();if(globalAngpauDilihat.add(id)){_tambahChat('\u0001ANGPAU|'+jsonEncode({'id':id,'pengirim':g['pengirim_nama'],'host_id':g['host_id'],'host_nama':g['host_nama'],'host_cover':g['host_cover'],'paket':g['paket']}));}}}}}catch(_){}}
void gerakAngpau(){if(!mounted){timerGerakAngpau?.cancel();return;}final sekarang=DateTime.now();final dt=gerakAngpauTerakhir==null?0.016:(sekarang.difference(gerakAngpauTerakhir!).inMicroseconds/1000000).clamp(0.0,0.05).toDouble();gerakAngpauTerakhir=sekarang;if(hujanAngpau){sisaSpawnAngpau+=dt;while(sisaSpawnAngpau>=0.28){sisaSpawnAngpau-=0.28;if(amplopAngpau.length<16)amplopAngpau.add({'id':++idAmplopAngpau,'x':.04+acakAngpau.nextDouble()*.84,'y':-.12,'r':(acakAngpau.nextDouble()-.5)*.35,'v':.16+acakAngpau.nextDouble()*.09,'f':acakAngpau.nextDouble()*6.28});}}else sisaSpawnAngpau=0;for(final a in amplopAngpau){a['y']=(a['y'] as double)+(a['v'] as double)*dt;a['f']=(a['f'] as double)+dt*1.6;}amplopAngpau.removeWhere((a)=>(a['y'] as double)>1.05);for(final m in melayangAngpau){m['y']=(m['y'] as double)-dt*.06;m['umur']=((m['umur'] as num?)?.toDouble()??0)+dt;}melayangAngpau.removeWhere((m)=>((m['umur'] as num?)?.toDouble()??0)>1.6);if(hujanAngpau||amplopAngpau.isNotEmpty||melayangAngpau.isNotEmpty)frameAngpauVN.value++;}
void tickAngpau(){final s=sesiAngpau;if(s==null){if(hujanAngpau||amplopAngpau.isNotEmpty)setState((){hujanAngpau=false;amplopAngpau.clear();});return;}final mulai=DateTime.tryParse(s['mulai_pada']?.toString()??'');final selisihMs=mulai==null?0:mulai.difference(DateTime.now()).inMilliseconds;final pool=(s['pool_sisa'] as num?)?.toInt()??0;sisaTungguAngpau=selisihMs<=0?0:(selisihMs/1000).ceil();hujanAngpau=selisihMs<=0&&selisihMs>-25000&&pool>0;if(selisihMs<=-25000&&amplopAngpau.isNotEmpty){amplopAngpau.clear();frameAngpauVN.value++;}final tanda='$sisaTungguAngpau|$hujanAngpau|$pool';if(mounted&&tanda!=tandaPillAngpau){tandaPillAngpau=tanda;setState((){});}}
Future<void> bukaAmplopAngpau(int id)async{final s=sesiAngpau;if(s==null)return;setState(()=>amplopAngpau.removeWhere((a)=>a['id']==id));final sekarang=DateTime.now();comboAngpau=(tapAngpauTerakhir!=null&&sekarang.difference(tapAngpauTerakhir!).inMilliseconds<900)?(comboAngpau+1).clamp(0,5).toInt():0;tapAngpauTerakhir=sekarang;bunyiAngpau();try{final r=await supa('POST','rpc/buka_angpau',{'p_sesi':s['id'],'p_user':userIdKu});if(!mounted)return;if(r is Map){if(sesiAngpau!=null)sesiAngpau!['pool_sisa']=r['pool_sisa'];if(r['ok']==true){final j=(r['jumlah'] as num).toInt();setState((){diamond+=j;melayangAngpau.add({'teks':'+$j diamond','x':.28+acakAngpau.nextDouble()*.4,'y':.48,'umur':0});});if(j>=3000){comboAngpau=5;bunyiAngpau();}}}}catch(_){}}
void masukRoomAngpau(String e){try{final d=Map<String,dynamic>.from(jsonDecode(e.substring(8)) as Map);final hostId=(d['host_id'] as num?)?.toInt();if(hostId==null||hostId==widget.host.ownerId)return;Navigator.push(context,MaterialPageRoute(builder:(_)=>LiveRoom(host:Host(d['host_nama']?.toString()??'Host',0,'',cover:d['host_cover']?.toString(),ownerId:hostId,namaTampil:d['host_nama']?.toString()),diamond:diamond)));}catch(_){}}
Widget pillAngpau(){final pool=(sesiAngpau?['pool_sisa'] as num?)?.toInt()??0;if(!hujanAngpau&&sisaTungguAngpau<=0)return const SizedBox.shrink();final teks=hujanAngpau?'Hujan ${formatAngka(pool)}':'${(sisaTungguAngpau~/60).toString().padLeft(2,'0')}:${(sisaTungguAngpau%60).toString().padLeft(2,'0')}';return Padding(padding:const EdgeInsets.fromLTRB(8,4,8,2),child:Align(alignment:Alignment.centerLeft,child:Container(padding:const EdgeInsets.fromLTRB(4,3,8,3),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF4A0E8F),Color(0xFFB5179E),Color(0xFFFF7A18)]),borderRadius:BorderRadius.circular(999),border:Border.all(color:const Color(0xFFFFC24B),width:1.2)),child:Row(mainAxisSize:MainAxisSize.min,children:[logoAngpau(20,25),const SizedBox(width:5),Text(teks,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:12)),const SizedBox(width:4),GestureDetector(onTap:()=>setState(()=>suaraAngpau=!suaraAngpau),child:Icon(suaraAngpau?Icons.volume_up:Icons.volume_off,color:const Color(0xFFFFD76A),size:16))]))));}
Widget lapisanHujanAngpau()=>ValueListenableBuilder<int>(valueListenable:frameAngpauVN,builder:(_,__,___)=>LayoutBuilder(builder:(c,b)=>Stack(children:[for(final a in amplopAngpau)Positioned(left:(a['x'] as double)*b.maxWidth+sin(a['f'] as double)*10,top:(a['y'] as double)*b.maxHeight,child:GestureDetector(onTap:()=>bukaAmplopAngpau(a['id'] as int),child:Transform.rotate(angle:a['r'] as double,child:Container(decoration:BoxDecoration(borderRadius:BorderRadius.circular(9),boxShadow:const [BoxShadow(color:Color(0x88FFC24B),blurRadius:14)]),child:logoAngpau(54,68))))),for(final m in melayangAngpau)Positioned(left:(m['x'] as double)*b.maxWidth,top:(m['y'] as double)*b.maxHeight,child:Text(m['teks'].toString(),style:const TextStyle(color:Color(0xFFFFD76A),fontSize:20,fontWeight:FontWeight.w900,shadows:[Shadow(color:Colors.black,blurRadius:6)])))])));
void panelAngpau(){String jenis='ruangan';int paket=25000;bool proses=false;showModalBottomSheet(context:context,isScrollControlled:true,backgroundColor:Colors.transparent,builder:(c)=>StatefulBuilder(builder:(c,set)=>Container(padding:const EdgeInsets.fromLTRB(16,14,16,20),decoration:BoxDecoration(gradient:const LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[Color(0xFF2A0A4A),Color(0xFF160722)]),borderRadius:const BorderRadius.vertical(top:Radius.circular(26)),border:Border.all(color:const Color(0x66FFC24B))),child:Column(mainAxisSize:MainAxisSize.min,children:[Row(children:[logoAngpau(62,78),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('Angpau Kitsune',style:TextStyle(color:Colors.white,fontSize:21,fontWeight:FontWeight.w900)),const Text('85% dibagikan ke penonton',style:TextStyle(color:Colors.white70,fontSize:12)),Text('Saldo ${formatAngka(diamond)} diamond',style:const TextStyle(color:Color(0xFFFFD76A),fontWeight:FontWeight.bold))]))]),const SizedBox(height:14),Row(children:[for(final j in ['ruangan','global'])Expanded(child:Padding(padding:const EdgeInsets.symmetric(horizontal:4),child:GestureDetector(onTap:()=>set((){jenis=j;if(j=='global')paket=150000;}),child:Container(padding:const EdgeInsets.symmetric(vertical:11),decoration:BoxDecoration(gradient:jenis==j?const LinearGradient(colors:[Color(0xFFFF2E88),Color(0xFF7B2FF7)]):null,color:jenis==j?null:Colors.white10,borderRadius:BorderRadius.circular(14),border:Border.all(color:jenis==j?const Color(0xFFFFC24B):Colors.white24)),child:Text(j=='ruangan'?'Ruangan':'Global',textAlign:TextAlign.center,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900))))))]),const SizedBox(height:12),Row(children:[for(final p in [25000,50000,100000,150000])Expanded(child:Padding(padding:const EdgeInsets.symmetric(horizontal:3),child:GestureDetector(onTap:(jenis=='global'&&p!=150000)?null:()=>set(()=>paket=p),child:Opacity(opacity:(jenis=='global'&&p!=150000)?0.35:1,child:Container(padding:const EdgeInsets.symmetric(vertical:10),decoration:BoxDecoration(color:paket==p?const Color(0x33FFC24B):Colors.white10,borderRadius:BorderRadius.circular(13),border:Border.all(color:paket==p?const Color(0xFFFFC24B):Colors.white24)),child:Column(children:[Text(formatAngka(p),style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:13)),Text(jenis=='global'&&p!=150000?'Terkunci':'diamond',style:const TextStyle(color:Colors.white60,fontSize:10))]))))))]),const SizedBox(height:10),Text(jenis=='global'?'Notif masuk tab Semua, penonton klik masuk ke room':'Hujan hanya di room ini',style:const TextStyle(color:Color(0xFFFF7AC2),fontSize:12,fontWeight:FontWeight.bold)),Text('Pool ${formatAngka(paket*85~/100)} - Host ${formatAngka(paket*10~/100)} poin - Jackpot ${formatAngka(paket*2~/100)}',style:const TextStyle(color:Colors.white60,fontSize:11)),const SizedBox(height:14),GestureDetector(onTap:proses?null:()async{if(diamond<paket){Navigator.pop(c);popupTopUp();return;}set(()=>proses=true);final r=await supa('POST','rpc/buat_angpau',{'p_pengirim':userIdKu,'p_nama':namaProfil.value,'p_host':widget.host.ownerId??0,'p_host_nama':widget.host.namaTampil??widget.host.name,'p_host_cover':widget.host.cover??'','p_jenis':jenis,'p_paket':paket});if(!mounted)return;if(r is Map&&r['ok']==true){setState((){diamond=(r['diamond'] as num).toInt();sesiAngpau=Map<String,dynamic>.from(r['sesi'] as Map);});if(c.mounted)Navigator.pop(c);pollAngpau();}else{set(()=>proses=false);ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(r is Map?r['pesan']?.toString()??'Angpau gagal':'Angpau gagal')));}},child:Container(width:double.infinity,padding:const EdgeInsets.symmetric(vertical:14),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFFFF2E88),Color(0xFF7B2FF7)]),borderRadius:BorderRadius.circular(999)),child:Text(proses?'Mengirim...':'Kirim Angpau',textAlign:TextAlign.center,style:const TextStyle(color:Colors.white,fontSize:16,fontWeight:FontWeight.w900))))]))));}

void panelGift({int? targetId,String targetNama=''}){giftTargetId=(targetId!=null&&targetId>0)?targetId:null;giftTargetNama=targetNama;
int tabGift=1;
final semua=[['✦','Kantong Hoki Rubah',500,'Lucky',1,0],['✦','Hujan Sakura',4000,'Lucky',1,0],['✦','Ekor Sakura',200,'Lucky',1,0],['✦','Bintang Ekor',500,'Lucky',1,0],['✦','Bulan Kitsune',1000,'Lucky',1,0],['✦','Lentera Kitsune',2000,'Lucky',1,0],['✦','Permata Ekor',200,'Lucky',1,5],['✦','Lonceng Rubah',200,'Lucky',1,5],['✦','Cermin Rubah',500,'Lucky',1,5],['✦','Topeng Rubah',200,'Lucky',1,5],['✦','Sembilan Ekor',1000,'Lucky',1,3],['✦','Payung Sakura',500,'Lucky',1,3],['✦','Gelang Lonceng',500,'Lucky',1,5],['✦','Rubah Emas',2000,'Lucky',1,5],['✦','Peti Rubah',1000,'Lucky',1,3],['✦','Kipas Sakura',200,'Lucky',1,3],['✦','Kipas Sembilan Ekor',500,'Lucky',1,3],['✦','Api Rubah',500,'Lucky',1,3],['✦','Mahkota Rubah',1000,'Lucky',1,3],['✦','Torii Sakura',1000,'Lucky',1,3],['✦','Keranjang Sakura',2000,'Lucky',1,3],['✦','Berlian Ekor',2000,'Lucky',1,3],['🌹','Mawar',100,'Event',0],['🚗','Mobil',35000,'Seru',2],['🦊','Kitsune',9600,'Vibe',2],['🎁','Kotak',500,'Event',0],['❤️','Hati',50,'',0],['⭐','Bintang',200,'',0],['👑','Mahkota',5000,'Seru',2],['💎','Berlian',10000,'Vibe',2],['🎂','Kue',2000,'Event',0],['✦','Kitsune Lentera',30000,'Vibe',2],['✦','Kitsune Bola Api',30000,'Vibe',2],['✦','Kitsune Sakura',50000,'Vibe',2],['✦','Kitsune Bulan',50000,'Vibe',2],['✦','Kitsune Torii',100000,'Vibe',2],['✦','Kitsune Berlian',100000,'Vibe',2],['✦','Angpau Kitsune',25000,'Global',2],];
showModalBottomSheet(context:context,isScrollControlled:true,backgroundColor:Colors.transparent,builder:(c)=>StatefulBuilder(builder:(c,set){panelSet=set;
final tampil=semua.where((g)=>tabGift==0||g[4]==tabGift).toList();
return Container(decoration:const BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[Color(0xFF33202F),Color(0xFF140B16)]),borderRadius:BorderRadius.vertical(top:Radius.circular(20))),padding:const EdgeInsets.fromLTRB(16,14,16,20),child:Column(mainAxisSize:MainAxisSize.min,children:[
Container(width:44,height:4,decoration:BoxDecoration(color:Colors.white30,borderRadius:BorderRadius.circular(4))),const SizedBox(height:12),
if(tamuMicInfo.isNotEmpty)Padding(padding:const EdgeInsets.only(bottom:4),child:Row(children:[const Text('Kirim ke:',style:TextStyle(color:Colors.white70,fontSize:12,fontWeight:FontWeight.w800)),const SizedBox(width:8),Expanded(child:SingleChildScrollView(scrollDirection:Axis.horizontal,child:Row(children:[
GestureDetector(onTap:()=>set((){giftTargetId=null;giftTargetNama='';}),child:Container(margin:const EdgeInsets.only(right:8),padding:const EdgeInsets.symmetric(horizontal:12,vertical:7),decoration:BoxDecoration(color:giftTargetId==null?const Color(0xFFFF2E7E):const Color(0xFF2B2B33),borderRadius:BorderRadius.circular(999),border:Border.all(color:giftTargetId==null?Colors.white:Colors.white24)),child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:130),child:Text('Host ${widget.host.namaTampil??widget.host.name}',maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(color:Colors.white,fontSize:12,fontWeight:FontWeight.w800))))),
for(final en in tamuMicInfo.entries.where((x)=>x.key>0))
GestureDetector(onTap:()=>set((){giftTargetId=en.key;giftTargetNama='${en.value['nama']??'Pengguna'}';}),child:Container(margin:const EdgeInsets.only(right:8),padding:const EdgeInsets.symmetric(horizontal:12,vertical:7),decoration:BoxDecoration(color:giftTargetId==en.key?const Color(0xFFFF2E7E):const Color(0xFF2B2B33),borderRadius:BorderRadius.circular(999),border:Border.all(color:giftTargetId==en.key?Colors.white:Colors.white24)),child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:130),child:Text('${en.value['nama']??'Pengguna'}${en.key==userIdKu?' (Kamu)':''}',maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(color:Colors.white,fontSize:12,fontWeight:FontWeight.w800))))),
])))])),
const SizedBox(height:14),
Container(margin:const EdgeInsets.only(bottom:6),padding:const EdgeInsets.symmetric(horizontal:14,vertical:7),decoration:BoxDecoration(color:const Color(0xFF453243),borderRadius:BorderRadius.circular(12)),child:Row(children:[const Icon(Icons.star,color:Color(0xFFFFD76A),size:22),const SizedBox(width:8),Text('Lv.$levelKu  +${(giftPilih?[2] as int?)??0} EXP',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:15)),const SizedBox(width:12),Expanded(child:ClipRRect(borderRadius:BorderRadius.circular(6),child:LinearProgressIndicator(value:progresExpKu(),minHeight:8,backgroundColor:Colors.white24,color:const Color(0xFFB388FF)))),const SizedBox(width:8),const Icon(Icons.chevron_right,color:Colors.white54,size:18)])),
Row(children:[
  for(var t in ['Hadiah','Beruntung','Seru','Klub Penggemar'].asMap().entries)
    Expanded(child:Padding(
      padding:const EdgeInsets.symmetric(horizontal:4),
      child:GestureDetector(
        onTap:()=>set(()=>tabGift=t.key),
        child:AnimatedContainer(
          duration:const Duration(milliseconds:220),
          padding:const EdgeInsets.symmetric(vertical:8),
          decoration:BoxDecoration(
            gradient:null,
            borderRadius:BorderRadius.circular(13),
            border:Border.all(color:Colors.transparent),
            boxShadow:null,
          ),
          child:Center(child:Text(
            t.value,maxLines:1,softWrap:false,
            style:TextStyle(
              color:tabGift==t.key?Colors.white:Colors.white38,
              fontSize:13.5,
              fontWeight:FontWeight.w900,
            ),
          )),
        ),
      ),
    )),
]),
const SizedBox(height:12),
SizedBox(height:232,child:GridView.count(
  crossAxisCount:4,
  shrinkWrap:false,
  physics:const ClampingScrollPhysics(),
  mainAxisSpacing:9,
  crossAxisSpacing:9,
  childAspectRatio:0.80,
  children:[
    for(var g in tampil)
      GestureDetector(
        onTap:()=>g[1]=='Angpau Kitsune'?panelAngpauDariGift(c):set((){giftPilih=g;if(g[3]=='Lucky')jumlahGift=1;}),
        child:AnimatedContainer(
          duration:const Duration(milliseconds:250),
          decoration:BoxDecoration(
            gradient:LinearGradient(
              begin:Alignment.topLeft,
              end:Alignment.bottomRight,
              colors:giftPilih?[1]==g[1]?[const Color(0xFF3D3D47),const Color(0xFF2B2B33)]:[Colors.transparent,Colors.transparent],
            ),
            borderRadius:BorderRadius.circular(16),
            border:Border.all(
              width:1,
              color:giftPilih?[1]==g[1]?Colors.white24:Colors.transparent,
            ),
            boxShadow:null,
          ),
          child:Stack(
            children:[
              Center(
                child:Column(
                  mainAxisAlignment:MainAxisAlignment.center,
                  children:[
                    AnimatedScale(
                      scale:giftPilih?[1]==g[1]?1.15:1.0,
                      duration:const Duration(milliseconds:300),
                      curve:Curves.elasticOut,
                      child:Image.asset(
                        (g[1] as String)=='Lucky Lonceng'?'assets/images/lucky_lonceng.webp':(g[1] as String)=='Lucky Lentera'?'assets/images/lucky_lentera.webp':(g[1] as String)=='Lucky Kipas'?'assets/images/lucky_kipas.webp':(g[1] as String)=='Lucky Bola Api'?'assets/images/lucky_bola_api.webp':(g[1] as String)=='Lucky Cincin'?'assets/images/lucky_cincin.webp':(g[1] as String)=='Lucky Tas'?'assets/images/lucky_tas.webp':(g[1] as String)=='Lucky Keranjang'?'assets/images/lucky_keranjang.webp':(g[1] as String)=='Lucky Rubah'?'assets/images/lucky_rubah.webp':(g[1] as String)=='Kitsune Lentera'
                          ?'assets/images/gift_lentera.webp'
                          :(g[1] as String)=='Kitsune Bola Api'
                          ?'assets/images/gift_bola_api.webp'
                          :(g[1] as String)=='Kitsune Sakura'
                          ?'assets/images/gift_sakura.webp'
                          :(g[1] as String)=='Kitsune Bulan'
                          ?'assets/images/gift_bulan.webp'
                          :(g[1] as String)=='Kitsune Torii'
                          ?'assets/images/gift_torii.webp'
                          :(g[1] as String)=='Kitsune Berlian'
                          ?'assets/images/logo_gift_kitsune_berlian.webp'
                           :(g[1] as String)=='Angpau Kitsune'?'assets/images/gift_angpau_kitsune.webp':g[3]=='Lucky'?gambarGift(g[1] as String):'assets/gift/'+(g[1] as String).split(' ')[0].toLowerCase().replaceAll('kitsune','istana')+'.webp',
                        width:54,
                        height:54,
                        fit:BoxFit.contain,
                        errorBuilder:(_,__,___)=>Text(g[0] as String,style:const TextStyle(fontSize:38)),
                      ),
                    ),
                    const SizedBox(height:4),
                    Text(
                      g[1] as String,
                      maxLines:1,
                      overflow:TextOverflow.ellipsis,
                      style:const TextStyle(color:Colors.white,fontSize:12,fontWeight:FontWeight.w500),
                    ),
                    Row(mainAxisAlignment:MainAxisAlignment.center,children:[logoBerlian(13),const SizedBox(width:3),Text('${g[2]}',style:const TextStyle(color:Colors.white60,fontSize:11))]),
                  ],
                ),
              ),
              if((g[3] as String).isNotEmpty)
                Positioned(
                  top:4,
                  right:4,
                  child:Container(
                    padding:const EdgeInsets.symmetric(horizontal:5,vertical:2),
                    decoration:BoxDecoration(
                      color:Colors.transparent,
                      borderRadius:BorderRadius.circular(7),
                    ),
                    child:Column(crossAxisAlignment:CrossAxisAlignment.end,children:[Container(padding:const EdgeInsets.symmetric(horizontal:5,vertical:2),decoration:BoxDecoration(color:const Color(0xFF9B30FF),borderRadius:BorderRadius.circular(4)),child:Text(g[3] as String,style:const TextStyle(color:Colors.white,fontSize:8,fontWeight:FontWeight.w900))),if(g[3]=='Lucky'&&g.length>5&&(g[5] as int)>0)Container(margin:const EdgeInsets.only(top:2),padding:const EdgeInsets.symmetric(horizontal:5,vertical:2),decoration:BoxDecoration(color:(g[5] as int)>=5?const Color(0xFFFF7A00):const Color(0xFF00BFA5),borderRadius:BorderRadius.circular(4)),child:Text('↑${g[5]}x',style:const TextStyle(color:Colors.white,fontSize:8,fontWeight:FontWeight.w900)))]),
                  ),
                ),
            ],
          ),
        ),
      ),
  ],
)),const SizedBox(height:14),Column(
  children:[
    Container(
      width:double.infinity,
      padding:const EdgeInsets.symmetric(horizontal:14,vertical:6),
      decoration:BoxDecoration(
        color:Colors.transparent,
      ),
      child:Row(children:[
        logoBerlian(26),
        const SizedBox(width:7),
        Text('$diamond',style:const TextStyle(color:Colors.white,fontSize:17,fontWeight:FontWeight.w700)),
        const SizedBox(width:8),
        GestureDetector(onTap:()=>popupTopUp(),child:Container(width:24,height:24,decoration:const BoxDecoration(color:Color(0xFF3D3D47),shape:BoxShape.circle),child:const Icon(Icons.add,color:Colors.white,size:16))),
        const Spacer(),
      ]),
    ),
    const SizedBox(height:10),
    if(luckyBanner!=null)Padding(padding:const EdgeInsets.only(bottom:8),child:Row(children:[CircleAvatar(radius:18,backgroundColor:Colors.purple,backgroundImage:luckyFoto.isNotEmpty?NetworkImage(luckyFoto):null,child:luckyFoto.isEmpty?const Icon(Icons.person,color:Colors.white,size:20):null),const SizedBox(width:8),Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisSize:MainAxisSize.min,children:[Text(luckyNama.isEmpty?namaProfil.value:luckyNama,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold,fontSize:14)),Text(giftTargetNama.isEmpty?'Dikirim ke host':'Dikirim ke $giftTargetNama',style:const TextStyle(color:Colors.white70,fontSize:11))]),const SizedBox(width:10),const Icon(Icons.card_giftcard,color:Color(0xFFFFD76A),size:24),const SizedBox(width:6),Text('x${comboHitung>0?comboHitung:luckyCombo}',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:22,fontStyle:FontStyle.italic))])),
    if(luckyBanner!=null)Padding(padding:const EdgeInsets.only(bottom:8),child:Align(alignment:Alignment.centerLeft,child:Container(padding:const EdgeInsets.symmetric(horizontal:18,vertical:8),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF7B2FFF),Color(0xFF3B0A6D)]),borderRadius:BorderRadius.circular(999),border:Border.all(color:const Color(0xFFFFC24B))),child:Text(luckyBanner!,style:const TextStyle(color:Color(0xFFFFD76A),fontSize:16,fontWeight:FontWeight.w900,fontStyle:FontStyle.italic))))),const Padding(padding:EdgeInsets.only(bottom:10,left:4),child:Align(alignment:Alignment.centerLeft,child:Text('RTP 96% • Saat hadiah ini dikirim, host memperoleh 4% dari keuntungan.',style:TextStyle(color:Colors.white54,fontSize:11)))), // WIN di panel
    Row(children:[
      Expanded(
        child:Container(
          padding:const EdgeInsets.all(4),
          decoration:BoxDecoration(color:const Color(0xFF2B2B33),borderRadius:BorderRadius.circular(24)),
          child:Row(
            mainAxisAlignment:MainAxisAlignment.spaceAround,
            children:[
              for(var q in ((giftPilih!=null&&giftPilih![3]=='Lucky')?[1,10,100,666]:[1,10,99,555,1000]))
                GestureDetector(
                  onTap:()=>set(()=>jumlahGift=q),
                  child:AnimatedContainer(
                    duration:const Duration(milliseconds:180),
                    padding:const EdgeInsets.symmetric(horizontal:7,vertical:9),
                    decoration:BoxDecoration(
                      color:jumlahGift==q?const Color(0xFF17171D):null,
                      borderRadius:BorderRadius.circular(18),
                    ),
                    child:Text('$q',style:TextStyle(color:jumlahGift==q?Colors.white:Colors.white54,fontSize:13,fontWeight:FontWeight.w700)),
                  ),
                ),
            ],
          ),
        ),
      ),
      const SizedBox(width:9),
      ElevatedButton(
        style:ElevatedButton.styleFrom(
          backgroundColor:comboHitung>0?const Color(0xFFFF2E7E):const Color(0xFFA020F0),
          foregroundColor:Colors.white,
          padding:EdgeInsets.symmetric(horizontal:comboHitung>0?30:19,vertical:comboHitung>0?18:13),
          elevation:8,
          shadowColor:const Color(0xFFFFD36C),
          shape:comboHitung>0?const CircleBorder():RoundedRectangleBorder(borderRadius:BorderRadius.circular(24)),
        ),
        onPressed:giftPilih==null?null:(){
if(comboGift==null||comboGift![1]!=giftPilih![1]){comboHitung=0;luckyCombo=0;luckyWin=0;totalCashbackCombo=0;}
comboGift=giftPilih;
comboHarga=(giftPilih![2] as int)*jumlahGift;
comboHitung+=jumlahGift;comboHitungVN.value=comboHitung;
mulaiCombo();
antreCombo(comboHarga,'${giftPilih![0]} ${giftPilih![1]}',jumlahGift);
set(()=>{});
Future.delayed(const Duration(milliseconds:800),(){if(c.mounted)set(()=>{});});
Future.delayed(const Duration(milliseconds:1800),(){if(c.mounted)set(()=>{});});
},
        child:Text(comboHitung>0?'Combo':'Kirim',style:TextStyle(fontSize:comboHitung>0?17:16,fontWeight:FontWeight.w900)),
      ),
    ]),
  ],
),
]));}));
}
Future<void> kirimLucky(int harga,String nama)async{
  
  if(diamond<harga){popupTopUp();return;}
  final hostId=hostIdUntukGift;
  if(hostId==null){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('ID host tidak valid. Gift belum dikirim.')));return;}
  // p_cashback hanya penanda agar server menjalankan undian; jumlah hadiah
  // dan saldo akhir selalu mengikuti hasil RPC, bukan hitungan dari aplikasi.
  final r=await supa('POST','rpc/kirim_lucky_gift',{
    'p_pengirim':userIdKu,'p_harga':harga,'p_host':hostId,'p_nama_gift':nama.replaceAll(RegExp(r' x\d+$'),'').split(' ').skip(1).join(' '),'p_jumlah':int.tryParse(RegExp(r'x(\d+)$').firstMatch(nama)?.group(1)??'1')??1,
  });
  if(r is List&&r.isNotEmpty&&mounted){
    final saldoBaru=(r[0]['saldo'] as num).toInt();
    final cashback=(r[0]['cashback'] as num?)?.toInt()??0;
    final tingkat=r[0]['jackpot_tingkat']?.toString();
    final jackpot=(r[0]['jackpot_menang'] as num?)?.toInt()??0;
    final pemenang=r[0]['pemenang']?.toString()??'-';
    supa('POST','kontribusi_gift',{'dari_id':userIdKu,'ke_id':hostId,'jumlah':harga});_kirimEventGift(namaGift:nama,harga:harga,jenis:'lucky',cashback:cashback,jackpot:jackpot,tier:tingkat??'',winner:pemenang);if(giftTargetId!=null&&tamuMicInfo.containsKey(giftTargetId)&&mounted)setState((){tamuMicInfo[giftTargetId]!['gift']=((tamuMicInfo[giftTargetId]!['gift'] as num?)?.toInt()??0)+harga;});
    _giftSenderName=namaProfil.value;
    final nilaiMenang=jackpot>0?jackpot:cashback;
    if(cashback>0||jackpot>0)cring();if(jackpot>0)tampilJackpot(jackpot,null,null,true);else if(cashback>=100000)tampilJackpot(cashback);
    luckyWin=nilaiMenang;
    setState((){
      diamond=saldoBaru;
      tambahExp(harga);
      giftMasuk+=harga;
      luckyKali++;
      if(luckyCombo<comboHitung)luckyCombo=comboHitung;
      luckyHarga=harga;
      final jmlKirim=int.tryParse(RegExp(r'x(\d+)$').firstMatch(nama)?.group(1)??'50')??50;luckyTime=(harga~/jmlKirim)>0?cashback~/(harga~/jmlKirim):0;totalCashbackCombo+=cashback;luckyNama=namaProfil.value;luckyFoto=fotoProfil.value;luckyBanner=jackpot>0?'🎉 $tingkat JACKPOT +$jackpot • ID PEMENANG $pemenang':cashback>0?'WIN ◆ x$cashback':luckyBanner;panelSet?.call((){});
      
    });
    await SharedPreferences.getInstance().then((p)=>p.setInt('diamond',diamond));
    final seqBanner=++luckyBannerSeq;Future.delayed(const Duration(seconds:7),(){if(mounted&&seqBanner==luckyBannerSeq)setState(()=>luckyBanner=null);});
  }else if(mounted){
    final prefs = await SharedPreferences.getInstance();
    final err = prefs.getString('kitsune_supabase_error');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 12),
        content: Text(err ?? 'Lucky Gift gagal. Tidak ada pesan error HTTP tersimpan.'),
      ),
    );
  }
}


Timer? comboBufferTimer;int comboBufferJumlah=0;int comboBufferHarga=0;String comboBufferNama='';
void antreCombo(int harga,String nama,int jumlah){
  
  if(diamond<harga*(comboBufferJumlah+jumlah)/jumlah){popupTopUp();return;}
  comboBufferNama=nama;comboBufferJumlah+=jumlah;comboBufferHarga+=harga;
  _giftSenderName=namaProfil.value;
  if(!giftLucky(nama))setState(()=>mintaAnimGift(nama));
  if(comboBufferTimer?.isActive!=true)comboBufferTimer=Timer(const Duration(milliseconds:120),(){comboBufferTimer=null;
    final totalHarga=comboBufferHarga;final totalJumlah=comboBufferJumlah;final namaGift=comboBufferNama;
    comboBufferHarga=0;comboBufferJumlah=0;comboBufferNama='';
    if(totalHarga>0)kirimGift(totalHarga,'$namaGift x$totalJumlah');
  });
}
Future<void> kirimGift(int harga,String nama)async{
  
  final skrg=DateTime.now();
  if(terakhirGift!=null&&skrg.difference(terakhirGift!).inMilliseconds<400&&!giftLucky(nama))return;
  terakhirGift=skrg;
  if(diamond<harga){popupTopUp();return;}
  final hostId=hostIdUntukGift;
  if(hostId==null){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('ID host tidak valid. Gift belum dikirim.')));return;}
  if(giftLucky(nama)){await kirimLucky(harga,nama);return;}
  final r=await supa('POST','rpc/kirim_gift',{
    'p_pengirim':userIdKu,'p_harga':harga,'p_cashback':0,'p_host':hostId,'p_nama_gift':nama.replaceAll(RegExp(r' x\d+$'),'').split(' ').skip(1).join(' '),'p_jumlah':int.tryParse(RegExp(r'x(\d+)$').firstMatch(nama)?.group(1)??'1')??1,
  });
  if(r is List&&r.isNotEmpty&&mounted){
    supa('POST','kontribusi_gift',{'dari_id':userIdKu,'ke_id':hostId,'jumlah':harga});_kirimEventGift(namaGift:nama,harga:harga,jenis:'normal');if(giftTargetId!=null&&tamuMicInfo.containsKey(giftTargetId)&&mounted)setState((){tamuMicInfo[giftTargetId]!['gift']=((tamuMicInfo[giftTargetId]!['gift'] as num?)?.toInt()??0)+harga;});
    _giftSenderName=namaProfil.value;
    final saldoBaru=(r[0]['saldo'] as num).toInt();
    setState(()=>diamond=saldoBaru);
    tambahExp(harga);
    giftMasuk+=harga;
    if(giftAnim==null)setState(()=>mulaiAnimGift(nama));else if(giftTimer?.isActive!=true)jadwalGift(giftAnim!);
    
    await SharedPreferences.getInstance().then((p)=>p.setInt('diamond',diamond));
    
  }else if(mounted){
    final prefs = await SharedPreferences.getInstance();
    final err = prefs.getString('kitsune_supabase_error');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 12),
        content: Text(err ?? 'Gift gagal. Tidak ada pesan error HTTP tersimpan.'),
      ),
    );
  }
}

@override Widget build(BuildContext context){
Widget tombolEmas(String teks,IconData ikon,VoidCallback? tap){
return GestureDetector(onTap:tap,child:Container(padding:const EdgeInsets.symmetric(horizontal:8,vertical:5),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF4A0E8F),Color(0xFFB5179E),Color(0xFFFF7A18)]),borderRadius:BorderRadius.circular(20),border:Border.all(color:const Color(0xFFFFC24B),width:1.5)),child:Row(mainAxisSize:MainAxisSize.min,children:[Icon(ikon,color:const Color(0xFFFFD76A),size:16),const SizedBox(width:5),Text(teks,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:12))])));}
Widget lingkaran(IconData ikon,VoidCallback? tap,{String? label,String? gambar}){
return GestureDetector(onTap:tap,child:Column(mainAxisSize:MainAxisSize.min,children:[Container(width:40,height:40,decoration:BoxDecoration(shape:BoxShape.circle,gradient:const LinearGradient(colors:[Color(0xFF2A0A4A),Color(0xFF6A1BFF)]),border:Border.all(color:const Color(0xFFFFC24B),width:1.5)),child:gambar!=null?ClipOval(child:Image.asset(gambar,width:40,height:40,fit:BoxFit.cover)):Icon(ikon,color:const Color(0xFFFFD76A),size:20)),if(label!=null)Text(label,style:const TextStyle(color:Colors.white,fontSize:10,fontWeight:FontWeight.bold))] ));}
Widget tombolKecil(String teks,IconData ikon,VoidCallback? tap){return GestureDetector(onTap:tap,child:Container(padding:const EdgeInsets.symmetric(horizontal:10,vertical:5),decoration:BoxDecoration(color:Colors.black45,borderRadius:BorderRadius.circular(16),border:Border.all(color:Colors.white24)),child:Row(mainAxisSize:MainAxisSize.min,children:[Icon(ikon,color:const Color(0xFFFFD76A),size:15),const SizedBox(width:5),Text(teks,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold,fontSize:12))])));}
if(MediaQuery.of(context).size.width<300)return Scaffold(backgroundColor:Colors.black,body:Stack(children:[Positioned.fill(child:videoArea())]));
return Scaffold(resizeToAvoidBottomInset:false,backgroundColor:Colors.black,body:Stack(children:[
Positioned.fill(child:videoArea()),
if(pkMatchId!=null)Positioned(top:MediaQuery.of(context).size.height*0.215,left:0,right:0,child:Column(children:[
Stack(alignment:Alignment.center,children:[
Row(children:[
Expanded(flex:pkFlexSaya,child:Container(height:28,padding:const EdgeInsets.only(left:12),alignment:Alignment.centerLeft,decoration:const BoxDecoration(color:Color(0xFFE91E63),borderRadius:BorderRadius.zero),child:Text(formatRupiah(pkSkorSaya),style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:14)))),
Expanded(flex:pkFlexLawan,child:Container(height:28,padding:const EdgeInsets.only(right:12),alignment:Alignment.centerRight,decoration:const BoxDecoration(color:Color(0xFF1E88E5),borderRadius:BorderRadius.zero),child:Text(formatRupiah(pkSkorLawan),style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:14)))),
]),
]),
const SizedBox(height:4),
Container(padding:const EdgeInsets.symmetric(horizontal:10,vertical:3),decoration:BoxDecoration(color:Colors.black54,borderRadius:BorderRadius.circular(999),border:Border.all(color:Colors.white24)),child:Text(pkWaktuLabel,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:13))),
if(pkHukuman)Padding(padding:const EdgeInsets.only(top:6),child:Container(padding:const EdgeInsets.symmetric(horizontal:14,vertical:7),decoration:BoxDecoration(color:pkSayaMenang?const Color(0xFFE91E63):const Color(0xFF37474F),borderRadius:BorderRadius.circular(999)),child:Text(pkSayaMenang?'MENANG - Lawan terima hukuman':'KALAH - Terima hukuman',style:const TextStyle(color:Colors.white,fontSize:13,fontWeight:FontWeight.bold)))),
])),
if(kendaraanTampil)Positioned.fill(key:ValueKey(kendaraanKe),child:IgnorePointer(child:overlayKendaraan(kendaraanKode,kendaraanNama,penuh:true,tingkat:kendaraanTingkat))),
if(hujanAngpau||amplopAngpau.isNotEmpty)Positioned.fill(child:lapisanHujanAngpau()),const Positioned(top:0,left:0,right:0,height:200,child:DecoratedBox(decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[Colors.black87,Colors.transparent])))),
Positioned(top:-100,right:8,child:GestureDetector(
  onTap:()=>showModalBottomSheet(context:context,isScrollControlled:true,backgroundColor:Colors.transparent,builder:(_)=>panelPenontonKontribusi()),
  child:Container(padding:const EdgeInsets.symmetric(horizontal:6,vertical:3),
    decoration:BoxDecoration(color:Colors.black45,borderRadius:BorderRadius.circular(999),
      border:Border.all(color:Colors.white24)),
    child:Row(mainAxisSize:MainAxisSize.min,children:[
      for(int i=0;i<3;i++)
        Padding(padding:EdgeInsets.only(left:i==0?0:3),child:avatarBaris(i,9)),
      const SizedBox(width:6),
      Text('${botPenonton+jmlPenonton}',
        style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:11)),
      const SizedBox(width:4),
    ])))),

const Positioned(bottom:0,left:0,right:0,height:220,child:DecoratedBox(decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.bottomCenter,end:Alignment.topCenter,colors:[Colors.black87,Colors.transparent])))),
SafeArea(child:Column(children:[
SizedBox(width:double.infinity,child:Stack(children:[

const DecoratedBox(decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.centerLeft,end:Alignment.centerRight,colors:[Colors.black54,Colors.transparent]))),
Padding(padding:const EdgeInsets.fromLTRB(8,6,8,2),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
Row(children:[
Container(decoration:BoxDecoration(shape:BoxShape.circle,border:Border.all(color:const Color(0xFFFFC24B),width:2)),child:CircleAvatar(radius:18,backgroundColor:const Color(0xFF4A0E8F),backgroundImage:((widget.host.fotoProfil??'').startsWith('http'))?NetworkImage(widget.host.fotoProfil!):((widget.host.cover??'').startsWith('http'))?NetworkImage(widget.host.cover!):null,child:(!((widget.host.fotoProfil??'').startsWith('http'))&&!((widget.host.cover??'').startsWith('http')))?Text(widget.host.name.isEmpty?'K':widget.host.name[0].toUpperCase(),style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:20)):null)),
const SizedBox(width:7),
Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
Row(mainAxisSize:MainAxisSize.min,children:[Flexible(child:Text((widget.host.namaTampil??widget.host.name).toUpperCase(),maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:14,shadows:[Shadow(color:Colors.black,blurRadius:6)]))),Container(padding:const EdgeInsets.symmetric(horizontal:6,vertical:2),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF7B1FA2),Color(0xFFB5179E)]),borderRadius:BorderRadius.circular(999),border:Border.all(color:Color(0xFFFFC24B),width:1)),child:Text(widget.host.ownerId==6666?'SUPER ADMIN':'HOST',style:const TextStyle(color:Colors.white,fontSize:9,fontWeight:FontWeight.w900)))]),
const SizedBox(height:3),
Row(children:[
Row(mainAxisSize:MainAxisSize.min,children:[FutureBuilder<Map?>(future:ambilStatusLevelHost(widget.host.ownerId),initialData:cacheStatusLevelHost[widget.host.ownerId],builder:(_,sn){final st=sn.data;final lv=(st?['level_host'] as num?)?.toInt()??1;final exp=(st?['exp_host'] as num?)?.toInt()??0;final awal=lv<=1?0:20000*lv*lv;final target=lv>=300?exp:20000*(lv+1)*(lv+1);final persen=lv>=300?100.0:((exp-awal)/(target-awal)*100).clamp(0.0,100.0);return Row(mainAxisSize:MainAxisSize.min,children:[Container(padding:const EdgeInsets.symmetric(horizontal:8,vertical:2),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF00C853),Color(0xFF00B248)]),borderRadius:BorderRadius.circular(6)),child:Row(mainAxisSize:MainAxisSize.min,children:[const Icon(Icons.trending_up,color:Colors.white,size:13),const SizedBox(width:3),Text('$lv',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:12))])),Container(padding:const EdgeInsets.symmetric(horizontal:7,vertical:2),decoration:BoxDecoration(color:Colors.black54,borderRadius:BorderRadius.circular(6)),child:Text('${persen.toStringAsFixed(2).replaceAll('.',',')}%',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:11)))]);}),]),
const SizedBox(width:7),
GestureDetector(onTap:()async{if(widget.host.ownerId==null)return;await supa('POST','follow_user',{'pengikut':userIdKu,'diikuti':widget.host.ownerId});if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Mengikuti host ini')));},child:Container(padding:const EdgeInsets.symmetric(horizontal:9,vertical:3),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFFFF2E88),Color(0xFFB5179E)]),borderRadius:BorderRadius.circular(16)),child:const Icon(Icons.favorite,color:Colors.white,size:14))),
]),
const SizedBox(height:3),
const SizedBox.shrink(),
])),
GestureDetector(onTap:()=>showModalBottomSheet(context:context,isScrollControlled:true,backgroundColor:Colors.transparent,builder:(_)=>panelPenontonKontribusi()),child:Row(mainAxisSize:MainAxisSize.min,children:[for(int i=0;i<3;i++)Padding(padding:EdgeInsets.only(left:i==0?0:3),child:avatarBaris(i,11)),const SizedBox(width:6),Text('${botPenonton+jmlPenonton}',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:13,shadows:[Shadow(color:Colors.black,blurRadius:4)]))])),
const SizedBox(width:5),
Container(decoration:const BoxDecoration(color:Colors.black45,shape:BoxShape.circle),child:IconButton(icon:const Icon(Icons.close,color:Colors.white,size:18),padding:const EdgeInsets.all(5),constraints:const BoxConstraints(),onPressed:(){if(!widget.isHost){Navigator.pop(context,diamond);return;}showDialog(context:context,builder:(c)=>AlertDialog(title:const Text('Akhiri live?'),content:const Text('Live akan ditutup untuk semua penonton.'),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('Cancel')),ElevatedButton(onPressed:(){Navigator.pop(c);Navigator.pop(context,diamond);},child:const Text('Akhiri'))]));})),
]),
const SizedBox(height:7),

])),
])),
Padding(padding:const EdgeInsets.fromLTRB(8,2,8,2),child:Row(children:[
Container(padding:const EdgeInsets.symmetric(horizontal:7,vertical:4),decoration:BoxDecoration(color:Colors.black54,borderRadius:BorderRadius.circular(16),border:Border.all(color:Colors.white24)),child:const Row(mainAxisSize:MainAxisSize.min,children:[Icon(Icons.bar_chart,color:Color(0xFFFFD76A),size:15),SizedBox(width:3),Text('Hour 100+',style:TextStyle(color:Colors.white,fontWeight:FontWeight.bold,fontSize:11))])),
const SizedBox(width:6),Container(padding:const EdgeInsets.symmetric(horizontal:7,vertical:2),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFFFFD76A),Color(0xFFFF7A18)]),borderRadius:BorderRadius.circular(10),border:Border.all(color:const Color(0xFFFFC24B))),child:FutureBuilder<int>(future:ambilLevelUser(widget.host.ownerId),initialData:cacheLevelUser[widget.host.ownerId]??1,builder:(_,sn)=>Text('Lv User ${sn.data??1}',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:11)))),const SizedBox(width:6),
Expanded(child:Container(height:20,decoration:BoxDecoration(color:const Color(0xFF123A6B),borderRadius:BorderRadius.circular(12),border:Border.all(color:Colors.white24)),child:const Center(child:Text('10    55,00%',style:TextStyle(color:Colors.white,fontSize:11,fontWeight:FontWeight.bold))))),
const SizedBox(width:6),
Text('ID: ${widget.host.ownerId??''}',style:const TextStyle(color:Colors.white,fontSize:11,fontWeight:FontWeight.bold,shadows:[Shadow(color:Colors.black,blurRadius:4)])),
])),
if(widget.isHost)Padding(padding:const EdgeInsets.fromLTRB(8,6,8,2),child:Row(children:[
tombolEmas('Reward',Icons.card_giftcard,(){Navigator.push(context,MaterialPageRoute(builder:(_)=>pusatRewardPage()));}),
])),
if(widget.host.ownerId!=null)tombolCekinPeti(),if(sesiAngpau!=null)pillAngpau(),
(status.startsWith('Menyambungkan')||status.startsWith('Kamu LIVE')||status.startsWith('Tersambung')||status.startsWith('Host tersambung'))?const SizedBox.shrink():Text(status,style:const TextStyle(color:Colors.white70,fontSize:11,shadows:[Shadow(color:Colors.black,blurRadius:4)])),
const Spacer(),
if(masukBanner!=null)Align(alignment:Alignment.centerLeft,child:TweenAnimationBuilder<double>(key:ValueKey(masukBanner!+masukId.toString()),tween:Tween(begin:0,end:1),duration:const Duration(milliseconds:350),curve:Curves.easeOut,builder:(_,v,child)=>Transform.translate(offset:Offset(-40*(1-v),0),child:Opacity(opacity:v,child:child)),child:Container(margin:const EdgeInsets.only(left:40,bottom:6),padding:const EdgeInsets.fromLTRB(6,6,14,6),decoration:BoxDecoration(color:Colors.black54,borderRadius:BorderRadius.circular(999),border:Border.all(color:const Color(0xFFFFC24B))),child:Row(mainAxisSize:MainAxisSize.min,children:[if(masukId>0)avatarAsli(masukId,17),if(masukId>0)const SizedBox(width:8),Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:[Text(masukNama,maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:13)),Text((masukHost?'Host masuk':'Penonton masuk')+' • Lv User '+masukLevel.toString(),style:const TextStyle(color:Color(0xFFFFD76A),fontWeight:FontWeight.bold,fontSize:11))])])))),
Row(crossAxisAlignment:CrossAxisAlignment.end,children:[
Column(children:['Semua','Ruang','Chat'].asMap().entries.map((e)=>GestureDetector(onTap:()=>setState(()=>tabChat=e.key),child:Container(width:26,padding:const EdgeInsets.symmetric(vertical:10),margin:const EdgeInsets.only(bottom:4),decoration:BoxDecoration(color:tabChat==e.key?const Color(0xFF6A1BFF):Colors.black45,borderRadius:const BorderRadius.only(topRight:Radius.circular(12),bottomRight:Radius.circular(12)),border:Border.all(color:const Color(0xFFFFC24B))),child:RotatedBox(quarterTurns:3,child:Text(e.value,style:const TextStyle(color:Colors.white,fontSize:12,fontWeight:FontWeight.bold)))))).toList()),
const SizedBox(width:6),
Expanded(child:SizedBox(height:MediaQuery.of(context).viewInsets.bottom>0?140:288,child:ShaderMask(shaderCallback:(r)=>const LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[Colors.transparent,Colors.white],stops:[0,0.14]).createShader(r),blendMode:BlendMode.dstIn,child:ListView.builder(reverse:true,physics:const ClampingScrollPhysics(),itemCount:chatTampil.length,itemBuilder:(_,i){final e=chatTampil[chatTampil.length-1-i];return Align(alignment:Alignment.centerLeft,child:GestureDetector(onTap:e.startsWith('\u0001ANGPAU|')?()=>masukRoomAngpau(e):(){final mId=RegExp(r'\[ID(\d+)\]').firstMatch(e);final idChat=mId==null?0:int.parse(mId.group(1)!);if(idChat>0)kartuProfil(idChat);},child:bubbleChat(e)));})))),
const SizedBox(width:84),
]),
Padding(padding:EdgeInsets.fromLTRB(8,6,8,2+MediaQuery.of(context).viewInsets.bottom),child:Row(children:[Expanded(child:TextField(controller:input,style:const TextStyle(color:Colors.white),decoration:InputDecoration(hintText:'Ketik...',hintStyle:const TextStyle(color:Colors.white70),filled:true,fillColor:Colors.black54,border:OutlineInputBorder(borderRadius:BorderRadius.circular(24),borderSide:const BorderSide(color:Color(0xFFFFC24B))),enabledBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(24),borderSide:const BorderSide(color:Color(0xFFFFC24B))),contentPadding:const EdgeInsets.symmetric(horizontal:14,vertical:8)),onSubmitted:(_){if(input.text.trim().isEmpty)return;final pesan=input.text.trim();_tambahChat('[ID$userIdKu]Kamu: $pesan');_kirimDataRoom({'t':'chat','id':userIdKu,'nama':'[Lv.$levelKu]${vipLevel()>0?' [VIP${vipLevel()}]':''}${sayaAdmin?' [SUPER ADMIN]':(statusHostKu=='disetujui')?' [HOST]':''} ${namaProfil.value}','pesan':pesan});input.clear();})),
const SizedBox(width:6),
lingkaran(Icons.grid_view_rounded,menuKotak,gambar:'assets/images/ikon_menu.webp'),
const SizedBox(width:6),
Stack(clipBehavior:Clip.none,children:[lingkaran(Icons.link,widget.isHost?bukaPermintaanMic:tekanGabungMic,gambar:'assets/images/ikon_tautan.webp'),if(widget.isHost&&permintaanMic.isNotEmpty)Positioned(right:-2,top:-2,child:Container(padding:const EdgeInsets.symmetric(horizontal:5,vertical:1),decoration:BoxDecoration(color:const Color(0xFFFF2E7E),borderRadius:BorderRadius.circular(999),border:Border.all(color:Colors.white,width:1.5)),child:Text('${permintaanMic.length}',style:const TextStyle(color:Colors.white,fontSize:10,fontWeight:FontWeight.w900))))]),
const SizedBox(width:6),
if(widget.isHost)...[lingkaran(Icons.sports_mma,menuPK,gambar:'assets/images/logo_pk_kitsune.webp'),const SizedBox(width:6)],lingkaran(Icons.sports_esports,()=>panelGameRoom(context)),const SizedBox(width:6),lingkaran(Icons.card_giftcard,panelGift,gambar:'assets/images/logo_gift.webp'),
])),
const SizedBox(height:8),
])),
Positioned(right:8,bottom:92,child:Column(children:[

...tamuMicInfo.values.take(4).map((e)=>kursiMic(e)),if(tamuMicInfo.length>4)Container(width:88,margin:const EdgeInsets.only(bottom:8),padding:const EdgeInsets.symmetric(vertical:4),decoration:BoxDecoration(color:Colors.black.withOpacity(.55),borderRadius:BorderRadius.circular(12)),child:Row(mainAxisAlignment:MainAxisAlignment.center,children:[Text('+${tamuMicInfo.length-4} lagi',style:const TextStyle(color:Colors.white,fontSize:11,fontWeight:FontWeight.bold)),const Icon(Icons.keyboard_arrow_down,color:Colors.white,size:16)])),GestureDetector(onTap:()=>setState(()=>eventTampil=!eventTampil),child:Container(width:22,height:22,decoration:BoxDecoration(color:Colors.black54,shape:BoxShape.circle,border:Border.all(color:const Color(0xFFFFC24B))),child:Icon(eventTampil?Icons.remove:Icons.add,color:Colors.white,size:16))),const SizedBox(height:4),if(eventTampil)GestureDetector(onTap:bukaRankHost,child:SizedBox(width:84,height:112,child:Stack(children:[
Positioned.fill(child:ClipRRect(borderRadius:BorderRadius.circular(14),child:Image.asset('assets/images/banner_event_rank_host.webp',fit:BoxFit.cover,errorBuilder:(_,__,___)=>Container(decoration:BoxDecoration(gradient:const LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[Color(0xFF4A0E8F),Color(0xFF1A0A2E)]),borderRadius:BorderRadius.circular(14),border:Border.all(color:const Color(0xFFFFC24B),width:1.5)),child:const Center(child:Text('EVENT\nRank Room Host\nHarian',textAlign:TextAlign.center,style:TextStyle(color:Color(0xFFFFD76A),fontWeight:FontWeight.w900,fontSize:11))))))),
Positioned(left:4,right:4,bottom:6,child:Container(padding:const EdgeInsets.symmetric(vertical:4,horizontal:2),decoration:BoxDecoration(color:Colors.black54,borderRadius:BorderRadius.circular(14)),child:Column(mainAxisSize:MainAxisSize.min,children:[Text(((rankSaya['rank'] as num?)?.toInt()??0)>0?'Rank #${rankSaya['rank']}':'Belum masuk',textAlign:TextAlign.center,maxLines:1,style:const TextStyle(color:Color(0xFFFFD76A),fontSize:11,fontWeight:FontWeight.w900)),Row(mainAxisAlignment:MainAxisAlignment.center,mainAxisSize:MainAxisSize.min,children:[logoBerlian(12),const SizedBox(width:3),Text('${(rankSaya['rate'] as num?)?.toInt()??0}/menit',maxLines:1,style:const TextStyle(color:Colors.white,fontSize:10,fontWeight:FontWeight.bold))]),Text('Masuk ${formatRupiah((rankSaya['sudah_masuk'] as num?)?.toInt()??0)}',textAlign:TextAlign.center,maxLines:1,style:const TextStyle(color:Colors.white70,fontSize:9))]))),
]))),

])),
if(luckyBanner!=null&&luckyWin>0)Positioned(bottom:212,left:40,right:90,child:TweenAnimationBuilder<double>(tween:Tween(begin:0,end:1),duration:const Duration(milliseconds:350),curve:Curves.easeOutCubic,builder:(_,v,anak)=>Transform.translate(offset:Offset(-70*(1-v),0),child:Opacity(opacity:v.clamp(0.0,1.0),child:anak)),child:Container(padding:const EdgeInsets.symmetric(horizontal:18,vertical:10),decoration:BoxDecoration(image:DecorationImage(image:AssetImage(luckyCombo>=99?'assets/images/banner_win_99.webp':luckyCombo>=50?'assets/images/banner_win_50.webp':luckyCombo>=10?'assets/images/banner_win_10.webp':'assets/images/banner_win_1.webp'),fit:BoxFit.cover),borderRadius:BorderRadius.circular(999),boxShadow:const [BoxShadow(color:Colors.black45,blurRadius:8)]),child:Row(children:[CircleAvatar(radius:18,backgroundColor:Colors.purple,backgroundImage:luckyFoto.isNotEmpty?NetworkImage(luckyFoto):null,child:luckyFoto.isEmpty?const Icon(Icons.person,color:Colors.white,size:20):null),const SizedBox(width:8),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisSize:MainAxisSize.min,children:[Text('${luckyNama.isEmpty?namaProfil.value:luckyNama} Kirim',maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:14)),Row(children:[const Text('WIN ◆ ',style:TextStyle(color:Color(0xFFFFD76A),fontSize:12,fontWeight:FontWeight.w900)),logoBerlian(16),Text(' ${'$luckyWin'.replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'),(m)=>'${m[1]}.')}',style:const TextStyle(color:Colors.white,fontSize:13,fontWeight:FontWeight.w900))])])),Text('x$luckyCombo',style:const TextStyle(color:Color(0xFFB388FF),fontWeight:FontWeight.w900,fontSize:22,fontStyle:FontStyle.italic,shadows:[Shadow(color:Colors.black,blurRadius:4)])),const SizedBox(width:6)])))),if(giftAnim!=null&&luckyBanner==null)Positioned(left:40,bottom:212,right:90,child:Container(padding:const EdgeInsets.symmetric(horizontal:10,vertical:6),decoration:BoxDecoration(color:Colors.black54,borderRadius:BorderRadius.circular(24),border:Border.all(color:const Color(0xFFFFC24B))),child:Row(mainAxisSize:MainAxisSize.min,children:[
const CircleAvatar(radius:18,backgroundColor:Colors.purple,child:Icon(Icons.person,color:Colors.white,size:20)),
const SizedBox(width:8),
Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisSize:MainAxisSize.min,children:[Text(_giftSenderName,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold,fontSize:14)),Text(giftTargetNama.isEmpty?'Dikirim ke host':'Dikirim ke $giftTargetNama',style:const TextStyle(color:Colors.white70,fontSize:11))]),
const SizedBox(width:10),
const Icon(Icons.card_giftcard,color:Color(0xFFFFD76A),size:24),
const SizedBox(width:4),
Text(giftAnim!.split(' ').last,style:const TextStyle(color:Colors.white,fontSize:20,fontWeight:FontWeight.bold,fontStyle:FontStyle.italic)),
]))),
if(bannerGlobal!=null)Positioned(left:0,bottom:268,child:TweenAnimationBuilder<double>(key:ValueKey(bannerGlobalSeq),tween:Tween(begin:0,end:1),duration:const Duration(milliseconds:400),curve:Curves.easeOutCubic,builder:(_,v,anak)=>Transform.translate(offset:Offset(-340*(1-v),0),child:anak),child:Container(padding:const EdgeInsets.fromLTRB(6,6,16,6),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFFFF5C8A),Color(0xFF7B2FFF)]),borderRadius:const BorderRadius.only(topRight:Radius.circular(999),bottomRight:Radius.circular(999)),border:Border.all(color:const Color(0xFFFFD76A),width:1.5),boxShadow:const [BoxShadow(color:Colors.black45,blurRadius:8)]),child:Row(mainAxisSize:MainAxisSize.min,children:[CircleAvatar(radius:20,backgroundColor:Colors.white24,backgroundImage:(bannerGlobal!['foto'] as String).isNotEmpty?NetworkImage(bannerGlobal!['foto'] as String):null,child:(bannerGlobal!['foto'] as String).isEmpty?const Icon(Icons.person,color:Colors.white,size:20):null),const SizedBox(width:8),Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisSize:MainAxisSize.min,children:[Row(mainAxisSize:MainAxisSize.min,children:[Text('${bannerGlobal!['nama']}  Kirim',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold,fontSize:13)),const SizedBox(width:4),Image.asset(gambarGift((bannerGlobal!['gift'] as String).replaceAll(RegExp(r' x\d+$'),'').split(' ').skip(1).join(' ')),width:22,height:22,errorBuilder:(_,__,___)=>const SizedBox(width:22))]),Text('Mendapat ${formatAngka(bannerGlobal!['win'] as int)}',style:const TextStyle(color:Color(0xFFFFE9A8),fontSize:12,fontWeight:FontWeight.bold))]),const SizedBox(width:10),const Text('WIN',style:TextStyle(color:Color(0xFFFFD76A),fontSize:20,fontWeight:FontWeight.w900,fontStyle:FontStyle.italic))])))),
if(comboGift!=null)Positioned(right:8,bottom:100,child:GestureDetector(onTap:(){comboHitung+=jumlahGift;comboHitungVN.value=comboHitung;if(luckyBanner!=null&&luckyCombo!=comboHitung)setState(()=>luckyCombo=comboHitung);mulaiCombo();antreCombo(comboHarga,'${comboGift![0]} ${comboGift![1]}',jumlahGift);},child:Column(mainAxisSize:MainAxisSize.min,children:[
Stack(alignment:Alignment.center,children:[
Container(width:72,height:72,decoration:const BoxDecoration(color:Colors.black54,shape:BoxShape.circle)),
ValueListenableBuilder<double>(valueListenable:comboSisaVN,builder:(_,v,__)=>SizedBox(width:72,height:72,child:CircularProgressIndicator(value:(v/15).clamp(0.0,1.0),strokeWidth:5,color:const Color(0xFF00E676),backgroundColor:Colors.white24))),
Column(mainAxisSize:MainAxisSize.min,children:[ValueListenableBuilder<int>(valueListenable:comboHitungVN,builder:(_,v,__)=>Text('X$v',style:const TextStyle(color:Colors.white,fontSize:12,fontWeight:FontWeight.bold))),Image.asset(gambarGift(comboGift![1] as String),width:46,height:46,fit:BoxFit.contain,errorBuilder:(_,__,___)=>Image.asset('assets/images/logo_gift.webp',width:46,height:46)),const Text('TIMES',style:TextStyle(color:Colors.white70,fontSize:11,fontWeight:FontWeight.bold))]),
]),
const SizedBox(height:4),
Container(padding:const EdgeInsets.symmetric(horizontal:12,vertical:4),decoration:BoxDecoration(color:Colors.black87,borderRadius:BorderRadius.circular(16)),child:Row(mainAxisSize:MainAxisSize.min,children:[logoBerlian(18),const SizedBox(width:4),Text('${diamond}',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold))])),
]))),
if(jackpotSuper>0)Positioned.fill(child:JackpotHidup(key:ValueKey('jp-$jackpotKe-$jackpotSuper'),jumlah:jackpotSuper,nama:jackpotNama,foto:jackpotFoto)),if(giftAnim!=null&&giftAnim!.toLowerCase().contains('mobil'))Positioned(left:0,right:0,bottom:55,height:330,child:MobilKitsuneGift(key:ValueKey('mobil-$giftAnim-$giftAnimKe'))),
 if(giftAnim!=null&&giftAnim!.contains('Lentera'))Positioned(left:0,right:0,bottom:110,child:IgnorePointer(child:Center(child:ShaderMask(shaderCallback:(r)=>LinearGradient(colors:[Colors.transparent,Colors.white,Colors.white,Colors.transparent],stops:[0,.16,.84,1]).createShader(r),blendMode:BlendMode.dstIn,child:ShaderMask(shaderCallback:(r)=>LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[Colors.transparent,Colors.white,Colors.white,Colors.transparent],stops:[0,.14,.86,1]).createShader(r),blendMode:BlendMode.dstIn,child:SizedBox(height:520,child:AnimasiGiftSekali(key:ValueKey('lentera-$giftAnimKe'),aset:'assets/gift_animations/gift_lentera.webp'))))))),
if(giftAnim!=null&&giftAnim!.contains('Kitsune Berlian'))Positioned.fill(child:IgnorePointer(child:Center(child:TweenAnimationBuilder<double>(key:ValueKey('fade-berlian-$giftAnimKe'),tween:Tween(begin:0,end:1),duration:const Duration(milliseconds:250),builder:(_,v,anak)=>Opacity(opacity:v,child:anak),child:ShaderMask(shaderCallback:(r)=>LinearGradient(colors:[Colors.transparent,Colors.white,Colors.white,Colors.transparent],stops:[0,.16,.84,1]).createShader(r),blendMode:BlendMode.dstIn,child:ShaderMask(shaderCallback:(r)=>LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[Colors.transparent,Colors.white,Colors.white,Colors.transparent],stops:[0,.14,.86,1]).createShader(r),blendMode:BlendMode.dstIn,child:ColorFiltered(colorFilter:const ColorFilter.matrix([1,0,0,0,0,0,1,0,0,0,0,0,1,0,0,1.35,1.35,1.35,0,-105]),child:Transform.scale(scale:1.16,child:AnimasiGiftSekali(key:ValueKey('berlian-$giftAnimKe'),aset:'assets/gift_animations/gift_kitsune_transparan.webp'))))))))),if(giftAnim!=null&&!giftAnim!.contains('Kitsune Sakura')&&!giftAnim!.toLowerCase().contains('mobil')&&!giftAnim!.contains('Lentera')&&!giftAnim!.contains('Kitsune Berlian'))Positioned.fill(child:GiftAnimationOverlay(key:ValueKey('gift-$giftAnim-$giftAnimKe'),giftName:giftAnim!,senderName:_giftSenderName,duration:const Duration(seconds:4))),
if(giftAnim!=null&&giftAnim!.contains('Kitsune Sakura'))Positioned.fill(child:KitsuneSakuraGift(key:ValueKey('sakura-$giftAnimKe'),senderName:_giftSenderName,giftName:'Kitsune Sakura',onFinished:(){if(mounted&&giftAnim!=null&&giftAnim!.contains('Kitsune Sakura'))setState(()=>giftAnim=null);})),
if(giftAnim!=null&&giftAnim!.contains('Kitsune '))const Positioned.fill(child:IgnorePointer(child:SakuraJatuh())),
]));}

}

class _BannerRubah extends StatefulWidget {
  final Widget child;
  const _BannerRubah({required this.child});
  @override State<_BannerRubah> createState() => _BannerRubahState();
}
class _BannerRubahState extends State<_BannerRubah>
    with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 900))
    ..repeat(reverse: true);
  @override void dispose() { c.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: c,
      builder: (_, __) {
        final t = c.value;
        return Stack(clipBehavior: Clip.none, children: [
          Transform.scale(scale: 1 + 0.03 * t, child: widget.child),
          Positioned(right: -4, top: -25 - 4 * t,
            child: Transform.rotate(angle: -0.08 + 0.16 * t,
              child: Image.asset('assets/images/lucky_rubah.webp',
                  height: 38, fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const SizedBox()))),
          ]);
          },
        );
  }
}



class SakuraJatuh extends StatefulWidget{const SakuraJatuh({super.key});@override State<SakuraJatuh> createState()=>_SakuraJatuhState();}
class _SakuraJatuhState extends State<SakuraJatuh> with SingleTickerProviderStateMixin{
  late final AnimationController c;
  final acak=Random(7);
  late final List<List<double>> kelopak=List.generate(14,(_)=>[acak.nextDouble(),acak.nextDouble(),0.5+acak.nextDouble()*0.9,7+acak.nextDouble()*8,acak.nextDouble()*6.28]);
  @override void initState(){super.initState();c=AnimationController(vsync:this,duration:const Duration(seconds:14))..repeat();}
  @override void dispose(){c.dispose();super.dispose();}
  @override Widget build(BuildContext context)=>AnimatedBuilder(animation:c,builder:(_,__)=>LayoutBuilder(builder:(_,box)=>Stack(children:[
    for(final k in kelopak)Positioned(
      left:((k[0]+0.05*sin(c.value*6.28*k[2]+k[4]))%1.0)*box.maxWidth,
      top:((k[1]+c.value*k[2])%1.05)*box.maxHeight-20,
      child:Transform.rotate(angle:c.value*6.28+k[4],child:Text('🌸',style:TextStyle(fontSize:k[3],color:Colors.white.withOpacity(0.55))))),
  ])));
}

class LogoRubah extends StatelessWidget{final double ukuran;const LogoRubah({super.key,this.ukuran=40});
@override Widget build(BuildContext context)=>SizedBox(width:ukuran,height:ukuran,child:CustomPaint(painter:_RubahPainter()));}
class _RubahPainter extends CustomPainter{
@override void paint(Canvas c,Size z){
  final w=z.width,h=z.height;
  Paint cat(Color warna)=>Paint()..color=warna..style=PaintingStyle.fill;
  final oranye=cat(const Color(0xFFFF7A18));
  final oranyeTua=cat(const Color(0xFFE85D04));
  final putih=cat(Colors.white);
  final pink=cat(const Color(0xFFFFB3C7));
  final hitam=cat(const Color(0xFF26222A));
  // telinga kiri kanan
  final telingaKiri=Path()..moveTo(w*0.08,h*0.42)..lineTo(w*0.16,h*0.02)..lineTo(w*0.42,h*0.24)..close();
  final telingaKanan=Path()..moveTo(w*0.92,h*0.42)..lineTo(w*0.84,h*0.02)..lineTo(w*0.58,h*0.24)..close();
  c.drawPath(telingaKiri,oranyeTua);c.drawPath(telingaKanan,oranyeTua);
  final dalamKiri=Path()..moveTo(w*0.17,h*0.34)..lineTo(w*0.21,h*0.13)..lineTo(w*0.36,h*0.25)..close();
  final dalamKanan=Path()..moveTo(w*0.83,h*0.34)..lineTo(w*0.79,h*0.13)..lineTo(w*0.64,h*0.25)..close();
  c.drawPath(dalamKiri,pink);c.drawPath(dalamKanan,pink);
  // wajah
  final wajah=Path()
    ..moveTo(w*0.08,h*0.40)
    ..quadraticBezierTo(w*0.10,h*0.78,w*0.50,h*0.98)
    ..quadraticBezierTo(w*0.90,h*0.78,w*0.92,h*0.40)
    ..quadraticBezierTo(w*0.72,h*0.16,w*0.50,h*0.16)
    ..quadraticBezierTo(w*0.28,h*0.16,w*0.08,h*0.40)..close();
  c.drawPath(wajah,oranye);
  // jambul tengah
  final jambul=Path()..moveTo(w*0.40,h*0.20)..lineTo(w*0.50,h*0.34)..lineTo(w*0.60,h*0.20)..quadraticBezierTo(w*0.50,h*0.12,w*0.40,h*0.20)..close();
  c.drawPath(jambul,putih);
  // pipi putih kiri kanan
  final pipiKiri=Path()..moveTo(w*0.10,h*0.52)..quadraticBezierTo(w*0.16,h*0.82,w*0.50,h*0.98)..quadraticBezierTo(w*0.42,h*0.68,w*0.28,h*0.56)..quadraticBezierTo(w*0.18,h*0.50,w*0.10,h*0.52)..close();
  final pipiKanan=Path()..moveTo(w*0.90,h*0.52)..quadraticBezierTo(w*0.84,h*0.82,w*0.50,h*0.98)..quadraticBezierTo(w*0.58,h*0.68,w*0.72,h*0.56)..quadraticBezierTo(w*0.82,h*0.50,w*0.90,h*0.52)..close();
  c.drawPath(pipiKiri,putih);c.drawPath(pipiKanan,putih);
  // blush
  c.drawOval(Rect.fromCenter(center:Offset(w*0.24,h*0.66),width:w*0.16,height:h*0.09),cat(const Color(0xFFFF8FA3).withOpacity(0.75)));
  c.drawOval(Rect.fromCenter(center:Offset(w*0.76,h*0.66),width:w*0.16,height:h*0.09),cat(const Color(0xFFFF8FA3).withOpacity(0.75)));
  // mata
  c.drawOval(Rect.fromCenter(center:Offset(w*0.35,h*0.52),width:w*0.09,height:h*0.13),hitam);
  c.drawOval(Rect.fromCenter(center:Offset(w*0.65,h*0.52),width:w*0.09,height:h*0.13),hitam);
  c.drawCircle(Offset(w*0.365,h*0.49),w*0.018,putih);
  c.drawCircle(Offset(w*0.665,h*0.49),w*0.018,putih);
  // hidung dan mulut
  final hidung=Path()..moveTo(w*0.455,h*0.74)..lineTo(w*0.545,h*0.74)..quadraticBezierTo(w*0.53,h*0.82,w*0.50,h*0.83)..quadraticBezierTo(w*0.47,h*0.82,w*0.455,h*0.74)..close();
  c.drawPath(hidung,hitam);
  final mulut=Paint()..color=const Color(0xFF26222A)..style=PaintingStyle.stroke..strokeWidth=w*0.022..strokeCap=StrokeCap.round;
  c.drawArc(Rect.fromCenter(center:Offset(w*0.455,h*0.83),width:w*0.11,height:h*0.09),0.2,2.2,false,mulut);
  c.drawArc(Rect.fromCenter(center:Offset(w*0.545,h*0.83),width:w*0.11,height:h*0.09),0.7,2.2,false,mulut);
}
@override bool shouldRepaint(covariant CustomPainter oldDelegate)=>false;
}

class EditProfilPage extends StatefulWidget{const EditProfilPage({super.key});@override State<EditProfilPage> createState()=>_EditProfilPageState();}
class _EditProfilPageState extends State<EditProfilPage>{
final namaC=TextEditingController();
final bioC=TextEditingController();
String jk='';
DateTime? tglLahir;
String kodeUndangan='';
List<String> galeri=[];
bool unggah=false;
bool simpanProses=false;
@override void initState(){super.initState();muat();}
@override void dispose(){namaC.dispose();bioC.dispose();super.dispose();}
String normalJK(String v){
  final t=v.toLowerCase();
  if(t.contains('perempuan')||t.contains('wanita')||t=='female')return 'Perempuan';
  if(t.contains('laki')||t.contains('pria')||t=='male')return 'Laki-laki';
  return v;
}
String tglTeks(){
  if(tglLahir==null)return 'Pilih tanggal';
  const bln=['Januari','Februari','Maret','April','Mei','Juni','Juli','Agustus','September','Oktober','November','Desember'];
  return '${tglLahir!.day} ${bln[tglLahir!.month-1]} ${tglLahir!.year}';
}
String tglSimpan()=> '${tglLahir!.year}-${tglLahir!.month.toString().padLeft(2,'0')}-${tglLahir!.day.toString().padLeft(2,'0')}';
Future<void> muat() async{
  final p=await SharedPreferences.getInstance();
  namaProfil.value=p.getString('nama')??namaProfil.value;
  bioProfil=p.getString('bio')??bioProfil;
  if((p.getString('foto')??'').isNotEmpty)fotoProfil.value=p.getString('foto')!;
  try{
    final r=await supa('GET','saldo?id=eq.$userIdKu&select=nama,bio,foto_profil,foto_galeri,jenis_kelamin,tanggal_lahir,kode_undangan&limit=1');
    if(r is List&&r.isNotEmpty){
      final m=r.first as Map;
      if((m['nama']??'').toString().isNotEmpty)namaProfil.value=m['nama'].toString();
      if((m['bio']??'').toString().isNotEmpty)bioProfil=m['bio'].toString();
      final g=m['foto_galeri'];
      if(g is List)galeri=g.map((e)=>e.toString()).where((e)=>e.startsWith('http')).take(6).toList();
      final f=(m['foto_profil']??'').toString();
      if(f.startsWith('http')){fotoProfil.value=f;galeri.remove(f);galeri.insert(0,f);}
      if(galeri.length>6)galeri=galeri.sublist(0,6);
      jk=normalJK((m['jenis_kelamin']??'').toString());
      tglLahir=DateTime.tryParse((m['tanggal_lahir']??'').toString());
      kodeUndangan=(m['kode_undangan']??'').toString();
    }
  }catch(_){}
  if(mounted)setState((){namaC.text=namaProfil.value;bioC.text=bioProfil;});
}
Future<void> simpanGaleri() async{
  await supa('PATCH','saldo?id=eq.$userIdKu',{'foto_profil':galeri.isEmpty?'':galeri.first,'foto_galeri':galeri});
  final p=await SharedPreferences.getInstance();
  await p.setString('foto',fotoProfil.value);
}
Future<void> tambahFoto() async{
  if(galeri.length>=6){
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Foto maksimal 6')));
    return;
  }
  final x=await ImagePicker().pickImage(source:ImageSource.gallery,imageQuality:80,maxWidth:1080);
  if(x==null)return;
  setState(()=>unggah=true);
  final url=await unggahFotoServer(x.path,'profil');
  if(url!=null&&url.startsWith('http')){
    setState((){
      if(!galeri.contains(url))galeri.add(url);
      fotoProfil.value=galeri.first;
    });
    await simpanGaleri();
  }
  if(mounted)setState(()=>unggah=false);
  if((url==null||!url.startsWith('http'))&&mounted){
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Upload foto gagal, coba lagi')));
  }
}
void lihatFoto(int i){
  showDialog(context:context,builder:(c)=>Dialog(insetPadding:EdgeInsets.all(16),child:gambarNet(galeri[i],fit:BoxFit.contain)));
}
void menuFoto(int i){
  showModalBottomSheet(context:context,builder:(c)=>SafeArea(child:Column(mainAxisSize:MainAxisSize.min,children:[
    ListTile(
      leading:Icon(Icons.star,color:Color(0xFFFF4FA3)),
      title:Text(i==0?'Foto profil saat ini':'Jadikan foto profil'),
      onTap:i==0?null:()async{
        Navigator.pop(c);
        final f=galeri.removeAt(i);
        galeri.insert(0,f);
        fotoProfil.value=f;
        setState((){});
        await simpanGaleri();
      },
    ),
    ListTile(
      leading:Icon(Icons.photo),
      title:Text('Lihat foto'),
      onTap:(){Navigator.pop(c);lihatFoto(i);},
    ),
    ListTile(
      leading:Icon(Icons.delete,color:Colors.red),
      title:Text('Hapus foto',style:TextStyle(color:Colors.red)),
      onTap:()async{
        Navigator.pop(c);
        setState((){
          galeri.removeAt(i);
          fotoProfil.value=galeri.isEmpty?'':galeri.first;
        });
        await simpanGaleri();
      },
    ),
  ])));
}
Future<void> editTeks({required String judul,required TextEditingController controller,required String hint,int maxLines=1}) async{
  final c=TextEditingController(text:controller.text);
  String normalkan(String t){
    final b=StringBuffer();
    for(final r in t.runes){
      int? a;
      if(r>=0x1D400&&r<=0x1D419)a=65+r-0x1D400;
      else if(r>=0x1D41A&&r<=0x1D433)a=97+r-0x1D41A;
      else if(r>=0x1D7CE&&r<=0x1D7D7)a=48+r-0x1D7CE;
      else if(r>=0x1D538&&r<=0x1D551)a=65+r-0x1D538;
      else if(r>=0x1D552&&r<=0x1D56B)a=97+r-0x1D552;
      else if(r>=0x1D7D8&&r<=0x1D7E1)a=48+r-0x1D7D8;
      else if(r>=0xFF21&&r<=0xFF3A)a=65+r-0xFF21;
      else if(r>=0xFF41&&r<=0xFF5A)a=97+r-0xFF41;
      else if(r>=0xFF10&&r<=0xFF19)a=48+r-0xFF10;
      else if(r>=0x24B6&&r<=0x24CF)a=65+r-0x24B6;
      else if(r>=0x24D0&&r<=0x24E9)a=97+r-0x24D0;
      else if(r==0x24EA)a=48;
      else if(r>=0x2460&&r<=0x2468)a=49+r-0x2460;
      else if(r>=0x1D49C&&r<=0x1D4B5)a=65+r-0x1D49C;
      else if(r>=0x1D4B6&&r<=0x1D4CF)a=97+r-0x1D4B6;
      else{const khusus=<int,int>{0x212C:66,0x2130:69,0x2131:70,0x210B:72,0x2110:73,0x2112:76,0x2133:77,0x211B:82,0x212F:101,0x210A:103,0x2134:111,0x2102:67,0x210D:72,0x2115:78,0x2119:80,0x211A:81,0x211D:82,0x2124:90};a=khusus[r];}
      b.writeCharCode(a??r);
    }
    return b.toString();
  }
  String ubahGaya(String t,String gaya){
    final dasar=normalkan(t);
    if(gaya=='normal')return dasar;
    final b=StringBuffer();
    for(final r in dasar.runes){
      int? a;
      final cap=r>=65&&r<=90,small=r>=97&&r<=122,dig=r>=48&&r<=57;
      if(gaya=='tebal'){if(cap)a=0x1D400+r-65;else if(small)a=0x1D41A+r-97;else if(dig)a=0x1D7CE+r-48;}
      else if(gaya=='script'){const k=<int,int>{66:0x212C,69:0x2130,70:0x2131,72:0x210B,73:0x2110,76:0x2112,77:0x2133,82:0x211B,101:0x212F,103:0x210A,111:0x2134};a=k[r]??(cap?0x1D49C+r-65:small?0x1D4B6+r-97:null);}
      else if(gaya=='double'){const k=<int,int>{67:0x2102,72:0x210D,78:0x2115,80:0x2119,81:0x211A,82:0x211D,90:0x2124};a=k[r]??(cap?0x1D538+r-65:small?0x1D552+r-97:dig?0x1D7D8+r-48:null);}
      else if(gaya=='bulat'){if(cap)a=0x24B6+r-65;else if(small)a=0x24D0+r-97;else if(r==48)a=0x24EA;else if(dig)a=0x2460+r-49;}
      else if(gaya=='lebar'){if(cap)a=0xFF21+r-65;else if(small)a=0xFF41+r-97;else if(dig)a=0xFF10+r-48;}
      b.writeCharCode(a??r);
    }
    return b.toString();
  }
  void sisip(String sim){
    final sel=c.selection,teks=c.text;
    final pos=(sel.isValid&&sel.start>=0)?sel.start:teks.length;
    final akhir=(sel.isValid&&sel.end>=pos)?sel.end:pos;
    c.value=TextEditingValue(text:teks.replaceRange(pos,akhir,sim),selection:TextSelection.collapsed(offset:pos+sim.length));
  }
  void pakaiGaya(String g){
    final hasil=ubahGaya(c.text,g);
    c.value=TextEditingValue(text:hasil,selection:TextSelection.collapsed(offset:hasil.length));
  }
  final ok=await showDialog<bool>(context:context,builder:(d)=>AlertDialog(
    title:Text(judul),
    content:SizedBox(width:double.maxFinite,child:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:[
      TextField(controller:c,maxLines:maxLines,autofocus:true,decoration:InputDecoration(hintText:hint,border:OutlineInputBorder())),
      if(judul=='Nama')...[
        const SizedBox(height:10),
        const Text('Pratinjau di room:',style:TextStyle(color:Colors.black54,fontSize:12)),
        const SizedBox(height:4),
        ValueListenableBuilder<TextEditingValue>(valueListenable:c,builder:(_,v,__)=>Container(width:double.infinity,padding:const EdgeInsets.symmetric(horizontal:12,vertical:10),decoration:BoxDecoration(color:const Color(0xFF1E0B33),borderRadius:BorderRadius.circular(12)),child:Text(v.text.trim().isEmpty?hint:v.text,style:const TextStyle(color:Colors.white,fontSize:17,fontWeight:FontWeight.bold)))),
        const SizedBox(height:12),
        const Text('Ketuk ikon buat masukin ke nama:',style:TextStyle(color:Colors.black54,fontSize:12)),
        const SizedBox(height:6),
        Wrap(spacing:6,runSpacing:6,children:[for(final sim in const ['🌺','♡','♥','✿','❀','☆','★','✦','✧','♛','♕','☾','⚡','♪','❥','♡⃝'])ActionChip(label:Text(sim),onPressed:()=>sisip(sim))]),
        const SizedBox(height:12),
        const Text('Model huruf:',style:TextStyle(color:Colors.black54,fontSize:12)),
        const SizedBox(height:6),
        Wrap(spacing:6,runSpacing:6,children:[for(final g in <String,String>{'Normal':'normal','𝐓𝐞𝐛𝐚𝐥':'tebal','𝓢𝓬𝓻𝓲𝓹𝓽':'script','𝔻𝕠𝕦𝕓𝕝𝕖':'double','Ⓑⓤⓛⓐⓣ':'bulat','ｌｅｂａｒ':'lebar'}.entries)ActionChip(label:Text(g.key),onPressed:()=>pakaiGaya(g.value))]),
        const SizedBox(height:8),
        const Text('Bisa juga tempel nama fancy buatanmu sendiri dari mana pun.',style:TextStyle(color:Colors.black54,fontSize:12)),
      ],
    ]))),
    actions:[
      TextButton(onPressed:()=>Navigator.pop(d,false),child:Text('Batal')),
      ElevatedButton(onPressed:()=>Navigator.pop(d,true),child:Text('Simpan')),
    ],
  ));
  if(ok==true&&mounted)setState(()=>controller.text=c.text.trim());
}
Future<void> editKode() async{
  final c=TextEditingController(text:kodeUndangan);
  final ok=await showDialog<bool>(context:context,builder:(d)=>AlertDialog(
    title:Text('Kode Undangan'),
    content:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:[
      TextField(controller:c,autofocus:true,decoration:InputDecoration(hintText:'Masukkan kode undangan',border:OutlineInputBorder())),
      SizedBox(height:10),
      Text('Kode dari orang atau agensi yang mengundang kamu.',style:TextStyle(color:Colors.black54,fontSize:13)),
    ]),
    actions:[
      TextButton(onPressed:()=>Navigator.pop(d,false),child:Text('Batal')),
      ElevatedButton(onPressed:()=>Navigator.pop(d,true),child:Text('Tautkan')),
    ],
  ));
  if(ok==true&&mounted)setState(()=>kodeUndangan=c.text.trim());
}
void pilihJK(){
  showModalBottomSheet(context:context,builder:(c)=>SafeArea(child:Column(mainAxisSize:MainAxisSize.min,children:[
    ListTile(
      leading:Icon(Icons.male,color:Color(0xFF2196F3)),
      title:Text('Laki-laki'),
      trailing:jk=='Laki-laki'?Icon(Icons.check,color:Color(0xFFFF4FA3)):null,
      onTap:(){setState(()=>jk='Laki-laki');Navigator.pop(c);},
    ),
    ListTile(
      leading:Icon(Icons.female,color:Color(0xFFFF4FA3)),
      title:Text('Perempuan'),
      trailing:jk=='Perempuan'?Icon(Icons.check,color:Color(0xFFFF4FA3)):null,
      onTap:(){setState(()=>jk='Perempuan');Navigator.pop(c);},
    ),
  ])));
}
Future<void> pilihTanggal() async{
  final d=await showDatePicker(context:context,initialDate:tglLahir??DateTime(2000,1,1),firstDate:DateTime(1950),lastDate:DateTime.now());
  if(d!=null&&mounted)setState(()=>tglLahir=d);
}
Future<void> simpan() async{
  final namaBaru=namaC.text.trim();
  if(namaBaru.isEmpty){
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Nama tidak boleh kosong')));
    return;
  }
  setState(()=>simpanProses=true);
  final data=<String,dynamic>{
    'nama':namaBaru,
    'bio':bioC.text.trim(),
    'jenis_kelamin':jk,
    'kode_undangan':kodeUndangan,
    'foto_profil':galeri.isEmpty?fotoProfil.value:galeri.first,
    'foto_galeri':galeri,
  };
  if(tglLahir!=null)data['tanggal_lahir']=tglSimpan();
  final hasil=await supa('PATCH','saldo?id=eq.$userIdKu',data);
  if(hasil is! List||hasil.isEmpty){
    final err=(await SharedPreferences.getInstance()).getString('kitsune_supabase_error');
    if(mounted){
      setState(()=>simpanProses=false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(duration:const Duration(seconds:12),content:Text('Nama gagal tersimpan: ${err??hasil}')));
    }
    return;
  }
  namaProfil.value=namaBaru;
  bioProfil=bioC.text.trim();
  final p=await SharedPreferences.getInstance();
  await p.setString('nama',namaBaru);
  await p.setString('nama_profil',namaBaru);
  await p.setString('bio',bioProfil);
  await supa('PATCH','hosts?owner_id=eq.$userIdKu',{'nama_tampil':namaBaru});
   await supa('PATCH','profil_publik?id=eq.$userIdKu',{'nama':namaBaru,'foto_profil':galeri.isEmpty?fotoProfil.value:galeri.first});
  if(mounted){
    setState(()=>simpanProses=false);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Profil tersimpan, nama baru langsung dipakai')));
    Navigator.pop(context,true);
  }
}
  Widget slotFoto(int i,double tinggi){
  if(i<galeri.length){
    return InkWell(onTap:()=>menuFoto(i),child:Container(
      height:tinggi,
      decoration:BoxDecoration(
        borderRadius:BorderRadius.circular(14),
        border:i==0?Border.all(color:Color(0xFFFF4FA3),width:2.5):null,
        image:DecorationImage(image:NetworkImage(galeri[i]),fit:BoxFit.cover),
      ),
      child:i==0?Align(alignment:Alignment.bottomLeft,child:Container(
        margin:EdgeInsets.all(8),
        padding:EdgeInsets.symmetric(horizontal:10,vertical:4),
        decoration:BoxDecoration(color:Color(0xFFFF4FA3),borderRadius:BorderRadius.circular(20)),
        child:Text('Foto Profil',style:TextStyle(color:Colors.white,fontSize:11,fontWeight:FontWeight.bold)),
      )):null,
    ));
  }
  return InkWell(onTap:()=>tambahFoto(),child:Container(
    height:tinggi,
    decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(14),border:Border.all(color:Color(0xFFE3E3EA))),
    child:Icon(Icons.add,color:Colors.grey,size:34),
  ));
}
Widget baris(String label,String nilai,VoidCallback onTap,{bool pink=false}){
  return InkWell(onTap:onTap,child:Padding(padding:EdgeInsets.symmetric(vertical:16),child:Row(children:[
    SizedBox(width:112,child:Text(label,style:TextStyle(fontSize:15,fontWeight:FontWeight.w700,color:Color(0xFF1A1A2E)))),
    Expanded(child:Text(nilai,textAlign:TextAlign.right,maxLines:1,overflow:TextOverflow.ellipsis,style:TextStyle(fontSize:15,color:pink?Color(0xFFFF4FA3):Colors.black54))),
    SizedBox(width:6),
    Icon(Icons.chevron_right,color:Colors.black38),
  ])));
}
@override Widget build(BuildContext context)=>Scaffold(
  backgroundColor:Color(0xFFF6F6F8),
  appBar:AppBar(
    backgroundColor:Color(0xFFF6F6F8),
    elevation:0,
    iconTheme:IconThemeData(color:Color(0xFF1A1A2E)),
    title:Text('Edit Profil',style:TextStyle(color:Color(0xFF1A1A2E),fontWeight:FontWeight.bold)),
    actions:[TextButton(onPressed:simpanProses?null:()=>simpan(),child:Text('Simpan',style:TextStyle(color:Color(0xFFFF4FA3),fontWeight:FontWeight.bold,fontSize:16)))],
  ),
  body:Stack(children:[
    ListView(padding:EdgeInsets.all(16),children:[
      Text('Foto (${galeri.length}/6)',style:TextStyle(fontSize:16,fontWeight:FontWeight.w800,color:Color(0xFF1A1A2E))),
      SizedBox(height:10),
      Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Expanded(flex:2,child:slotFoto(0,230)),
        SizedBox(width:10),
        Expanded(child:Column(children:[slotFoto(1,110),SizedBox(height:10),slotFoto(2,110)])),
      ]),
      SizedBox(height:10),
      Row(children:[
        Expanded(child:slotFoto(3,110)),
        SizedBox(width:10),
        Expanded(child:slotFoto(4,110)),
        SizedBox(width:10),
        Expanded(child:slotFoto(5,110)),
      ]),
      SizedBox(height:18),
      Container(
        padding:EdgeInsets.symmetric(horizontal:16),
        decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(16)),
        child:Column(children:[
          baris('Nama',namaC.text.isEmpty?'Atur nama':namaC.text,()=>editTeks(judul:'Nama',controller:namaC,hint:'Nama kamu')),
          Divider(height:1),
          baris('Jenis Kelamin',jk.isEmpty?'Pilih':jk,pilihJK),
          Divider(height:1),
          baris('Tanggal Lahir',tglTeks(),()=>pilihTanggal()),
          Divider(height:1),
          baris('Tentang Saya',bioC.text.isEmpty?'Tulis tentang kamu':bioC.text,()=>editTeks(judul:'Tentang Saya',controller:bioC,hint:'Tulis tentang kamu',maxLines:4)),
          Divider(height:1),
          baris('Kode Undangan',kodeUndangan.isEmpty?'Ketuk untuk menautkan':kodeUndangan,()=>editKode(),pink:kodeUndangan.isEmpty),
        ]),
      ),
      SizedBox(height:20),
      SizedBox(width:double.infinity,child:ElevatedButton(
        onPressed:simpanProses?null:()=>simpan(),
        style:ElevatedButton.styleFrom(backgroundColor:Color(0xFFFF4FA3),foregroundColor:Colors.white,padding:EdgeInsets.symmetric(vertical:16),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(14))),
        child:Text(simpanProses?'Menyimpan...':'Simpan',style:TextStyle(fontWeight:FontWeight.bold,fontSize:16)),
      )),
    ]),
    if(unggah)Positioned.fill(child:Container(color:Colors.black26,child:Center(child:CircularProgressIndicator(color:Color(0xFFFF4FA3))))),
  ]),
);
}

double bHalus=beautyHalus,bCerah=beautyCerah,bMerah=beautyMerah,bTajam=beautyTajam,bTirus=beautyTirus;

class PersiapanPage extends StatefulWidget{
const PersiapanPage({super.key,required this.onMulai,this.onMulaiParty});
final void Function(String,String,int) onMulai;
final void Function(String,int,bool)? onMulaiParty;
@override State<PersiapanPage> createState()=>_PersiapanPageState();}
class _PersiapanPageState extends State<PersiapanPage>{
final judul=TextEditingController();
String? cover;String? coverUrl;bool unggah=false;int efek=1;bool panel=false;bool modeParty=false;bool partyAudio=false;int kursiParty=9;
lk.LocalVideoTrack? prevTrack;bool prevSiap=false;
final mimi=<double>[0,100,40,55,10];
@override void initState(){super.initState();mulaiPreview();muatCoverLama();}
Future<void> muatCoverLama()async{final p=await SharedPreferences.getInstance();final lokal=p.getString('cover_host')??'';if(lokal.startsWith('http')&&mounted)setState(()=>coverUrl=lokal);try{final r=await supa('GET','hosts?owner_id=eq.$userIdKu&select=cover&limit=1');if(r is List&&r.isNotEmpty){final c=(r.first['cover']??'').toString();if(c.startsWith('http')){await p.setString('cover_host',c);if(mounted&&cover==null)setState(()=>coverUrl=c);}}}catch(_){}}
Future<void> mulaiPreview()async{
await [Permission.camera,Permission.microphone].request();await muatBeautyRemote();bHalus=mimi[1]/100;bCerah=mimi[2]/100;bMerah=0;bTajam=mimi[3]/100;bTirus=mimi[4]/100;beautyHalus=bHalus;beautyCerah=bCerah;beautyMerah=0;beautyTajam=bTajam;beautyTirus=bTirus;
try{prevTrack=await lk.LocalVideoTrack.createCameraTrack(await OrbitBeauty.cameraOptions(OrbitBeautySettings.of(OrbitBeautyProfile.fairSoft).copyWith(temperature:bSuhu,blemish:bTitik,darkFactor:bGelap,blurRadius:bBlur,lipShade:OrbitMakeupShade.berry,blushShade:OrbitMakeupShade.softPink,smooth:beautyHalus*0.35*bCapSmooth,whiten:beautyCerah*1.12*bCapCerah,rosy:beautyMerah*bKaliMerah>1?1:beautyMerah*bKaliMerah,thinFace:beautyTirus*6*bKaliTirus,sharpen:beautyTajam*1.09*bKaliTajam,glow:beautyCerah*bKaliGlow,eyeBrighten:beautyHalus*bKaliMata,lipTint:beautyMerah*bKaliBibir>1?1:beautyMerah*bKaliBibir,lipGloss:beautyMerah*bKaliLipGloss>1?1:beautyMerah*bKaliLipGloss,eyeDefine:beautyHalus*bKaliEyeDefine,contour:beautyHalus*bKaliContour,highlight:beautyCerah*bKaliHighlight,contrast:beautyHalus*0.6*bKaliKontras,vibrance:beautyCerah*bKaliVibrance,lowLight:beautyCerah*bKaliLowLight),base:lk.CameraCaptureOptions(params:lk.VideoParameters(dimensions:lk.VideoDimensions(720,1280),encoding:lk.VideoEncoding(maxBitrate:br720,maxFramerate:25)))));}catch(_){}
if(mounted)setState(()=>prevSiap=prevTrack!=null);}
void terapkanPreview(){
  bHalus=mimi[1]/100;bCerah=mimi[2]/100;bMerah=0;bTajam=mimi[3]/100;bTirus=mimi[4]/100;
  beautyHalus=bHalus;beautyCerah=bCerah;beautyMerah=0;beautyTajam=bTajam;beautyTirus=bTirus;
  final t=prevTrack;
  if(t!=null){
    OrbitBeauty.of(t as dynamic)?.setSettings(
      OrbitBeautySettings.of(OrbitBeautyProfile.fairSoft)
        .copyWith(temperature:bSuhu,blemish:bTitik,darkFactor:bGelap,blurRadius:bBlur,lipShade:OrbitMakeupShade.berry,blushShade:OrbitMakeupShade.softPink,smooth:bHalus*0.35*bCapSmooth,whiten:bCerah*1.12*bCapCerah,rosy:bMerah*bKaliMerah>1?1:bMerah*bKaliMerah,thinFace:bTirus*6*bKaliTirus,sharpen:bTajam*1.09*bKaliTajam,glow:bCerah*bKaliGlow,eyeBrighten:bHalus*bKaliMata,lipTint:bMerah*bKaliBibir>1?1:bMerah*bKaliBibir,lipGloss:bMerah*bKaliLipGloss>1?1:bMerah*bKaliLipGloss,eyeDefine:bHalus*bKaliEyeDefine,contour:bHalus*bKaliContour,highlight:bCerah*bKaliHighlight,contrast:bHalus*0.6*bKaliKontras,vibrance:bCerah*bKaliVibrance,lowLight:bCerah*bKaliLowLight));
  }
}
void pilihEfek(int i){efek=i;if(i==0){mimi[1]=0;mimi[2]=0;mimi[3]=0;mimi[4]=0;}terapkanPreview();setState((){});} void atur(double v){mimi[efek]=v*100;terapkanPreview();setState((){});} @override void dispose(){prevTrack?.stop();judul.dispose();super.dispose();}
Future<void> pilihCover()async{
final x=await ImagePicker().pickImage(source:ImageSource.gallery,imageQuality:80,maxWidth:1080);
if(x!=null){setState((){cover=x.path;unggah=true;});final url=await unggahFotoServer(x.path);if(url!=null)(await SharedPreferences.getInstance()).setString('cover_host',url);if(mounted)setState((){coverUrl=url;unggah=false;});if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(url!=null?'Foto cover tersimpan di server':'Foto gagal naik ke server, cek bucket foto')));}}
Widget sliderBeauty(String l,double v,ValueChanged<double> f)=>Row(children:[SizedBox(width:95,child:Text(l,style:const TextStyle(color:Colors.white))),Expanded(child:Slider(value:v,activeColor:const Color(0xFFFF2E63),onChanged:f))]);
@override Widget build(BuildContext context)=>Scaffold(backgroundColor:Colors.black,
body:Stack(children:[
Positioned.fill(child:(modeParty&&partyAudio)?Container(decoration:const BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[Color(0xFF2A1450),Color(0xFF170A33)]))):prevSiap?(videoSamaHost(prevTrack!,false)):const Center(child:Column(mainAxisSize:MainAxisSize.min,children:[CircularProgressIndicator(color:Color(0xFFFF2E88)),SizedBox(height:16),Text('KITSUNE LIVE',style:TextStyle(color:Colors.white,fontSize:22,fontWeight:FontWeight.w900,letterSpacing:4))]))),
SafeArea(child:Column(children:[
Row(children:[IconButton(icon:const Icon(Icons.close,color:Colors.white,size:30),onPressed:()=>Navigator.pop(context)),const Spacer(),if(!(modeParty&&partyAudio))IconButton(icon:const Icon(Icons.auto_fix_high,color:Colors.white,size:26),onPressed:()=>setState(()=>panel=!panel)),if(!(modeParty&&partyAudio))IconButton(icon:const Icon(Icons.cameraswitch,color:Colors.white,size:26),onPressed:(){if(prevTrack!=null)rtc.Helper.switchCamera(prevTrack!.mediaStreamTrack);})]),
Container(margin:const EdgeInsets.symmetric(horizontal:16),padding:const EdgeInsets.all(10),
decoration:BoxDecoration(color:Colors.black54,borderRadius:BorderRadius.circular(16)),
child:Row(children:[
GestureDetector(onTap:pilihCover,child:Container(width:64,height:64,
decoration:BoxDecoration(color:Colors.white24,borderRadius:BorderRadius.circular(12),
image:cover!=null?DecorationImage(image:FileImage(File(cover!)),fit:BoxFit.cover):coverUrl!=null?DecorationImage(image:NetworkImage(coverUrl!),fit:BoxFit.cover):null),
child:(cover==null&&coverUrl==null)?const Column(mainAxisAlignment:MainAxisAlignment.center,children:[
Icon(Icons.add_photo_alternate,color:Colors.white),Text('Cover',style:TextStyle(color:Colors.white,fontSize:11))]):null)),
const SizedBox(width:12),
Expanded(child:TextField(controller:judul,maxLength:60,
style:const TextStyle(color:Colors.white,fontSize:16),
decoration:const InputDecoration(hintText:'Masukkan judul live',
hintStyle:TextStyle(color:Colors.white54),border:InputBorder.none,counterText:'')))])),
const Spacer(),
if(panel&&!(modeParty&&partyAudio))Container(margin:const EdgeInsets.symmetric(horizontal:16),
padding:const EdgeInsets.all(14),
decoration:BoxDecoration(color:Colors.black54,borderRadius:BorderRadius.circular(20)),
child:Column(children:[
Row(children:[const Text('Percantik',style:TextStyle(color:Colors.white,fontWeight:FontWeight.bold,fontSize:16)),const SizedBox(width:16),InkWell(onTap:(){},child:const Text('Filter',style:TextStyle(color:Colors.white54,fontSize:16))),const SizedBox(width:16),InkWell(onTap:(){},child:const Text('Stiker',style:TextStyle(color:Colors.white54,fontSize:16))),const Spacer(),InkWell(onTap:(){mimi[1]=100;mimi[2]=40;mimi[3]=55;mimi[4]=10;efek=1;terapkanPreview();setState((){});},child:const Text('Reset',style:TextStyle(color:Colors.white54)))]),
const SizedBox(height:14),
Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[
for(var e in [('none',Icons.block),('Smooth',Icons.face_retouching_natural),('Brighten',Icons.wb_sunny_outlined),('Sharpen',Icons.change_history),('Slim Face',Icons.face_outlined)].asMap().entries)
InkWell(onTap:()=>pilihEfek(e.key),child:Column(children:[
Container(width:52,height:52,decoration:BoxDecoration(shape:BoxShape.circle,color:Colors.white10,border:Border.all(color:efek==e.key?const Color(0xFFFF2E63):Colors.white38,width:efek==e.key?2:1)),child:Icon(e.value.$2,color:Colors.white,size:26)),
const SizedBox(height:6),
Text(e.value.$1,style:TextStyle(color:efek==e.key?Colors.white:Colors.white70,fontSize:11))]))]),
const SizedBox(height:8),
if(efek>0)sliderBeauty(['none','Smooth','Brighten','Sharpen','Slim Face'][efek],mimi[efek]/100,atur)])),
const SizedBox(height:12),
if(modeParty)Column(children:[
Row(mainAxisAlignment:MainAxisAlignment.center,children:[
for(final a in [false,true])Padding(padding:const EdgeInsets.symmetric(horizontal:6),child:GestureDetector(onTap:()=>setState((){partyAudio=a;if(!a&&kursiParty==16)kursiParty=9;}),child:Container(padding:const EdgeInsets.symmetric(horizontal:22,vertical:10),decoration:BoxDecoration(color:partyAudio==a?const Color(0xFF7B2FF7):Colors.white24,borderRadius:BorderRadius.circular(24)),child:Row(mainAxisSize:MainAxisSize.min,children:[Icon(a?Icons.mic:Icons.videocam,color:Colors.white,size:18),const SizedBox(width:6),Text(a?'Audio':'Video',style:TextStyle(color:Colors.white,fontWeight:partyAudio==a?FontWeight.bold:FontWeight.normal))])))),
]),
const SizedBox(height:14),
Row(mainAxisAlignment:MainAxisAlignment.center,crossAxisAlignment:CrossAxisAlignment.start,children:[
for(final k in partyAudio?[4,6,9,16]:[4,6,9])Padding(padding:const EdgeInsets.symmetric(horizontal:14),child:GestureDetector(onTap:()=>setState(()=>kursiParty=k),child:Column(children:[
Column(children:[for(var r=0;r<(k/(k==4?2:k==16?4:3)).ceil();r++)Row(mainAxisSize:MainAxisSize.min,children:[for(var c=0;c<(k==4?2:k==16?4:3);c++)Container(width:k==16?7.0:11.0,height:k==16?7.0:11.0,margin:const EdgeInsets.all(1.5),decoration:BoxDecoration(color:kursiParty==k?Colors.white:Colors.white38,borderRadius:BorderRadius.circular(2)))])]),
const SizedBox(height:4),
Text('$k',style:TextStyle(color:kursiParty==k?Colors.white:Colors.white54,fontSize:11,fontWeight:kursiParty==k?FontWeight.bold:FontWeight.normal)),
]))),
]),
const SizedBox(height:14),
])
else Row(mainAxisAlignment:MainAxisAlignment.spaceEvenly,children:[
TextButton.icon(onPressed:()=>setState(()=>panel=!panel),icon:const Icon(Icons.auto_fix_high,color:Colors.white),label:Text('Percantik',style:TextStyle(color:panel?const Color(0xFFFF2E63):Colors.white))),
TextButton.icon(onPressed:(){if(prevTrack!=null)rtc.Helper.switchCamera(prevTrack!.mediaStreamTrack);},icon:const Icon(Icons.cameraswitch,color:Colors.white),label:const Text('Balik',style:TextStyle(color:Colors.white)))]),
Padding(padding:const EdgeInsets.symmetric(horizontal:16,vertical:8),child:SizedBox(width:double.infinity,height:54,child:ElevatedButton(style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFF7B2FF7),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(28))),onPressed:modeParty?()async{await prevTrack?.stop();prevTrack=null;widget.onMulaiParty?.call(judul.text.trim().isEmpty||judul.text.trim()=='Live pertamaku'?(partyAudio?'Party Audio':'Party Video'):judul.text.trim(),kursiParty,partyAudio);}:(cover==null&&coverUrl==null)?pilihCover:unggah?null:()async{if(coverUrl==null){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Cover belum tersimpan di server, pilih ulang covernya')));return;}ScaffoldMessenger.of(context).hideCurrentSnackBar();await prevTrack?.stop();prevTrack=null;widget.onMulai(coverUrl!,judul.text.trim().isEmpty?'Live pertamaku':judul.text.trim(),efek);},child:Row(mainAxisAlignment:MainAxisAlignment.center,children:[Icon(modeParty&&partyAudio?Icons.mic:Icons.videocam,color:Colors.white),const SizedBox(width:8),Text(modeParty?'Mulai Live':(cover==null&&coverUrl==null)?'Pilih Cover Dulu':unggah?'Mengunggah foto...':'Mulai Live',style:const TextStyle(color:Colors.white,fontSize:18,fontWeight:FontWeight.bold))])))),
Row(mainAxisAlignment:MainAxisAlignment.center,children:[
GestureDetector(onTap:()=>setState(()=>modeParty=false),child:Column(children:[Text('Live',style:TextStyle(color:!modeParty?Colors.white:Colors.white54,fontWeight:!modeParty?FontWeight.bold:FontWeight.normal,fontSize:16)),const SizedBox(height:4),Container(width:5,height:5,decoration:BoxDecoration(shape:BoxShape.circle,color:!modeParty?Colors.white:Colors.transparent))])),
const SizedBox(width:56),
GestureDetector(onTap:()=>setState(()=>modeParty=true),child:Column(children:[Text('Pesta',style:TextStyle(color:modeParty?Colors.white:Colors.white54,fontWeight:modeParty?FontWeight.bold:FontWeight.normal,fontSize:16)),const SizedBox(height:4),Container(width:5,height:5,decoration:BoxDecoration(shape:BoxShape.circle,color:modeParty?Colors.white:Colors.transparent))])),
]),
const SizedBox(height:14)]))]));
}


class VerifikasiIdentitasPage extends StatelessWidget{
const VerifikasiIdentitasPage({super.key});
Widget _tips(IconData ikon,String label)=>Expanded(child:Column(children:[Container(width:64,height:64,decoration:const BoxDecoration(shape:BoxShape.circle,color:Color(0xFFF1F1F5)),child:Icon(ikon,color:Colors.black54,size:28)),const SizedBox(height:8),Text(label,textAlign:TextAlign.center,style:const TextStyle(color:Colors.black54,fontSize:13))]));
@override Widget build(BuildContext context){
if(statusHostKu=='menunggu'){return Scaffold(backgroundColor:Colors.white,body:SafeArea(child:Padding(padding:const EdgeInsets.all(20),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[Align(alignment:Alignment.centerLeft,child:IconButton(onPressed:()=>Navigator.pop(context),icon:const Icon(Icons.arrow_back_ios_new,color:Colors.black87))),const Spacer(),const Icon(Icons.hourglass_top,color:Color(0xFF7B2FF7),size:72),const SizedBox(height:18),const Text('Menunggu Persetujuan',textAlign:TextAlign.center,style:TextStyle(color:Colors.black87,fontSize:24,fontWeight:FontWeight.w800)),const SizedBox(height:10),const Text('Verifikasi wajah kamu sudah terkirim dan sedang dicek manual oleh admin.',textAlign:TextAlign.center,style:TextStyle(color:Colors.black54,height:1.4)),const Spacer()]))));}
return Scaffold(backgroundColor:Colors.white,body:Container(decoration:const BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[Color(0xFFEAF4FF),Colors.white,Color(0xFFFFF0F7)])),child:SafeArea(child:Padding(padding:const EdgeInsets.fromLTRB(20,8,20,24),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
Row(children:[IconButton(onPressed:()=>Navigator.pop(context),icon:const Icon(Icons.arrow_back_ios_new,color:Colors.black87)),const Expanded(child:Text('Verifikasi Identitas',textAlign:TextAlign.center,style:TextStyle(color:Colors.black87,fontSize:17,fontWeight:FontWeight.w700))),const SizedBox(width:48)]),
const SizedBox(height:34),
const Text('Verifikasi Identitas',textAlign:TextAlign.center,style:TextStyle(color:Colors.black87,fontSize:28,fontWeight:FontWeight.w800)),
const SizedBox(height:10),
const Text('Pastikan pencahayaan baik dan selesaikan sendiri.',textAlign:TextAlign.center,style:TextStyle(color:Colors.black45,fontSize:15,height:1.4)),
const SizedBox(height:38),
Center(child:Stack(alignment:Alignment.center,children:[Container(width:190,height:190,decoration:const BoxDecoration(shape:BoxShape.circle,gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[Color(0xFFBFE3FF),Color(0xFFEAF7FF)]))),const Icon(Icons.face,color:Color(0xFF5B7C99),size:118),Positioned(top:58,child:Container(width:178,height:3,color:const Color(0xFF35C4FF)))])),
const Spacer(),
Row(children:[_tips(Icons.visibility_off,'Hindari silau'),_tips(Icons.wb_sunny,'Cahaya cukup'),_tips(Icons.block,'18+ saja')]),
const SizedBox(height:38),
InkWell(onTap:()async{final hasil=await Navigator.push<File>(context,MaterialPageRoute(builder:(_)=>const VerifikasiWajahScanPage()));if(hasil!=null&&context.mounted)Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>DaftarHostPage(selfieAwal:hasil)));},borderRadius:BorderRadius.circular(999),child:Container(height:58,decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFFFF4FD8),Color(0xFF7B2FF7)]),borderRadius:BorderRadius.circular(999)),child:const Center(child:Text('Verifikasi',style:TextStyle(color:Colors.white,fontSize:18,fontWeight:FontWeight.w800))))),
])))));
}
}
Path _pathSegiEnam(Size s)=>Path()..moveTo(s.width*.5,0)..lineTo(s.width,s.height*.25)..lineTo(s.width,s.height*.75)..lineTo(s.width*.5,s.height)..lineTo(0,s.height*.75)..lineTo(0,s.height*.25)..close();
class _SegiEnamClipper extends CustomClipper<Path>{@override Path getClip(Size s)=>_pathSegiEnam(s);@override bool shouldReclip(covariant CustomClipper<Path> old)=>false;}
class _BingkaiWajahPainter extends CustomPainter{
final double progres;const _BingkaiWajahPainter(this.progres);
@override void paint(Canvas c,Size s){
final path=_pathSegiEnam(s);
c.drawPath(path,Paint()..color=Colors.grey.shade300..style=PaintingStyle.stroke..strokeWidth=5);
if(progres>0){for(final m in path.computeMetrics()){c.drawPath(m.extractPath(0,m.length*progres),Paint()..color=Colors.amber..style=PaintingStyle.stroke..strokeWidth=6..strokeCap=StrokeCap.round);}}
final wajah=Rect.fromCenter(center:Offset(s.width*.5,s.height*.44),width:s.width*.70,height:s.height*.68);
final garis=Paint()..color=Colors.white..style=PaintingStyle.stroke..strokeWidth=2.5;
c.drawOval(wajah,garis);
c.drawArc(Rect.fromCenter(center:Offset(s.width*.5,s.height*.98),width:s.width*.82,height:s.height*.42),pi,pi,false,garis);
double y=wajah.top+18;while(y<wajah.center.dy){c.drawLine(Offset(s.width*.5,y),Offset(s.width*.5,y+8),garis);y+=16;}
}
@override bool shouldRepaint(covariant _BingkaiWajahPainter old)=>old.progres!=progres;
}
class VerifikasiWajahScanPage extends StatefulWidget{const VerifikasiWajahScanPage({super.key});@override State<VerifikasiWajahScanPage> createState()=>_VerifikasiWajahScanPageState();}
class _VerifikasiWajahScanPageState extends State<VerifikasiWajahScanPage>{
final _renderer=rtc.RTCVideoRenderer();
final _detektor=FaceDetector(options:FaceDetectorOptions(performanceMode:FaceDetectorMode.fast,enableClassification:true,minFaceSize:0.12));
rtc.MediaStream? _stream;Timer? _timer;bool _siap=false;bool _cek=false;bool _selesai=false;bool _mataTutup=false;bool _sudahKedip=false;double _progres=0;String _pesan='Menyiapkan kamera...';bool _pesanBuruk=false;DateTime? _diamSejak;
@override void initState(){super.initState();_terangLayar(1);_mulai();}
@override void dispose(){_terangLayar(-1);_timer?.cancel();_detektor.close();final stream=_stream;if(stream!=null){for(final t in stream.getTracks()){t.stop();}}_renderer.dispose();super.dispose();}
static const _perangkat=MethodChannel('kitsune/perangkat');Future<void> _terangLayar(double nilai)async{try{await _perangkat.invokeMethod('terangLayar',nilai);}catch(_){}}Future<void> _mulai()async{
final izin=await Permission.camera.request();
if(!izin.isGranted){if(mounted)setState((){_pesan='Izin kamera ditolak';_pesanBuruk=true;});return;}
try{
await _renderer.initialize();
_stream=await rtc.navigator.mediaDevices.getUserMedia({'audio':false,'video':{'facingMode':'user'}});
_renderer.srcObject=_stream;
if(!mounted)return;
setState((){_siap=true;_pesan='Posisikan wajah di dalam bingkai';});
_timer=Timer.periodic(const Duration(milliseconds:400),(_)=>_cekWajah());
}catch(_){if(mounted)setState((){_pesan='Kamera gagal dibuka';_pesanBuruk=true;});}
}
Future<void> _cekWajah()async{
if(_cek||_selesai||_stream==null)return;_cek=true;
try{
final tracks=_stream!.getVideoTracks();if(tracks.isEmpty)return;
final buffer=await tracks.first.captureFrame();final bytes=buffer.asUint8List();
final dir=await getTemporaryDirectory();final berkas=File('${dir.path}/cek_wajah_verifikasi.png');await berkas.writeAsBytes(bytes,flush:true);
final wajah=await _detektor.processImage(InputImage.fromFilePath(berkas.path));
final codec=await ui.instantiateImageCodec(bytes);final frame=await codec.getNextFrame();final gambar=frame.image;
final data=await gambar.toByteData(format:ui.ImageByteFormat.rawRgba);
String pesan;bool buruk=false;bool pas=false;
if(wajah.isEmpty){pesan='Posisikan wajah di dalam bingkai';buruk=true;}
else if(wajah.length>1){pesan='Pastikan hanya satu wajah';buruk=true;}
else{
final f=wajah.first;final b=f.boundingBox;
final cx=(b.left+b.width/2)/gambar.width;final cy=(b.top+b.height/2)/gambar.height;
final lebarWajah=b.width/gambar.width;final tinggiWajah=b.height/gambar.height;
double terang=128;
if(data!=null){final px=data.buffer.asUint8List();int total=0;int jumlah=0;final x0=b.left.clamp(0.0,gambar.width-1.0).toInt();final x1=b.right.clamp(0.0,gambar.width.toDouble()).toInt();final y0=b.top.clamp(0.0,gambar.height-1.0).toInt();final y1=b.bottom.clamp(0.0,gambar.height.toDouble()).toInt();final langkahX=max(1,((x1-x0)/24).floor());final langkahY=max(1,((y1-y0)/24).floor());for(int y=y0;y<y1;y+=langkahY){for(int x=x0;x<x1;x+=langkahX){final idx=(y*gambar.width+x)*4;if(idx+2<px.length){total+=(px[idx]*.299+px[idx+1]*.587+px[idx+2]*.114).round();jumlah++;}}}if(jumlah>0)terang=total/jumlah;}
if(terang<55){pesan='Cahaya terlalu gelap';buruk=true;}
else if(terang>218){pesan='Cahaya terlalu terang';buruk=true;}
else if(cx<.28||cx>.72||cy<.20||cy>.74){pesan='Posisikan wajah di dalam bingkai';buruk=true;}
else if(lebarWajah<.18||tinggiWajah<.15){pesan='Dekatkan wajah ke kamera';buruk=true;}
else if(lebarWajah>.92||tinggiWajah>.98){pesan='Jauhkan wajah sedikit';buruk=true;}
else if((f.headEulerAngleY??0).abs()>25||(f.headEulerAngleZ??0).abs()>25){pesan='Hadapkan wajah lurus ke kamera';buruk=true;}
else{
pas=true;
final kiri=f.leftEyeOpenProbability;final kanan=f.rightEyeOpenProbability;
if(kiri==null||kanan==null){_sudahKedip=true;}
else if(kiri<.35&&kanan<.35){_mataTutup=true;}
else if(_mataTutup&&kiri>.6&&kanan>.6){_sudahKedip=true;_mataTutup=false;}
pesan=_sudahKedip?'Diam sebentar':'Kedip sekali';
}
}
gambar.dispose();codec.dispose();
if(!mounted)return;
if(pas&&_sudahKedip){
_diamSejak??=DateTime.now();
final lama=DateTime.now().difference(_diamSejak!).inMilliseconds;
_progres=(lama/1800).clamp(0.0,1.0).toDouble();
if(_progres>=1){
_selesai=true;_timer?.cancel();
final hasil=File('${dir.path}/verifikasi_wajah_${DateTime.now().millisecondsSinceEpoch}.png');
await hasil.writeAsBytes(bytes,flush:true);
if(mounted)Navigator.pop(context,hasil);
return;
}
}else{_diamSejak=null;_progres=0;}
setState((){_pesan=pesan;_pesanBuruk=buruk;});
}catch(_){}finally{_cek=false;}
}
@override Widget build(BuildContext context){
final lebar=min(MediaQuery.of(context).size.width*.92,380.0);
return Scaffold(backgroundColor:Colors.white,body:SafeArea(child:Column(children:[
Align(alignment:Alignment.centerRight,child:IconButton(onPressed:()=>Navigator.pop(context),icon:const Icon(Icons.close,color:Colors.black87,size:28))),
const Spacer(),
Center(child:SizedBox(width:lebar,height:lebar*1.05,child:Stack(children:[
ClipPath(clipper:_SegiEnamClipper(),child:Container(color:Colors.black,child:_siap?ColorFiltered(colorFilter:const ColorFilter.matrix([1.35,0,0,0,18,0,1.35,0,0,18,0,0,1.35,0,18,0,0,0,1,0]),child:rtc.RTCVideoView(_renderer,mirror:true,objectFit:rtc.RTCVideoViewObjectFit.RTCVideoViewObjectFitCover)):const Center(child:CircularProgressIndicator(color:Colors.white)))),
Positioned.fill(child:CustomPaint(painter:_BingkaiWajahPainter(_progres))),
]))),
const SizedBox(height:26),
Padding(padding:const EdgeInsets.symmetric(horizontal:24),child:Text(_pesan,textAlign:TextAlign.center,style:TextStyle(color:_pesanBuruk?Colors.red:Colors.black87,fontSize:18,fontWeight:FontWeight.w600))),
const Spacer(),
const Text('Pastikan hanya kamu yang terlihat',style:TextStyle(color:Colors.black45,fontSize:13)),
const SizedBox(height:24),
])));
}
}
class DaftarHostPage extends StatefulWidget{const DaftarHostPage({super.key,this.selfieAwal});final File? selfieAwal;@override State<DaftarHostPage> createState()=>_DaftarHostPageState();}
class _DaftarHostPageState extends State<DaftarHostPage>{
 final namaC=TextEditingController();final waC=TextEditingController();final kodeC=TextEditingController();
 File? selfie;bool proses=false;bool selesai=false;bool kodeTerikat=false;@override void initState(){super.initState();selfie=widget.selfieAwal;supa('POST','rpc/status_kode_undangan',{}).then((r){if(r is Map&&r['terikat']==true&&mounted)setState(()=>kodeTerikat=true);});}
 Future<void> ambilWajah()async{final hasil=await Navigator.push<File>(context,MaterialPageRoute(builder:(_)=>const VerifikasiWajahScanPage()));if(hasil!=null&&mounted)setState(()=>selfie=hasil);}
 bool get lengkap=>namaC.text.trim().isNotEmpty&&waC.text.trim().length>=9&&selfie!=null;
 Future<void> kirim() async {
    if (!lengkap || proses) return;
    setState(() => proses = true);

    try {
      final selfiePath = await unggahFotoVerifikasi(selfie!.path);
      if (selfiePath == null) {
        throw Exception('Upload selfie gagal');
      }

      final r = await supa('POST', 'rpc/kirim_pengajuan_host', {
        'p_nama': namaC.text.trim(),
        'p_wa': waC.text.trim(),
        'p_selfie_path': selfiePath,
        'p_ktp_path': null,
      });

      if (r is! num) {
        throw Exception('Pengajuan gagal disimpan');
      }
      final kodeUndangan=int.tryParse(kodeC.text.trim());
      if (kodeUndangan != null) {
        await supa('POST', 'rpc/tautkan_kode_undangan', {'p_kode': kodeUndangan});
      }

      await supa('POST','rpc/setujui_host_otomatis',{});
      if (!mounted) return;
      setState(() {
        proses = false;
        selesai = true;
      });
    } catch (e) {
      debugPrint('Pengajuan host gagal: $e');
      if (!mounted) return;
      setState(() => proses = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengirim pendaftaran: $e')),
      );
    }
  }

  Widget kotak(String judul,String sub,File? f,IconData ikon,VoidCallback tap)=>Expanded(child:InkWell(onTap:tap,child:Container(height:150,decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(16),border:Border.all(color:Colors.pink.shade200,width:2)),child:f!=null?ClipRRect(borderRadius:BorderRadius.circular(14),child:Stack(fit:StackFit.expand,children:[Image.file(f,fit:BoxFit.cover),const Positioned(top:6,right:6,child:CircleAvatar(backgroundColor:Colors.green,radius:14,child:Icon(Icons.check,color:Colors.white,size:16)))])):Column(mainAxisAlignment:MainAxisAlignment.center,children:[Icon(ikon,size:42,color:Colors.pink),const SizedBox(height:8),Text(judul,style:const TextStyle(fontWeight:FontWeight.bold,color:Color(0xFF3A2438))),Text(sub,style:const TextStyle(fontSize:11,color:Colors.grey),textAlign:TextAlign.center)]))));
 Widget rank(String a,String b,Color c)=>Container(margin:const EdgeInsets.only(bottom:8),padding:const EdgeInsets.symmetric(horizontal:14,vertical:12),decoration:BoxDecoration(color:c,borderRadius:BorderRadius.circular(12)),child:Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[Text(a,style:const TextStyle(fontWeight:FontWeight.bold,color:Color(0xFF3A2438))),Text('$b diamond/menit',style:const TextStyle(fontWeight:FontWeight.bold,fontSize:16,color:Color(0xFF3A2438)))]));
 @override Widget build(BuildContext context)=>Scaffold(backgroundColor:const Color(0xFFFFF0F6),appBar:AppBar(backgroundColor:Colors.pink,foregroundColor:Colors.white,title:const Text('Jadi Host Kitsune')),body:Theme(data:ThemeData.light(),child:selesai?const Center(child:Padding(padding:EdgeInsets.all(24),child:Column(mainAxisSize:MainAxisSize.min,children:[Icon(Icons.check_circle,color:Colors.green,size:80),SizedBox(height:16),Text('Verifikasi berhasil!',style:TextStyle(fontSize:22,fontWeight:FontWeight.bold)),SizedBox(height:8),Text('Kamu sudah jadi host. Sekarang bisa mulai live.',textAlign:TextAlign.center)]))):ListView(padding:const EdgeInsets.all(16),children:[
  ClipRRect(borderRadius:BorderRadius.circular(16),child:Image.asset('assets/images/banner_join_host.webp')),
  const SizedBox(height:16),
  if(kodeTerikat)Container(padding:const EdgeInsets.symmetric(horizontal:14,vertical:12),decoration:BoxDecoration(color:Colors.green.shade50,borderRadius:BorderRadius.circular(12),border:Border.all(color:Colors.green.shade300)),child:const Row(children:[Icon(Icons.check_circle,color:Colors.green),SizedBox(width:8),Expanded(child:Text('Kode undangan sudah terpasang',style:TextStyle(fontWeight:FontWeight.bold,color:Color(0xFF2E7D32))))])),
  if(!kodeTerikat)TextField(controller:kodeC,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Kode Undangan (kalau ada)',hintText:'Isi kode dari teman yang mengajak kamu',prefixIcon:Icon(Icons.mail,color:Colors.pink),filled:true,fillColor:Colors.white,border:OutlineInputBorder())),
  const SizedBox(height:16),
  const Text('Dapat Diamond Per Menit',style:TextStyle(fontSize:20,fontWeight:FontWeight.bold,color:Color(0xFF3A2438))),
  const Text('Rate malam di bawah ini, pagi separuhnya. Makin tinggi rank, makin besar penghasilanmu!',style:TextStyle(color:Color(0xFF6B5566))),
  const SizedBox(height:12),
  rank('🏆 Rank 1-10','100',Colors.orange.shade100),
  rank('🥈 Rank 11-20','50',Colors.purple.shade100),
  rank('🥉 Lainnya','20',Colors.pink.shade100),
  Container(padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:Colors.amber.shade100,borderRadius:BorderRadius.circular(12)),child:const Text('Pagi 09.00-18.00: 50/25/10 diamond\nMalam 18.00-00.00: 100/50/20 diamond\nMaks 4 jam per sesi',textAlign:TextAlign.center,style:TextStyle(fontWeight:FontWeight.bold,color:Color(0xFF3A2438)))),
  const SizedBox(height:16),
  TextField(controller:namaC,onChanged:(_)=>setState((){}),decoration:const InputDecoration(labelText:'Nama Lengkap *',filled:true,fillColor:Colors.white,border:OutlineInputBorder())),
  const SizedBox(height:12),
  TextField(controller:waC,onChanged:(_)=>setState((){}),keyboardType:TextInputType.phone,decoration:const InputDecoration(labelText:'Nomor WhatsApp *',hintText:'Contoh: 081234567890',filled:true,fillColor:Colors.white,border:OutlineInputBorder())),
  const SizedBox(height:16),
  Row(children:[kotak('Verifikasi Wajah','Scan wajah langsung',selfie,Icons.face,()=>ambilWajah())]),
  const SizedBox(height:20),
  SizedBox(height:54,child:ElevatedButton(onPressed:lengkap&&!proses?kirim:null,style:ElevatedButton.styleFrom(backgroundColor:Colors.pink,foregroundColor:Colors.white),child:Text(proses?'Mengirim...':'Kirim Pendaftaran →',style:const TextStyle(fontSize:17,fontWeight:FontWeight.bold)))),
  const SizedBox(height:10),
  const Text('Data kamu hanya digunakan untuk verifikasi host.',textAlign:TextAlign.center,style:TextStyle(fontSize:11,color:Colors.grey)),
 ])));
}

Future<void> gantiFotoProfil(BuildContext context)async{
 final x=await ImagePicker().pickImage(source:ImageSource.gallery,imageQuality:80,maxWidth:800);
 if(x==null)return;
 if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Mengupload foto...')));
 final url=await unggahFotoServer(x.path,'profil');
 if(url==null){if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Gagal upload foto, coba lagi')));return;}
 fotoProfil.value=url;await (await SharedPreferences.getInstance()).setString('foto',url);
 await supa('PATCH','saldo?id=eq.$userIdKu',{'foto_profil':url});
 if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Foto profil tersimpan')));
}

class PartyRoom extends StatefulWidget{
  final Host host;final bool isHost;
  const PartyRoom({super.key,required this.host,required this.isHost});
  @override State<PartyRoom> createState()=>_PartyRoomState();
}
class _PartyRoomState extends State<PartyRoom>{
  lk.Room? lkRoom;lk.EventsListener<lk.RoomEvent>? lkListener;
  List<Map<String,dynamic>> kursi=[];List<Map<String,dynamic>> chat=[];
  int diamondParty=0;List? giftPilihParty;int jumlahGiftParty=1;int? giftTargetParty;String giftTargetNamaParty='';bool giftSemuaParty=false;
  final semuaParty=[['✦','Kantong Hoki Rubah',500,'Lucky',1,0],['✦','Hujan Sakura',4000,'Lucky',1,0],['✦','Ekor Sakura',200,'Lucky',1,0],['✦','Bintang Ekor',500,'Lucky',1,0],['✦','Bulan Kitsune',1000,'Lucky',1,0],['✦','Lentera Kitsune',2000,'Lucky',1,0],['✦','Permata Ekor',200,'Lucky',1,5],['✦','Lonceng Rubah',200,'Lucky',1,5],['✦','Cermin Rubah',500,'Lucky',1,5],['✦','Topeng Rubah',200,'Lucky',1,5],['✦','Sembilan Ekor',1000,'Lucky',1,3],['✦','Payung Sakura',500,'Lucky',1,3],['✦','Gelang Lonceng',500,'Lucky',1,5],['✦','Rubah Emas',2000,'Lucky',1,5],['✦','Peti Rubah',1000,'Lucky',1,3],['✦','Kipas Sakura',200,'Lucky',1,3],['✦','Kipas Sembilan Ekor',500,'Lucky',1,3],['✦','Api Rubah',500,'Lucky',1,3],['✦','Mahkota Rubah',1000,'Lucky',1,3],['✦','Torii Sakura',1000,'Lucky',1,3],['✦','Keranjang Sakura',2000,'Lucky',1,3],['✦','Berlian Ekor',2000,'Lucky',1,3],['🌹','Mawar',100,'Event',0],['🚗','Mobil',35000,'Seru',2],['🦊','Kitsune',9600,'Vibe',2],['🎁','Kotak',500,'Event',0],['❤️','Hati',50,'',0],['⭐','Bintang',200,'',0],['👑','Mahkota',5000,'Seru',2],['💎','Berlian',10000,'Vibe',2],['🎂','Kue',2000,'Event',0],['✦','Kitsune Lentera',30000,'Vibe',2],['✦','Kitsune Bola Api',30000,'Vibe',2],['✦','Kitsune Sakura',50000,'Vibe',2],['✦','Kitsune Bulan',50000,'Vibe',2],['✦','Kitsune Torii',100000,'Vibe',2],['✦','Kitsune Berlian',100000,'Vibe',2],['✦','Angpau Kitsune',25000,'Global',2],];
  Set<String> bicaraIds={};bool micKu=false;bool kameraKu=false;bool tersambung=false;
  String status='Menyambungkan...';Timer? timer;int penonton=0;
  final input=TextEditingController();
  String get channel=>'kitsune-Host${widget.host.ownerId}';
  String? get roomId=>widget.host.roomId;
  Map<String,dynamic>? get kursiKu{
    for(final k in kursi){if('${k['user_id']}'=='$userIdKu')return k;}
    return null;
  }
  
String temaKode='';String kendaraanKode='';String kendaraanNama='';bool kendaraanTampil=false;Timer? timerKendaraan;int kendaraanKe=0;int kendaraanTingkat=0;List<List<Object>> kendaraanAntrean=[];bool kendaraanSibuk=false;Set<int> kursiDikenal={};DateTime waktuMasukParty=DateTime.now();
Future<void> muatTemaParty()async{final id=widget.host.ownerId??0;if(id<=0)return;final m=await itemDipakaiUser(id);final k=m['tema']??'';if(k.isNotEmpty&&mounted)setState(()=>temaKode=k);}
Future<void> tampilKendaraan(int id,String nama,{int tingkat=0})async{
 kendaraanAntrean.add(<Object>[id,nama,tingkat]);
 if(kendaraanSibuk)return;
 kendaraanSibuk=true;
 while(kendaraanAntrean.isNotEmpty&&mounted){
  final a=kendaraanAntrean.removeAt(0);
  var m=await itemDipakaiUser(a[0] as int);
  var k=m['kendaraan']??'';
  if(k.isEmpty){_cacheItemDipakai.remove(a[0] as int);m=await itemDipakaiUser(a[0] as int);k=m['kendaraan']??'';}
  if(k.isEmpty||!mounted)continue;
  timerKendaraan?.cancel();
  setState((){kendaraanKode=k;kendaraanNama=a[1] as String;kendaraanTingkat=a[2] as int;kendaraanTampil=true;kendaraanKe++;});
  await Future.delayed(const Duration(milliseconds:4400));
  if(mounted)setState(()=>kendaraanTampil=false);
  await Future.delayed(const Duration(milliseconds:160));
 }
 kendaraanSibuk=false;
}
void cekKendaraanKursi(){
 final sekarang=<int>{};
 for(final k in kursi){final id=int.tryParse('${k['user_id']}')??0;if(id>0)sekarang.add(id);}
 if(DateTime.now().difference(waktuMasukParty).inSeconds<8){kursiDikenal=sekarang;return;}
 final baru=sekarang.difference(kursiDikenal);
 kursiDikenal=sekarang;
 
}

@override void initState(){super.initState();muatTemaParty();if(!widget.isHost)Future.delayed(const Duration(milliseconds:150),(){if(mounted)tampilKendaraan(userIdKu,namaProfil.value,tingkat:levelKu);});jumlahKursi=widget.host.jumlahKursi;mulai();}
  Future<void> mulai()async{
    await muatKursi();await muatChat();await sambung(widget.isHost);
    if(!widget.isHost){
      await supa('DELETE','kehadiran?id=eq.$userIdKu');
      await supa('POST','kehadiran',{'id':'$userIdKu','host':channel});
    }
    timer=Timer.periodic(const Duration(seconds:3),(_){if(DateTime.now().second%15<3){muatKursi();hitungPenonton();}if(DateTime.now().second%30<3)muatChat();if(widget.isHost&&roomId!=null&&DateTime.now().second%15<3){supa('PATCH','hosts?id=eq.$roomId',{'last_seen':DateTime.now().toUtc().toIso8601String(),'penonton':penonton});}});
    hitungPenonton();
  }
  Future<void> hitungPenonton()async{
    final r=await supa('GET','kehadiran?host=eq.${Uri.encodeComponent(channel)}&select=id');
    if(r is List&&mounted)setState(()=>penonton=r.length);
  }
  Future<void> muatKursi()async{
    if(roomId==null)return;
    final r=await supa('GET','party_kursi?room_id=eq.$roomId&select=nomor,user_id,nama,foto,mic_nyala,terkunci,gift_total&order=nomor.asc');
    if(r is List&&mounted){
      setState(()=>kursi=r.map((e)=>Map<String,dynamic>.from(e as Map)).toList());
      final k=kursiKu;
      if(k!=null&&k['mic_nyala']==false&&micKu){
        micKu=false;lkRoom?.localParticipant?.setMicrophoneEnabled(false);
        if(mounted)setState((){});
      }
      if(k==null&&(micKu||kameraKu)&&!widget.isHost){
        micKu=false;kameraKu=false;lkRoom?.localParticipant?.setMicrophoneEnabled(false);lkRoom?.localParticipant?.setCameraEnabled(false);
        if(mounted)setState((){});
      }
    }
  cekKendaraanKursi();}
  Future<void> muatChat()async{
    final r=await supa('GET','chat_room?room=eq.${Uri.encodeComponent(channel)}&select=*&order=id.desc&limit=50');
    if(r is List&&mounted){
      setState(()=>chat=r.reversed.map((e)=>Map<String,dynamic>.from(e as Map)).toList());
    }
  }
  void _tambahChatParty(Map<String,dynamic> m){if(!mounted)return;setState((){chat.add(m);if(chat.length>80)chat.removeRange(0,chat.length-80);});} void _terimaDataParty(List<int> bytes){try{final payload=Map<String,dynamic>.from(jsonDecode(utf8.decode(bytes)) as Map);if(payload['t']=='party_kursi'){muatKursi();return;}if(payload['t']=='party_gift'){if('${payload['pengirim']}'!='$userIdKu')_tambahChatParty({'pengirim':payload['pengirim'],'nama':payload['nama']??'Tamu','pesan':payload['pesan']??'','level':payload['level']??0,'vip':payload['vip']??0});muatKursi();return;}if(payload['t']!='party_chat')return;if('${payload['pengirim']}'=='$userIdKu')return;_tambahChatParty({'pengirim':payload['pengirim'],'nama':payload['nama']??'Tamu','pesan':payload['pesan']??'','level':payload['level']??0,'vip':payload['vip']??0});}catch(_){}} Future<void> _kirimDataParty(Map<String,dynamic> payload)async{try{await lkRoom?.localParticipant?.publishData(utf8.encode(jsonEncode(payload)),reliable:true);}catch(_){}} Future<void> sambung(bool bolehMic)async{
    try{
      if(bolehMic){
        final izin=await Permission.microphone.request();
        if(izin!=PermissionStatus.granted){
          if(mounted)setState(()=>status='Izin mic ditolak, aktifkan di Pengaturan HP');
          return;
        }
        if(partyVideo){
          final izinKamera=await Permission.camera.request();
          if(izinKamera!=PermissionStatus.granted&&mounted)setState(()=>status='Izin kamera ditolak, tampil foto saja');
        }
      }
      final c=HttpClient();c.connectionTimeout=const Duration(seconds:8);
      final param=widget.isHost?'host=1':(bolehMic?'mic=1':'host=0');
      final r=await c.getUrl(Uri.parse('https://live.kitsunelive.my.id/token?room=${Uri.encodeComponent(channel)}&identity=$userIdKu&name=${Uri.encodeComponent(namaProfil.value)}&$param'));
      r.headers.set('apikey',supaKey);
      final sesi=Supabase.instance.client.auth.currentSession?.accessToken??supaKey;
      r.headers.set('Authorization','Bearer $sesi');
      r.headers.set('content-type','application/json');
      final resp=await r.close().timeout(const Duration(seconds:8));
      final txt=await resp.transform(utf8.decoder).join().timeout(const Duration(seconds:8));
      c.close();
      final data=jsonDecode(txt) as Map;
      final token=data['token']?.toString()??'';
      final url=data['url']?.toString()??'';
      if(token.isEmpty||url.isEmpty){
        if(mounted)setState(()=>status='Gagal ambil token: $txt');
        return;
      }
      final lama=lkRoom;
      final room=lk.Room(roomOptions:const lk.RoomOptions(adaptiveStream:true,dynacast:true));
      lkRoom=room;
      lkListener=room.createListener()
        ..on<lk.ActiveSpeakersChangedEvent>((e){
          if(mounted)setState(()=>bicaraIds=e.speakers.map((p)=>p.identity).toSet());
        })
        ..on<lk.TrackSubscribedEvent>((e){if(e.track is lk.VideoTrack)e.publication.setVideoQuality(lk.VideoQuality.HIGH);if(e.track is lk.AudioTrack){try{rtc.Helper.setVolume(volumeLive,e.track.mediaStreamTrack);}catch(_){}}if(mounted)setState((){});})
        ..on<lk.TrackUnsubscribedEvent>((e){if(mounted)setState((){});})
        ..on<lk.ParticipantConnectedEvent>((e){if(mounted)setState((){});final id=int.tryParse(e.participant.identity.replaceAll(RegExp(r"[^0-9]"),''))??0;if(id>0&&id!=userIdKu){()async{final pr=await supa('GET','profil_publik?id=eq.$id&select=nama,level');var nama=e.participant.name.isNotEmpty?e.participant.name:'ID $id';var tingkat=0;if(pr is List&&pr.isNotEmpty){if('${pr.first['nama']??''}'.trim().isNotEmpty)nama='${pr.first['nama']}'.trim();tingkat=int.tryParse('${pr.first['level']??0}')??0;}if(mounted)await tampilKendaraan(id,nama,tingkat:tingkat);}();}})
        ..on<lk.ParticipantDisconnectedEvent>((e){if(mounted)setState((){});})..on<lk.DataReceivedEvent>((e){_terimaDataParty(e.data);});
      await lama?.disconnect();
      await room.connect(url,token).timeout(const Duration(seconds:10));
      try{await lk.Hardware.instance.setSpeakerphoneOn(true);aturJalurVolumeLive(true);}catch(_){}
      if(bolehMic){
        await room.localParticipant?.setMicrophoneEnabled(true,audioCaptureOptions:opsiMicLive);
        micKu=true;
        if(partyVideo){
          try{await room.localParticipant?.setCameraEnabled(true);kameraKu=true;}catch(_){kameraKu=false;}
        }
      }
      if(mounted)setState((){tersambung=true;status=widget.isHost?'Party kamu jalan':'Tersambung';});
    }catch(e){
      if(mounted)setState(()=>status='Gagal sambung: $e');
    }
  }
  Future<void> naikKursi(int nomor)async{
    if(roomId==null)return;
    final r=await supa('POST','rpc/party_naik_kursi',{'p_room_id':roomId,'p_nomor':nomor});
    if(r is Map&&r['ok']==true){
      await muatKursi();await sambung(true);await _kirimDataParty({'t':'party_kursi'});
    }else if(mounted){
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('${r is Map?(r['message']??r):r}')));
    }
  }
  Future<void> turunKursi()async{
    if(roomId==null)return;
    await supa('POST','rpc/party_turun_kursi',{'p_room_id':roomId});
    micKu=false;kameraKu=false;
    await lkRoom?.localParticipant?.setMicrophoneEnabled(false);
    await lkRoom?.localParticipant?.setCameraEnabled(false);
    await muatKursi();await _kirimDataParty({'t':'party_kursi'});
    if(mounted)setState((){});
  }
  Future<void> aturKursi(int nomor,String aksi)async{
    if(roomId==null)return;
    final r=await supa('POST','rpc/party_atur_kursi',{'p_room_id':roomId,'p_nomor':nomor,'p_aksi':aksi});
    if(r is Map&&r['ok']==true){await muatKursi();await _kirimDataParty({'t':'party_kursi'});}
    else if(mounted){
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('${r is Map?(r['message']??r):r}')));
    }
  }
  Future<void> ubahJumlah(int jumlah)async{
    if(roomId==null)return;
    final r=await supa('POST','rpc/party_ubah_jumlah_kursi',{'p_room_id':roomId,'p_jumlah_kursi':jumlah});
    if(r is Map&&r['ok']==true){
      if(mounted)setState((){});
      await muatKursi();await _kirimDataParty({'t':'party_kursi'});
    }else if(mounted){
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('${r is Map?(r['message']??r):r}')));
    }
  }
  Future<void> kirimChat()async{
    final teks=input.text.trim();if(teks.isEmpty)return;
    input.clear();
    final item=<String,dynamic>{'pengirim':userIdKu,'nama':namaProfil.value,'pesan':teks,'level':levelKu,'vip':vipLevel()};_tambahChatParty(item);await _kirimDataParty({'t':'party_chat',...item});await supa('POST','chat_room',{'room':channel,...item});
  }
  Future<void> keluar()async{
    if(widget.isHost){final ya=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:const Text('Akhiri live?'),content:const Text('Party akan ditutup untuk semua penonton.'),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Cancel')),ElevatedButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Akhiri'))]));if(ya!=true)return;}
    if(widget.isHost&&roomId!=null){
      await supa('POST','rpc/party_tutup_room',{'p_room_id':roomId});
    }else{
      await turunKursi();
      await supa('DELETE','kehadiran?id=eq.$userIdKu');
    }
    if(mounted)Navigator.pop(context);
  }
  @override void dispose(){
    aturJalurVolumeLive(false);timer?.cancel();input.dispose();
    lkListener?.dispose();lkRoom?.disconnect();
    if(!widget.isHost)supa('DELETE','kehadiran?id=eq.$userIdKu');
    super.dispose();
  }
  int jumlahKursi=9;
  Map<String,dynamic>? kursiNomor(int nomor){
    for(final k in kursi){if((k['nomor'] as num?)?.toInt()==nomor)return k;}
    return null;
  }
  
  Future<void> muatDiamondParty()async{
    final r=await supa('GET','saldo?id=eq.$userIdKu&select=diamond');
    if(r is List&&r.isNotEmpty&&mounted)setState(()=>diamondParty=int.tryParse('${r[0]['diamond']}')??diamondParty);
  }
  Future<void> kirimGiftParty(List g,int jumlah,void Function(void Function()) set)async{
    final targetAwal=giftTargetParty??widget.host.ownerId;
    if(targetAwal==null){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('ID tujuan tidak valid, gift belum terkirim')));return;}
    var targets=giftSemuaParty?kursi.where((k)=>k['user_id']!=null).map((k)=>int.tryParse('${k['user_id']}')??0).where((id)=>id>0).toSet().toList():<int>[targetAwal];
    if(targets.isEmpty)targets=[targetAwal];
    final hargaSatuan=(g[2] as int)*jumlah;
    final harga=hargaSatuan*targets.length;
    if(diamondParty<harga){Navigator.push(context,MaterialPageRoute(builder:(_)=>halamanTopUpUmum(diamondParty)));return;}
    final lucky=g[3]=='Lucky';
    var saldoBaru=diamondParty;var cashback=0;var jackpot=0;var terkirim=0;
    for(final target in targets){
      final r=await supa('POST',lucky?'rpc/kirim_lucky_gift':'rpc/kirim_gift',{'p_pengirim':userIdKu,'p_harga':hargaSatuan,'p_host':target,if(!lucky)'p_cashback':0,'p_nama_gift':g[1],'p_jumlah':jumlah});
      if(r is List&&r.isNotEmpty){saldoBaru=(r[0]['saldo'] as num).toInt();cashback+=(r[0]['cashback'] as num?)?.toInt()??0;jackpot+=(r[0]['jackpot_menang'] as num?)?.toInt()??0;terkirim++;supa('POST','kontribusi_gift',{'dari_id':userIdKu,'ke_id':target,'jumlah':hargaSatuan});}else break;
    }
    if(terkirim>0&&mounted){
      setState(()=>diamondParty=saldoBaru);set((){});
      (await SharedPreferences.getInstance()).setInt('diamond',saldoBaru);
      final ke=giftSemuaParty?'Semua (${targets.length} orang)':(giftTargetNamaParty.isNotEmpty?giftTargetNamaParty:(widget.host.namaTampil??widget.host.name));
      final pesan='mengirim ${g[1]} x$jumlah ke $ke${jackpot>0?' JACKPOT +$jackpot':cashback>0?' WIN +$cashback':''}';
      _tambahChatParty({'pengirim':userIdKu,'nama':namaProfil.value,'pesan':pesan,'level':levelKu,'vip':vipLevel()});
      await _kirimDataParty({'t':'party_gift','pengirim':userIdKu,'nama':namaProfil.value,'pesan':pesan,'level':levelKu,'vip':vipLevel()});
      muatKursi();
      if(terkirim<targets.length)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Gift terkirim ke $terkirim dari ${targets.length} orang')));
      else if(cashback>0||jackpot>0)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(jackpot>0?'JACKPOT +$jackpot diamond':'WIN +$cashback diamond')));
    }else if(mounted){
      final prefs=await SharedPreferences.getInstance();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(duration:const Duration(seconds:12),content:Text(prefs.getString('kitsune_supabase_error')??'Gift gagal terkirim')));
    }
  }

  Future<void> panelGiftParty({int? targetId,String targetNama=''})async{
    giftTargetParty=(targetId!=null&&targetId>0)?targetId:null;giftSemuaParty=false;
    giftTargetNamaParty=targetNama;
    await muatDiamondParty();
    if(!mounted)return;
    int tabGift=1;
    showModalBottomSheet(context:context,isScrollControlled:true,backgroundColor:Colors.transparent,builder:(c)=>StatefulBuilder(builder:(c,set){
      final tampil=semuaParty.where((g)=>g[1]!='Angpau Kitsune'&&(tabGift==0||g[4]==tabGift)).toList();
      return Container(decoration:const BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[Color(0xFF33202F),Color(0xFF140B16)]),borderRadius:BorderRadius.vertical(top:Radius.circular(20))),padding:const EdgeInsets.fromLTRB(16,14,16,20),child:Column(mainAxisSize:MainAxisSize.min,children:[
        Container(width:44,height:4,decoration:BoxDecoration(color:Colors.white30,borderRadius:BorderRadius.circular(4))),
        const SizedBox(height:10),
        Align(alignment:Alignment.centerLeft,child:Text('Kirim gift ke ${giftSemuaParty?'Semua yang duduk':giftTargetNamaParty.isNotEmpty?giftTargetNamaParty:(widget.host.namaTampil??widget.host.name)}',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:15))),
        const SizedBox(height:10),
        SizedBox(height:58,child:ListView(scrollDirection:Axis.horizontal,children:[
for(final k in kursi.where((k)=>k['user_id']!=null)) Builder(builder:(_){final id=int.tryParse('${k['user_id']}')??0;final foto='${k['foto']??''}';final namaK='${k['nama']??'Tamu'}'.trim();final dipilih=!giftSemuaParty&&(giftTargetParty??widget.host.ownerId)==id;return GestureDetector(onTap:()=>set((){giftSemuaParty=false;giftTargetParty=id==widget.host.ownerId?null:id;giftTargetNamaParty=namaK.isEmpty?'Tamu':namaK;}),child:Container(margin:const EdgeInsets.only(right:10),padding:const EdgeInsets.all(2),decoration:BoxDecoration(shape:BoxShape.circle,border:Border.all(color:dipilih?const Color(0xFFFF4D8D):Colors.white24,width:dipilih?2.5:1)),child:Stack(clipBehavior:Clip.none,children:[CircleAvatar(radius:23,backgroundColor:const Color(0xFFFF7AC6),backgroundImage:foto.startsWith('http')?NetworkImage(foto):null,child:foto.startsWith('http')?null:Text(namaK.isEmpty?'T':namaK.substring(0,1).toUpperCase(),style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900))),if((int.tryParse('${k['nomor']}')??0)>1)Positioned(right:-2,bottom:-2,child:Container(width:17,height:17,decoration:const BoxDecoration(color:Color(0xFF2B2B33),shape:BoxShape.circle),child:Center(child:Text('${k['nomor']}',style:const TextStyle(color:Colors.white,fontSize:10,fontWeight:FontWeight.w900)))))])));}),
GestureDetector(onTap:()=>set((){giftSemuaParty=true;giftTargetNamaParty='Semua';}),child:Container(width:54,height:46,margin:const EdgeInsets.only(top:4),decoration:BoxDecoration(color:giftSemuaParty?const Color(0xFFA020F0):const Color(0xFF3D3D47),borderRadius:BorderRadius.circular(24),border:Border.all(color:giftSemuaParty?Colors.white54:Colors.transparent)),child:const Center(child:Text('All',style:TextStyle(color:Colors.white,fontSize:15,fontWeight:FontWeight.w900))))),
])),
if(giftSemuaParty&&giftPilihParty!=null)Align(alignment:Alignment.centerLeft,child:Padding(padding:const EdgeInsets.only(top:2),child:Text('Total ${(giftPilihParty![2] as int)*jumlahGiftParty*kursi.where((k)=>k['user_id']!=null).length} diamond buat ${kursi.where((k)=>k['user_id']!=null).length} orang yang duduk',style:const TextStyle(color:Colors.white54,fontSize:12)))),
const SizedBox(height:6),
        Row(children:[for(var t in ['Hadiah','Beruntung','Seru','Klub Penggemar'].asMap().entries)
          Expanded(child:GestureDetector(onTap:()=>set(()=>tabGift=t.key),child:Padding(padding:const EdgeInsets.symmetric(vertical:8),child:Center(child:Text(t.value,maxLines:1,style:TextStyle(color:tabGift==t.key?Colors.white:Colors.white38,fontSize:13.5,fontWeight:FontWeight.w900))))))]),
        const SizedBox(height:12),
        SizedBox(height:232,child:GridView.count(crossAxisCount:4,physics:const ClampingScrollPhysics(),mainAxisSpacing:9,crossAxisSpacing:9,childAspectRatio:0.80,children:[
          for(var g in tampil) GestureDetector(
            onTap:()=>set((){giftPilihParty=g;if(g[3]=='Lucky')jumlahGiftParty=1;}),
            child:Container(decoration:BoxDecoration(color:giftPilihParty?[1]==g[1]?const Color(0xFF3D3D47):Colors.transparent,borderRadius:BorderRadius.circular(16),border:Border.all(color:giftPilihParty?[1]==g[1]?Colors.white24:Colors.transparent)),child:Stack(children:[
              Center(child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
                Image.asset(gambarGift(g[1] as String),width:54,height:54,fit:BoxFit.contain,errorBuilder:(_,__,___)=>Text(g[0] as String,style:const TextStyle(fontSize:38))),
                const SizedBox(height:4),
                Text(g[1] as String,maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(color:Colors.white,fontSize:12)),
                Row(mainAxisAlignment:MainAxisAlignment.center,children:[logoBerlian(13),const SizedBox(width:3),Text('${g[2]}',style:const TextStyle(color:Colors.white60,fontSize:11))]),
              ])),
              if((g[3] as String).isNotEmpty)Positioned(top:4,right:4,child:Container(padding:const EdgeInsets.symmetric(horizontal:5,vertical:2),decoration:BoxDecoration(color:const Color(0xFF9B30FF),borderRadius:BorderRadius.circular(4)),child:Text(g[3] as String,style:const TextStyle(color:Colors.white,fontSize:8,fontWeight:FontWeight.w900)))),
            ])),
          ),
        ])),
        const SizedBox(height:14),
        Row(children:[logoBerlian(26),const SizedBox(width:7),Text('$diamondParty',style:const TextStyle(color:Colors.white,fontSize:17,fontWeight:FontWeight.w700)),
          const SizedBox(width:8),
          GestureDetector(onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>halamanTopUpUmum(diamondParty))),child:Container(width:24,height:24,decoration:const BoxDecoration(color:Color(0xFF3D3D47),shape:BoxShape.circle),child:const Icon(Icons.add,color:Colors.white,size:16))),
        ]),
        const SizedBox(height:10),
        Row(children:[
          Expanded(child:Container(padding:const EdgeInsets.all(4),decoration:BoxDecoration(color:const Color(0xFF2B2B33),borderRadius:BorderRadius.circular(24)),child:Row(mainAxisAlignment:MainAxisAlignment.spaceAround,children:[
            for(var q in ((giftPilihParty!=null&&giftPilihParty![3]=='Lucky')?[1,10,100,666]:[1,10,99,555,1000]))
              GestureDetector(onTap:()=>set(()=>jumlahGiftParty=q),child:Container(padding:const EdgeInsets.symmetric(horizontal:7,vertical:9),decoration:BoxDecoration(color:jumlahGiftParty==q?const Color(0xFF17171D):null,borderRadius:BorderRadius.circular(18)),child:Text('$q',style:TextStyle(color:jumlahGiftParty==q?Colors.white:Colors.white54,fontSize:13,fontWeight:FontWeight.w700)))),
          ]))),
          const SizedBox(width:9),
          ElevatedButton(style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFFA020F0),foregroundColor:Colors.white,padding:const EdgeInsets.symmetric(horizontal:19,vertical:13),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(24))),
            onPressed:giftPilihParty==null?null:()=>kirimGiftParty(giftPilihParty!,jumlahGiftParty,set),
            child:const Text('Kirim',style:TextStyle(fontSize:16,fontWeight:FontWeight.w900))),
        ]),
      ]));
    }));
  }
  void menuKursi(int nomor){
    final k=kursiNomor(nomor);
    final terisi=k!=null&&k['user_id']!=null;
    showModalBottomSheet(context:context,builder:(c)=>SafeArea(child:Column(mainAxisSize:MainAxisSize.min,children:[
      ListTile(title:Text(terisi?'${k['nama']??'Tamu'}':'Kursi $nomor',style:const TextStyle(fontWeight:FontWeight.bold))),
      if(terisi)ListTile(leading:const Icon(Icons.person),title:const Text('Lihat profil'),onTap:(){Navigator.pop(c);final id=int.tryParse('${k?['user_id']}')??0;if(id>0)kartuProfilUmum(context,id);}),
      if(terisi)ListTile(leading:const Icon(Icons.card_giftcard),title:const Text('Kirim gift'),onTap:(){Navigator.pop(c);panelGiftParty(targetId:int.tryParse('${k?['user_id']}')??0,targetNama:'${k?['nama']??'Tamu'}');}),
                  if(widget.isHost&&terisi)ListTile(leading:const Icon(Icons.mic_off),title:Text(k['mic_nyala']==false?'Nyalakan mic tamu':'Matikan mic tamu'),onTap:(){Navigator.pop(c);aturKursi(nomor,k['mic_nyala']==false?'unmute':'mute');}),
      if(widget.isHost&&terisi)ListTile(leading:const Icon(Icons.arrow_downward),title:const Text('Turunkan dari kursi'),onTap:(){Navigator.pop(c);aturKursi(nomor,'turunkan');}),
      if(widget.isHost&&!terisi&&k?['terkunci']!=true)ListTile(leading:const Icon(Icons.lock),title:const Text('Kunci kursi'),onTap:(){Navigator.pop(c);aturKursi(nomor,'kunci');}),
      if(widget.isHost&&k?['terkunci']==true)ListTile(leading:const Icon(Icons.lock_open),title:const Text('Buka kunci kursi'),onTap:(){Navigator.pop(c);aturKursi(nomor,'buka');}),
      if(!widget.isHost&&!terisi&&k?['terkunci']!=true&&kursiKu==null)ListTile(leading:const Icon(Icons.event_seat),title:const Text('Naik kursi ini'),onTap:(){Navigator.pop(c);naikKursi(nomor);}),
      if(terisi&&'${k['user_id']}'=='$userIdKu'&&!widget.isHost)ListTile(leading:const Icon(Icons.arrow_downward),title:const Text('Turun dari kursi'),onTap:(){Navigator.pop(c);turunKursi();}),
    ])));
  }
bool get partyVideo=>widget.host.jenis=='party_video';
  lk.VideoTrack? trackVideo(String id){
    final room=lkRoom;if(room==null)return null;
    lk.Participant? peserta;
    if(id=='$userIdKu'){peserta=room.localParticipant;}
    else{for(final p in room.remoteParticipants.values){if(p.identity==id){peserta=p;break;}}}
    if(peserta==null)return null;
    for(final pub in peserta.videoTrackPublications){final t=pub.track;if(t is lk.VideoTrack)return t;}
    return null;
  }
  Widget kursiWidget(int nomor,double ukuran){
    final k=kursiNomor(nomor);
    final terisi=k!=null&&k['user_id']!=null;
    final terkunci=k?['terkunci']==true;
    final bicara=terisi&&bicaraIds.contains('${k?['user_id']}');
    final foto='${k?['foto']??''}';
    final nama=terisi?'${k?['nama']??'Tamu'}':(terkunci?'Terkunci':'Kosong');
    final gift=terisi?((k?['gift_total'] as num?)?.toInt()??0):0;
    final micMati=terisi&&(k?['mic_nyala']==false||('${k?['user_id']}'=='$userIdKu'&&!micKu));
    final track=(partyVideo&&terisi)?trackVideo('${k?['user_id']}'):null;
    final sendiri=terisi&&'${k?['user_id']}'=='$userIdKu';
    Widget isi;
    if(track!=null){
      isi=Transform(alignment:Alignment.center,transform:Matrix4.diagonal3Values(sendiri?-1.0:1.0,1,1),child:lk.VideoTrackRenderer(track,fit:lk.VideoViewFit.cover));
    }else if(terisi&&foto.startsWith('http')){
      isi=SizedBox(width:ukuran,height:partyVideo?ukuran*1.25:ukuran,child:gambarNet(foto,fit:BoxFit.cover));
    }else{
      isi=Center(child:Icon(terkunci?Icons.lock:(terisi?Icons.person:Icons.weekend),color:Colors.white54,size:ukuran*0.42));
    }
    if(partyVideo){
      return GestureDetector(onTap:()=>menuKursi(nomor),child:Container(width:ukuran,height:ukuran*1.25,decoration:BoxDecoration(color:Colors.white10,borderRadius:BorderRadius.circular(16),border:Border.all(color:bicara?const Color(0xFFFF7AC6):const Color(0xFF8B5CF6),width:bicara?3:1),boxShadow:bicara?[const BoxShadow(color:Color(0x662EE66B),blurRadius:14,spreadRadius:2)]:null),child:ClipRRect(borderRadius:BorderRadius.circular(15),child:Stack(fit:StackFit.expand,children:[
        isi,
        Positioned(left:0,right:0,bottom:0,child:Container(padding:const EdgeInsets.symmetric(horizontal:6,vertical:4),decoration:const BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[Colors.transparent,Colors.black87])),child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text(nama,maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(color:Colors.white,fontSize:11,fontWeight:FontWeight.bold)),
          if(terisi)Row(mainAxisSize:MainAxisSize.min,children:[const Icon(Icons.card_giftcard,color:Color(0xFFFFC24B),size:11),const SizedBox(width:3),Text(formatAngka(gift),style:const TextStyle(color:Colors.white70,fontSize:10))]),
        ]))),
        if(micMati)Positioned(top:6,right:6,child:Container(padding:const EdgeInsets.all(4),decoration:const BoxDecoration(color:Colors.black54,shape:BoxShape.circle),child:const Icon(Icons.mic_off,color:Colors.white,size:13))),
        if(nomor==1)Positioned(top:6,left:6,child:Container(padding:const EdgeInsets.symmetric(horizontal:6,vertical:2),decoration:BoxDecoration(color:const Color(0xFF7B2FF7),borderRadius:BorderRadius.circular(8)),child:const Text('HOST',style:TextStyle(color:Colors.white,fontSize:8,fontWeight:FontWeight.bold)))),
      ]))));
    }
    return GestureDetector(onTap:()=>menuKursi(nomor),child:SizedBox(width:ukuran+20,child:Column(mainAxisSize:MainAxisSize.min,children:[
      Stack(children:[
        Container(width:ukuran,height:ukuran,decoration:BoxDecoration(shape:BoxShape.circle,color:Colors.white12,border:Border.all(color:bicara?const Color(0xFF2EE66B):Colors.white24,width:bicara?3:1),boxShadow:bicara?[const BoxShadow(color:Color(0x662EE66B),blurRadius:16,spreadRadius:3)]:null),child:ClipOval(child:isi)),
        if(micMati)Positioned(right:0,bottom:0,child:Container(padding:const EdgeInsets.all(4),decoration:const BoxDecoration(color:Color(0xFF3A1C66),shape:BoxShape.circle),child:const Icon(Icons.mic_off,color:Colors.white,size:13))),
        if(nomor==1)Positioned(left:0,bottom:0,child:Container(padding:const EdgeInsets.symmetric(horizontal:5,vertical:1),decoration:BoxDecoration(color:const Color(0xFF7B2FF7),borderRadius:BorderRadius.circular(8)),child:const Text('HOST',style:TextStyle(color:Colors.white,fontSize:7,fontWeight:FontWeight.bold)))),
      ]),
      const SizedBox(height:4),
      Text(nama,textAlign:TextAlign.center,maxLines:1,overflow:TextOverflow.ellipsis,style:TextStyle(color:Colors.white,fontSize:ukuran<56?10:12,fontWeight:nomor==1?FontWeight.bold:FontWeight.normal)),
      if(terisi)Row(mainAxisAlignment:MainAxisAlignment.center,children:[const Icon(Icons.card_giftcard,color:Color(0xFFFFC24B),size:12),const SizedBox(width:3),Text(formatAngka(gift),style:const TextStyle(color:Colors.white70,fontSize:11))]),
    ])));
  }
@override Widget build(BuildContext context){
    final barisKursi = jumlahKursi==4 ? [[1,2],[3,4]]
        : jumlahKursi==6 ? [[1,2,3],[4,5,6]]
        : jumlahKursi==16 ? [[1,2,3],[4,5,6],[7,8,9,10,11],[12,13,14,15,16]]
        : [[1,2,3],[4,5,6],[7,8,9]];
    double ukuranKursi(int isi) => partyVideo ? (isi==2?118:96) : (isi==2?72:isi==3?58:44);
    final totalGift = kursi.fold<int>(0,(a,k)=>a+(((k['gift_total'] as num?)?.toInt()??0)));
    return Scaffold(resizeToAvoidBottomInset:false,body: Stack(fit: StackFit.expand, children: [
        Image.asset('assets/images/bg_party_audio.webp', fit: BoxFit.cover),
        Container(color: const Color(0xB3160A2E)),
        if (kendaraanTampil) Positioned.fill(key:ValueKey(kendaraanKe),child:IgnorePointer(child:overlayKendaraan(kendaraanKode,kendaraanNama,penuh:true,tingkat:kendaraanTingkat))),
        SafeArea(child: Column(children: [
          
          Padding(padding: const EdgeInsets.fromLTRB(12,8,12,0), child: Row(children: [
            Container(width:42,height:42,decoration:BoxDecoration(shape:BoxShape.circle,gradient:const LinearGradient(colors:[Color(0xFFFF7AC6),Color(0xFF8B5CF6)]),image:(widget.host.cover!=null&&widget.host.cover!.startsWith('http'))?DecorationImage(image:NetworkImage(widget.host.cover!),fit:BoxFit.cover):null),
              child:(widget.host.cover==null||!widget.host.cover!.startsWith('http'))?const Icon(Icons.person,color:Colors.white):null),
            const SizedBox(width:8),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(widget.host.namaTampil??widget.host.name,maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold,fontSize:16)),
              Text('ID: ${widget.host.ownerId??'-'} - $status',maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(color:Colors.white70,fontSize:11)),
            ])),
            GestureDetector(onTap:(){
              final urut=[...kursi.where((k)=>k['user_id']!=null)]..sort((a,b)=>(((b['gift_total'] as num?)?.toInt()??0)).compareTo(((a['gift_total'] as num?)?.toInt()??0)));
              showDialog(context:context,builder:(c)=>AlertDialog(backgroundColor:const Color(0xFF241447),title:const Text('Kontribusi',style:TextStyle(color:Colors.white)),
                content:SizedBox(width:double.maxFinite,child:urut.isEmpty?const Text('Belum ada kontribusi',style:TextStyle(color:Colors.white70))
                :ListView(shrinkWrap:true,children:[for(final k in urut)ListTile(
                  leading:CircleAvatar(backgroundColor:const Color(0xFF2A1450),backgroundImage:'${k['foto']??''}'.startsWith('http')?NetworkImage('${k['foto']}'):null,child:'${k['foto']??''}'.startsWith('http')?null:const Icon(Icons.person,color:Colors.white70)),
                  title:Text('${k['nama']??'Tamu'}',style:const TextStyle(color:Colors.white)),
                  trailing:Text(formatAngka(((k['gift_total'] as num?)?.toInt()??0)),style:const TextStyle(color:Color(0xFFFFD166),fontWeight:FontWeight.bold)))]))));
            },child:Container(padding:const EdgeInsets.symmetric(horizontal:14,vertical:7),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFFFF7AC6),Color(0xFF8B5CF6)]),borderRadius:BorderRadius.circular(20)),child:const Text('Kontribusi',style:TextStyle(color:Colors.white,fontWeight:FontWeight.bold,fontSize:13)))),
            const SizedBox(width:6),
            Container(padding:const EdgeInsets.symmetric(horizontal:9,vertical:5),decoration:BoxDecoration(color:Colors.black38,borderRadius:BorderRadius.circular(16)),child:Row(mainAxisSize:MainAxisSize.min,children:[const Icon(Icons.remove_red_eye,color:Colors.white,size:14),const SizedBox(width:4),Text('$penonton',style:const TextStyle(color:Colors.white,fontSize:12))])),
            if (widget.isHost) PopupMenuButton<int>(icon:const Icon(Icons.more_vert,color:Colors.white),onSelected:(v){jumlahKursi=v;ubahJumlah(v);},itemBuilder:(c)=>[for(final v in partyVideo?[4,6,9]:[4,6,9,16])PopupMenuItem(value:v,child:Text('$v Kursi'))]),
            IconButton(icon:const Icon(Icons.close,color:Colors.white),onPressed:keluar),
          ])),
          Container(height:44,margin:const EdgeInsets.fromLTRB(12,8,12,10),decoration:BoxDecoration(borderRadius:BorderRadius.circular(12),image:const DecorationImage(image:AssetImage('assets/images/banner_jackpot_party.webp'),fit:BoxFit.cover)),
            child:Padding(padding:const EdgeInsets.only(left:86,right:10),child:Align(alignment:Alignment.centerLeft,child:Text('Jackpot Party  ${formatAngka(totalGift)}',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold,fontSize:15,shadows:[Shadow(color:Colors.black,blurRadius:6)]))))),
          for (final baris in barisKursi) Padding(padding:const EdgeInsets.only(bottom:10),child:Row(mainAxisAlignment:MainAxisAlignment.spaceEvenly,crossAxisAlignment:CrossAxisAlignment.start,children:[for(final n in baris) kursiWidget(n,ukuranKursi(baris.length))])),
          Expanded(child: chat.isEmpty
            ? const Center(child:Text('Belum ada chat, sapa dulu yuk',style:TextStyle(color:Colors.white70)))
            : ShaderMask(shaderCallback:(r)=>const LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[Colors.transparent,Colors.white],stops:[0,0.14]).createShader(r),blendMode:BlendMode.dstIn,child:ListView.builder(reverse:true,physics:const ClampingScrollPhysics(),padding:const EdgeInsets.symmetric(horizontal:12),itemCount:chat.length,itemBuilder:(c,i){
                final m=chat[chat.length-1-i];
                final lv=(m['level'] as num?)?.toInt()??0;
                final vip=(m['vip'] as num?)?.toInt()??0;
                final e='[ID${m['pengirim']}]${lv>0?'[Lv.$lv]':''}${vip>0?'[VIP$vip]':''} ${m['nama']??'Tamu'}: ${m['pesan']??''}';
                return Align(alignment:Alignment.centerLeft,child:GestureDetector(
                  onTap:(){final id=int.tryParse('${m['pengirim']}')??0;if(id>0)kartuProfilUmum(context,id);},
                  child:bubbleChat(e)));
              }))),
          Container(height:40,margin:const EdgeInsets.fromLTRB(12,0,12,8),decoration:BoxDecoration(borderRadius:BorderRadius.circular(12),image:const DecorationImage(image:AssetImage('assets/images/banner_gift_party.webp'),fit:BoxFit.cover)),
            child:const Padding(padding:EdgeInsets.only(left:76,right:10),child:Align(alignment:Alignment.centerLeft,child:Text('Kirim gift buat dukung host',style:TextStyle(color:Color(0xFFFFD166),fontWeight:FontWeight.bold,fontSize:13))))),
          Padding(padding:const EdgeInsets.fromLTRB(12,0,12,10),child:Row(children:[
            if (widget.isHost||kursiKu!=null) IconButton(icon:Icon(micKu?Icons.mic:Icons.mic_off,color:Colors.white),
              style:IconButton.styleFrom(backgroundColor:micKu?const Color(0xFF8B5CF6):Colors.black38),
              onPressed:()async{micKu=!micKu;await lkRoom?.localParticipant?.setMicrophoneEnabled(micKu);if(mounted)setState((){});}),
            if (partyVideo&&(widget.isHost||kursiKu!=null)) IconButton(icon:Icon(kameraKu?Icons.videocam:Icons.videocam_off,color:Colors.white),
              style:IconButton.styleFrom(backgroundColor:kameraKu?const Color(0xFF8B5CF6):Colors.black38),
              onPressed:()async{final nyala=!kameraKu;try{await lkRoom?.localParticipant?.setCameraEnabled(nyala);kameraKu=nyala;}catch(e){if(mounted)setState(()=>status='Kamera gagal: $e');}if(mounted)setState((){});}),
            const SizedBox(width:4),
            Expanded(child:TextField(controller:input,style:const TextStyle(color:Colors.white),
              decoration:InputDecoration(hintText:'Tulis pesan...',hintStyle:const TextStyle(color:Colors.white54),filled:true,fillColor:const Color(0x662A1450),
                contentPadding:const EdgeInsets.symmetric(horizontal:14,vertical:10),
                border:OutlineInputBorder(borderRadius:BorderRadius.circular(24),borderSide:BorderSide.none)),
              onSubmitted:(_)=>kirimChat())),
            const SizedBox(width:8),
            IconButton(icon:const Icon(Icons.sports_esports,color:Colors.white),style:IconButton.styleFrom(backgroundColor:const Color(0xFFFFB300)),onPressed:()=>panelGameRoom(context)),const SizedBox(width:4),IconButton(icon:const Icon(Icons.card_giftcard,color:Colors.white),
              style:IconButton.styleFrom(backgroundColor:const Color(0xFFFF7AC6)),
              onPressed:()=>panelGiftParty()),
            const SizedBox(width:4),
            IconButton(icon:const Icon(Icons.send,color:Colors.white),
              style:IconButton.styleFrom(backgroundColor:const Color(0xFF8B5CF6)),onPressed:kirimChat),
          ])),
        ])),
      ]),
    );
  }

}


class TokoKitsunePage extends StatefulWidget{const TokoKitsunePage({super.key,this.dekor=false});final bool dekor;@override State<TokoKitsunePage> createState()=>_TokoKitsunePageState();}
class _TokoKitsunePageState extends State<TokoKitsunePage>{
 static const _kat=[['bingkai','Bingkai'],['skin','Skin Profil'],['gelembung','Gelembung Chat'],['tema','Tema Pesta'],['kendaraan','Kendaraan']];
 bool _muat=true;bool _koleksiSaja=false;String _kategori='bingkai';String? _proses;
 List<Map<String,dynamic>> _items=[];Map<String,Map<String,dynamic>> _koleksi={};int _diamond=0;
 String _fmt(int v)=>v.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'),(m)=>'${m[1]}.');
 String _url(Map it,String ext)=>'https://live.kitsunelive.my.id/toko/${it['kode']}.$ext';
 @override void initState(){super.initState();_koleksiSaja=widget.dekor;if(widget.dekor)_kategori='semua';_muatData();}
 Future<void> _muatData() async{
  try{
   final a=await supa('GET','toko_item?select=*&order=kategori.asc,urutan.asc');
   final b=await supa('GET','koleksi_user?user_id=eq.$userIdKu&select=*');
   final c=await supa('GET','saldo?id=eq.$userIdKu&select=diamond');
   if(!mounted)return;
   setState((){
    if(a is List)_items=a.map((e)=>Map<String,dynamic>.from(e as Map)).toList();
    _koleksi={};
    if(b is List){for(final e in b){final m=Map<String,dynamic>.from(e as Map);_koleksi['${m['item_kode']}']=m;}}
    if(c is List&&c.isNotEmpty)_diamond=((c.first as Map)['diamond'] as num?)?.toInt()??0;
    _muat=false;
   });
  }catch(e){if(mounted)setState(()=>_muat=false);_pesan('Gagal muat toko: $e');}
 }
 void _pesan(String s){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(s)));}
 bool _aktif(Map it){final k=_koleksi['${it['kode']}'];if(k==null)return false;final t=DateTime.tryParse('${k['berakhir']}');return t!=null&&t.isAfter(DateTime.now());}
 int _sisaHari(Map it){final k=_koleksi['${it['kode']}'];final t=k==null?null:DateTime.tryParse('${k['berakhir']}');if(t==null)return 0;final d=t.difference(DateTime.now()).inDays+1;return d<0?0:d;}
 Future<void> _beli(Map it) async{
  final harga=(it['harga'] as num).toInt();
  final ok=await showDialog<bool>(context:context,builder:(d)=>AlertDialog(
   title:Text('Beli ${it['nama']}'),
   content:Text('Harga ${_fmt(harga)} diamond untuk ${it['durasi_hari']} hari.\nDiamond kamu: ${_fmt(_diamond)}'),
   actions:[TextButton(onPressed:()=>Navigator.pop(d,false),child:const Text('Batal')),ElevatedButton(onPressed:()=>Navigator.pop(d,true),child:const Text('Beli'))]));
  if(ok!=true)return;
  setState(()=>_proses='${it['kode']}');
  try{
   final r=await supa('POST','rpc/beli_item',{'p_id':userIdKu,'p_kode':'${it['kode']}'});
   if(r=='ok'){_pesan('${it['nama']} berhasil dibeli');await _muatData();}
   else if(r=='diamond_kurang')_pesan('Diamond kamu kurang');
   else _pesan('Gagal beli: $r');
  }catch(e){_pesan('Gagal beli: $e');}
  if(mounted)setState(()=>_proses=null);
 }
 Future<void> _pakai(Map it,String kode) async{
  setState(()=>_proses='${it['kode']}');
  try{
   final r=await supa('POST','rpc/pakai_item',{'p_id':userIdKu,'p_kategori':'${it['kategori']}','p_kode':kode});
   if(r=='ok'){_cacheItemDipakai.remove(userIdKu);_cacheGelembung.remove(userIdKu);versiItemDipakai.value++;_pesan(kode==''?'Item dilepas':'${it['nama']} dipakai');await _muatData();}
   else _pesan('Gagal pakai: $r');
  }catch(e){_pesan('Gagal pakai: $e');}
  if(mounted)setState(()=>_proses=null);
 }
 Widget _pratinjau(Map it,bool besar){
  final kat='${it['kategori']}';
  if(kat=='bingkai'){
   return Stack(alignment:Alignment.center,children:[
    ValueListenableBuilder<String>(valueListenable:fotoProfil,builder:(_,foto,__)=>CircleAvatar(radius:besar?68:27,backgroundColor:const Color(0xFF2A1B4A),backgroundImage:foto.startsWith('http')?NetworkImage(foto):null,child:foto.startsWith('http')?null:Icon(Icons.person,color:Colors.white70,size:besar?56:24))),
    gambarNet(_url(it,'webp'),width:besar?230:92,height:besar?230:92,fit:BoxFit.contain,errorBuilder:(_,__,___)=>const SizedBox()),
   ]);
  }
  if(kat=='gelembung'){
   return Stack(alignment:Alignment.center,children:[
    gambarNet(_url(it,'webp'),width:besar?320:130,fit:BoxFit.contain,errorBuilder:(_,__,___)=>const SizedBox()),
    Padding(padding:EdgeInsets.symmetric(horizontal:besar?52:22),child:Text('Halo, ini contoh chat',textAlign:TextAlign.center,maxLines:2,style:TextStyle(color:Colors.white,fontSize:besar?16:9,fontWeight:FontWeight.w700))),
   ]);
  }
  if(kat=='kendaraan'){
   return gambarNet(_url(it,'webp'),width:besar?340:140,fit:BoxFit.contain,errorBuilder:(_,__,___)=>const SizedBox());
  }
  if(!besar){
   return ClipRRect(borderRadius:BorderRadius.circular(10),child:gambarNet(_url(it,'jpg'),fit:BoxFit.cover,width:double.infinity,height:double.infinity,errorBuilder:(_,__,___)=>const ColoredBox(color:Color(0xFF2A1B4A))));
  }
  return Center(child:AspectRatio(aspectRatio:9/16,child:ClipRRect(borderRadius:BorderRadius.circular(18),child:Stack(fit:StackFit.expand,children:[
   _VideoLoop(url:_url(it,'mp4'),poster:_url(it,'jpg')),
   if(kat=='skin')Positioned(left:14,bottom:14,child:Row(children:[
     ValueListenableBuilder<String>(valueListenable:fotoProfil,builder:(_,foto,__)=>CircleAvatar(radius:22,backgroundColor:const Color(0xFF2A1B4A),backgroundImage:foto.startsWith('http')?NetworkImage(foto):null,child:foto.startsWith('http')?null:const Icon(Icons.person,color:Colors.white70))),
     const SizedBox(width:8),
     ValueListenableBuilder<String>(valueListenable:namaProfil,builder:(_,nama,__)=>Text(nama,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:16))),
   ])),
   if(kat=='tema')const Positioned(left:0,right:0,bottom:16,child:Text('Contoh tema pesta',textAlign:TextAlign.center,style:TextStyle(color:Colors.white,fontWeight:FontWeight.w800))),
  ]))));
 }
 void _lihat(Map it){
  final aktif=_aktif(it);final dipakai=_koleksi['${it['kode']}']?['dipakai']==true;
  showDialog(context:context,builder:(d)=>Dialog(backgroundColor:const Color(0xFF241447),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(20)),child:Padding(padding:const EdgeInsets.all(18),child:Column(mainAxisSize:MainAxisSize.min,children:[
   Text('${it['nama']}',style:const TextStyle(color:Colors.white,fontSize:19,fontWeight:FontWeight.w900)),
   const SizedBox(height:6),
   Text(aktif?'Sisa ${_sisaHari(it)} hari':'${_fmt((it['harga'] as num).toInt())} diamond / ${it['durasi_hari']} hari',style:const TextStyle(color:Color(0xFFFFD76A),fontWeight:FontWeight.w800)),
   const SizedBox(height:14),
   SizedBox(height:330,child:_pratinjau(it,true)),
   const SizedBox(height:14),
   Row(children:[
    Expanded(child:OutlinedButton(onPressed:()=>Navigator.pop(d),child:const Text('Tutup'))),
    const SizedBox(width:10),
    Expanded(child:ElevatedButton(style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFFFF5C8A),foregroundColor:Colors.white),onPressed:(){Navigator.pop(d);if(aktif){_pakai(it,dipakai?'':'${it['kode']}');}else{_beli(it);}},child:Text(!aktif?'Beli':(dipakai?'Lepas':'Pakai')))),
   ]),
  ]))));
 }
 @override Widget build(BuildContext context){
  final daftar=_items.where((it)=>_koleksiSaja?(_aktif(it)&&(widget.dekor==false||_kategori=='semua'||it['kategori']==_kategori)):it['kategori']==_kategori).toList();
  return Scaffold(
   backgroundColor:const Color(0xFF1B1035),
   appBar:AppBar(backgroundColor:const Color(0xFF1B1035),elevation:0,title:Text(widget.dekor?'Dekorku':'Toko Kitsune',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w900)),iconTheme:const IconThemeData(color:Colors.white),actions:[
    Padding(padding:const EdgeInsets.only(right:14),child:Row(children:[const Icon(Icons.diamond,color:Color(0xFFFFD76A),size:19),const SizedBox(width:5),Text(_fmt(_diamond),style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900))])),
   ]),
   body:_muat?const Center(child:CircularProgressIndicator(color:Color(0xFFFF5C8A))):Column(children:[if(widget.dekor)const Padding(padding:EdgeInsets.fromLTRB(14,10,14,2),child:VipBanner()),
    if(widget.dekor==false)Padding(padding:const EdgeInsets.fromLTRB(14,6,14,0),child:Row(children:[
     ChoiceChip(label:const Text('Semua Item'),selected:!_koleksiSaja,onSelected:(_)=>setState(()=>_koleksiSaja=false)),
     const SizedBox(width:8),
     ChoiceChip(label:const Text('Koleksi Saya'),selected:_koleksiSaja,onSelected:(_)=>setState(()=>_koleksiSaja=true)),
    ])),
    if(_koleksiSaja==false||widget.dekor)SizedBox(height:52,child:ListView(scrollDirection:Axis.horizontal,padding:const EdgeInsets.symmetric(horizontal:14,vertical:8),children:[
     if(widget.dekor)Padding(padding:const EdgeInsets.only(right:8),child:ChoiceChip(label:const Text('Semua'),selected:_kategori=='semua',selectedColor:const Color(0xFFFF5C8A),onSelected:(_)=>setState(()=>_kategori='semua'))),for(final k in _kat)Padding(padding:const EdgeInsets.only(right:8),child:ChoiceChip(label:Text(k[1]),selected:_kategori==k[0],selectedColor:const Color(0xFFFF5C8A),labelStyle:TextStyle(color:_kategori==k[0]?Colors.white:Colors.black87,fontWeight:FontWeight.w800),onSelected:(_)=>setState(()=>_kategori=k[0]))),
    ])),
    Expanded(child:daftar.isEmpty?Center(child:Text(_koleksiSaja?(widget.dekor?'Koleksi kategori ini masih kosong':'Koleksi kamu masih kosong'):'Item belum ada',style:const TextStyle(color:Colors.white70))):GridView.builder(
     padding:const EdgeInsets.all(14),
     gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:3,crossAxisSpacing:10,mainAxisSpacing:10,childAspectRatio:0.62),
     itemCount:daftar.length,
     itemBuilder:(c,i){
      final it=daftar[i];final aktif=_aktif(it);final dipakai=_koleksi['${it['kode']}']?['dipakai']==true;
      return InkWell(onTap:()=>_lihat(it),borderRadius:BorderRadius.circular(16),child:Container(
       decoration:BoxDecoration(color:const Color(0xFF2A1B4A),borderRadius:BorderRadius.circular(16),border:Border.all(color:dipakai?const Color(0xFFFFD76A):Colors.white12,width:dipakai?2:1)),
       padding:const EdgeInsets.all(8),
       child:Column(children:[
        Expanded(child:Center(child:_pratinjau(it,false))),
        const SizedBox(height:6),
        Text('${it['nama']}',maxLines:2,textAlign:TextAlign.center,overflow:TextOverflow.ellipsis,style:const TextStyle(color:Colors.white,fontSize:12,fontWeight:FontWeight.w800,height:1.15)),
        const SizedBox(height:4),
        Text(aktif?'Sisa ${_sisaHari(it)} hari':'${_fmt((it['harga'] as num).toInt())} diamond',style:const TextStyle(color:Color(0xFFFFD76A),fontSize:11,fontWeight:FontWeight.w800)),
        const SizedBox(height:6),
        SizedBox(width:double.infinity,height:32,child:ElevatedButton(
         style:ElevatedButton.styleFrom(backgroundColor:dipakai?const Color(0xFFFFD76A):const Color(0xFFFF5C8A),foregroundColor:dipakai?Colors.black:Colors.white,padding:EdgeInsets.zero,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(10))),
         onPressed:_proses!=null?null:(){if(aktif){_pakai(it,dipakai?'':'${it['kode']}');}else{_beli(it);}},
         child:_proses=='${it['kode']}'?const SizedBox(width:16,height:16,child:CircularProgressIndicator(strokeWidth:2,color:Colors.white)):Text(!aktif?'Beli':(dipakai?'Lepas':'Pakai'),style:const TextStyle(fontWeight:FontWeight.w900,fontSize:13)),
        )),
       ]),
      ));
     },
    )),
   ]),
  );
 }
}
class _VideoLoop extends StatefulWidget{final String url;final String poster;const _VideoLoop({required this.url,required this.poster});@override State<_VideoLoop> createState()=>_VideoLoopState();}
class _VideoLoopState extends State<_VideoLoop>{
 VideoPlayerController? _c;
 @override void initState(){super.initState();_mulai();}
 Future<void> _mulai() async{
  final c=VideoPlayerController.networkUrl(Uri.parse(widget.url));_c=c;
  try{await c.initialize();await c.setLooping(true);await c.setVolume(0);await c.play();if(mounted)setState((){});}catch(_){}
 }
 @override void dispose(){_c?.dispose();super.dispose();}
 @override Widget build(BuildContext context){
  final c=_c;
  if(c==null||!c.value.isInitialized)return gambarNet(widget.poster,fit:BoxFit.cover,errorBuilder:(_,__,___)=>const ColoredBox(color:Color(0xFF2A1B4A)));
  return FittedBox(fit:BoxFit.cover,clipBehavior:Clip.hardEdge,child:SizedBox(width:c.value.size.width,height:c.value.size.height,child:VideoPlayer(c)));
 }
}
