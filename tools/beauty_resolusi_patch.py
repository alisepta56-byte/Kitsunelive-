import pathlib
p=pathlib.Path('lib/main.dart');s=p.read_text()
def ganti(a,b):
    global s
    assert a in s,'TIDAK KETEMU: '+a[:60]
    s=s.replace(a,b,1);print('OK',a[:50])
ganti('await room.localParticipant?.setCameraEnabled(true);',
"await room.localParticipant?.setCameraEnabled(true,cameraCaptureOptions:const lk.CameraCaptureOptions(params:lk.VideoParameters(dimensions:lk.VideoDimensions(540,960),encoding:lk.VideoEncoding(maxBitrate:800000,maxFramerate:24))));")
ganti('await prev!.enableVideo();pilihEfek(efek);',
"await prev!.enableVideo();await prev!.setVideoEncoderConfiguration(const VideoEncoderConfiguration(dimensions:VideoDimensions(width:540,height:960),frameRate:24,bitrate:800,orientationMode:OrientationMode.orientationModeAdaptive));pilihEfek(efek);")
p.write_text(s);print('SELESAI')
