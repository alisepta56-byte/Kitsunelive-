import pathlib
p=pathlib.Path('lib/main.dart');s=p.read_text()
def rep(a,b):
    global s;assert s.count(a)==1,(a[:60],s.count(a));s=s.replace(a,b)
rep("import 'package:flutter/material.dart';",
"import 'package:flutter/material.dart';\nimport 'package:flutter/services.dart';")
rep("Timer? timerMasuk;Timer? timerPeti;",
"Timer? timerMasuk;Timer? timerPeti;int jumlahCekin=0;bool sudahCekin=false;")
rep("}_sambungRealtimeGift();","}muatCekin();_sambungRealtimeGift();")
rep("try{final info=await DeviceInfoPlugin().androidInfo;perangkatIdKu=info.id;}catch(_){}",
"try{perangkatIdKu=await const MethodChannel('kitsune/perangkat').invokeMethod<String>('androidId');}catch(_){}if(perangkatIdKu==null||perangkatIdKu!.length<8){try{final info=await DeviceInfoPlugin().androidInfo;perangkatIdKu=info.fingerprint;}catch(_){}}")
rep("Future<void> mulaiHadir()async{",
"""Future<void> muatCekin()async{if(widget.isHost||widget.host.ownerId==null)return;final pid=await ambilPerangkatId();final r=await supa('POST','rpc/status_cekin',{'p_host':widget.host.ownerId,'p_perangkat':pid??''});if(r is Map&&mounted)setState((){jumlahCekin=(r['jumlah'] as num?)?.toInt()??0;sudahCekin=r['sudah']==true;});}
Future<void> mulaiHadir()async{""")
rep("Future<void> mulaiHadir()async{",
"""Future<void> cekinRoom()async{final pid=await ambilPerangkatId();final r=await supa('POST','rpc/cekin_room',{'p_host':widget.host.ownerId,'p_perangkat':pid??''});if(!mounted)return;if(r is Map&&r['ok']==true){final d=(r['diamond'] as num).toInt();setState((){sudahCekin=true;jumlahCekin=(r['jumlah'] as num).toInt();diamond+=d;});showDialog(context:context,builder:(_)=>AlertDialog(shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(24)),title:const Text('Check-in Berhasil'),content:Column(mainAxisSize:MainAxisSize.min,children:[const Icon(Icons.diamond,size:64,color:Color(0xFFFF2E7E)),const SizedBox(height:10),Text('+$d diamond',style:const TextStyle(fontSize:28,fontWeight:FontWeight.w900))]),actions:[TextButton(onPressed:()=>Navigator.pop(context),child:const Text('Ambil'))]));}else{ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(r is Map?'${r['pesan']}':'Check-in gagal, coba lagi')));muatCekin();}}
Future<void> mulaiHadir()async{""")
rep("""tombolEmas('Ajak',Icons.group_add,(){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Ajak teman masuk room ini')));}),
])),""",
"""tombolEmas('Ajak',Icons.group_add,(){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Ajak teman masuk room ini')));}),
])),
if(!widget.isHost)Padding(padding:const EdgeInsets.fromLTRB(8,4,8,2),child:Align(alignment:Alignment.centerLeft,child:tombolEmas(sudahCekin?'Sudah Check-in':jumlahCekin>=10?'Check-in Penuh':'Check-in $jumlahCekin/10',Icons.calendar_month,(sudahCekin||jumlahCekin>=10)?null:cekinRoom))),""")
p.write_text(s);print('CEKIN OK')
