import pathlib
p = pathlib.Path('lib/main.dart')
s = p.read_text()
awal = s

# putaran cepat enteng kayak contoh: 2,13 detik -> 1,15 detik
s = s.replace('durasiMs:(turbo?650:1250)+col*220',
              'durasiMs:(turbo?450:650)+col*(turbo?70:110)')
s = s.replace('Duration(milliseconds:(turbo?1530:2130)+(antisipasi?1300:0))',
              'Duration(milliseconds:(turbo?750:1150)+(antisipasi?700:0))')

# logo Jungle Hunt lebih gede kayak contoh
s = s.replace("Center(child:Image.asset('assets/jungle_logo.webp',height:110))",
              "Center(child:Image.asset('assets/jungle_logo.webp',height:150))")

# bar jackpot satu baris kayak contoh
s = s.replace("child:Text('JACKPOT\\n$jackpot',textAlign:TextAlign.center,",
              "child:Text('JACKPOT  $jackpot',textAlign:TextAlign.center,")

# angka 15 di kiri kanan frame kayak contoh
s = s.replace("child:Row(children:[for(int col=0;col<5;col++)Expanded(child:Padding(padding:const EdgeInsets.symmetric(horizontal:2),",
              "child:Row(children:[const Text('15',style:TextStyle(color:Color(0xFFFFE29A),fontWeight:FontWeight.w900)),const SizedBox(width:4),for(int col=0;col<5;col++)Expanded(child:Padding(padding:const EdgeInsets.symmetric(horizontal:2),")
s = s.replace("latar:Colors.brown.shade800)))])),",
              "latar:Colors.brown.shade800))),const SizedBox(width:4),const Text('15',style:TextStyle(color:Color(0xFFFFE29A),fontWeight:FontWeight.w900))])),")

# frame kayu lebih tebal
s = s.replace("decoration:BoxDecoration(color:const Color(0xFF451A03),borderRadius:BorderRadius.circular(18),",
              "decoration:BoxDecoration(color:const Color(0xFF451A03),borderRadius:BorderRadius.circular(18),")

# tombol SPIN hijau membulat kayak contoh
s = s.replace("child:Container(width:110,height:62,alignment:Alignment.center,",
              "child:Container(width:110,height:62,alignment:Alignment.center,")
s = s.replace("decoration:BoxDecoration(borderRadius:BorderRadius.circular(16),",
              "decoration:BoxDecoration(borderRadius:BorderRadius.circular(14),border:Border.all(color:const Color(0xFF14532D),width:3),")

p.write_text(s)
print('jungle contoh oke' if s != awal else 'TIDAK ADA YANG BERUBAH')
