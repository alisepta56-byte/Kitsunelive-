import pathlib
p=pathlib.Path('lib/main.dart');s=p.read_text()
a="]))),\n\n])),\n])),\nif(luckyBanner"
b="]))),\n\n])),\nif(luckyBanner"
assert s.count(a)==1,s.count(a)
s=s.replace(a,b);p.write_text(s);print('OK kurung dobel dihapus')
