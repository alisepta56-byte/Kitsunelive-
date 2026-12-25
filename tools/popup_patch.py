import pathlib
p = pathlib.Path('lib/main.dart')
s = p.read_text()
awal = s

# 1. Popup paket top-up di dalam room
popup = '''
void popupTopUp(){
  final paket=[[26000,26],[78000,78],[128000,128],[252000,252],[744000,744],[1220000,1220],[2440000,2440],[7200000,7200],[10000000,10000]];
  String fmt(int n){final t='$n';final b=StringBuffer();for(int i=0;i<t.length;i++){if(i>0&&(t.length-i)%3==0)b.write('.');b.write(t[i]);}return b.toString();}
  showDialog(context:context,builder:(_)=>AlertDialog(
    backgroundColor:const Color(0xFF1D1038),
    title:const Text('Diamond Kurang',style:TextStyle(color:Colors.white,fontWeight:FontWeight.bold)),
    content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[
      Container(padding:const EdgeInsets.all(10),decoration:BoxDecoration(color:const Color(0xFF3A1C00),borderRadius:BorderRadius.circular(10),border:Border.all(color:const Color(0xFFFFC24B))),child:const Text('BONUS TOP UP PERTAMA +100%\\nBeli pertama kali, diamond masuk 2x lipat. Klaim lewat WA admin.',textAlign:TextAlign.center,style:TextStyle(color:Color(0xFFFFE9B0),fontWeight:FontWeight.bold))),
      const SizedBox(height:12),
      Text('Saldo kamu ${fmt(diamond)} diamond',style:const TextStyle(color:Colors.white70)),
      const SizedBox(height:10),
      for(final pk in paket)GestureDetector(
        onTap:()=>showDialog(context:context,builder:(_)=>AlertDialog(backgroundColor:const Color(0xFF1D1038),title:Text('${fmt(pk[0])} Berlian',style:const TextStyle(color:Colors.white)),content:Text('Bayar Rp ${pk[1]}K.\\nOrder asli WA: 082379846686\\nSebutkan ID kamu dan bilang top up pertama kalau mau klaim bonus +100%.',style:const TextStyle(color:Colors.white70)),actions:[TextButton(onPressed:()=>Navigator.pop(context),child:const Text('Tutup',style:Text
~PY~
