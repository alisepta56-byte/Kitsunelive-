import pathlib
p=pathlib.Path('lib/main.dart');s=p.read_text()
def ganti(a,b,nama):
    global s
    assert s.count(a)==1,(nama,s.count(a))
    s=s.replace(a,b);print('OK',nama)

ganti("body:ListView(padding:const EdgeInsets.all(16),children:[const VipBanner(),const SizedBox(height:18),",
r"""body:ListView(padding:const EdgeInsets.all(16),children:[const VipBanner(),const SizedBox(height:14),if(v<10)GestureDetector(onTap:()async{final sisa=vipHarga[v]-expKu;final ya=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:Text('Upgrade VIP ${v+1}'),content:Text('Harga ${formatRupiah(sisa)} diamond. Diamond kamu dipotong sekarang.'),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Batal')),TextButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Beli'))]));if(ya!=true||!context.mounted)return;final r=await supa('POST','rpc/beli_vip',{'p_id':userIdKu});if(!context.mounted)return;if(r is Map&&r['ok']==true){expKu=(r['exp'] as num).toInt();levelKu=levelDariExpKu(expKu);ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Berhasil, sekarang VIP ${r['vip']}')));Navigator.pop(context);}else{ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(r is Map?'${r['pesan']??'Gagal beli VIP'}':'Gagal beli VIP, cek koneksi')));}},child:Container(padding:const EdgeInsets.symmetric(vertical:14),decoration:BoxDecoration(borderRadius:BorderRadius.circular(18),gradient:const LinearGradient(colors:[Color(0xFFFFD700),Color(0xFFFF8A00)])),child:Row(mainAxisAlignment:MainAxisAlignment.center,children:[Image.asset('assets/images/ikon_berlian.png',width:26,height:26),const SizedBox(width:8),Text('Upgrade VIP ${v+1} - ${formatRupiah(vipHarga[v]-expKu)}',style:const TextStyle(color:Colors.black,fontSize:17,fontWeight:FontWeight.w900))]))),const SizedBox(height:18),""",
'tombol upgrade vip')

ganti("Text(vipFmt(vipHarga[i-1]),style:TextStyle(fontSize:11,color:i<=v?Colors.black54:Colors.white54)),",
r"""Row(mainAxisSize:MainAxisSize.min,children:[Image.asset('assets/images/ikon_berlian.png',width:14,height:14),const SizedBox(width:3),Text(vipFmt(vipHarga[i-1]),style:TextStyle(fontSize:11,color:i<=v?Colors.black54:Colors.white54))]),""",
'logo diamond harga level')

p.write_text(s);print('SELESAI')
