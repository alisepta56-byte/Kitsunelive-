import pathlib
p=pathlib.Path('lib/main.dart');s=p.read_text()
def rep(a,b):
    global s;assert s.count(a)==1,(a[:60],s.count(a));s=s.replace(a,b)
rep("['Siaran langsung selama 120 menit','(0/120)','','+500 diamond']",
"['Siaran langsung selama 120 menit','(0/120)','Live 120 menit dan pendapatan gift hari ini minimal 25.000 poin.','+30.000 poin']")
rep("case 'live120':return '($menit/120)';",
"case 'live120':return '($menit/120) gift $gift/25.000';")
p.write_text(s);print('TUGAS120 OK')
