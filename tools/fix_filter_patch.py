import pathlib
p = pathlib.Path('lib/main.dart'); s = p.read_text()
def ganti(lama, baru, nama):
    global s
    assert s.count(lama) == 1, nama + ' ketemu ' + str(s.count(lama))
    s = s.replace(lama, baru)

# helper: kirim nilai slider ke OrbitBeauty sambil live
ganti("void menuBeauty(){",
"""void terapkanBeauty(){
  beautyHalus=bHalus;beautyCerah=bCerah;beautyMerah=bMerah;
  final t=lkTrack;
  if(t!=null){
    OrbitBeauty.of(t as dynamic)?.setSettings(
      OrbitBeautySettings.of(OrbitBeautyProfile.softGlow)
        .copyWith(smooth:bHalus,whiten:bCerah,rosy:bMerah));
  }
}
void menuBeauty(){""", 'helper beauty')

# slider di dalam room langsung menerapkan
ganti("sliderBeauty('Kehalusan',bHalus,(v){setSheet(()=>bHalus=v);}),",
      "sliderBeauty('Kehalusan',bHalus,(v){setSheet(()=>bHalus=v);terapkanBeauty();}),", 'slider halus')
ganti("sliderBeauty('Kecerahan',bCerah,(v){setSheet(()=>bCerah=v);}),",
      "sliderBeauty('Kecerahan',bCerah,(v){setSheet(()=>bCerah=v);terapkanBeauty();}),", 'slider cerah')
ganti("sliderBeauty('Kemerahan',bMerah,(v){setSheet(()=>bMerah=v);})",
      "sliderBeauty('Kemerahan',bMerah,(v){setSheet(()=>bMerah=v);terapkanBeauty();})", 'slider merah')

# ===== halaman persiapan: preview juga pakai OrbitBeauty =====
kepala, ekor = s.split('class PersiapanPage', 1)
def ganti2(lama, baru, nama):
    global ekor
    assert ekor.count(lama) == 1, nama + ' ketemu ' + str(ekor.count(lama))
    ekor = ekor.replace(lama, baru)

# kamera preview dinyalakan dengan filter, bukan kamera polos
ganti2("prevTrack=await lk.LocalVideoTrack.createCameraTrack(const lk.CameraCaptureOptions(params:lk.VideoParameters(dimensions:lk.VideoDimensions(720,1280))));",
"""prevTrack=await lk.LocalVideoTrack.createCameraTrack(await OrbitBeauty.cameraOptions(OrbitBeautySettings.of(OrbitBeautyProfile.softGlow).copyWith(smooth:beautyHalus,whiten:beautyCerah,rosy:beautyMerah),base:const lk.CameraCaptureOptions(params:lk.VideoParameters(dimensions:lk.VideoDimensions(720,1280)))));""",
'preview orbit')

# helper kirim nilai ke preview
ganti2("void pilihEfek(int i){",
"""void terapkanPreview(){
  bHalus=preset[efek][0];bCerah=preset[efek][1];bMerah=preset[efek][2];
  beautyHalus=bHalus;beautyCerah=bCerah;beautyMerah=bMerah;
  final t=prevTrack;
  if(t!=null){
    OrbitBeauty.of(t as dynamic)?.setSettings(
      OrbitBeautySettings.of(OrbitBeautyProfile.softGlow)
        .copyWith(smooth:bHalus,whiten:bCerah,rosy:bMerah));
  }
}
void pilihEfek(int i){efek=i;terapkanPreview();""",
'helper preview')

# geser slider langsung berubah
ganti2("void atur(int idx,double v){setState((){preset[efek][idx]=v;",
       "void atur(int idx,double v){preset[efek][idx]=v;terapkanPreview();setState((){preset[efek][idx]=v;",
       'slider preview')

s = kepala + 'class PersiapanPage' + ekor
p.write_text(s)
print('filter ok')
