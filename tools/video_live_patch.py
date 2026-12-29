import pathlib,re
p=pathlib.Path('lib/main.dart');s=p.read_text()
def ganti(a,b,nama):
    global s
    assert s.count(a)==1,(nama,s.count(a))
    s=s.replace(a,b);print('OK',nama)

ganti("return Stack(children:[Positioned.fill(child:Opacity(opacity:.45,child:lk.VideoTrackRenderer(lkTrack!,fit:lk.VideoViewFit.cover))),Positioned.fill(child:Container(color:Colors.black38)),RepaintBoundary(key:kunciLayar,child:Transform.scale(scale:.86,child:SizedBox.expand(child:lk.VideoTrackRenderer(lkTrack!,fit:lk.VideoViewFit.cover))))]);",
"return Stack(children:[Positioned.fill(child:ImageFiltered(imageFilter:ui.ImageFilter.blur(sigmaX:18,sigmaY:18),child:lk.VideoTrackRenderer(lkTrack!,fit:lk.VideoViewFit.cover))),Positioned.fill(child:Container(color:Colors.black26)),Positioned.fill(child:Center(child:AspectRatio(aspectRatio:9/16,child:RepaintBoundary(key:kunciLayar,child:SizedBox.expand(child:lk.VideoTrackRenderer(lkTrack!,fit:lk.VideoViewFit.cover))))))]);",
'video room full tanpa kepotong')

ganti("Positioned.fill(child:prevSiap?(ColorFiltered(colorFilter:ColorFilter.matrix(efekMatriks[efek]),\nchild:lk.VideoTrackRenderer(prevTrack!,fit:lk.VideoViewFit.cover)))",
"if(prevSiap)Positioned.fill(child:ImageFiltered(imageFilter:ui.ImageFilter.blur(sigmaX:18,sigmaY:18),child:lk.VideoTrackRenderer(prevTrack!,fit:lk.VideoViewFit.cover))),Positioned.fill(child:prevSiap?Center(child:AspectRatio(aspectRatio:9/16,child:ColorFiltered(colorFilter:ColorFilter.matrix(efekMatriks[efek]),child:lk.VideoTrackRenderer(prevTrack!,fit:lk.VideoViewFit.cover))))",
'preview live sama kayak room')

s,n=re.subn(r"final chat=<String>\['Selamat datang[^']*'", "final chat=<String>['Selamat datang! Dilarang konten vulgar, kekerasan, anak di bawah umur, dan cashback uang tunai. Admin memantau 24 jam.'", s, count=1)
assert n==1,('teks aturan',n)
print('OK teks aturan dipendekkan')

p.write_text(s);print('SELESAI')
