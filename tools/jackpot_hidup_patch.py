import pathlib, re
p = pathlib.Path('lib/main.dart'); s = p.read_text()
if "import 'jackpot_hidup.dart';" not in s:
    s = s.replace("import 'package:flutter/material.dart';",
                  "import 'package:flutter/material.dart';\nimport 'jackpot_hidup.dart';", 1)
baru = "if(jackpotSuper>0)Positioned.fill(child:JackpotHidup(key:ValueKey(jackpotSuper),jumlah:jackpotSuper))"
s2, n = re.subn(r"if\(jackpotSuper>0\)Positioned\.fill\(.*?\)\),(?=if\(giftAnim!=null)", baru + ",", s, count=1, flags=re.S)
print('jackpot diganti:', n)
p.write_text(s2)
