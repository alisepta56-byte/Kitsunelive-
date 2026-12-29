import pathlib
for nama in ['lib/main.dart','lib/game.dart']:
    p = pathlib.Path(nama)
    if not p.exists():
        continue
    s = p.read_text()
    awal = s
    # suara kolom berhenti pas reel-nya berhenti: 650,760,870,980,1090
    s = s.replace('await Future.delayed(Duration(milliseconds:i==0?(turbo?650:1250):(turbo?150:240)));',
                  'await Future.delayed(Duration(milliseconds:i==0?(turbo?450:650):(turbo?70:110)));')
    # antisipasi jangan kelamaan, spin tambahannya cuma 700ms
    s = s.replace('if(antisipasi){for(int i=0;i<5;i++){await Future.delayed(const Duration(milliseconds:240));bunyiSlot(0.55+i*0.22,0.8);}}',
                  'if(antisipasi){for(int i=0;i<5;i++){await Future.delayed(const Duration(milliseconds:140));bunyiSlot(0.55+i*0.22,0.8);}}')
    # buang cring di awal spin, itu yang numpuk dobel
    s = s.replace('bunyiSlot(0.5,0.7);suaraKolomBerhenti', 'suaraKolomBerhenti')
    p.write_text(s)
    print(nama, 'oke' if s != awal else 'TIDAK BERUBAH')
