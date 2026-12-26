import pathlib
p=pathlib.Path('lib/main.dart');s=p.read_text()
def rep(a,b):
    global s;assert s.count(a)==1,(a[:60],s.count(a));s=s.replace(a,b)
rep("return SizedBox.expand(child:lk.VideoTrackRenderer(lkTrack!,fit:rtc.RTCVideoViewObjectFit.RTCVideoViewObjectFitCover));",
"return RepaintBoundary(key:kunciLayar,child:SizedBox.expand(child:lk.VideoTrackRenderer(lkTrack!,fit:rtc.RTCVideoViewObjectFit.RTCVideoViewObjectFitCover)));")
rep("supa('POST','rpc/catat_menit_live',{});timerPeti=Timer.periodic(const Duration(minutes:1),(_){if(mounted)supa('POST','rpc/catat_menit_live',{});});}",
"menitSesi=1;supa('POST','rpc/catat_menit_live',{});timerPeti=Timer.periodic(const Duration(minutes:1),(_){if(mounted){menitSesi++;supa('POST','rpc/catat_menit_live',{});}});timerWajah=Timer.periodic(const Duration(seconds:15),(_)=>cekWajah());}")
rep("@override void dispose(){timerPeti?.cancel();",
"@override void dispose(){timerPeti?.cancel();timerWajah?.cancel();detektorWajah?.close();")
p.write_text(s);print('BAGIAN 2 OK')
