import pathlib
p=pathlib.Path('lib/main.dart');s=p.read_text()
s=s.replace("profilItem(context,Icons.groups,'Agen Saya','Komisi 4% sampai 12%')","profilItem(context,Icons.groups,'My Agent','Komisi 4% sampai 12%')")
s=s.replace("l=='Agen Saya'?agenSayaPage()","l=='My Agent'?agenSayaPage()")
s=s.replace("title:const Text('Agen Saya',style:TextStyle(color:Color(0xFF1A1A2E)","title:const Text('My Agent',style:TextStyle(color:Color(0xFF1A1A2E)")
p.write_text(s)
p=pathlib.Path('lib/ikon_hidup.dart');s=p.read_text()
s=s.replace("'Agen Saya'=>'agen'","'Agen Saya'=>'agen','My Agent'=>'agen'")
p.write_text(s);print('jadi My Agent')
