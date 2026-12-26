import pathlib,re
p=pathlib.Path('lib/main.dart');s=p.read_text()
s2=re.sub(r"TweenAnimationBuilder<int>\(tween:IntTween\(begin:0,end:luckyWin\).*?Text\('Mendapat \$v',maxLines:1,softWrap:false,style:const TextStyle\(color:Color\(0xFFFFD76A\),fontSize:12,fontWeight:FontWeight\.bold\)\)\)",
"Text('Mendapat $luckyWin berlian',maxLines:1,softWrap:false,style:const TextStyle(color:Color(0xFFFFD76A),fontSize:12,fontWeight:FontWeight.bold))",s,count=1)
assert s2!=s,'TIDAK KETEMU'
p.write_text(s2);print('SELESAI')
