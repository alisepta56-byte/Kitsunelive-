import pathlib
p=pathlib.Path('lib/main.dart'); s=p.read_text()

helper="""
bool peranAdminKu=false;
bool peranHostKu=false;
Widget badgePeran({bool? admin,bool? host}){
  final a=admin??peranAdminKu;
  final h=host??peranHostKu;
  if(!a&&!h)return const SizedBox.shrink();
  return Container(
    margin:const EdgeInsets.only(left:6),
    padding:const EdgeInsets.symmetric(horizontal:9,vertical:2),
    decoration:BoxDecoration(
      gradient:LinearGradient(colors:a
        ?const [Color(0xFF7A0C0C),Color(0xFFE53935),Color(0xFFFFC24B)]
        :const [Color(0xFF2A0A5E),Color(0xFF6A1BFF),Color(0xFF00B8FF)]),
      borderRadius:const BorderRadius.only(
        topLeft:Radius.circular(3),topRight:Radius.circular(10),
        bottomLeft:Radius.circular(10),bottomRight:Radius.circular(3)),
      border:Border.all(color:a?const Color(0xFFFFD76A):const Color(0xFFB388FF),width:1),
      boxShadow:const [BoxShadow(color:Colors.black45,blurRadius:4)],
    ),
    child:Text(a?'SUPER ADMIN':'HOST',
      style:const TextStyle(color:Colors.white,fontSize:10,
        fontWeight:FontWeight.w900,fontStyle:FontStyle.italic,letterSpacing:0.5)),
  );
}

"""
if 'badgePeran' not in s:
    i=s.find('Widget levelPage()')
    if i<0: raise SystemExit('levelPage tidak ketemu')
    s=s[:i]+helper+s[i:]
    print('ok badge HOST dan SUPER ADMIN')

lama="sayaAdmin = id == 6666 || (admin is List && admin.isNotEmpty);"
if lama in s and 'peranAdminKu=sayaAdmin' not in s:
    s=s.replace(lama,lama+"\n          peranAdminKu=sayaAdmin;",1)
    print('ok tanda super admin')
else:
    print('tanda admin tidak ketemu / sudah ada')

lama="sayaHost = sayaAdmin || statusHostKu == 'disetujui';"
if lama in s and 'peranHostKu=' not in s.split('peranHostKu=false;')[-1]:
    s=s.replace(lama,lama+"\n            peranHostKu=statusHostKu=='disetujui';",1)
    print('ok tanda host terverifikasi')
else:
    print('tanda host tidak ketemu / sudah ada')

# nama di profil
lama="Text(namaProfil.value,style:const TextStyle(color:Colors.white,fontSize:18,fontWeight:FontWeight.w900))"
baru=("Row(mainAxisSize:MainAxisSize.min,children:[Flexible(child:Text(namaProfil.value,"
      "maxLines:1,overflow:TextOverflow.ellipsis,"
      "style:const TextStyle(color:Colors.white,fontSize:18,fontWeight:FontWeight.w900))),badgePeran()])")
if lama in s:
    s=s.replace(lama,baru,1); print('ok badge di profil')
else:
    print('nama profil tidak ketemu')

# nama host di dalam room
lama="Text((widget.host.namaTampil??widget.host.name).toUpperCase(),maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:17,shadows:[Shadow(color:Colors.black,blurRadius:6)]))"
baru=("Row(mainAxisSize:MainAxisSize.min,children:[Flexible(child:Text((widget.host.namaTampil??widget.host.name).toUpperCase(),"
      "maxLines:1,overflow:TextOverflow.ellipsis,"
      "style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:17,shadows:[Shadow(color:Colors.black,blurRadius:6)]))),"
      "badgePeran(admin:widget.host.ownerId==6666,host:true)])")
if lama in s:
    s=s.replace(lama,baru,1); print('ok badge di room live')
else:
    print('nama host di room tidak ketemu')

# tanda di chat room
lama="'nama':'[Lv.$levelKu] ${namaProfil.value}'"
baru="'nama':'[Lv.$levelKu]${peranAdminKu?' [SUPER ADMIN]':peranHostKu?' [HOST]':''} ${namaProfil.value}'"
if lama in s:
    s=s.replace(lama,baru,1); print('ok tanda di chat room')
else:
    print('nama chat tidak ketemu')

p.write_text(s)
print('selesai')
