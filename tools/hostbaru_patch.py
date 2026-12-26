import pathlib
p=pathlib.Path('lib/main.dart');s=p.read_text()
def rep(a,b):
    global s;assert s.count(a)==1,(a[:60],s.count(a));s=s.replace(a,b)
rep("int cekin=0;int streak=0;Set<String> sudah={};",
"int cekin=0;int streak=0;Set<String> sudah={};bool hostBaru=false;bool sudahHost=false;int sisaHari=0;")
rep("sudah=((r['sudah'] as List?)??[]).map((e)=>'$e').toSet();});});}",
"sudah=((r['sudah'] as List?)??[]).map((e)=>'$e').toSet();hostBaru=r['host_baru']==true;sudahHost=r['sudah_host']==true;sisaHari=(r['sisa_hari'] as num?)?.toInt()??0;});});}")
rep("children:[if(tab==0)Container(margin:const EdgeInsets.only(bottom:12),padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(16)),child:Row(children:[Image.asset(petiBuka?",
"""children:[if(tab==0&&hostBaru)Container(margin:const EdgeInsets.only(bottom:12),padding:const EdgeInsets.symmetric(horizontal:16,vertical:12),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF7B1FA2),Color(0xFFFF2E7E)]),borderRadius:BorderRadius.circular(16)),child:Text('TUGAS HOST BARU, sisa $sisaHari hari lagi. Lewat 7 hari tugas ini hilang, ganti earning level host.',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,height:1.35))),
if(tab==0)Container(margin:const EdgeInsets.only(bottom:12),padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(16)),child:Row(children:[Image.asset(petiBuka?""")
rep("for(var t in data[tab]!)Container(",
"for(var t in data[tab]!.where((t)=>tab!=0||!sudahHost||hostBaru||kodeTugas(t[0])=='bonusgift'))Container(")
p.write_text(s);print('HOST BARU OK')
