import pathlib
p=pathlib.Path('lib/main.dart');s=p.read_text()
def rep(a,b):
    global s;assert s.count(a)==1,(a[:60],s.count(a));s=s.replace(a,b)
kode=r'''
Future<void> cekWajah()async{
 if(!mounted||!widget.isHost||roomDimatikan||sedangCekWajah||lkTrack==null)return;
 sedangCekWajah=true;
 try{
  final ctx=kunciLayar.currentContext;if(ctx==null)return;
  final batas=ctx.findRenderObject() as RenderRepaintBoundary;
  final gambar=await batas.toImage(pixelRatio:0.3);
  final png=await gambar.toByteData(format:ui.ImageByteFormat.png);
  if(png==null)return;
  final bytes=png.buffer.asUint8List();
  double terang=255;
  final mentah=await gambar.toByteData(format:ui.ImageByteFormat.rawRgba);
  if(mentah!=null){final d=mentah.buffer.asUint8List();int total=0,n=0;
   for(int i=0;i+2<d.length;i+=400){total+=(d[i]+d[i+1]+d[i+2])~/3;n++;}
   if(n>0)terang=total/n;}
  bool kelihatan=false;
  if(terang>=18){
   final dir=await getTemporaryDirectory();
   final berkas=File('${dir.path}/cek_wajah.png');
   await berkas.writeAsBytes(bytes,flush:true);
   detektorWajah??=FaceDetector(options:FaceDetectorOptions(performanceMode:FaceDetectorMode.fast,minFaceSize:0.08));
   final wajah=await detektorWajah!.processImage(InputImage.fromFilePath(berkas.path));
   kelihatan=wajah.any((w)=>(w.headEulerAngleX??0)>-25);
  }
  if(kelihatan){wajahHilangSejak=null;peringatan5=false;return;}
  wajahHilangSejak??=DateTime.now();
  final hilang=DateTime.now().difference(wajahHilangSejak!);
  if(hilang>=const Duration(minutes:7)){await turunkanHost();return;}
  if(hilang>=const Duration(minutes:5)&&!peringatan5){
   peringatan5=true;
   supa('POST','rpc/peringatan_wajah',{'p_alasan':'wajah tidak kelihatan / room gelap'});
   if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(duration:Duration(seconds:10),content:Text('Peringatan sistem: wajah tidak kelihatan / room gelap sudah 5 menit. Muncul dalam 2 menit atau room dimatikan otomatis.')));
  }
 }catch(_){}finally{sedangCekWajah=false;}
}
Future<void> turunkanHost()async{
 if(roomDimatikan)return;roomDimatikan=true;
 timerPeti?.cancel();timerWajah?.cancel();
 await supa('POST','rpc/matikan_room_sistem',{'p_menit':menitSesi,'p_alasan':'host tidak kelihatan / room gelap'});
 if(!mounted)return;
 await showDialog(context:context,barrierDismissible:false,builder:(_)=>AlertDialog(title:const Text('Room Dimatikan Sistem'),content:const Text('Room telah dimatikan karena host tidak kelihatan di room atau room gelap selama 7 menit.\n\nKamu bisa live kembali 30 menit kemudian. Durasi sesi ini tidak dihitung.'),actions:[TextButton(onPressed:()=>Navigator.pop(context),child:const Text('OK'))]));
 if(mounted)Navigator.pop(context);
}
'''
rep("Future<void> mulaiHadir()async{",kode+"\nFuture<void> mulaiHadir()async{")
p.write_text(s);print('BAGIAN 3 OK')
