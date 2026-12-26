import pathlib
p=pathlib.Path('lib/main.dart');s=p.read_text()
def rep(a,b):
    global s;assert s.count(a)==1,(a[:60],s.count(a));s=s.replace(a,b)
rep("final bodyHost={'nama':'Host$userId'",
"""final jeda=await supa('POST','rpc/cek_jeda_live',{});
if(jeda is Map&&((jeda['sisa_menit'] as num?)??0)>0){
 if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Room kamu dimatikan sistem karena wajah tidak kelihatan / room gelap. Bisa live lagi ${jeda['sisa_menit']} menit lagi.')));
 return;
}
final bodyHost={'nama':'Host$userId'""")
p.write_text(s);print('BAGIAN 4 OK')
