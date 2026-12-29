import pathlib
p = pathlib.Path('lib/main.dart')
s = p.read_text()
if 'banner_diamond_termurah' in s:
    print('Banner diamond sudah terpasang, gambarnya saja yang diganti')
else:
    start = s.find('i==1?Container(')
    if start < 0:
        print('GA KETEMU blok banner cashback')
        raise SystemExit
    i = start + len('i==1?')
    depth = 0
    in_s = in_d = esc = False
    j = i
    while j < len(s):
        c = s[j]
        if esc:
            esc = False
        elif c == '\\':
            esc = True
        elif in_s:
            if c == "'":
                in_s = False
        elif in_d:
            if c == '"':
                in_d = False
        elif c == "'":
            in_s = True
        elif c == '"':
            in_d = True
        elif c == '(':
            depth += 1
        elif c == ')':
            depth -= 1
            if depth == 0:
                break
        j += 1
    old = s[i:j+1]
    if 'CASHBACK LUCKY' not in old:
        print('Blok i==1 bukan cashback, patch dibatalkan')
        raise SystemExit
    new = "Image.asset('assets/images/banner_diamond_termurah.jpg',width:double.infinity,height:118,fit:BoxFit.cover)"
    s = s[:i] + new + s[j+1:]
    print('BERES, banner cashback jadi banner diamond nomor 3')
s = s.replace('SizedBox(height:92,child:PageView.builder',
              'SizedBox(height:118,child:PageView.builder', 1)
s = s.replace("banner_host_star.jpg',width:double.infinity,height:92",
              "banner_host_star.jpg',width:double.infinity,height:118", 1)
p.write_text(s)
