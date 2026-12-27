import pathlib
p=pathlib.Path('lib/main.dart');s=p.read_text()
# 1. buat halaman My Agent: aktif langsung kelola, belum aktif tampil Gabung + Daftar
if 'Widget agenSayaPage' not in s:
    s=s.replace("Widget statusAgencyPage()",
"""Widget agenSayaPage()=>agencyKu!=null&&agencyKu!['status']=='aktif'?kelolaAgenPage():Scaffold(backgroundColor:const Color(0xFF12071F),appBar:AppBar(backgroundColor:const Color(0xFF12071F),elevation:0,iconTheme:const IconThemeData(color:Colors.white),title:const Text('My Agent',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w900))),body:ListView(padding:const EdgeInsets.all(14),children:[menuAgency()]));
Widget statusAgencyPage()""",1)
# 2. sambungkan menu profil My Agent ke halaman itu
s=s.replace("l=='Verifikasi'?DaftarHostPage():halamanFitur(l)",
            "l=='Verifikasi'?DaftarHostPage():l=='My Agent'?agenSayaPage():halamanFitur(l)")
# 3. tulisan menu Kelola Agency jadi gelap biar kelihatan
s=s.replace("title:Text(t),trailing:const Icon(Icons.chevron_right,color:Colors.grey)",
            "title:Text(t,style:const TextStyle(color:Color(0xFF1A1A2E),fontWeight:FontWeight.w600)),trailing:const Icon(Icons.chevron_right,color:Colors.grey)")
# 4. tile Agen Saya jadi Kelola Agency
s=s.replace("agencyKu!['status']=='aktif'?'Agen Saya':'My Agent'",
            "agencyKu!['status']=='aktif'?'Kelola Agency':'Daftar Jadi Agency'")
p.write_text(s);print('my agent beres')
