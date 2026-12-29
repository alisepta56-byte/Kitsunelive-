import pathlib
p = pathlib.Path('lib/main.dart')
s = p.read_text()
awal = s
i = s.find('void tambahExp')
j = s.find('if(mounted)setState((){});panelSet?.call((){});', i)
if i >= 0 and j >= 0:
    s = s[:j] + 'Future.microtask((){if(mounted)setState((){});panelSet?.call((){});});' + s[j+len('if(mounted)setState((){});panelSet?.call((){});'):]
p.write_text(s)
print('level sinkron oke' if s != awal else 'TIDAK ADA YANG BERUBAH')
