import pathlib
p=pathlib.Path('lib/admin_dashboard.dart'); s=p.read_text()
baru=pathlib.Path.home().joinpath('storage/downloads/admin_jackpot_page.txt').read_text()
a=s.index('class AdminJackpotPage')
b=s.index('class AdminPenarikanPage')
s=s[:a]+baru+s[b:]
p.write_text(s)
print('halaman jackpot diganti')
