import pathlib,sys,re
p=pathlib.Path('lib/main.dart');s=p.read_text()
if 'tugasMuat' in s:
    print('Sudah pernah dipatch');sys.exit()
def ganti(s,a,b,label):
    c=s.count(a)
    if c!=1:
        print('GAGAL',label,'ketemu',c);sys.exit(1)
    return s.replace(a,b)
s=ganti(s,"Widget panelTugasPolicy(){",
"Widget panelTugasPolicy(){bool tugasMuat=false;",
'flag muat reward')
pola=r"return StatefulBuilder\(builder:\(context,setS\)\{\s*Widget kartu"
if len(re.findall(pola,s))!=1:
    print('GAGAL muat status tugas ketemu',len(re.findall(pola,s)));sys.exit(1)
muat="return StatefulBuilder(builder:(context,setS){if(!tugasMuat){tugasMuat=true;supa('POST','rpc/status_tugas',{}).then((r){if(r is Map&&context.mounted)setS((){_phMenit=(r['menit'] as num?)?.toInt()??0;_phGift=(r['gift'] as num?)?.toInt()??0;_phCekin=(r['cekin'] as num?)?.toInt()??0;});});}Widget kartu"
s=re.sub(pola,lambda m:muat,s,count=1)
pasangan=[
("kartu('Live Jam Ke-1','Live total 1 jam, wajah terlihat jelas','3.000 Poin',0,'0 / 60 menit')",
"kartu('Live Jam Ke-1','Live total 1 jam, wajah terlihat jelas','3.000 Poin',(_phMenit/60).clamp(0,1),'$_phMenit / 60 menit')"),
("kartu('Live Jam Ke-2','Live total 2 jam, wajah terlihat jelas','7.000 Poin',0,'0 / 120 menit')",
"kartu('Live Jam Ke-2','Live total 2 jam, wajah terlihat jelas','7.000 Poin',(_phMenit/120).clamp(0,1),'$_phMenit / 120 menit')"),
("kartu('5 Tiket Check-in','Kumpulkan 5 tiket check-in penonton','4.000 Poin',0,'0 / 5 tiket')",
"kartu('5 Tiket Check-in','Kumpulkan 5 tiket check-in penonton','4.000 Poin',(_phCekin/5).clamp(0,1),'$_phCekin / 5 tiket')"),
("kartu('10 Tiket Check-in','Kumpulkan 10 tiket check-in penonton','Total 8.000 Poin',0,'0 / 10 tiket')",
"kartu('10 Tiket Check-in','Kumpulkan 10 tiket check-in penonton','Total 8.000 Poin',(_phCekin/10).clamp(0,1),'$_phCekin / 10 tiket')"),
("kartu('Bonus Gift 10.000','Pendapatan Gift hari ini mencapai 10.000 Poin','5.000 Poin',0,'0 / 10.000 Poin')",
"kartu('Bonus Gift 10.000','Pendapatan Gift hari ini mencapai 10.000 Poin','5.000 Poin',(_phGift/10000).clamp(0,1),'${formatRupiah(_phGift)} / 10.000 Poin')"),
("kartu('Bonus Gift 25.000','Pendapatan Gift hari ini mencapai 25.000 Poin','12.000 Poin',0,'0 / 25.000 Poin')",
"kartu('Bonus Gift 25.000','Pendapatan Gift hari ini mencapai 25.000 Poin','12.000 Poin',(_phGift/25000).clamp(0,1),'${formatRupiah(_phGift)} / 25.000 Poin')"),
("kartu('Live Jam Ke-1','Live total 1 jam, syarat Gift hari ini minimal 8.000 Poin','1.000 Poin',0,'0 / 60 menit')",
"kartu('Live Jam Ke-1','Live total 1 jam, syarat Gift hari ini minimal 8.000 Poin','1.000 Poin',(_phMenit/60).clamp(0,1),'$_phMenit / 60 menit')"),
("kartu('Live Jam Ke-2','Live total 2 jam, syarat Gift hari ini minimal 8.000 Poin','3.000 Poin',0,'0 / 120 menit')",
"kartu('Live Jam Ke-2','Live total 2 jam, syarat Gift hari ini minimal 8.000 Poin','3.000 Poin',(_phMenit/120).clamp(0,1),'$_phMenit / 120 menit')"),
("kartu('5 Tiket Check-in','Kumpulkan 5 tiket check-in penonton','2.000 Poin',0,'0 / 5 tiket')",
"kartu('5 Tiket Check-in','Kumpulkan 5 tiket check-in penonton','2.000 Poin',(_phCekin/5).clamp(0,1),'$_phCekin / 5 tiket')"),
("kartu('10 Tiket Check-in','Kumpulkan 10 tiket check-in penonton','Total 5.000 Poin',0,'0 / 10 tiket')",
"kartu('10 Tiket Check-in','Kumpulkan 10 tiket check-in penonton','Total 5.000 Poin',(_phCekin/10).clamp(0,1),'$_phCekin / 10 tiket')"),
("kartu('Bonus Gift 25.000','Pendapatan Gift hari ini mencapai 25.000 Poin','8.000 Poin',0,'0 / 25.000 Poin')",
"kartu('Bonus Gift 25.000','Pendapatan Gift hari ini mencapai 25.000 Poin','8.000 Poin',(_phGift/25000).clamp(0,1),'${formatRupiah(_phGift)} / 25.000 Poin')"),
]
for a,b in pasangan:
    s=ganti(s,a,b,a[:40])
p.write_text(s);print('OK reward sinkron status tugas')
