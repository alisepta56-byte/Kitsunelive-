import pathlib

# pubspec: naik LiveKit, tambah orbit_beauty terkunci 0.3.1
p = pathlib.Path('pubspec.yaml')
s = p.read_text()
if 'orbit_beauty' not in s:
    lama = '  livekit_client: 2.3.4'
    if lama not in s:
        raise SystemExit('livekit_client 2.3.4 tidak ketemu di pubspec')
    s = s.replace(lama, '  livekit_client: ^2.11.0\n  orbit_beauty: 0.3.1\n  flutter_webrtc: ^1.6.0', 1)
    p.write_text(s)
    print('ok pubspec')
else:
    print('pubspec sudah ada orbit_beauty')

# main.dart: import + processor di kamera live
p = pathlib.Path('lib/main.dart')
s = p.read_text()
imp = "import 'package:livekit_client/livekit_client.dart' as lk;"
if 'orbit_beauty' not in s:
    if imp not in s:
        raise SystemExit('import livekit tidak ketemu')
    s = s.replace(imp, imp + "\nimport 'package:orbit_beauty/orbit_beauty.dart';", 1)
    print('ok import')

lama = "await room.localParticipant?.setCameraEnabled(true,cameraCaptureOptions:const lk.CameraCaptureOptions(params:lk.VideoParameters(dimensions:lk.VideoDimensions(720,1280),encoding:lk.VideoEncoding(maxBitrate:1800000,maxFramerate:30))));"
baru = "await room.localParticipant?.setCameraEnabled(true,cameraCaptureOptions:await OrbitBeauty.cameraOptions(OrbitBeautySettings.of(OrbitBeautyProfile.softGlow).copyWith(smooth:beautyHalus,whiten:beautyCerah,rosy:beautyMerah),base:const lk.CameraCaptureOptions(params:lk.VideoParameters(dimensions:lk.VideoDimensions(720,1280),encoding:lk.VideoEncoding(maxBitrate:1800000,maxFramerate:30)))));"
if lama in s:
    s = s.replace(lama, baru, 1)
    print('ok processor kamera live')
elif 'OrbitBeauty.cameraOptions' in s:
    print('processor sudah terpasang')
else:
    raise SystemExit('baris setCameraEnabled tidak ketemu persis')
p.write_text(s)
print('filter live terpasang')
