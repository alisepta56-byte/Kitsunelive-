import pathlib
p=pathlib.Path('lib/main.dart');s=p.read_text()
a="if(token.isEmpty||url.isEmpty){if(mounted)setState(()=>status='Gagal ambil token LiveKit');return;}"
assert s.count(a)==1
s=s.replace(a,"if(token.isEmpty||url.isEmpty){if(mounted)setState(()=>status='Gagal ambil token LiveKit ${resp.statusCode}: $txt');return;}")
p.write_text(s);print('TOKEN DEBUG OK')
