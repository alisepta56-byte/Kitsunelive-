import pathlib
p=pathlib.Path('lib/main.dart'); s=p.read_text()
ganti=[
 ("int _jpKe=0;final _jpPool=List.generate(4,(_)=>AudioPlayer());void suaraJackpot(){try{final p=_jpPool[_jpKe++%4];p.stop();p.play(AssetSource('jackpot.mp3'));}catch(_){}}",
  "int _jpKe=0;final _jpPool=List.generate(6,(_){final p=AudioPlayer();p.setPlayerMode(PlayerMode.lowLatency);p.setReleaseMode(ReleaseMode.stop);p.setSource(AssetSource('jackpot.mp3'));return p;});void suaraJackpot(){try{final p=_jpPool[_jpKe++%6];p.seek(Duration.zero);p.resume();}catch(_){}}"),
 ("void tampilJackpot(int nilai,[String? nama,String? foto]){if(nilai<=0)return;",
  "void tampilJackpot(int nilai,[String? nama,String? foto]){if(nilai<50000)return;"),
]
for a,b in ganti:
    print(a[:45],s.count(a)); s=s.replace(a,b,1)
p.write_text(s)
