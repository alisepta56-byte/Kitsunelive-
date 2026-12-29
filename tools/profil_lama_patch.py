import pathlib

def ambil(s, awal):
    i = s.index(awal)
    depth = 0
    kutip = None
    esc = False
    j = i
    mulai_kurung = False
    while j < len(s):
        c = s[j]
        if kutip:
            if esc:
                esc = False
            elif c == '\\':
                esc = True
            elif c == kutip:
                kutip = None
        else:
            if c in ("'", '"'):
                kutip = c
            elif c in '([{':
                depth += 1
                mulai_kurung = True
            elif c in ')]}':
                depth -= 1
                if mulai_kurung and depth == 0 and s[i:i+60].find('{') != -1 and '=>' not in s[i:s.index('{', i)]:
                    return i, j + 1
            elif c == ';' and depth == 0 and mulai_kurung:
                return i, j + 1
        j += 1
    raise SystemExit('batas fungsi tidak ketemu')

lama = pathlib.Path('tools/main_lama.dart').read_text()
p = pathlib.Path('lib/main.dart')
baru = p.read_text()
a1, a2 = ambil(lama, 'Widget profilePage(BuildContext context)')
b1, b2 = ambil(baru, 'Widget profilePage(BuildContext context)')
print('profil lama', a2 - a1, 'karakter, profil sekarang', b2 - b1, 'karakter')
baru = baru[:b1] + lama[a1:a2] + baru[b2:]
p.write_text(baru)
print('profil lama terpasang')
