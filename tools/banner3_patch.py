from pathlib import Path

p = Path('lib/main.dart')
s = p.read_text()

lama1 = "static const daftarBanner=['assets/images/banner_join_host.jpg','assets/kitsune_banner.jpg'];"
baru1 = "static const daftarBanner=['assets/images/banner_join_host.jpg','assets/kitsune_banner.jpg','assets/images/banner_host_star.jpg'];"
if lama1 not in s:
    raise SystemExit('daftarBanner tidak ketemu')
s = s.replace(lama1, baru1, 1)

lama2 = "child:InkWell(onTap:widget.onTap,child:ClipRRect(borderRadius:BorderRadius.circular(14),child:i==1?"
baru2 = "child:InkWell(onTap:i==2?()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const HostStarPage())):widget.onTap,child:ClipRRect(borderRadius:BorderRadius.circular(14),child:i==2?Image.asset('assets/images/banner_host_star.jpg',width:double.infinity,height:92,fit:BoxFit.cover,errorBuilder:(_,__,___)=>Container(width:double.infinity,padding:const EdgeInsets.symmetric(horizontal:14),decoration:const BoxDecoration(gradient:LinearGradient(colors:[Color(0xFF3B0A6D),Color(0xFFFF2E7E),Color(0xFFFFB800)])),child:const Column(mainAxisAlignment:MainAxisAlignment.center,crossAxisAlignment:CrossAxisAlignment.start,children:[Text('INGIN JADI HOST STAR?',style:TextStyle(color:Colors.white,fontSize:20,fontWeight:FontWeight.w900)),Text('Live siang 1 jam + malam 2 jam, dapat Rp25.000 per hari',style:TextStyle(color:Colors.white,fontSize:12,fontWeight:FontWeight.bold)),Text('Klik untuk lihat syarat',style:TextStyle(color:Colors.white70,fontSize:11))]))):i==1?"
if lama2 not in s:
    raise SystemExit('itemBuilder banner tidak ketemu')
s = s.replace(lama2, baru2, 1)

lama3 = ",const SizedBox(height:8),Padding(padding:const EdgeInsets.symmetric(horizontal:8),child:bannerHostStar(context))"
if lama3 not in s:
    raise SystemExit('Banner terpisah di beranda tidak ketemu')
s = s.replace(lama3, '', 1)

p.write_text(s)
print('OK carousel jadi 3 banner, blok terpisah dihapus')
