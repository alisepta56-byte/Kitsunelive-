import pathlib
p=pathlib.Path('lib/main.dart');s=p.read_text()
lama="if(resLive is String){liveId=resLive;liveIdAktif=liveId;}"
baru="""if(resLive is String){liveId=resLive;liveIdAktif=liveId;}else{final err=(await SharedPreferences.getInstance()).getString('kitsune_supabase_error');if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(duration:const Duration(seconds:12),content:Text('Gagal mulai live: ${err??resLive}')));return;}"""
assert lama in s
s=s.replace(lama,baru,1)
p.write_text(s);print('error mulai live dimunculkan')
