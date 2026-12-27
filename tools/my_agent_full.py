import pathlib
p=pathlib.Path('lib/main.dart');s=p.read_text()
s=s.replace("Widget agenSayaPage()=>Scaffold(","Widget agenSayaPage()=>agencyKu!=null&&agencyKu!['status']=='aktif'?kelolaAgenPage():Scaffold(")
s=s.replace("title:const Text('Kelola Agen'","title:const Text('My Agent'")
s=s.replace("builder:(_)=>subAgencyPage(t)","builder:(_)=>t=='Gabung Agency'?gabungAgencyPage():subAgencyPage(t)")
s=s.replace("menu(Icons.list,'Daftar Anchor'),","menu(Icons.key,'Gabung Agency'),\n    menu(Icons.list,'Daftar Anchor'),")
s=s.replace("Text('WA: ${a['whatsapp']}'","Text('Kode ID Agency: $userIdKu',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold)),\n          Text('WA: ${a['whatsapp']}'")
p.write_text(s);print('my agent full')
