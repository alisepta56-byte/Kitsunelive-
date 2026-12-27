import pathlib
p=pathlib.Path('lib/main.dart'); s=p.read_text()
ganti=[
 ("int jackpotSuper=0;Timer? jackpotTimer;void tampilJackpot(int nilai){if(nilai<=0)return;jackpotTimer?.cancel();setState(()=>jackpotSuper=nilai);",
  "int jackpotSuper=0;String jackpotNama='';String jackpotFoto='';Timer? jackpotTimer;void tampilJackpot(int nilai,[String? nama,String? foto]){if(nilai<=0)return;jackpotTimer?.cancel();setState((){jackpotSuper=nilai;jackpotNama=(nama==null||nama.isEmpty)?namaProfil.value:nama;jackpotFoto=foto??fotoProfil.value;});"),
 ("JackpotHidup(key:ValueKey(jackpotSuper),jumlah:jackpotSuper)",
  "JackpotHidup(key:ValueKey(jackpotSuper),jumlah:jackpotSuper,nama:jackpotNama,foto:jackpotFoto)"),
]
for a,b in ganti:
    print(a[:45],s.count(a)); s=s.replace(a,b,1)
p.write_text(s)
