import pathlib
p=pathlib.Path('lib/main.dart');s=p.read_text()
def ganti(a,b):
    global s
    assert a in s,'TIDAK KETEMU: '+a[:60]
    s=s.replace(a,b,1);print('OK',a[:50])
ganti("Positioned.fill(child:prevSiap?(ColorFiltered(colorFilter:ColorFilter.matrix(efekMatriks[efek]),",
"Positioned.fill(child:prevSiap?(ImageFiltered(imageFilter:ui.ImageFilter.blur(sigmaX:1.1,sigmaY:1.1),child:ColorFiltered(colorFilter:ColorFilter.matrix(efekMatriks[efek]),")
ganti("child:AgoraVideoView(controller:VideoViewController(rtcEngine:prev!,canvas:const VideoCanvas(uid:0))))):const Center(child:Text('Memuat kamera...'",
"child:AgoraVideoView(controller:VideoViewController(rtcEngine:prev!,canvas:const VideoCanvas(uid:0))))))):const Center(child:Text('Memuat kamera...'")
ganti("return widget.isHost?ColorFiltered(colorFilter:ColorFilter.matrix(efekMatriks[efekSaya]),child:v):v;",
"return widget.isHost?ImageFiltered(imageFilter:ui.ImageFilter.blur(sigmaX:0.9,sigmaY:0.9),child:ColorFiltered(colorFilter:ColorFilter.matrix(efekMatriks[efekSaya]),child:v)):v;")
p.write_text(s);print('SELESAI')
