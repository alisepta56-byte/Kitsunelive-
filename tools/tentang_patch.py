import pathlib,re
p=pathlib.Path('lib/main.dart');s=p.read_text()
def rep(a,b):
    global s;assert s.count(a)==1,(a[:50],s.count(a));s=s.replace(a,b)
rep("import 'pulau_seru.dart';","import 'pulau_seru.dart';\nimport 'tentang_kitsune.dart';")
s2=re.sub(r"else if\(label=='Pengaturan'\)\{isi=ListView\(padding:const EdgeInsets\.all\(16\),children:\[.*?\]\);\}",
"else if(label=='Pengaturan'){isi=pengaturanKitsune(context,versi:versiApp,userId:userId,keamanan:hpRoot?'ROOT terdeteksi':hpEmulator?'Emulator terdeteksi':'HP asli');}",s,count=1)
assert s2!=s;s=s2
rep("else if(label=='Privasi')",
"else if(label=='Tentang Kitsune'){isi=tentangKitsune(versiApp);}\n  else if(label=='Privasi')")
p.write_text(s);print('TENTANG OK')
