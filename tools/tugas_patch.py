import pathlib
p=pathlib.Path('lib/main.dart');s=p.read_text()
def rep(a,b):
    global s;assert s.count(a)==1,(a[:60],s.count(a));s=s.replace(a,b)
rep("int menit=-1;bool klaim=false;int gift=0;",
"int menit=-1;bool klaim=false;int gift=0;int cekin=0;int streak=0;Set<String> sudah={};")
rep("const tabs=['Live','PK','Undang','Progres','Game'];",
"""const tabs=['Live','PK','Undang','Progres','Game'];
String kodeTugas(String j)=>j.contains('5 Penonton')?'cekin5':j.contains('10 Penonton')?'cekin10':j.contains('120 menit')?'live120':j.contains('180 menit')?'live180':j.contains('7 Hari')?'streak7':j.contains('Bonus Poin')?'bonusgift':'';
String progresTugas(List<String> t){switch(kodeTugas(t[0])){case 'cekin5':return '($menit/60) ($cekin/5)';case 'cekin10':return '($menit/60) ($cekin/10)';case 'live120':return '($menit/120)';case 'live180':return '($menit/180)';case 'streak7':return '($streak/7)';case 'bonusgift':return 'Gift hari ini: $gift poin';default:return t[1];}}""")
rep("gift=(r['gift'] as num?)?.toInt()??0;});});}",
"gift=(r['gift'] as num?)?.toInt()??0;cekin=(r['cekin'] as num?)?.toInt()??0;streak=(r['streak'] as num?)?.toInt()??0;sudah=((r['sudah'] as List?)??[]).map((e)=>'$e').toSet();});});}")
rep("'Live 1 jam dan 5 penonton check-in di room kamu.','+200 diamond'",
"'Live 1 jam dan 5 penonton check-in di room kamu.','+4.000 poin'")
rep("'Live 1 jam dan 10 penonton check-in di room kamu.','+300 diamond'",
"'Live 1 jam dan 10 penonton check-in di room kamu. Tambahan dari tugas 5 check-in, total 8.000 poin.','+4.000 poin'")
rep("if(t[1].isNotEmpty)Text(t[1],style:const TextStyle(color:Colors.black54)),",
"if(progresTugas(t).isNotEmpty)Text(progresTugas(t),style:const TextStyle(color:Colors.black54)),")
rep("""onPressed:(){ScaffoldMessenger.of(context).hideCurrentSnackBar();ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Selesaikan tugasnya dulu, tombol berubah jadi Klaim. Reset jam 00.00, 1x sehari.')));},child:const Text('Mulai',style:TextStyle(fontWeight:FontWeight.w900)))""",
"""onPressed:()async{final kode=kodeTugas(t[0]);ScaffoldMessenger.of(context).hideCurrentSnackBar();if(tab!=0||kode.isEmpty){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Selesaikan tugasnya dulu. Reset jam 00.00, 1x sehari.')));return;}if(sudah.contains(kode))return;final r=await supa('POST','rpc/klaim_tugas',{'p_kode':kode});if(!context.mounted)return;if(r is Map&&r['ok']==true){setS(()=>sudah.add(kode));ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('+${r['hadiah']} ${r['jenis']} masuk')));}else{ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(r is Map?'${r['pesan']}':'Klaim gagal, coba lagi')));}},child:Text(tab==0?(sudah.contains(kodeTugas(t[0]))?'Selesai':'Klaim'):'Mulai',style:const TextStyle(fontWeight:FontWeight.w900)))""")
p.write_text(s);print('TUGAS OK')
