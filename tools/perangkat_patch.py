import pathlib,re
p=pathlib.Path('pubspec.yaml');s=p.read_text()
if 'device_info_plus' not in s:
    s=s.replace('shared_preferences: ^2.3.2','shared_preferences: ^2.3.2\n  device_info_plus: ^11.0.0',1)
    p.write_text(s);print('OK pubspec')
p=pathlib.Path('lib/main.dart');s=p.read_text()
def ganti(a,b):
    global s
    assert a in s,'TIDAK KETEMU: '+a[:60]
    s=s.replace(a,b,1);print('OK',a[:50])
ganti("import 'package:shared_preferences/shared_preferences.dart';",
"import 'package:shared_preferences/shared_preferences.dart';\nimport 'package:device_info_plus/device_info_plus.dart';")
ganti('bool hpEmulator=false;',
"bool hpEmulator=false;\nString? perangkatIdKu;\nFuture<String?> ambilPerangkatId()async{if(perangkatIdKu!=null)return perangkatIdKu;try{final info=await DeviceInfoPlugin().androidInfo;perangkatIdKu=info.id;}catch(_){}return perangkatIdKu;}")
s2=re.sub(r"('nama':\s*nm,\s*)(\}\);)",r"\1'perangkat_id': await ambilPerangkatId(),\n\2",s,count=1)
assert s2!=s,'TIDAK KETEMU blok buat akun'
s=s2;print('OK akun baru kirim perangkat')
ganti("await prefs.setInt('user_id', id);",
r"await prefs.setInt('user_id', id);if(akun['perangkat_id']==null){final pid=await ambilPerangkatId();if(pid!=null)await supa('PATCH','saldo?id=eq.$id',{'perangkat_id':pid});}")
p.write_text(s);print('SELESAI')
