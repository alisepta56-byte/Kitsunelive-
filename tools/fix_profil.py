import pathlib,re
p=pathlib.Path('lib/ikon_hidup.dart');s=p.read_text()
s=s.replace("final String asset;final double ukuran;","final String asset;final double ukuran;final IconData cadangan;")
s=s.replace("const IkonGambar(this.asset,{super.key,this.ukuran=28});","const IkonGambar(this.asset,{super.key,this.ukuran=28,this.cadangan=Icons.star});")
s=s.replace("child:Image.asset(widget.asset,width:widget.ukuran,height:widget.ukuran,fit:BoxFit.contain))));",
"child:SizedBox(width:widget.ukuran,height:widget.ukuran,child:Image.asset(widget.asset,width:widget.ukuran,height:widget.ukuran,fit:BoxFit.contain,errorBuilder:(_,__,___)=>Icon(widget.cadangan,color:const Color(0xFFFF5CA8),size:widget.ukuran*0.8))))));")
p.write_text(s)
p=pathlib.Path('lib/main.dart');s=p.read_text()
s=s.replace("child:IkonGambar(ikonProfil(l),ukuran:40)","child:Center(child:IkonGambar(ikonProfil(l),ukuran:40,cadangan:i))")
old=re.search(r"Widget profilItem\(BuildContext context,IconData i,String l,String r\)=>ListTile\(.*?\);\n",s,re.S)
baru="""Widget profilItem(BuildContext context,IconData i,String l,String r)=>InkWell(onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>l=='Edit Profil'?EditProfilPage():l=='Level'?levelPage():l=='Verifikasi'?DaftarHostPage():halamanFitur(l))),child:SizedBox(height:58,child:Padding(padding:const EdgeInsets.symmetric(horizontal:16),child:Row(children:[SizedBox(width:34,child:Center(child:IkonGambar(ikonProfil(l),ukuran:30,cadangan:i))),const SizedBox(width:12),Expanded(child:Text(l,style:const TextStyle(color:Colors.white,fontSize:15),maxLines:1,overflow:TextOverflow.ellipsis)),if(r.isNotEmpty)Text(r,style:const TextStyle(color:Colors.white54,fontSize:12)),const Icon(Icons.chevron_right,color:Colors.white38)]))));
"""
s=s[:old.start()]+baru+s[old.end():] if old else s
p.write_text(s);print('profil diperbaiki',bool(old))
