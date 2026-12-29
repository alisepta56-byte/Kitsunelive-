import pathlib
p=pathlib.Path('lib/main.dart');s=p.read_text()
a="const vipHarga="
b="String formatRupiah(int n){final t=n.toString();final b=StringBuffer();for(int i=0;i<t.length;i++){if(i>0&&(t.length-i)%3==0)b.write('.');b.write(t[i]);}return b.toString();}\nconst vipHarga="
assert s.count(a)==1,s.count(a)
assert "String formatRupiah" not in s.split("const vipHarga=")[0]
s=s.replace(a,b);p.write_text(s);print('OK formatRupiah umum ditambah')
