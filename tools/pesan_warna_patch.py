import pathlib
p = pathlib.Path('lib/main.dart')
s = p.read_text()
ganti = [
    ("title:const Text('Notifikasi Sistem',style:TextStyle(fontWeight:FontWeight.w900))",
     "title:const Text('Notifikasi Sistem',style:TextStyle(color:Color(0xFF1A1A2E),fontWeight:FontWeight.w900))"),
    ("title:const Text('Pesan dari Orang Asing',style:TextStyle(fontWeight:FontWeight.w900))",
     "title:const Text('Pesan dari Orang Asing',style:TextStyle(color:Color(0xFF1A1A2E),fontWeight:FontWeight.w900))"),
    ("title:Text(namaDari(id),style:const TextStyle(fontWeight:FontWeight.w900))",
     "title:Text(namaDari(id),style:const TextStyle(color:Color(0xFF1A1A2E),fontWeight:FontWeight.w900))"),
    ("maxLines:1,overflow:TextOverflow.ellipsis),trailing:Column(mainAxisAlignment:MainAxisAlignment.center,children:[Text(_jamPesan(e['created_at'])",
     "style:const TextStyle(color:Colors.black54),maxLines:1,overflow:TextOverflow.ellipsis),trailing:Column(mainAxisAlignment:MainAxisAlignment.center,children:[Text(_jamPesan(e['created_at'])"),
    ("maxLines:1,overflow:TextOverflow.ellipsis),trailing:Column(mainAxisAlignment:MainAxisAlignment.center,children:[Text(sistem.isEmpty?'':_jamPesan(sistem.first['created_at'])",
     "style:const TextStyle(color:Colors.black54),maxLines:1,overflow:TextOverflow.ellipsis),trailing:Column(mainAxisAlignment:MainAxisAlignment.center,children:[Text(sistem.isEmpty?'':_jamPesan(sistem.first['created_at'])"),
    ("maxLines:1,overflow:TextOverflow.ellipsis),trailing:Column(mainAxisAlignment:MainAxisAlignment.center,children:[Text(asing.isEmpty?'':_jamPesan(percakapan[asing.first]!['created_at'])",
     "style:const TextStyle(color:Colors.black54),maxLines:1,overflow:TextOverflow.ellipsis),trailing:Column(mainAxisAlignment:MainAxisAlignment.center,children:[Text(asing.isEmpty?'':_jamPesan(percakapan[asing.first]!['created_at'])"),
]
for lama, baru in ganti:
    if lama not in s:
        raise SystemExit('tidak ketemu: ' + lama[:60])
    s = s.replace(lama, baru, 1)
    print('ok', lama[:45])
p.write_text(s)
print('warna teks pesan diperbaiki')
