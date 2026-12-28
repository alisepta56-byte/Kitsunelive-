from pathlib import Path

p = Path('lib/main.dart')
s = p.read_text()

hapus = [
"int angkaStar(dynamic v)=>v is num?v.toInt():(int.tryParse('${v??''}')??0);",
"bool boolStar(dynamic v)=>v==true||v=='true';",
"String teksStar(dynamic v)=>v?.toString()??'';",
"Map<String,dynamic>? mapStar(dynamic r){if(r is Map)return Map<String,dynamic>.from(r);if(r is List&&r.isNotEmpty&&r.first is Map)return Map<String,dynamic>.from(r.first as Map);return null;",
]
tambah = hapus[:3] + [hapus[3] + '}']

for h in hapus:
    if h not in s:
        raise SystemExit('Helper tidak ketemu: ' + h[:30])
    s = s.replace(h + '\n', '', 1)

tujuan = s.find('\nWidget bannerHostStar(')
if tujuan < 0:
    raise SystemExit('bannerHostStar tidak ketemu')

s = s[:tujuan] + '\n' + '\n'.join(tambah) + '\n' + s[tujuan:]
p.write_text(s)
print('OK helper Host Star dipindah keluar class')
