import pathlib
p=pathlib.Path('lib/main.dart'); s=p.read_text()
ganti=[
 ("'Dapat Poin Per Menit'","'Dapat Diamond Per Menit'"),
 ("rank('🏆 Rank 1-10','300'","rank('🏆 Rank 1-10','100'"),
 ("rank('🥈 Rank 11-20','100'","rank('🥈 Rank 11-20','50'"),
 ("rank('🥉 Lainnya','50'","rank('🥉 Lainnya','20'"),
 ("rank('🏆 Rank 1-10','150'","rank('🏆 Rank 1-10','100'"),
 ("rank('🥈 Rank 11-20','75'","rank('🥈 Rank 11-20','50'"),
 ("rank('🥉 Lainnya','30'","rank('🥉 Lainnya','20'"),
 ("Text('💎 $b/menit',style:const TextStyle(fontWeight:FontWeight.bold,fontSize:16))",
  "Text('$b diamond/menit',style:const TextStyle(fontWeight:FontWeight.bold,fontSize:16,color:Color(0xFF3A2438)))"),
 ("Text('$b poin/menit',style:const TextStyle(fontWeight:FontWeight.bold,fontSize:16,color:Color(0xFF3A2438)))",
  "Text('$b diamond/menit',style:const TextStyle(fontWeight:FontWeight.bold,fontSize:16,color:Color(0xFF3A2438)))"),
 ("children:[Text(a,style:const TextStyle(fontWeight:FontWeight.bold))",
  "children:[Text(a,style:const TextStyle(fontWeight:FontWeight.bold,color:Color(0xFF3A2438)))"),
 ("style:TextStyle(fontSize:20,fontWeight:FontWeight.bold))",
  "style:TextStyle(fontSize:20,fontWeight:FontWeight.bold,color:Color(0xFF3A2438)))"),
 ("const Text('Makin tinggi rank, makin besar penghasilanmu!')",
  "const Text('Rate malam di bawah ini, pagi separuhnya. Makin tinggi rank, makin besar penghasilanmu!',style:TextStyle(color:Color(0xFF6B5566)))"),
 ("Text('🕐 Jam 18.00-00.00, maks 2 jam per hari',textAlign:TextAlign.center,style:TextStyle(fontWeight:FontWeight.bold))",
  r"Text('Pagi 09.00-18.00: 50/25/10 diamond\nMalam 18.00-00.00: 100/50/20 diamond\nMaks 2 jam per sesi',textAlign:TextAlign.center,style:TextStyle(fontWeight:FontWeight.bold,color:Color(0xFF3A2438)))"),
 ("Text('Jam 19.00-00.00 WIB, maks 2 jam per hari',textAlign:TextAlign.center,style:TextStyle(fontWeight:FontWeight.bold,color:Color(0xFF3A2438)))",
  r"Text('Pagi 09.00-18.00: 50/25/10 diamond\nMalam 18.00-00.00: 100/50/20 diamond\nMaks 2 jam per sesi',textAlign:TextAlign.center,style:TextStyle(fontWeight:FontWeight.bold,color:Color(0xFF3A2438)))"),
 ("Text(judul,style:const TextStyle(fontWeight:FontWeight.bold))",
  "Text(judul,style:const TextStyle(fontWeight:FontWeight.bold,color:Color(0xFF3A2438)))"),
]
kena=0
for lama,baru in ganti:
    if lama in s:
        s=s.replace(lama,baru,1); kena+=1; print('ok',baru[:50])
print('total kena',kena)
p.write_text(s)
