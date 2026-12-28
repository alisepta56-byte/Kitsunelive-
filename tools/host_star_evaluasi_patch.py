from pathlib import Path

p = Path('lib/main.dart')
s = p.read_text()

if 'Target evaluasi: gift masuk' not in s:
    lama = "        const Text('Bonus harian total Rp25.000. Sesi siang dan malam tidak bisa saling menambal.',style:TextStyle(color:Colors.white70,fontSize:12)),"
    baru = lama + "\n        const SizedBox(height:4),\n        const Text('Target evaluasi: gift masuk rata-rata 150.000 diamond per hari, dinilai tiap 7 hari.',style:TextStyle(color:Color(0xFFFFD76A),fontSize:12,fontWeight:FontWeight.bold)),"
    if lama not in s:
        raise SystemExit('Anchor kartu reward Host Star tidak ketemu')
    s = s.replace(lama, baru, 1)
    print('Target evaluasi masuk kartu Pusat Reward')

if 'Target Evaluasi Host Star' not in s:
    lama = "              const SizedBox(height:16),\n              if(star)Container("
    baru = r"""              const SizedBox(height:16),
              Container(
                padding:const EdgeInsets.all(14),
                decoration:BoxDecoration(color:const Color(0xFF1E0B33),borderRadius:BorderRadius.circular(16),border:Border.all(color:const Color(0xFFFFC24B))),
                child:const Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                  Text('Target Evaluasi Host Star',style:TextStyle(color:Color(0xFFFFD76A),fontSize:16,fontWeight:FontWeight.w900)),
                  SizedBox(height:8),
                  Text('• Live siang 60 menit sebelum 18.00 WIB\n• Live malam 120 menit mulai 18.00 WIB\n• Target gift masuk rata-rata 150.000 diamond per hari\n• Makeup rapi, cover bagus, penampilan sesuai standar\n• Dilarang live di aplikasi lain\n• Dilarang gift palsu atau muter diamond\n• Masa percobaan 14 hari, evaluasi tiap 7 hari\n• Satu hari sepi tidak langsung dicabut, yang dinilai rata-rata 7 hari\n• Di bawah 100.000 diamond per hari, sering bolong jadwal, atau penampilan menurun bisa kena peringatan sampai dicabut',style:TextStyle(color:Colors.white70,fontSize:12,height:1.45)),
                ]),
              ),
              const SizedBox(height:16),
              if(star)Container("""
    if lama not in s:
        raise SystemExit('Anchor halaman Host Star tidak ketemu')
    s = s.replace(lama, baru, 1)
    print('Target evaluasi masuk halaman Host Star')

p.write_text(s)
print('Patch evaluasi Host Star selesai')
