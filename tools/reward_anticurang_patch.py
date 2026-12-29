import pathlib
p = pathlib.Path('lib/main.dart')
s = p.read_text()
lama = """        const Text('Gift dari akun sendiri, akun satu Agency untuk manipulasi, dan akun satu perangkat tidak dihitung. Wajah wajib terlihat selama Live, durasi yang dihentikan sistem tidak dihitung.',
          style:TextStyle(fontSize:12,color:Color(0xFF607D8B))),"""
baru = """        Container(padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:const Color(0xFFFFF3E0),borderRadius:BorderRadius.circular(12)),
          child:const Text('Aturan Reward: semua tugas reset setiap hari pukul 00.00 WIB mengikuti jam server. Satu HP hanya untuk satu akun. Penggunaan IP palsu, IMEI palsu, emulator, dan reset pabrik untuk mengganti identitas perangkat dilarang. Apabila terdeteksi, seluruh hadiah tugas menjadi 5 Poin per klaim. Gift dari akun sendiri, akun satu Agency untuk manipulasi, dan akun satu perangkat tidak dihitung. Wajah wajib terlihat selama Live, durasi yang dihentikan sistem tidak dihitung.',
            style:TextStyle(fontSize:12,color:Color(0xFF6D4C00)))),"""
if baru in s:
    print('aturan anti curang sudah ada')
elif lama in s:
    s = s.replace(lama, baru, 1)
    p.write_text(s)
    print('ok aturan anti curang terpasang di panel tugas')
else:
    raise SystemExit('teks aturan lama tidak ketemu, panel tugas mungkin belum terpasang')
