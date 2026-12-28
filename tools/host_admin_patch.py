import pathlib,sys
p=pathlib.Path('lib/main.dart');s=p.read_text()
if 'waktuStatusLevelHost' in s:
    print('Sudah pernah dipatch');sys.exit()
def ganti(s,a,b,label):
    c=s.count(a)
    if c!=1:
        print('GAGAL',label,'ketemu',c);sys.exit(1)
    return s.replace(a,b)
s=ganti(s,"peranHostKu=statusHostKu=='disetujui';",
"peranHostKu=statusHostKu=='disetujui'||userIdKu==6666;",
'admin jadi host')
s=ganti(s,"if(peranHostKu)FutureBuilder<int>(future:ambilLevelHost(userIdKu)",
"if(peranHostKu||userIdKu==6666)FutureBuilder<int>(future:ambilLevelHost(userIdKu)",
'badge host profil admin')
s=ganti(s,"if(sayaHost)profilItem(context,Icons.mic,'Pusat Host','Lihat Statistik'),if(!sayaHost)profilItem(context,Icons.verified_user,'Verifikasi'",
"if(sayaHost||userIdKu==6666)profilItem(context,Icons.mic,'Pusat Host','Lihat Statistik'),if(!sayaHost&&userIdKu!=6666)profilItem(context,Icons.verified_user,'Verifikasi'",
'menu pusat host admin')
s=ganti(s,"Future<Map?> ambilStatusLevelHost(int? id)async{if(id==null)return null;if(cacheStatusLevelHost.containsKey(id))return cacheStatusLevelHost[id];try{final r=await supa('POST','rpc/status_level_host',{'p_id':id});if(r is Map){cacheStatusLevelHost[id]=r;return r;}}catch(_){}return null;}",
"final Map<int,int> waktuStatusLevelHost={};Future<Map?> ambilStatusLevelHost(int? id)async{if(id==null)return null;final sekarang=DateTime.now().millisecondsSinceEpoch;if(cacheStatusLevelHost.containsKey(id)&&sekarang-(waktuStatusLevelHost[id]??0)<5000)return cacheStatusLevelHost[id];waktuStatusLevelHost[id]=sekarang;try{final r=await supa('POST','rpc/status_level_host',{'p_id':id});if(r is Map){cacheStatusLevelHost[id]=r;return r;}}catch(_){}return cacheStatusLevelHost[id];}",
'persen level host refresh')
s=ganti(s,"FutureBuilder<Map?>(future:ambilStatusLevelHost(widget.host.ownerId),builder:",
"FutureBuilder<Map?>(future:ambilStatusLevelHost(widget.host.ownerId),initialData:cacheStatusLevelHost[widget.host.ownerId],builder:",
'persen tidak flicker')
p.write_text(s);print('OK host admin persen refresh')
