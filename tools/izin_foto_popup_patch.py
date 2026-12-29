import pathlib
p = pathlib.Path('lib/main.dart')
s = p.read_text()
asli = """Future<bool> izinFoto(BuildContext c)async{var st=await Permission.photos.status;if(!st.isGranted)st=await Permission.photos.request();if(st.isGranted||st.isLimited)return true;if(c.mounted)showDialog(context:c,builder:(d)=>AlertDialog(title:const Text('Izin Foto Ditolak'),content:const Text('Galeri tidak bisa dibuka. Izinkan akses Foto dulu di Pengaturan.'),actions:[TextButton(onPressed:()=>Navigator.pop(d),child:const Text('Batal')),ElevatedButton(onPressed:(){Navigator.pop(d);openAppSettings();},child:const Text('Buka Pengaturan'))]));return false;}"""
if 'izinFoto(BuildContext c)async{return true;}' in s:
    s = s.replace('Future<bool> izinFoto(BuildContext c)async{return true;}', asli)
    print('izinFoto dibalikin ke cek izin beneran')
elif 'Permission.photos.request()' in s:
    print('izinFoto memang masih versi cek izin')
else:
    print('GA KETEMU izinFoto, patch dibatalkan')
    raise SystemExit
s = s.replace('Permission.notification,Permission.photos',
              'Permission.notification')
p.write_text(s)

m = pathlib.Path('android/app/src/main/AndroidManifest.xml')
t = m.read_text()
t = t.replace('android:name=" android.permission.', 'android:name="android.permission.')
izin = [
    '    <uses-permission android:name="android.permission.READ_MEDIA_IMAGES"/>',
    '    <uses-permission android:name="android.permission.READ_MEDIA_VISUAL_USER_SELECTED"/>',
    '    <uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" android:maxSdkVersion="32"/>',
]
baru = [x for x in izin if x.split('"')[1] not in t]
if baru:
    anchor = '<uses-permission android:name="android.permission.INTERNET"/>'
    if anchor not in t:
        print('GA KETEMU baris INTERNET di manifest, patch dibatalkan')
        raise SystemExit
    t = t.replace(anchor, anchor + '\n' + '\n'.join(baru), 1)
m.write_text(t)
print('BERES, popup izin foto aktif. Izin baru di manifest:', len(baru))
print('sisa Permission.photos di main:', s.count('Permission.photos'))
