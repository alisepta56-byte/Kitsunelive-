import pathlib
p=pathlib.Path('lib/main.dart');s=p.read_text()
s=s.replace("lk.VideoDimensions(720,1280)","lk.VideoDimensions(540,960)")
s=s.replace("RTCVideoViewObjectFit.RTCVideoViewObjectFitContain",
            "RTCVideoViewObjectFit.RTCVideoViewObjectFitCover")
p.write_text(s);print('kamera full layar')
