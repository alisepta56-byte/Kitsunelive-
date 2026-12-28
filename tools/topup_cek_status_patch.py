import pathlib,sys
p=pathlib.Path('lib/main.dart')
s=p.read_text()
if 'cekOrder' in s:
    print('Sudah pernah dipatch');sys.exit()
def ganti(s,a,b,label):
    c=s.count(a)
    if c!=1:
        print('GAGAL',label,'ketemu',c);sys.exit(1)
    return s.replace(a,b)
s=ganti(s,
"int tab=0;int metode=0;int pilih=0;int? nominalOrder;int qrisKeOrder=1;int jmlOrder=0;bool proses=false;",
"int tab=0;int metode=0;int pilih=0;int? nominalOrder;int qrisKeOrder=1;int jmlOrder=0;bool proses=false;Timer? cekOrder;bool orderBerhasil=false;bool orderDitolak=false;",
'variabel')
s=ganti(s,
"setSt((){proses=false;nominalOrder=nominal;qrisKeOrder=qrisKe;jmlOrder=jml;});",
r"""setSt((){proses=false;nominalOrder=nominal;qrisKeOrder=qrisKe;jmlOrder=jml;orderBerhasil=false;orderDitolak=false;});cekOrder?.cancel();cekOrder=Timer.periodic(const Duration(seconds:3),(_)async{if(!context.mounted){cekOrder?.cancel();return;}final r=await supa('GET','topup_order?user_id=eq.$idTujuan&nominal=eq.$nominal&select=status&order=created_at.desc&limit=1');if(r is List&&r.isNotEmpty){final st='${r.first['status']}';if(st!='menunggu'){cekOrder?.cancel();await refreshSaldo();if(context.mounted)setSt((){nominalOrder=null;orderBerhasil=st=='disetujui'||st=='sukses'||st=='berhasil';orderDitolak=!orderBerhasil;});}}});""",
'cek status')
s=ganti(s,
"if(nominalOrder!=null)const SizedBox(height:16),",
r"""if(orderBerhasil)const SizedBox(height:16),if(orderBerhasil)Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:const Color(0xFFDCFCE7),borderRadius:BorderRadius.circular(16)),child:Text('Top up berhasil. ${fmt(jmlOrder)} Diamond sudah masuk ke ID ${idCtrl.text.trim()}.',textAlign:TextAlign.center,style:const TextStyle(color:Color(0xFF166534),fontSize:16,fontWeight:FontWeight.bold))),if(orderDitolak)const SizedBox(height:16),if(orderDitolak)Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:const Color(0xFFFEE2E2),borderRadius:BorderRadius.circular(16)),child:const Text('Top up ditolak admin. Hubungi admin kalau kamu sudah bayar.',textAlign:TextAlign.center,style:TextStyle(color:Color(0xFF991B1B),fontSize:16,fontWeight:FontWeight.bold))),if(nominalOrder!=null)const SizedBox(height:16),""",
'tampilan hasil')
p.write_text(s)
print('OK cek status topup')
