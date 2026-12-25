import pathlib
p=pathlib.Path('lib/main.dart');s=p.read_text()
def ganti(a,b):
    global s
    assert a in s, 'TIDAK KETEMU: '+a[:60]
    s=s.replace(a,b,1);print('OK',a[:50])
ganti('int luckyKali=0;int luckyCombo=0;','int luckyKali=0;int luckyCombo=0;int luckyTime=0;')
ganti("onTap:()=>set(()=>giftPilih=g),","onTap:()=>set((){giftPilih=g;if(g[3]=='Lucky'&&jumlahGift<50)jumlahGift=50;}),")
ganti('for(var q in [1,10,99,555,1000])',"for(var q in ((giftPilih!=null&&giftPilih![3]=='Lucky')?[50,99,555,1000]:[1,10,99,555,1000]))")
ganti('comboGift=giftPilih;',"if(giftPilih![3]=='Lucky'&&jumlahGift<50)jumlahGift=50;comboGift=giftPilih;")
ganti('luckyCombo++;',r"final jml=int.tryParse(RegExp(r'x(\d+)$').firstMatch(namaGift)?.group(1)??'50')??50;luckyCombo+=jml;luckyTime=(harga~/jml)>0?cashback~/(harga~/jml):0;")
ganti('totalCashbackCombo+=cashback;',r"final jmlKirim=int.tryParse(RegExp(r'x(\d+)$').firstMatch(nama)?.group(1)??'50')??50;luckyTime=(harga~/jmlKirim)>0?cashback~/(harga~/jmlKirim):0;totalCashbackCombo+=cashback;")
ganti('key:ValueKey(luckyCombo)','key:ValueKey(luckyTime)')
ganti("Text('x$luckyCombo'","Text('TIME $luckyTime'")
p.write_text(s);print('SELESAI')
