import pathlib
p=pathlib.Path('lib/main.dart');s=p.read_text()
s=s.replace("""      'diamond': 0,
      'is_bot': false,""",
"""      'diamond': 0,
      'level': 1,
      'exp': 0,
      'poin': 0,
      'kacang': 0,
      'kacang_hari_ini': 0,
      'bonus_diamond': 0,
      'is_bot': false,""",1)
p.write_text(s);print('akun baru beres')
