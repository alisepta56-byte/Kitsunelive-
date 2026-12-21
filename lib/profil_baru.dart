
import 'package:flutter/material.dart';
Widget profilBaru(BuildContext c)=>Scaffold(
backgroundColor:const Color(0xFF0B0618),
body:SafeArea(child:SingleChildScrollView(
padding:const EdgeInsets.fromLTRB(12,10,12,20),
child:Column(children:[
Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
Container(width:82,height:82,padding:const EdgeInsets.all(3),
decoration:BoxDecoration(shape:BoxShape.circle,
gradient:const LinearGradient(colors:[Colors.amber,Colors.purple,Colors.orange])),
child:const CircleAvatar(backgroundColor:Color(0xFF3B1470),
child:Text('🦊',style:TextStyle(fontSize:42)))),
const SizedBox(width:12),
Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
const Text('KITSUNE 🦊💗',style:TextStyle(color:Colors.white,fontSize:26,fontWeight:FontWeight.w900,fontStyle:FontStyle.italic)),
const SizedBox(height:4),
Container(padding:const EdgeInsets.symmetric(horizontal:8,vertical:3),
decoration:BoxDecoration(color:Colors.white12,borderRadius:BorderRadius.circular(20)),
child:const Text('🦊 ID: 88291077  ⧉',style:TextStyle(color:Colors.white70,fontSize:12))),
const SizedBox(height:8),
Row(children:[bdg('🦊 Lv.32',Colors.deepPurple),const SizedBox(width:6),
bdg('👑 VIP 5',const Color(0xFF8A5A00)),const SizedBox(width:6),
bdg('🔥 S9',Colors.deepOrange)]),
])),
Container(margin:const EdgeInsets.only(top:52),
padding:const EdgeInsets.symmetric(horizontal:10,vertical:7),
decoration:BoxDecoration(border:Border.all(color:Colors.purpleAccent),borderRadius:BorderRadius.circular(20)),
child:const Text('✎ Edit Profil',style:TextStyle(color:Colors.white,fontSize:11))),
]),
const SizedBox(height:12),
bx(Row(mainAxisAlignment:MainAxisAlignment.spaceAround,children:[
st('👥','1.2K','Teman'),st('💗','8.6K','Favorit'),
st('💜','25.4K','Penggemar'),st('👁️','128K','Pengunjung')])),
const SizedBox(height:10),
Container(height:92,width:double.infinity,padding:const EdgeInsets.all(14),
decoration:BoxDecoration(borderRadius:BorderRadius.circular(14),
border:Border.all(color:Colors.amber),
gradient:const LinearGradient(colors:[Color(0xFF2B0A5E),Color(0xFF6A1B9A),Color(0xFFFF6D00)])),
child:const Row(children:[Text('👑',style:TextStyle(fontSize:52)),SizedBox(width:12),
Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisAlignment:MainAxisAlignment.center,children:[
Text('VIP',style:TextStyle(color:Color(0xFFFFD54F),fontSize:30,fontWeight:FontWeight.w900)),
Text('KITSUNE VIP',style:TextStyle(color:Colors.white,fontWeight:FontWeight.bold)),
Text('Nikmati fitur eksklusif & lencana spesial',style:TextStyle(color:Colors.white70,fontSize:11))])),
Text('🦊🔥',style:TextStyle(fontSize:34))])),
const SizedBox(height:10),
Row(children:[Expanded(child:wl('💎','Berlian','12.480')),
const SizedBox(width:10),Expanded(child:wl('🪙','Poin','3.276'))]),
const SizedBox(height:10),
Container(height:108,width:double.infinity,padding:const EdgeInsets.all(14),
decoration:BoxDecoration(borderRadius:BorderRadius.circular(14),
border:Border.all(color:Colors.deepOrange),
gradient:const LinearGradient(colors:[Color(0xFF1A0533),Color(0xFF4A148C),Color(0xFFFF6D00)])),
child:Row(children:[
Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
const Text('REKRUT AGENSI 🦊',style:TextStyle(color:Color(0xFFFFCC80),fontSize:21,fontWeight:FontWeight.w900,fontStyle:FontStyle.italic)),
const Text('Ajak host favoritmu & raih komisi hingga 30%',style:TextStyle(color:Colors.white,fontSize:12)),
const SizedBox(height:8),
Container(padding:const EdgeInsets.symmetric(horizontal:14,vertical:7),
decoration:BoxDecoration(gradient:const LinearGradient(colors:[Colors.orange,Colors.amber]),borderRadius:BorderRadius.circular(20)),
child:const Text('Gabung Sekarang >',style:TextStyle(fontWeight:FontWeight.bold,fontSize:12)))])),
const Text('🦊🔥',style:TextStyle(fontSize:54))])),
const SizedBox(height:10),
bx(GridView.count(crossAxisCount:4,shrinkWrap:true,
physics:const NeverScrollableScrollPhysics(),childAspectRatio:.92,
children:[mn('🎁','Hadiah'),mn('🏆','Peringkat'),mn('💌','Undang'),mn('🎮','Game'),
mn('🛍️','Toko'),mn('🛡️','Guardian'),mn('👥','Klub'),mn('🔥','Event')])),
const SizedBox(height:10),
bx(Column(children:[
rw('💜','Level','Lv.32'),rw('🛋️','Dekorku','Tema: Api Ungu'),
rw('👑','Agen Saya','Agensi Nine Tails 30%'),
rw('🎤','Pusat Host','Lihat Statistik'),rw('🎧','Bantuan',''),
rw('🛡️','Verifikasi','✓ Terverifikasi')])),
]))));
Widget bdg(String t,Color c)=>Container(padding:const EdgeInsets.symmetric(horizontal:7,vertical:4),
decoration:BoxDecoration(color:c,borderRadius:BorderRadius.circular(8),border:Border.all(color:Colors.amber)),
child:Text(t,style:const TextStyle(color:Colors.white,fontSize:11,fontWeight:FontWeight.bold)));
Widget bx(Widget x)=>Container(width:double.infinity,padding:const EdgeInsets.all(12),
decoration:BoxDecoration(color:const Color(0xFF170B33),borderRadius:BorderRadius.circular(14),
border:Border.all(color:Colors.purple)),child:x);
Widget st(String i,String v,String l)=>Column(children:[Text(i),
Text(v,style:const TextStyle(color:Colors.white,fontSize:18,fontWeight:FontWeight.bold)),
Text(l,style:const TextStyle(color:Colors.white60,fontSize:11))]);
Widget wl(String i,String l,String v)=>bx(Row(children:[Text(i,style:const TextStyle(fontSize:32)),
const SizedBox(width:8),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
Text(l,style:const TextStyle(color:Colors.white70,fontSize:12)),
Text(v,style:const TextStyle(color:Colors.white,fontSize:20,fontWeight:FontWeight.bold))])),
const CircleAvatar(radius:16,backgroundColor:Color(0xFF3A2410),
child:Icon(Icons.add,color:Colors.amber,size:18))]));
Widget mn(String i,String l)=>Column(mainAxisAlignment:MainAxisAlignment.center,children:[
Container(width:52,height:52,decoration:BoxDecoration(shape:BoxShape.circle,
color:const Color(0xFF2A145E),border:Border.all(color:Colors.purpleAccent)),
child:Center(child:Text(i,style:const TextStyle(fontSize:26)))),
const SizedBox(height:5),Text(l,style:const TextStyle(color:Colors.white,fontSize:12))]);
Widget rw(String i,String t,String r)=>Padding(padding:const EdgeInsets.symmetric(vertical:11),
child:Row(children:[Text(i,style:const TextStyle(fontSize:20)),const SizedBox(width:12),
Expanded(child:Text(t,style:const TextStyle(color:Colors.white,fontSize:15))),
Text(r,style:const TextStyle(color:Colors.white60,fontSize:12)),
const Icon(Icons.chevron_right,color:Colors.white38,size:18)]));
