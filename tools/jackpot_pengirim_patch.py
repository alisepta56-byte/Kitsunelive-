import pathlib
p=pathlib.Path('lib/main.dart'); s=p.read_text()
lama="if(jackpot>0)tampilJackpot(jackpot);"
baru="if(jackpot>0)tampilJackpot(jackpot,pengirim,data['sender_photo']?.toString()??'');"
print('pengirim disambung:',s.count(lama))
s=s.replace(lama,baru,1); p.write_text(s)
