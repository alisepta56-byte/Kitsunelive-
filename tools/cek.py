s=open('lib/main.dart').read();o=[];i=0;n=len(s)
while i<n:
 c=s[i]
 if s.startswith('//',i):
  j=s.find('\n',i);i=n if j<0 else j;continue
 if c in '\'"':
  q=c;i+=1
  while i<n and s[i]!=q and s[i]!='\n':
   i+=2 if s[i]=='\\' else 1
  i+=1;o.append('""');continue
 o.append(c);i+=1
d=0
for idx,l in enumerate(''.join(o).splitlines(),1):
 b=d;d+=l.count('{')-l.count('}')
 if 'class ' in l or 'Widget build' in l:print(idx,b,'->',d,l.strip()[:55])
print('akhir',d)
