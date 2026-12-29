from pathlib import Path
import re

p = Path('lib/main.dart')
s = p.read_text()

s2, n = re.subn(r'\);\s*\n\}\s*\n(Widget hostStarRewardCard)', r');\n\n\1', s, count=1)
if n == 0:
    raise SystemExit('Kurung nyasar tidak ketemu')
s = s2

lama = "onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>pusatRewardPage())),style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFFFF2E7E),foregroundColor:Colors.white),child:const Text('Buka Pusat Reward')"
baru = "onPressed:(){final m=ScaffoldMessenger.of(context);Navigator.pop(context);m.showSnackBar(const SnackBar(content:Text('Tugas Host Star ada di menu Hadiah')));},style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFFFF2E7E),foregroundColor:Colors.white),child:const Text('Buka Pusat Reward')"
if lama not in s:
    raise SystemExit('Tombol Pusat Reward tidak ketemu')
s = s.replace(lama, baru, 1)

p.write_text(s)
print('OK kurung nyasar dibuang, tombol Pusat Reward diperbaiki')
