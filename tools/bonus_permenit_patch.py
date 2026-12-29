import pathlib
p=pathlib.Path('lib/main.dart'); s=p.read_text()
if 'klaim_bonus_permenit' in s:
    print('bonus per menit sudah terpasang')
else:
    metode="""
Timer? timerBonusMenit;
void mulaiBonusPermenit(){
  if(!widget.isHost)return;
  timerBonusMenit?.cancel();
  timerBonusMenit=Timer.periodic(const Duration(seconds:60),(_)async{
    await supa('POST','rpc/klaim_bonus_permenit',{'p_host':userIdKu});
  });
}

"""
    i=s.find('Future<void> initLiveKit()')
    if i<0: raise SystemExit('initLiveKit tidak ketemu')
    s=s[:i]+metode+s[i:]
    print('ok metode bonus per menit')

    lama='muatCekin();mulaiPantauanPK();'
    if lama in s:
        s=s.replace(lama,'muatCekin();mulaiPantauanPK();mulaiBonusPermenit();',1)
        print('ok bonus mulai saat masuk room')
    else:
        print('titik initState tidak ketemu')

    lama='timerMasuk?.cancel();'
    if lama in s:
        s=s.replace(lama,'timerMasuk?.cancel();timerBonusMenit?.cancel();',1)
        print('ok bonus berhenti saat keluar room')
    p.write_text(s)
