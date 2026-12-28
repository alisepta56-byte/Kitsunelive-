import pathlib, re
p = pathlib.Path('lib/main.dart'); s = p.read_text()
assert 'levelDariExpKu' not in s, 'sudah dipatch'

# 1. rumus level global, sama persis tabel 300
s = s.replace('int expKu=0;', '''int expKu=0;
int totalExpLevelKu(int lv){if(lv<=1)return 0;if(lv<=10)return (122*pow(lv,2.69)).round();return (59753*pow(lv/10,2.85)).round();}
int levelDariExpKu(int e){int lv=1;while(lv<300&&e>=totalExpLevelKu(lv+1))lv++;return lv;}
double progresExpKu(){final a=totalExpLevelKu(levelKu);final b=totalExpLevelKu(levelKu+1);if(b<=a)return 1;return ((expKu-a)/(b-a)).clamp(0.0,1.0);}
final Map<int,int> cacheLevelHost={};
Future<int> ambilLevelHost(int? id)async{if(id==null)return 1;if(cacheLevelHost.containsKey(id))return cacheLevelHost[id]!;
  try{final r=await supa('GET','saldo?id=eq.$id&select=level,exp');
    if(r is List&&r.isNotEmpty){final e=int.tryParse('${r[0]['exp']}')??0;final lv=levelDariExpKu(e);cacheLevelHost[id]=lv;return lv;}}catch(_){}
  return 1;}''', 1)

# 2. profil: level dihitung dari EXP, bukan kolom level yang bisa basi
s = re.sub(r'levelKu = lv;\s*expKu = ex;', 'expKu = ex; levelKu = levelDariExpKu(expKu);', s, count=1)

# 3. tambahExp: EXP total, level dari rumus yang sama, server yang pegang angka akhir
s, n = re.subn(r'void tambahExp\(int n\)\{.*?int\? get hostIdUntukGift',
  """void tambahExp(int n){expKu+=n;levelKu=levelDariExpKu(expKu);levelUser=levelKu;expUser=expKu;
    if(mounted)setState((){});panelSet?.call((){});
    supa('POST','rpc/tambah_exp',{'p_id':userIdKu,'p_tambah':n}).then((r){
      if(r is List&&r.isNotEmpty){expKu=(r[0]['exp'] as num).toInt();levelKu=(r[0]['level'] as num).toInt();
        levelUser=levelKu;expUser=expKu;cacheLevelHost[userIdKu]=levelKu;
        if(mounted)setState((){});panelSet?.call((){});}});}
  int? get hostIdUntukGift""", s, count=1, flags=re.S)
assert n == 1, 'tambahExp tidak ketemu'

# 4. bar EXP panel gift dan expBar pakai progres rumus asli
s = s.replace('value:((expKu%1000)/1000).clamp(0.0,1.0)', 'value:progresExpKu()')
s = s.replace('value:expUser/(levelUser*100)', 'value:progresExpKu()')

# 5. badge host pakai level host sendiri dari server
lama = "child:Text('Lv.$levelKu',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:12))"
baru = """child:FutureBuilder<int>(future:ambilLevelHost(widget.host.ownerId),initialData:cacheLevelHost[widget.host.ownerId]??1,builder:(_,sn)=>Text('Lv.${sn.data??1}',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:12)))"""
assert lama in s, 'badge host tidak ketemu'
s = s.replace(lama, baru, 1)

p.write_text(s)
print('level sync oke')
