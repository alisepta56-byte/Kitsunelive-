import pathlib
p=pathlib.Path('lib/tentang_kitsune.dart');s=p.read_text()
a="Widget tentangKitsune(int versi)=>_rangka('Tentang KITSUNE',Builder(builder:(context)=>ListView(children:["
assert s.count(a)==1
s=s.replace(a,"Widget tentangKitsune(int versi,{bool rangka=true}){final isi=Builder(builder:(context)=>ListView(children:[")
b="    child:Text(d[1],style:const TextStyle(fontSize:15,height:1.55,color:_gelap)))))),\n])));"
assert s.count(b)==1
s=s.replace(b,"    child:Text(d[1],style:const TextStyle(fontSize:15,height:1.55,color:_gelap)))))),\n]));\n return rangka?_rangka('Tentang KITSUNE',isi):isi;\n}")
p.write_text(s)
q=pathlib.Path('lib/main.dart');t=q.read_text()
assert t.count("tentangKitsune(versiApp)")==1
q.write_text(t.replace("tentangKitsune(versiApp)","tentangKitsune(versiApp,rangka:false)"))
print('RAPII OK')
