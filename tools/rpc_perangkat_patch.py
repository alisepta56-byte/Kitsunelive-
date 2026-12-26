import pathlib
p=pathlib.Path('lib/main.dart');s=p.read_text()
def ganti(a,b):
    global s
    assert a in s,'TIDAK KETEMU: '+a[:60]
    s=s.replace(a,b,1);print('OK',a[:50])
ganti(r"await supa('PATCH','saldo?id=eq.$id',{'perangkat_id':pid});",
r"await supa('POST','rpc/catat_perangkat',{'p_perangkat':pid});")
ganti(r"final cek=await supa('GET','saldo?id=eq.$idTujuan&select=id');if(cek is! List||cek.isEmpty)",
r"final cek=await supa('POST','rpc/cek_id_ada',{'p_id':idTujuan});if(cek!=true)")
p.write_text(s);print('SELESAI')
