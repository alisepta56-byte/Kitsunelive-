import pathlib

def ambil(s, awal):
    i = s.index(awal)
    j = i + len(awal)
    # lewati spasi setelah tanda tangan fungsi
    while s[j] in ' \t\r\n':
        j += 1
    if s[j] == '{':
        # fungsi blok: cari kurung kurawal penutup pasangannya
        depth = 0
        kutip = None
        esc = False
        k = j
        while k < len(s):
            c = s[k]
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
                elif c == '{':
                    depth += 1
                elif c == '}':
                    depth -= 1
                    if depth == 0:
                        return i, k + 1
            k += 1
    else:
        # fungsi panah: sampai titik koma di kedalaman nol
        depth = 0
        kutip = None
        esc = False
        k = j
        while k < len(s):
            c = s[k]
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
                elif c in ')]}':
                    depth -= 1
                elif c == ';' and depth == 0:
                    return i, k + 1
            k += 1
    raise SystemExit('batas fungsi tidak ketemu')

lama = pathlib.Path('tools/main_lama.dart').read_text()
p = pathlib.Path('lib/main.dart')
baru = p.read_text()
a1, a2 = ambil(lama, 'Widget profilePage(BuildContext context)')
b1, b2 = ambil(baru, 'Widget profilePage(BuildContext context)')
print('profil lama', a2 - a1, 'karakter, profil sekarang', b2 - b1, 'karakter')
if b2 - b1 < 1000:
    raise SystemExit('profil sekarang kepotong, batal')
baru = baru[:b1] + lama[a1:a2] + baru[b2:]
p.write_text(baru)
print('profil lama terpasang')
