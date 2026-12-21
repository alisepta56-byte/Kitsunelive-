import 'game.dart' hide TukarPage, SlotPage, JunglePage;
import 'main.dart';

import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

// Halaman Pulau Seru - versi aman
// Kacang didapat dari game skill/misi, BUKAN taruhan slot.
// Poin host baru bisa ditarik kalau target tercapai.

class PulauSeruPage extends StatefulWidget {
  final String nama;
  final int diamond;
  final double jamLiveBulanIni; // contoh: 3.5
  final int hariLiveBulanIni;   // contoh: 2
  final int follower;
  final int kacangAwal;
  final int kacangHariIniAwal;
  final void Function(int)? onTambahKacang;

  const PulauSeruPage({
    super.key,
    required this.nama,
    required this.diamond,
    this.jamLiveBulanIni = 0,
    this.hariLiveBulanIni = 0,
    this.follower = 0,
    this.kacangAwal = 1000,
    this.kacangHariIniAwal = 0,
    this.onTambahKacang,
  });

  @override
  State<PulauSeruPage> createState() => _PulauSeruPageState();
}

class _PulauSeruPageState extends State<PulauSeruPage> {
  late int kacang = widget.kacangAwal;
  late int kacangHariIni = widget.kacangHariIniAwal;
  static const int batasKacangHarian = 500;

  // Target host pemula
  static const double targetJam = 5;
  static const int targetHari = 3;
  static const int targetFollower = 50;

  bool get targetTercapai =>
      widget.jamLiveBulanIni >= targetJam &&
      widget.hariLiveBulanIni >= targetHari &&
      widget.follower >= targetFollower;

  final games = const [
    ('🍎', 'Kebun Buah', Colors.teal, true),
    ('🦁', 'Perburuan Rimba', Colors.green, true),
    ('🦈', 'Era Perikanan', Colors.blue, true),
    ('🦊', 'Wisata Bali', Colors.orange, true),
    ('🐙', 'Perburuan Laut', Colors.purple, true),
    ('🐯', 'Naga Harimau', Colors.red, true),
  ];


  void tambahKacang(int j){if(kacangHariIni>=batasKacangHarian)return;final d=min(j,batasKacangHarian-kacangHariIni);setState((){kacang+=d;kacangHariIni+=d;});widget.onTambahKacang?.call(d);}
  void bukaGame(String nama){final tema={'Kebun Buah':['🍎','🍌','🍇','🍓','🍊','🍍','🍒'],'Perburuan Rimba':['🦁','🐯','🐘','🦓','🦒','🐵','🍃'],'Perburuan Laut':['🐙','🦀','🦐','🐠','🐡','🦑','⭐'],'Era Perikanan':['🦈','🐟','🐠','🎣','⚓','💎','⭐'],'Wisata Bali':['🦊','🌺','🏝️','🛕','🌴','☀️','💎'],'Naga Harimau':['🐲','🐯','🔥','⚡','👑','💎','⭐']};mainSlot(nama,tema[nama]!);}
  void mainSlot(String judul,List<String> simbol){var reel=[simbol[0],simbol[1],simbol[2]];var muter=false;var pesan='Tekan PUTAR, gratis tanpa pasang kacang';
    showDialog(context:context,builder:(_)=>StatefulBuilder(builder:(context,setDialog){
      void putar(){if(muter)return;setDialog((){muter=true;pesan='Berputar...';});int tick=0;
        Timer.periodic(const Duration(milliseconds:90),(timer){tick++;setDialog((){
          if(tick<12)reel[0]=simbol[Random().nextInt(simbol.length)];
          if(tick<20)reel[1]=simbol[Random().nextInt(simbol.length)];
          if(tick<28)reel[2]=simbol[Random().nextInt(simbol.length)];});
          if(tick>=28){timer.cancel();final sama3=reel[0]==reel[1]&&reel[1]==reel[2];final sama2=reel[0]==reel[1]||reel[1]==reel[2]||reel[0]==reel[2];final hadiah=sama3?200:(sama2?50:0);if(hadiah>0)tambahKacang(hadiah);
            setDialog((){muter=false;pesan=sama3?'Tiga sama, dapat $hadiah kacang 🎉':sama2?'Dua sama, dapat $hadiah kacang 🎉':'Belum jejer, putar lagi gratis';});}});}
      return AlertDialog(title:Text(judul),content:Column(mainAxisSize:MainAxisSize.min,children:[
        Container(padding:const EdgeInsets.symmetric(horizontal:12,vertical:18),decoration:BoxDecoration(color:Colors.deepPurple.shade900,borderRadius:BorderRadius.circular(18),border:Border.all(color:Colors.amber,width:3)),child:Row(mainAxisAlignment:MainAxisAlignment.spaceEvenly,children:reel.map((b)=>Container(width:64,height:76,alignment:Alignment.center,decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(12)),child:Text(b,style:const TextStyle(fontSize:40)))).toList())),
        const SizedBox(height:14),Text(pesan,textAlign:TextAlign.center),const SizedBox(height:16),
        SizedBox(width:double.infinity,height:52,child:ElevatedButton(onPressed:muter?null:putar,style:ElevatedButton.styleFrom(backgroundColor:Colors.amber),child:Text(muter?'BERPUTAR...':'PUTAR',style:const TextStyle(fontSize:20,fontWeight:FontWeight.bold,color:Colors.black)))),
      ]),actions:[TextButton(onPressed:()=>Navigator.pop(context),child:const Text('Keluar'))]);}));}

  Widget barTarget(String label, double nilai, double target, String satuan) {
    final persen = (nilai / target).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label),
              Text('${nilai.toStringAsFixed(nilai % 1 == 0 ? 0 : 1)}/$target $satuan'),
            ],
          ),
          const SizedBox(height: 4),
          LinearProgressIndicator(value: persen, minHeight: 10, borderRadius: BorderRadius.circular(99)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pulau Seru')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              const CircleAvatar(radius: 34, child: Text('🦊', style: TextStyle(fontSize: 34))),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.nama, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Text('💎 ${widget.diamond}    🫘 $kacang'),
                    Text('Kacang hari ini: $kacangHariIni/$batasKacangHarian', style: const TextStyle(color: Colors.grey)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    targetTercapai ? '✅ Target host tercapai, tarik terbuka' : '🔒 Target host belum tercapai',
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  barTarget('Jam live bulan ini', widget.jamLiveBulanIni, targetJam, 'jam'),
                  barTarget('Hari live bulan ini', widget.hariLiveBulanIni.toDouble(), targetHari.toDouble(), 'hari'),
                  barTarget('Follower', widget.follower.toDouble(), targetFollower.toDouble(), 'orang'),
                  if (!targetTercapai)
                    const Text('Poin tetap aman, tombol tarik baru terbuka setelah semua target penuh.'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text('Game Kacang', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          ListTile(tileColor:Color(0xFF7F1D1D),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16)),leading:Text('💎',style:TextStyle(fontSize:28)),title:Text('TUKAR BERLIAN MERAH',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w900)),trailing:Text('MAIN',style:TextStyle(color:Color(0xFFFFD700),fontWeight:FontWeight.w900)),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>TukarPage()))),const SizedBox(height:10),
ListTile(tileColor:Color(0xFF991B1B),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16)),leading:Text('🐯',style:TextStyle(fontSize:28)),title:Text('SLOT TIGER',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w900)),trailing:Text('MAIN',style:TextStyle(color:Color(0xFFFFD700),fontWeight:FontWeight.w900)),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>SlotPage()))),const SizedBox(height:10),
ListTile(tileColor:Color(0xFF365314),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16)),leading:Text('🦍',style:TextStyle(fontSize:28)),title:Text('SLOT JUNGLE HUNT',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w900)),trailing:Text('MAIN',style:TextStyle(color:Color(0xFFFFD700),fontWeight:FontWeight.w900)),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>JunglePage()))),const SizedBox(height:10),
GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: games.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.72,
            ),
            itemBuilder: (_, i) {
              final g = games[i];
              return InkWell(
                onTap: () => bukaGame(g.$2),
                child: Container(
                  decoration: BoxDecoration(
                    color: g.$3,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(g.$1, style: const TextStyle(fontSize: 48)),
                      const SizedBox(height: 10),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Text(
                          g.$2,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
