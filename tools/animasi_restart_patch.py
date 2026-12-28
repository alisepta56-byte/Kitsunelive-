import pathlib,sys
p=pathlib.Path('lib/main.dart');s=p.read_text()
ganti=[
("int giftMasuk=0;","int giftMasuk=0;int giftAnimKe=0;int giftAnimAntre=0;DateTime? giftAnimMulai;"),
("void jadwalGift(String nama,[int detik=8]){giftTimer?.cancel();giftTimer=Timer(Duration(seconds:nama.contains('Mobil')?detik:nama.contains('Kitsune Berlian')?10:4),(){if(!mounted||giftAnim!=nama)return;if(comboGift!=null&&comboSisa>7){jadwalGift(nama,1);return;}setState(()=>giftAnim=null);});}",
"void mulaiAnimGift(String nama){if(nama.contains('Kitsune Berlian'))PaintingBinding.instance.imageCache.evict(const AssetImage('assets/gift_animations/gift_kitsune_transparan.webp'));giftAnimKe++;giftAnimMulai=DateTime.now();giftAnim=nama;if(nama.contains('Mobil'))bunyiMobil();jadwalGift(nama);}\nvoid mintaAnimGift(String nama){final mulai=giftAnimMulai;final jalan=mulai==null?99999:DateTime.now().difference(mulai).inMilliseconds;if(giftAnim!=nama||jalan>9000)mulaiAnimGift(nama);else giftAnimAntre=1;}\nvoid jadwalGift(String nama,[int detik=8]){giftTimer?.cancel();final int ms=nama.contains('Mobil')?detik*1000:nama.contains('Kitsune Berlian')?10066:4000;giftTimer=Timer(Duration(milliseconds:ms),(){if(!mounted||giftAnim!=nama)return;if(giftAnimAntre>0){giftAnimAntre=0;setState(()=>mulaiAnimGift(nama));return;}if(!nama.contains('Kitsune Berlian')&&comboGift!=null&&comboSisa>7){jadwalGift(nama,1);return;}setState(()=>giftAnim=null);});}"),
("giftAnim=(anim!=null&&giftLucky(anim))?null:anim;if(anim!=null&&anim.contains('Mobil'))bunyiMobil();",
"if(anim!=null&&!giftLucky(anim))mintaAnimGift(anim);else giftAnim=null;"),
("if(anim!=null)jadwalGift(anim);",""),
("if(!giftLucky(nama)&&giftAnim==null){setState(()=>giftAnim=nama);if(nama.contains('Mobil'))bunyiMobil();}",
"if(!giftLucky(nama))setState(()=>mintaAnimGift(nama));"),
("if(giftAnim==null){setState(()=>giftAnim=nama);if(nama.contains('Mobil'))bunyiMobil();}",
"if(giftAnim==null)setState(()=>mulaiAnimGift(nama));"),
("jadwalGift(giftAnim??nama);",""),
]
for lama,baru in ganti:
    n=s.count(lama);print(n,lama[:60])
    if n!=1:sys.exit('berhenti, tidak pas 1')
    s=s.replace(lama,baru)
p.write_text(s);print('bagian 1 ok')
