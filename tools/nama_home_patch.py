import pathlib
p=pathlib.Path('lib/main.dart');s=p.read_text()
a="""      return Host(
        '${e['nama']??'Host'}',"""
b="""      final tampil=(e['nama_tampil'] as String?)?.trim();
      return Host(
        (tampil!=null&&tampil.isNotEmpty)?tampil:'${e['nama']??'Host'}',"""
assert s.count(a)==1,s.count(a)
p.write_text(s.replace(a,b));print('NAMA HOME OK')
