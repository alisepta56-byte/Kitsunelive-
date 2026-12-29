import pathlib
p=pathlib.Path('lib/main.dart');s=p.read_text()

a="[[10000,5],[20500,10],[42000,20],[110000,50],[230000,100]]"
b="[[10000,5],[20500,10],[42000,20],[110000,50],[230000,100],[590000,252],[1790000,744],[2990000,1220],[6100000,2440],[18400000,7200],[26000000,10000]]"
assert s.count(a)==2,s.count(a)
s=s.replace(a,b);print('OK paket besar 2 tempat')

a="ClipRRect(borderRadius:BorderRadius.circular(10),child:Image.asset('assets/images/berlian${i+1}.png',width:64,height:46,fit:BoxFit.cover))"
b="Image.asset('assets/images/ikon_berlian.png',width:(38+i*3).toDouble(),height:46,fit:BoxFit.contain)"
assert s.count(a)==1,s.count(a)
s=s.replace(a,b);print('OK logo diamond')

p.write_text(s);print('SELESAI')
