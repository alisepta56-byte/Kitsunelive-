from pathlib import Path

p = Path('lib/main.dart')
s = p.read_text()

start = s.find('\nWidget bannerHostStar()')
if start < 0:
    start = s.find('\nWidget hostStarRewardCard()')
if start < 0:
    raise SystemExit('Marker Host Star tidak ketemu')

# Tutup _MainShellState sebelum blok Host Star
s = s[:start] + '\n}\n' + s[start:]

def class_end(text, start):
    i = text.find('{', start)
    depth = 0
    quote = None
    esc = False
    comment = False
    while i < len(text):
        c = text[i]
        n = text[i+1] if i + 1 < len(text) else ''
        if comment:
            if c == '\n':
                comment = False
        elif quote:
            if esc:
                esc = False
            elif c == '\\':
                esc = True
            elif c == quote:
                quote = None
        elif c == '/' and n == '/':
            comment = True
            i += 1
        elif c in ("'", '"'):
            quote = c
        elif c == '{':
            depth += 1
        elif c == '}':
            depth -= 1
            if depth == 0:
                return i + 1
        i += 1
    raise SystemExit('Akhir class AdminHostStarPage tidak ketemu')

admin = s.find('class AdminHostStarPage')
if admin < 0:
    raise SystemExit('AdminHostStarPage tidak ketemu')

end = class_end(s, admin)
j = end
while j < len(s) and s[j].isspace():
    j += 1

# Hapus kurung tutup lama _MainShellState yang sekarang kelebihan
if j < len(s) and s[j] == '}':
    s = s[:j] + s[j+1:]
else:
    print('Peringatan: kurung tutup lama tidak ketemu, cek manual')

p.write_text(s)
print('OK posisi class Host Star diperbaiki')
