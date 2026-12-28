import pathlib
p = pathlib.Path('lib/main.dart')
s = p.read_text()

# 1. Chat orang lain langsung muncul dari realtime, tidak nunggu polling
lama = "if(!pesan.startsWith(_giftEventPrefix))return;"
baru = "if(!pesan.startsWith(_giftEventPrefix)){setState(()=>chat.add('${row['nama']}: $pesan'));return;}"
print('chat realtime:', s.count(lama)); s = s.replace(lama, baru)

# 2. Pull refresh daftar live di luar room
lama = "Expanded(child:hosts.isEmpty?const Center(child:Text('Belum ada host live."
baru = "Expanded(child:RefreshIndicator(onRefresh:muatHosts,child:hosts.isEmpty?ListView(physics:const AlwaysScrollableScrollPhysics(),children:[const SizedBox(height:220),Center(child:Text('Belum ada host live."
print('refresh awal:', s.count(lama)); s = s.replace(lama, baru)

lama = "color:Color(0xFF555770)))):GridView.builder("
baru = "color:Color(0xFF555770)))]):GridView.builder(physics:const AlwaysScrollableScrollPhysics(),"
print('refresh kosong:', s.count(lama)); s = s.replace(lama, baru)

lama = "}))]),const Positioned.fill(child:IgnorePointer(child:SakuraJatuh()))]));"
baru = "}))])),const Positioned.fill(child:IgnorePointer(child:SakuraJatuh()))]));"
print('refresh tutup:', s.count(lama)); s = s.replace(lama, baru)

p.write_text(s)
print('selesai')
