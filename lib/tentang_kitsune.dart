import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _pink=Color(0xFFFF2E7E);
const _gelap=Color(0xFF1A1A2E);

Widget _baris(BuildContext c,String judul,{String? kanan,VoidCallback? onTap})=>Container(
 color:Colors.white,child:ListTile(title:Text(judul,style:const TextStyle(color:_gelap)),
 trailing:Row(mainAxisSize:MainAxisSize.min,children:[
  if(kanan!=null)Text(kanan,style:const TextStyle(color:Colors.grey)),
  const Icon(Icons.chevron_right,color:Colors.grey)]),onTap:onTap));

void _ke(BuildContext c,Widget halaman)=>Navigator.push(c,MaterialPageRoute(builder:(_)=>halaman));

Widget _rangka(String judul,Widget isi)=>Scaffold(backgroundColor:Colors.white,
 appBar:AppBar(backgroundColor:Colors.white,elevation:0,
 iconTheme:const IconThemeData(color:_gelap),
 title:Text(judul,style:const TextStyle(color:_gelap,fontWeight:FontWeight.w900))),body:isi);

Future<void> _keluar(BuildContext c,String judul)async{
 final ya=await showDialog<bool>(context:c,builder:(_)=>AlertDialog(
  title:Text(judul),content:const Text('Kamu akan keluar dari akun ini.'),
  actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Batal')),
   TextButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Keluar'))]));
 if(ya!=true)return;
 await Supabase.instance.client.auth.signOut();
 if(c.mounted)Navigator.popUntil(c,(r)=>r.isFirst);
}

Widget pengaturanKitsune(BuildContext context,{required int versi,required int userId,required String keamanan,VoidCallback? onCekUpdate}){
 return Container(color:const Color(0xFFF5F5F7),child:ListView(children:[
  _baris(context,'Bahasa',kanan:'Indonesia',onTap:()=>showDialog(context:context,
   builder:(_)=>AlertDialog(title:const Text('Bahasa'),content:const Text('Bahasa Indonesia (terpilih)\n\nBahasa lain menyusul.'),actions:[TextButton(onPressed:()=>Navigator.pop(context),child:const Text('OK'))]))),
  const SizedBox(height:10),
  _baris(context,'Keamanan Akun',onTap:()=>_ke(context,_rangka('Keamanan Akun',
   ListView(children:[_baris(context,'ID akun',kanan:'$userId'),
    _baris(context,'Keamanan perangkat',kanan:keamanan),
    _baris(context,'Kode keamanan',onTap:()=>_kodeKeamanan(context))])))),
  _baris(context,'Kode keamanan',onTap:()=>_kodeKeamanan(context)),
  _baris(context,'Daftar Hitam',onTap:()=>_ke(context,daftarHitamPage())),
  const SizedBox(height:10),
  _baris(context,'KITSUNE',kanan:'Version 1.0.$versi',onTap:onCekUpdate),
  _baris(context,'Tentang KITSUNE',onTap:()=>_ke(context,tentangKitsune(versi))),
  _baris(context,'Hapus Cache',onTap:()async{
Future<int> ukuran(dynamic dir)async{var total=0;try{await for(final e in dir.list(recursive:true,followLinks:false)){try{final n=await (e as dynamic).length();if(n is int)total+=n;}catch(_){}}}catch(_){}return total;}
Future<List<dynamic>> daftarDir()async{final dirs=<dynamic>[];try{dirs.add(await getTemporaryDirectory());}catch(_){}try{dirs.add(await getApplicationCacheDirectory());}catch(_){}try{final ext=await getExternalCacheDirectories();if(ext!=null)dirs.addAll(ext);}catch(_){}final unik=<String,dynamic>{};for(final d in dirs)unik['${d.path}']=d;return unik.values.toList();}
String formatMB(int b)=>'${(b/1024/1024).toStringAsFixed(1).replaceAll('.',',')} MB';
final dirs=await daftarDir();
var sebelum=0;for(final d in dirs)sebelum+=await ukuran(d);
if(!context.mounted)return;
final ok=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:const Text('Hapus Cache?',style:TextStyle(fontWeight:FontWeight.w900)),content:Text('Cache sebesar ${formatMB(sebelum)} akan dihapus. Akun tidak akan keluar dan saldo tetap aman.'),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Batal')),ElevatedButton(style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFFFF2E7E)),onPressed:()=>Navigator.pop(c,true),child:const Text('Hapus',style:TextStyle(color:Colors.white)))]));
if(ok!=true)return;
PaintingBinding.instance.imageCache.clear();
PaintingBinding.instance.imageCache.clearLiveImages();
for(final d in dirs){try{for(final f in d.listSync()){try{f.deleteSync(recursive:true);}catch(_){}}}catch(_){}}
var sesudah=0;for(final d in dirs)sesudah+=await ukuran(d);
final bebas=sebelum>sesudah?sebelum-sesudah:0;
if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Cache berhasil dihapus (${formatMB(bebas)})')));
}),
  const SizedBox(height:10),
  _baris(context,'Ganti Akun',onTap:()=>_keluar(context,'Ganti Akun')),
  _baris(context,'Keluar',onTap:()=>_keluar(context,'Keluar')),
 ]));
}

Future<void> _kodeKeamanan(BuildContext c)async{
 final sp=await SharedPreferences.getInstance();
 final lama=sp.getString('kode_keamanan');
 final ctrl=TextEditingController();
 if(!c.mounted)return;
 final simpan=await showDialog<bool>(context:c,builder:(_)=>AlertDialog(
  title:const Text('Kode Keamanan'),
  content:Column(mainAxisSize:MainAxisSize.min,children:[
   Text(lama==null?'Belum ada kode keamanan. Buat 6 angka buat melindungi penarikan.':'Kode keamanan sudah aktif. Isi baru buat mengganti.'),
   const SizedBox(height:12),
   TextField(controller:ctrl,keyboardType:TextInputType.number,maxLength:6,obscureText:true,
    decoration:const InputDecoration(hintText:'6 angka',border:OutlineInputBorder()))]),
  actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Batal')),
   TextButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Simpan'))]));
 if(simpan!=true)return;
 if(ctrl.text.length!=6||int.tryParse(ctrl.text)==null){
  if(c.mounted)ScaffoldMessenger.of(c).showSnackBar(const SnackBar(content:Text('Kode harus 6 angka')));return;}
 await sp.setString('kode_keamanan',ctrl.text);
 if(c.mounted)ScaffoldMessenger.of(c).showSnackBar(const SnackBar(content:Text('Kode keamanan tersimpan')));
}

Widget daftarHitamPage()=>_rangka('Daftar Hitam',FutureBuilder<List<String>>(
 future:SharedPreferences.getInstance().then((sp)=>sp.getStringList('daftar_hitam')??[]),
 builder:(c,snap){
  final daftar=snap.data??[];
  if(daftar.isEmpty)return const Center(child:Padding(padding:EdgeInsets.all(24),
   child:Text('Belum ada pengguna di daftar hitam. Pengguna yang kamu blokir akan muncul di sini.',textAlign:TextAlign.center)));
  return ListView(children:daftar.map((id)=>ListTile(title:Text('ID $id'))).toList());
 }));

Widget tentangKitsune(int versi,{bool rangka=true}){final isi=Builder(builder:(context)=>ListView(children:[
 const SizedBox(height:36),
 Center(child:Container(width:96,height:96,decoration:BoxDecoration(
  gradient:const LinearGradient(colors:[Color(0xFFFF2E7E),Color(0xFF8B3DFF)]),
  borderRadius:BorderRadius.circular(24)),alignment:Alignment.center,
  child:const Text('KITSUNE',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:15)))),
 const SizedBox(height:16),
 const Center(child:Text('KITSUNE',style:TextStyle(fontSize:20,fontWeight:FontWeight.w900,color:_gelap))),
 Center(child:Text('Version 1.0.$versi',style:const TextStyle(color:Colors.grey))),
 const SizedBox(height:36),
 for(final d in dokumenKitsune)
  _baris(context,d[0],onTap:()=>_ke(context,_rangka(d[0],
   SingleChildScrollView(padding:const EdgeInsets.all(20),
    child:Text(d[1],style:const TextStyle(fontSize:15,height:1.55,color:_gelap)))))),
]));
 return rangka?_rangka('Tentang KITSUNE',isi):isi;
}

const dokumenKitsune=[
['Kebijakan Privasi',r'''
Terakhir diperbarui: Desember 2026

Kebijakan ini menjelaskan data apa yang Kitsune Live kumpulkan, kenapa dibutuhkan, dan pilihan kamu atas data itu. Dengan memakai Kitsune Live, kamu menyetujui pemrosesan data seperti dijelaskan di sini.

1. Data yang kamu berikan
Saat mendaftar kami menerima nama tampilan, email dari akun Google yang kamu pakai masuk, dan foto profil. Kalau mendaftar jadi host, kami juga menerima nomor WhatsApp, foto selfie, dan foto KTP untuk verifikasi identitas dan umur.

2. Data saat memakai aplikasi
Kami mencatat identitas perangkat untuk mencegah bonus disalahgunakan akun ganda, alamat IP dan jenis perangkat untuk keamanan, serta aktivitas seperti room yang dimasuki, chat, gift, check-in, dan durasi siaran.

3. Data wajah
Foto selfie verifikasi hanya dipakai petugas untuk memastikan kamu sama dengan KTP dan sudah cukup umur. Saat siaran, aplikasi memeriksa di HP kamu sendiri apakah wajah host terlihat; gambar pemeriksaan itu tidak dikirim ke server.

4. Untuk apa data dipakai
Menjalankan akun dan siaran, menghitung diamond, poin, komisi agency, dan penarikan, mencegah penipuan, menindak pelanggaran, dan menjawab pertanyaan kamu.

5. Dengan siapa data dibagikan
Kami tidak menjual data pribadi. Data hanya dibagikan ke penyedia server, database, dan pembayaran sebatas yang mereka butuhkan, atau dibuka kalau diminta penegak hukum sesuai peraturan Indonesia.

6. Lama penyimpanan
Data akun disimpan selama akun aktif. Permintaan hapus akun diproses paling lambat 60 hari setelah terverifikasi, kecuali catatan transaksi yang wajib disimpan menurut hukum.

7. Hak kamu
Sesuai UU Nomor 27 Tahun 2022 tentang Pelindungan Data Pribadi, kamu berhak meminta akses, perbaikan, penghapusan, dan pembatasan pemrosesan data kamu, serta menarik persetujuan. Ajukan lewat email di bawah.

8. Keamanan dan umur
Token masuk dilindungi enkripsi, saldo hanya berubah lewat server. Kitsune Live hanya untuk usia 18 tahun ke atas; data anak di bawah 18 tahun yang kami ketahui akan dihapus dan akunnya ditutup.

9. Perubahan dan kontak
Perubahan penting kebijakan ini diumumkan lewat aplikasi sebelum berlaku. Pertanyaan privasi kirim ke alisepta56@gmail.com.
'''],
['Ketentuan Layanan',r'''
Terakhir diperbarui: Desember 2026

Selamat datang di Kitsune Live. Dengan membuat akun atau memakai aplikasi ini, kamu setuju dengan ketentuan berikut. Kalau tidak setuju, jangan memakai Kitsune Live.

1. Syarat pengguna
Kamu harus berusia minimal 18 tahun dan cakap hukum. Satu orang hanya boleh punya satu akun utama; akun ganda untuk mengambil bonus, check-in, atau hadiah bisa ditutup dan saldonya dibatalkan.

2. Akun kamu
Kamu bertanggung jawab atas semua aktivitas dari akunmu. Jangan membagikan akses akun, jangan memakai akun orang lain, dan segera lapor admin kalau akunmu dipakai orang tanpa izin.

3. Diamond, poin, dan kacang
Diamond dipakai mengirim gift dan bermain. Poin adalah penghasilan host dari gift yang bisa ditarik sesuai aturan penarikan. Kacang adalah hadiah permainan. Ketiganya bukan uang elektronik dan tidak bisa dipindahkan ke luar Kitsune Live kecuali penarikan poin host yang disetujui.

4. Yang dilarang
Dilarang menipu, mengancam, melecehkan, atau memeras pengguna lain; menyamar jadi orang lain; menyebar konten melanggar hukum, pornografi, atau kekerasan; mempromosikan judi dan pinjaman ilegal di luar fitur resmi; memakai bot, script, emulator yang dimodifikasi, atau cara lain untuk memalsukan penonton, check-in, gift, dan durasi live; serta mengganggu server atau mencoba masuk ke akun dan data orang lain.

5. Konten kamu
Siaran, chat, foto, dan nama yang kamu tampilkan adalah tanggung jawabmu. Kamu memberi Kitsune Live izin menampilkan konten itu di dalam aplikasi untuk menjalankan layanan. Kami bisa menghapus konten dan menutup room yang melanggar ketentuan ini.

6. Penindakan
Pelanggaran bisa berakibat peringatan, room dimatikan, jeda siaran, saldo hasil kecurangan dibatalkan, sampai akun ditutup permanen, tergantung beratnya.

7. Ketersediaan layanan
Kami berusaha aplikasi selalu jalan, tapi siaran bisa terganggu jaringan, perawatan, atau keadaan di luar kendali kami. Fitur, harga gift, dan aturan bonus bisa berubah; perubahan penting diumumkan di aplikasi.

8. Akun tidak aktif
Akun yang lama tidak dipakai dan saldonya berasal dari bonus bisa dibersihkan setelah pemberitahuan di aplikasi. Poin hasil gift yang sah tetap bisa diajukan penarikannya selama akun tidak ditutup karena pelanggaran.

9. Hukum dan sengketa
Ketentuan ini tunduk pada hukum Republik Indonesia. Sengketa diselesaikan dulu lewat musyawarah dengan admin; kalau tidak selesai, lewat pengadilan negeri yang berwenang di Indonesia.

10. Kontak
Pertanyaan soal ketentuan ini kirim ke alisepta56@gmail.com.
'''],
['Perjanjian Siaran Langsung',r'''
Terakhir diperbarui: Desember 2026

Perjanjian ini berlaku buat kamu yang siaran langsung sebagai host di Kitsune Live, selain Ketentuan Layanan.

1. Menjadi host
Host wajib lulus verifikasi wajah dan KTP, berusia 18 tahun ke atas, dan siaran memakai wajah sendiri. Memakai rekaman, wajah orang lain, atau kamera yang ditutup untuk pura-pura live dilarang.

2. Wajah harus terlihat
Selama siaran wajah host harus terlihat jelas dan ruangan cukup terang. Kalau wajah tidak terlihat, ruangan gelap, atau host menunduk terus selama 5 menit, sistem memberi peringatan. Kalau sampai 7 menit belum muncul, room dimatikan otomatis, host baru bisa siaran lagi 30 menit kemudian, dan durasi sesi itu tidak dihitung.

3. Isi siaran
Dilarang siaran telanjang atau mengarah seksual, mabuk, memakai narkoba, kekerasan, ujaran kebencian, meminta transfer di luar aplikasi, dan mengajak penonton pindah ke platform lain dengan iming-iming hadiah.

4. Penghasilan host
Gift biasa memberi host 70 persen nilainya sebagai poin. Lucky Gift memberi bagian host 5 persen, sisanya kembali ke penonton dalam bentuk hadiah acak. Tugas host baru berlaku 7 hari sejak verifikasi disetujui; sesudah itu host mengikuti earning level berdasarkan pendapatan gift 7 hari terakhir. Angka tugas, level, dan bonus yang berlaku adalah yang tampil di Pusat Reward.

5. Agency
Host yang bergabung agency menyetujui komisi agency dihitung dari poin host sesuai tingkatan yang berlaku. Keluar agency mengikuti persetujuan agency dan admin.

6. Penarikan
Poin bisa ditarik setelah mencapai minimum yang tampil di aplikasi, ke rekening atau dompet digital atas nama host sendiri. Penarikan dari hasil kecurangan, gift akun sendiri, atau gift hasil penipuan akan dibatalkan.

7. Penindakan host
Pelanggaran bisa berakibat room dimatikan, jeda siaran, tugas dan earning hari itu hangus, sampai status host dicabut.
'''],
['Perjanjian Isi Ulang Pengguna',r'''
Terakhir diperbarui: Desember 2026

Perjanjian ini mengatur pembelian diamond di Kitsune Live.

1. Cara isi ulang
Isi ulang dilakukan lewat cara pembayaran resmi yang tampil di aplikasi atau reseller resmi yang ditunjuk admin. Selalu periksa ID tujuan sebelum membayar; diamond yang masuk ke ID yang kamu ketik sendiri tidak bisa ditarik kembali.

2. Harga dan bonus
Harga paket dan bonus isi ulang pertama adalah yang tampil saat kamu membayar. Bonus hanya berlaku satu kali per perangkat dan per orang; memakai akun atau perangkat lain untuk mengambil bonus berulang membuat bonus dan saldonya bisa dibatalkan.

3. Diamond bukan uang
Diamond hanya bisa dipakai di dalam Kitsune Live untuk gift dan permainan. Diamond tidak bisa ditukar kembali jadi uang, dipindahkan ke aplikasi lain, atau dijual ke pengguna lain di luar reseller resmi.

4. Pembayaran gagal dan pengembalian
Kalau pembayaran terpotong tapi diamond belum masuk, kirim bukti pembayaran dan ID kamu ke admin paling lambat 7 hari. Pengembalian dana hanya untuk pembayaran yang terbukti gagal masuk, dikembalikan ke cara pembayaran asal. Diamond yang sudah terpakai mengirim gift tidak bisa dikembalikan.

5. Pembayaran curang
Memakai kartu, akun pembayaran, atau bukti transfer orang lain, serta mengajukan pengembalian dana setelah diamond terpakai, membuat akun ditutup dan saldo dibekukan.

6. Anak di bawah umur
Pembelian hanya boleh dilakukan pengguna 18 tahun ke atas dengan uang dan alat pembayaran milik sendiri.
'''],
['Kebijakan Perlindungan Anak',r'''
Terakhir diperbarui: Desember 2026

Kitsune Live adalah aplikasi khusus dewasa. Kami tidak menoleransi pelecehan dan eksploitasi anak dalam bentuk apa pun.

1. Batas umur
Pengguna dan host harus berusia 18 tahun ke atas. Host membuktikannya lewat verifikasi KTP dan wajah. Akun yang terbukti milik anak di bawah 18 tahun ditutup.

2. Yang dilarang keras
Dilarang menampilkan, meminta, mengirim, atau menyimpan gambar dan video anak yang bersifat seksual; mengajak anak bertemu, berpacaran, atau bertukar kontak pribadi; memeras anak dengan ancaman menyebar gambar; memperdagangkan anak; dan menampilkan anak dalam siaran untuk meminta gift.

3. Anak muncul di siaran
Host wajib memastikan tidak ada anak yang tampil sebagai pengisi siaran. Kalau anak tidak sengaja lewat di latar, host harus segera menjauhkan kamera. Room yang menampilkan anak untuk menarik penonton dimatikan.

4. Melaporkan
Kalau kamu melihat dugaan pelecehan atau eksploitasi anak, jangan ikut menyebarkan buktinya. Laporkan ID pelaku dan waktu kejadian ke admin lewat email alisepta56@gmail.com atau fitur bantuan di aplikasi. Laporan yang terbukti berakibat akun ditutup permanen dan diteruskan ke penegak hukum.

5. Kerja sama dengan hukum
Kami menyimpan catatan yang diperlukan dan menyerahkannya ke kepolisian atau instansi berwenang kalau diminta sesuai hukum Indonesia.
'''],
];
