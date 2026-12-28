import pathlib,sys
p=pathlib.Path('lib/main.dart')
s=p.read_text()
def ganti(s,a,b,label):
    n=s.count(a)
    if n!=1:
        print('GAGAL',label,'ketemu',n);sys.exit(1)
    return s.replace(a,b)
s=ganti(s,'terakhirGift=skrg;giftTimer?.cancel();','terakhirGift=skrg;','batal timer')
s=ganti(s,'if(giftAnim==null)setState(()=>mulaiAnimGift(nama));','if(giftAnim==null)setState(()=>mulaiAnimGift(nama));else if(giftTimer?.isActive!=true)jadwalGift(giftAnim!);','jadwal ulang')
s=ganti(s,"if(!nama.contains('Kitsune Berlian')&&comboGift!=null&&comboSisa>7){jadwalGift(nama,1);return;}","",'perpanjangan combo')
p.write_text(s)
print('OK animasi sekali')
