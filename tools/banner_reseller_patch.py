import pathlib
p=pathlib.Path('lib/main.dart'); s=p.read_text()
i=s.find('Jadi Agent Reseller')
if i<0: raise SystemExit('banner Jadi Agent Reseller tidak ketemu')
awal=max(0,i-3000); akhir=min(len(s),i+9000)
seg=s[awal:akhir]; asli=seg
ganti=[
 ('Rp17.500','Rp17.000'),
 ('Rp4.375','Rp4.250'),('Rp8.750','Rp8.500'),
 ('Rp43.750','Rp42.500'),('Rp87.500','Rp85.000'),
 ('10.300.000','5.882.000'),
 ('Rp2.850.000','Rp2.941.000'),
 ('Rp350.000','Rp441.000'),
 ('362.000','230.000'),('180.000','110.000'),
 ('71.500','42.000'),('35.000','20.500'),
 ('17.500','10.000'),
]
for lama,baru in ganti:
    if lama in seg:
        print('diubah',lama,'->',baru,'x',seg.count(lama))
        seg=seg.replace(lama,baru)
if seg==asli:
    print('tidak ada angka lama di banner, mungkin sudah baru')
else:
    s=s[:awal]+seg+s[akhir:]
    p.write_text(s)
    print('ok banner reseller harga terbaru')
