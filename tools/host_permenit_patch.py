import pathlib
p=pathlib.Path('lib/main.dart'); s=p.read_text()
i=s.find('Dapat Diamond Per Menit')
if i<0: i=s.find('Dapat Poin Per Menit')
if i<0: raise SystemExit('halaman Jadi Host tidak ketemu')
awal=max(0,i-500); akhir=min(len(s),i+7000)
seg=s[awal:akhir]; asli=seg
ganti=[
 ('Dapat Diamond Per Menit','Dapat Poin Per Menit'),
 ('300/menit','150 poin/menit'),
 ('100/menit','75 poin/menit'),
 ('50/menit','30 poin/menit'),
]
for lama,baru in ganti:
    if lama in seg:
        print('diubah',lama,'->',baru,'x',seg.count(lama))
        seg=seg.replace(lama,baru)
# tulisan pucat di kartu rank: putih di atas pastel jadi gelap
n=seg.count('color:Colors.white')
if n:
    seg=seg.replace('color:Colors.white','color:Color(0xFF3A2438)')
    print('warna tulisan digelapkan x',n)
if seg==asli:
    print('tidak ada yang berubah')
else:
    s=s[:awal]+seg+s[akhir:]
    p.write_text(s)
    print('ok hitungan host per menit')
