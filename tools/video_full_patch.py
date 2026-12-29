import pathlib
p=pathlib.Path('lib/main.dart');s=p.read_text()
def ganti(a,b,nama):
    global s
    assert s.count(a)==1,(nama,s.count(a))
    s=s.replace(a,b);print('OK',nama)

ganti("return Stack(children:[Positioned.fill(child:ImageFiltered(imageFilter:ui.ImageFilter.blur(sigmaX:18,sigmaY:18),child:lk.VideoTrackRenderer(lkTrack!,fit:lk.VideoViewFit.cover))),Positioned.fill(child:Container(color:Colors.black26)),Positioned.fill(child:Center(child:AspectRatio(aspectRatio:9/16,child:RepaintBoundary(key:kunciLayar,child:SizedBox.expand(child:lk.VideoTrackRenderer(lkTrack!,fit:lk.VideoViewFit.cover))))))]);",
"return RepaintBoundary(key:kunciLayar,child:SizedBox.expand(child:lk.VideoTrackRenderer(lkTrack!,fit:lk.VideoViewFit.cover)));",
'video room full layar')

ganti("if(prevSiap)Positioned.fill(child:ImageFiltered(imageFilter:ui.ImageFilter.blur(sigmaX:18,sigmaY:18),child:lk.VideoTrackRenderer(prevTrack!,fit:lk.VideoViewFit.cover))),Positioned.fill(child:prevSiap?Center(child:AspectRatio(aspectRatio:9/16,child:ColorFiltered(colorFilter:ColorFilter.matrix(efekMatriks[efek]),child:lk.VideoTrackRenderer(prevTrack!,fit:lk.VideoViewFit.cover))))",
"Positioned.fill(child:prevSiap?(ColorFiltered(colorFilter:ColorFilter.matrix(efekMatriks[efek]),child:lk.VideoTrackRenderer(prevTrack!,fit:lk.VideoViewFit.cover)))",
'preview full layar')

p.write_text(s);print('SELESAI')
