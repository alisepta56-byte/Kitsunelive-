import pathlib, re
p = pathlib.Path('lib/tentang_kitsune.dart')
s = p.read_text()
if 'getExternalCacheDirectories' in s:
    print('Hapus cache versi baru sudah terpasang')
    raise SystemExit
m = re.search(r"_baris\(context,\s*'Hapus Cache'", s)
if not m:
    print('GA KETEMU baris Hapus Cache')
    raise SystemExit
start = m.start()
depth = 0
in_s = in_d = esc = False
j = start
while j < len(s):
    c = s[j]
    if esc:
        esc = False
    elif c == '\\':
        esc = True
    elif in_s:
        if c == "'":
            in_s = False
    elif in_d:
        if c == '"':
            in_d = False
    elif c == "'":
        in_s = True
    elif c == '"':
        in_d = True
    elif c == '(':
        depth += 1
    elif c == ')':
        depth -= 1
        if depth == 0:
            break
    j += 1
old = s[start:j+1]
if 'getTemporaryDirectory' not in old:
    print('Isi barisnya beda dari dugaan, patch dibatalkan')
    print(old[:300])
    raise SystemExit
new = r"""_baris(context,'Hapus Cache',onTap:()async{
Future<int> ukuran(dynamic dir)async{var total=0;try{await for(final e in dir.list(recursive:true,followLinks:false)){try{final n=await (e as dynamic).length();if(n is int)total+=n;}catch(_){}}}catch(_){}return total;}
Future<List<dynamic>> daftarDir()async{final dirs=<dynamic>[];try{dirs.add(await getTemporaryDirectory());}catch(_){}try{dirs.add(await getApplicationCacheDirectory());}catch(_){}try{final ext=await getExternalCacheDirectories();if(ext!=null)dirs.addAll(ext);}catch(_){}final unik=<String,dynamic>{};for(final d in dirs)unik['${d.path}']=d;return unik.values.toList();}
String formatMB(int b)=>'${(b/1024/1024).toStringAsFixed(1).replaceAll('.',',')} MB';
final dirs=await daftarDir();
var sebelum=0;for(final d in dirs)sebelum+=await ukuran(d);
if(!context.mounted)return;
final ok=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:const Text('Hapus Cache?',style:TextStyle(fontWeight:FontWeight.w900)),content:Text('Cache sebesar ${formatMB(sebelum)} akan dihapus. Akun tidak akan keluar dan saldo tetap aman.'),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Batal')),ElevatedButton(style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFFFF2E7E)),onPressed:()=>Navigator.pop(c,true),child:const Text('Hapus',style:TextStyle(color:Colors.white)))]));
if(ok!=true)return;
PaintingBinding.instance.imageCache.clear();
PaintingBinding.instance.imageCache.clearLiveImages();
for(final d in dirs){try{for(final f in d.listSync()){try{f.deleteSync(recursive:true);}catch(_){}}}catch(_){}}
var sesudah=0;for(final d in dirs)sesudah+=await ukuran(d);
final bebas=sebelum>sesudah?sebelum-sesudah:0;
if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Cache berhasil dihapus (${formatMB(bebas)})')));
})"""
s = s[:start] + new + s[j+1:]
p.write_text(s)
print('BERES, hapus cache sekarang pakai dialog dan ukuran MB')
