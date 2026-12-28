from pathlib import Path

p = Path('lib/main.dart')
s = p.read_text()

def ganti(lama, baru, nama):
    global s
    if lama not in s:
        raise SystemExit(nama + ' tidak ketemu')
    s = s.replace(lama, baru, 1)
    print('OK', nama)

ganti('double beautyHalus=.9', 'double beautyHalus=.45', 'filter halus')
ganti('maxBitrate:1800000', 'maxBitrate:2500000', 'bitrate kamera')

lama = "return RepaintBoundary(key:kunciLayar,child:SizedBox.expand(child:lk.VideoTrackRenderer(lkTrack!,fit:lk.VideoViewFit.cover)));"
baru = "return Stack(children:[Positioned.fill(child:Opacity(opacity:.45,child:lk.VideoTrackRenderer(lkTrack!,fit:lk.VideoViewFit.cover))),Positioned.fill(child:Container(color:Colors.black38)),RepaintBoundary(key:kunciLayar,child:Transform.scale(scale:.86,child:SizedBox.expand(child:lk.VideoTrackRenderer(lkTrack!,fit:lk.VideoViewFit.cover))))]);"
ganti(lama, baru, 'skala video host')

p.write_text(s)
print('Selesai')
