import pathlib
p=pathlib.Path('lib/main.dart'); s=p.read_text()
lama="void suaraJackpot(){try{_jackpotPlayer.stop();_jackpotPlayer.play(AssetSource('jackpot.wav'));}catch(_){}}"
baru="int _jpKe=0;final _jpPool=List.generate(4,(_)=>AudioPlayer());void suaraJackpot(){try{final p=_jpPool[_jpKe++%4];p.stop();p.play(AssetSource('jackpot.mp3'));}catch(_){}}"
print('player diganti:',s.count(lama))
s=s.replace(lama,baru,1); p.write_text(s)
