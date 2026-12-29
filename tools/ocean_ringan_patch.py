import pathlib
p = pathlib.Path('lib/main.dart')
s = p.read_text()
awal = s

# strip reel dipendekin: 24/34 -> 10/16 gambar per kolom
s = s.replace('final jumlah=widget.antisipasi?34:24;',
              'final jumlah=widget.antisipasi?16:10;')

# antisipasi tidak lama-lama
s = s.replace('widget.durasiMs+(widget.antisipasi?1300:0)',
              'widget.durasiMs+(widget.antisipasi?700:0)')

# gambar simbol pakai cache kecil biar enteng
s = s.replace("return Image.asset(huruf?'assets/s$h.webp':'assets/$h.webp',width:uk,height:uk,fit:BoxFit.contain);",
              "return Image.asset(huruf?'assets/s$h.webp':'assets/$h.webp',width:uk,height:uk,fit:BoxFit.contain,cacheWidth:(uk*2).round(),filterQuality:FilterQuality.low);")

# durasi kolom lebih cepat, berhenti satu-satu kayak contoh
s = s.replace('durasiMs:(turbo?650:900)+col*(turbo?110:200)',
              'durasiMs:(turbo?450:650)+col*(turbo?70:110)')

# total waktu spin 1,9 detik -> 1,15 detik
s = s.replace('Duration(milliseconds:(turbo?1100:1900)+(antisipasi?1300:0))',
              'Duration(milliseconds:(turbo?750:1150)+(antisipasi?700:0))')

# jeda auto lebih rapat kayak contoh
s = s.replace('await Future.delayed(const Duration(milliseconds:700));spin();',
              'await Future.delayed(const Duration(milliseconds:350));spin();')

# frame reel lebih tebal coklat emas kayak contoh
s = s.replace('border:Border.all(color:const Color(0xFFF59E0B),width:2)),          child:Column(children:[',
              'border:Border.all(color:const Color(0xFFB45309),width:5)),          child:Column(children:[')

p.write_text(s)
print('ocean ringan oke' if s != awal else 'TIDAK ADA YANG BERUBAH')
