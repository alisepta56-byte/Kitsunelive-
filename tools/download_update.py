import pathlib
p = pathlib.Path('lib/main.dart'); s = p.read_text()

# import
lama = "import 'package:permission_handler/permission_handler.dart';"
baru = lama + "\nimport 'package:http/http.dart' as http;\nimport 'package:path_provider/path_provider.dart';\nimport 'package:open_filex/open_filex.dart';"
assert lama in s
if 'open_filex' not in s: s = s.replace(lama, baru, 1)

# fungsi unduh di dalam aplikasi
fungsi = """Future<void> unduhUpdate(BuildContext ctx,String link)async{Navigator.pop(ctx);final persen=ValueNotifier<double>(0);showDialog(context:context,barrierDismissible:false,builder:(_)=>AlertDialog(shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(24)),content:Column(mainAxisSize:MainAxisSize.min,children:[ClipRRect(borderRadius:BorderRadius.circular(16),child:Image.asset('assets/images/popup_update.webp',height:100,width:double.infinity,fit:BoxFit.cover,errorBuilder:(_,__,___)=>const SizedBox(height:100))),const SizedBox(height:14),const Text('Mengunduh Pembaruan',style:TextStyle(fontSize:18,fontWeight:FontWeight.w900,color:Color(0xFF6A1B9A))),const SizedBox(height:14),ValueListenableBuilder<double>(valueListenable:persen,builder:(_,v,__)=>Column(children:[LinearProgressIndicator(value:v>0?v:null,minHeight:10,borderRadius:BorderRadius.circular(8),color:const Color(0xFFEC407A),backgroundColor:const Color(0xFFF3E5F5)),const SizedBox(height:8),Text('${(v*100).round()}%',style:const TextStyle(fontWeight:FontWeight.bold))]))])));try{final res=await http.Client().send(http.Request('GET',Uri.parse(link)));final total=res.contentLength??0;var terima=0;final dir=await getExternalStorageDirectory()??await getApplicationDocumentsDirectory();final file=File('${dir.path}/KitsuneLive.apk');final sink=file.openWrite();await for(final potong in res.stream){terima+=potong.length;sink.add(potong);if(total>0)persen.value=terima/total;}await sink.close();if(mounted)Navigator.pop(context);await OpenFilex.open(file.path,type:'application/vnd.android.package-archive');}catch(e){if(mounted){Navigator.pop(context);ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Gagal mengunduh, coba lagi')));}}}
"""
if 'unduhUpdate' not in s:
    s = s.replace('Future<void> cekUpdate()', fungsi + 'Future<void> cekUpdate()', 1)

# tombol perbarui tidak lagi ke browser
lama2 = "GestureDetector(onTap:()async{final u=Uri.tryParse(link);Navigator.pop(ctx);if(u!=null)await launchUrl(u,mode:LaunchMode.externalApplication);},"
baru2 = "GestureDetector(onTap:()=>unduhUpdate(ctx,link),"
assert lama2 in s, 'tombol perbarui tidak ketemu'
s = s.replace(lama2, baru2, 1)
p.write_text(s)

# pubspec
q = pathlib.Path('pubspec.yaml'); t = q.read_text()
if 'open_filex' not in t:
    t = t.replace('  url_launcher: ^6.3.1\n',
        '  url_launcher: ^6.3.1\n  http: ^1.2.2\n  path_provider: ^2.1.4\n  open_filex: ^4.5.0\n', 1)
    q.write_text(t)

# manifest izin install
m = pathlib.Path('android/app/src/main/AndroidManifest.xml'); u = m.read_text()
if 'REQUEST_INSTALL_PACKAGES' not in u:
    u = u.replace('<manifest xmlns:android="http://schemas.android.com/apk/res/android">',
        '<manifest xmlns:android="http://schemas.android.com/apk/res/android">\n    <uses-permission android:name="android.permission.INTERNET"/>\n    <uses-permission android:name="android.permission.REQUEST_INSTALL_PACKAGES"/>', 1)
    m.write_text(u)
print('download dalam aplikasi terpasang')
