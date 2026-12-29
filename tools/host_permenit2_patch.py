import pathlib
p=pathlib.Path('lib/main.dart'); s=p.read_text()
ganti=[
 ("rank('🏆 Rank 1-10','300'","rank('🏆 Rank 1-10','150'"),
 ("rank('🥈 Rank 11-20','100'","rank('🥈 Rank 11-20','75'"),
 ("rank('🥉 Lainnya','50'","rank('🥉 Lainnya','30'"),
 ("Text('💎 $b/menit',style:const TextStyle(fontWeight:FontWeight.bold,fontSize:16))",
  "Text('$b poin/menit',style:const TextStyle(fontWeight:FontWeight.bold,fontSize:16,color:Color(0xFF3A2438)))"),
 ("children:[Text(a,style:const TextStyle(fontWeight:FontWeight.bold))",
  "children:[Text(a,style:const TextStyle(fontWeight:FontWeight.bold,color:Color(0xFF3A2438)))"),
 ("const Text('Dapat Poin Per Menit',style:TextStyle(fontSize:20,fontWeight:FontWeight.bold))",
  "const Text('Dapat Poin Per Menit',style:TextStyle(fontSize:20,fontWeight:FontWeight.bold,color:Color(0xFF3A2438)))"),
 ("const Text('Makin tinggi rank, makin besar penghasilanmu!')",
  "const Text('Makin tinggi rank, makin besar penghasilanmu!',style:TextStyle(color:Color(0xFF6B5566)))"),
 ("Text('🕐 Jam 18.00-00.00, maks 2 jam per hari',textAlign:TextAlign.center,style:TextStyle(fontWeight:FontWeight.bold))",
  "Text('Jam 19.00-00.00 WIB, maks 2 jam per hari',textAlign:TextAlign.center,style:TextStyle(fontWeight:FontWeight.bold,color:Color(0xFF3A2438)))"),
 ("Text(judul,style:const TextStyle(fontWeight:FontWeight.bold))",
  "Text(judul,style:const TextStyle(fontWeight:FontWeight.bold,color:Color(0xFF3A2438)))"),
]
for lama,baru in ganti:
    if lama in s:
        s=s.replace(lama,baru,1); print('ok',lama[:45])
    else:
        print('tidak ketemu',lama[:45])
p.write_text(s)
print('selesai')
