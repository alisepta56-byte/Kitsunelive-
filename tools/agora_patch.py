import pathlib,re
p=pathlib.Path('lib/main.dart');s=p.read_text()
def rep(a,b):
    global s;assert s.count(a)==1,(a[:60],s.count(a));s=s.replace(a,b)
def hapus(pola):
    global s;s2,n=re.subn(pola,'',s,flags=re.S);assert n==1,(pola[:50],n);s=s2
hapus(r"import 'package:agora_rtc_engine/agora_rtc_engine\.dart';\n")
hapus(r"bool pakaiLiveKit=true;\n")
hapus(r"const agoraAppId='[^']*';\n")
hapus(r"const agoraChannel='[^']*';\n")
hapus(r"Future<void> initAgora\(\)async\{.*?(?=Future<void> muatRankHost)")
rep("if(pakaiLiveKit)initLiveKit();else initAgora();","initLiveKit();")
rep("String status='Menyambungkan v2 ke Agora...';","String status='Menyambungkan ke server live...';")
rep("RtcEngine? engine;bool joined=false;int? remoteUid;","bool joined=false;")
rep("engine?.leaveChannel();engine?.release();","")
hapus(r"Future<void> terapkanBeauty\(RtcEngine e\)async\{.*?\n(?=Widget sliderBeauty)")
rep("if(pakaiLiveKit){if(lkTrack==null)","if(lkTrack==null)")
ls=s.splitlines(True)
i=[n for n,l in enumerate(ls) if 'final e=engine;' in l]
assert len(i)==1,i;i=i[0]
assert 'Cover' in ls[i-1] and 'return Center' in ls[i+4],(ls[i-1][-80:],ls[i+4][:80])
ls[i-1]=ls[i-1].replace('Cover));}','Cover));')
ls[i:i+5]=['}\n']
s=''.join(ls)
rep("await engine?.muteLocalAudioStream(!micOn);",
"await lkRoom?.localParticipant?.setMicrophoneEnabled(micOn);")
rep("(){engine?.switchCamera();Navigator.pop(c);}",
"()async{try{await (lkTrack as dynamic).switchCamera();}catch(_){}if(c.mounted)Navigator.pop(c);}")
s=s.replace("if(engine!=null)terapkanBeauty(engine!);","")
assert 'agora' not in s.lower(),[l[:100] for l in s.splitlines() if 'agora' in l.lower()]
assert 'engine' not in s,[l[:100] for l in s.splitlines() if 'engine' in l]
p.write_text(s);print('AGORA HILANG OK')
