import pathlib
p=pathlib.Path('lib/main.dart');s=p.read_text()
i=s.index("'Saldo Diamond'")
j=s.index("const SizedBox(height:10),",i)+len("const SizedBox(height:10),")
win="""
    if(luckyBanner!=null)Padding(padding:const EdgeInsets.only(bottom:10),child:Container(width:double.infinity,padding:const EdgeInsets.symmetric(horizontal:12,vertical:9),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFFFF4D8D),Color(0xFFFF9F1C)]),borderRadius:BorderRadius.circular(14)),child:Text(luckyBanner!,textAlign:TextAlign.center,style:const TextStyle(color:Colors.white,fontSize:14,fontWeight:FontWeight.w900)))),"""
if 'WIN di panel' not in s:
    s=s[:j]+win+" // WIN di panel"+s[j:]
p.write_text(s);print('win masuk panel')
