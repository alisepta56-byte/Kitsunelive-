import pathlib
p = pathlib.Path('lib/main.dart')
s = p.read_text()

lama = "if(cashback>0||jackpot>0)cring();if(jackpot>0)tampilJackpot(jackpot);"
baru = "if(cashback>0||jackpot>0)cring();if(jackpot>0)tampilJackpot(jackpot);else if(cashback>=100000)tampilJackpot(cashback);"

if lama in s:
    s = s.replace(lama, baru, 1)
    print('ok animasi cashback 100rb ke atas')
else:
    print('tidak ketemu: baris tampilJackpot')

p.write_text(s)
print('selesai')
