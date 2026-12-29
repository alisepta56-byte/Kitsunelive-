import pathlib
p=pathlib.Path('lib/main.dart'); s=p.read_text()

# 1. cadangan fingerprint diganti penanda kosong, biar tidak menyamakan semua HP se-model
s=s.replace("perangkatIdKu=info.fingerprint;","perangkatIdKu='tanpa-android-id-'+info.model;")

fungsi=r"""
Future<Map<String,dynamic>> infoPerangkatReward()async{
  String model=''; bool fisik=true; String alasan='';
  try{
    final info=await DeviceInfoPlugin().androidInfo;
    model='${info.brand} ${info.model}';
    fisik=info.isPhysicalDevice;
    final tanda='${info.model} ${info.product} ${info.hardware} ${info.manufacturer}'.toLowerCase();
    if(!fisik||tanda.contains('emulator')||tanda.contains('sdk_gphone')||tanda.contains('generic')){
      alasan='emulator';
    }
  }catch(_){}
  final androidId=await ambilPerangkatId()??'';
  if(androidId.isEmpty||androidId.startsWith('tanpa-android-id')) alasan='identitas perangkat tidak wajar';
  return {'sidik':'$androidId|$model','android_id':androidId,'model':model,
    'curang':alasan.isNotEmpty,'alasan':alasan};
}

String kodeTugasDariJudul(String judul,bool baru){
  final j=judul.toLowerCase();
  if(j.contains('live jam ke-1')) return baru?'baru_live_1':'reguler_live_1';
  if(j.contains('live jam ke-2')) return baru?'baru_live_2':'reguler_live_2';
  if(j.contains('5 tiket')) return baru?'baru_cekin_5':'reguler_cekin_5';
  if(j.contains('10 tiket')) return baru?'baru_cekin_10':'reguler_cekin_10';
  if(j.contains('bonus gift 10.000')) return 'baru_gift_10000';
  if(j.contains('bonus gift 25.000')) return baru?'baru_gift_25000':'reguler_gift_25000';
  if(j.contains('selesaikan pk')) return 'pk_selesai';
  if(j.contains('menangkan pk')) return 'pk_menang';
  if(j.contains('skor pk')) return 'pk_skor_10000';
  return '';
}

Future<void> klaimTugasReward(BuildContext context,String judul,int mode)async{
  final kode=kodeTugasDariJudul(judul,mode==0);
  if(kode.isEmpty){
    showDialog(context:context,builder:(c)=>AlertDialog(title:Text(judul),
      content:const Text('Tugas ini diklaim otomatis oleh sistem setelah syaratnya tercapai.'),
      actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('Tutup'))]));
    return;
  }
  final d=await infoPerangkatReward();
  final r=await supa('POST','rpc/klaim_tugas_reward',{
    'p_akun_id':'$userIdKu','p_sidik_jari':d['sidik'],'p_android_id':d['android_id'],
    'p_model_hp':d['model'],'p_curang':d['curang'],'p_alasan':d['alasan'],'p_kode_tugas':kode});
  if(!context.mounted)return;
  final pesan=(r is Map)?'${r['pesan']??'Klaim gagal'}${r['ok']==true?' (+${r['poin']} Poin)':''}':'Klaim gagal, coba lagi';
  showDialog(context:context,builder:(c)=>AlertDialog(title:Text(judul),content:Text(pesan),
    actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('OK'))]));
}

"""
if 'infoPerangkatReward' not in s:
    i=s.find('Widget panelTugasPolicy()')
    if i<0: raise SystemExit('panelTugasPolicy tidak ketemu')
    s=s[:i]+fungsi+s[i:]
    print('ok fungsi klaim reward terpasang')
else:
    print('fungsi klaim sudah ada')

lama="actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('Tutup'))]));"
baru="actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('Tutup')),ElevatedButton(onPressed:(){Navigator.pop(c);klaimTugasReward(context,judul,mode);},child:const Text('Klaim Sekarang'))]));"
if baru in s:
    print('tombol klaim sudah tersambung')
elif lama in s:
    s=s.replace(lama,baru,1)
    print('ok tombol klaim tersambung ke server')
else:
    print('dialog klaim tidak ketemu persis, cek panel tugas')
p.write_text(s)
