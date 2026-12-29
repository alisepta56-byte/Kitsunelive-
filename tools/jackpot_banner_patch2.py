import pathlib
p = pathlib.Path('lib/main.dart')
s = p.read_text()

lama = "if(cashback>0||jackpot>0)cring();if(jackpot>0)tampilJackpot(jackpot);else if(cashback>0)tampilJackpot(cashback);"
baru = "if(cashback>0||jackpot>0)cring();if(jackpot>0)tampilJackpot(jackpot);"

if lama in s:
    s = s.replace(lama, baru, 1)
    print('ok banner jackpot cuma buat jackpot server')
else:
    print('tidak ketemu: baris tampilJackpot')

p.write_text(s)
print('selesai')
