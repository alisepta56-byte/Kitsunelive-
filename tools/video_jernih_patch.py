from pathlib import Path
p = Path('lib/main.dart')
s = p.read_text()
ganti = [
    ("double beautyHalus=.45,beautyCerah=.25,beautyMerah=.15;",
     "double beautyHalus=.22,beautyCerah=.18,beautyMerah=.10;"),
    ("maxBitrate:2500000", "maxBitrate:3800000"),
    ("adaptiveStream:true", "adaptiveStream:false"),
]
for lama, baru in ganti:
    if lama not in s:
        raise SystemExit('Tidak ketemu: ' + lama)
    s = s.replace(lama, baru, 1)
p.write_text(s)
print('Video jernih OK')
