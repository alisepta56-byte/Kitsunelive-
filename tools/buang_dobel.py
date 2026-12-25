import pathlib
p = pathlib.Path('lib/main.dart'); baris = p.read_text().split('\n')
# baris 2307..2371 dalam hitungan manusia = indeks 2306..2370
blok1 = baris[2141:2206]
blok2 = baris[2306:2371]
print('blok sama persis:', blok1 == blok2)
assert baris[2306].startswith('class SakuraJatuh')
assert baris[2371].startswith('class DaftarHostPage')
del baris[2306:2371]
p.write_text('\n'.join(baris))
print('blok dobel dibuang')
