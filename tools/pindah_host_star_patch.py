from pathlib import Path

p = Path('lib/main.dart')
s = p.read_text()

def class_end(text, start):
    i = text.find('{', start)
    depth = 0
    stack = [('code', None, False)]
    interp = []
    while i < len(text):
        kind, quote, raw = stack[-1]
        c = text[i]
        n = text[i+1] if i + 1 < len(text) else ''
        if kind == 'string':
            if not raw and c == '\\':
                i += 2
                continue
            if not raw and c == '$' and n == '{':
                interp.append(depth)
                depth += 1
                stack.append(('code', None, False))
                i += 2
                continue
            if c == quote:
                stack.pop()
            i += 1
            continue
        if c == '/' and n == '/':
            j = text.find('\n', i)
            i = len(text) if j < 0 else j
            continue
        if c == '/' and n == '*':
            j = text.find('*/', i + 2)
            i = len(text) if j < 0 else j + 2
            continue
        if c == 'r' and n in ("'", '"'):
            stack.append(('string', n, True))
            i += 2
            continue
        if c in ("'", '"'):
            stack.append(('string', c, False))
            i += 1
            continue
        if c == '{':
            depth += 1
        elif c == '}':
            depth -= 1
            if interp and depth == interp[-1]:
                interp.pop()
                stack.pop()
            elif depth == 0:
                return i + 1
        i += 1
    raise SystemExit('Akhir class tidak ketemu')

banner = s.find('\nWidget bannerHostStar()')
if banner < 0:
    raise SystemExit('bannerHostStar tidak ketemu')

# Buang kurung tutup kepagian yang disisipkan patch sebelumnya
j = banner - 1
while j >= 0 and s[j].isspace():
    j -= 1
if s[j] != '}':
    raise SystemExit('Kurung sisipan tidak ketemu')
s = s[:j] + s[j+1:]

banner = s.find('\nWidget bannerHostStar()')
admin = s.find('class _AdminHostStarPageState')
if admin < 0:
    raise SystemExit('_AdminHostStarPageState tidak ketemu')
end = class_end(s, admin)

block = s[banner:end].strip('\n')
s = s[:banner] + '\n' + s[end:]

tujuan = s.find('\nclass BannerGeser')
if tujuan < 0:
    raise SystemExit('BannerGeser tidak ketemu')

# Pastikan sebelum BannerGeser adalah kurung tutup _MainShellState
k = tujuan - 1
while k >= 0 and s[k].isspace():
    k -= 1
if s[k] != '}':
    raise SystemExit('Sebelum BannerGeser bukan kurung tutup, batal')

s = s[:tujuan] + '\n\n' + block + '\n' + s[tujuan:]
p.write_text(s)
print('OK blok Host Star dipindah sebelum BannerGeser')
