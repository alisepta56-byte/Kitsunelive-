import pathlib
p=pathlib.Path('lib/main.dart')
s=p.read_text()
dart=r'''
Widget panelTugasPolicy(){
  return StatefulBuilder(builder:(context,setState){
    int mode=0;
    return StatefulBuilder(builder:(context,setS){
      Widget kartu(String judul,String syarat,String hadiah,double progres,String teksProgres){
        return Container(margin:const EdgeInsets.only(bottom:10),padding:const EdgeInsets.all(14),
          decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(14),
            boxShadow:[BoxShadow(color:Colors.black.withOpacity(0.05),blurRadius:8,offset:const Offset(0,2))]),
          child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Row(children:[Expanded(child:Text(judul,style:const TextStyle(fontSize:15,fontWeight:FontWeight.bold,color:Color(0xFF263238)))),
              Container(padding:const EdgeInsets.symmetric(horizontal:10,vertical:4),
                decoration:BoxDecoration(color:const Color(0xFFFCE4EC),borderRadius:BorderRadius.circular(20)),
                child:Text(hadiah,style:const TextStyle(color:Color(0xFFC2185B),fontWeight:FontWeight.bold,fontSize:13)))]),
            const SizedBox(height:4),
            Text(syarat,style:const TextStyle(fontSize:12.5,color:Color(0xFF607D8B))),
            const SizedBox(height:10),
            ClipRRect(borderRadius:BorderRadius.circular(6),
              child:LinearProgressIndicator(value:progres,minHeight:8,backgroundColor:const Color(0xFFFCE4EC),color:const Color(0xFFC2185B))),
            const SizedBox(height:8),
            Row(children:[Expanded(child:Text(teksProgres,style:const TextStyle(fontSize:12,color:Color(0xFF607D8B)))),
              ElevatedButton(onPressed:(){
                showDialog(context:context,builder:(c)=>AlertDialog(
                  title:Text(judul),
                  content:Text('Syarat: $syarat\nHadiah: $hadiah\n\nKlaim sebelum pukul 00.00 WIB. Hadiah yang tidak diklaim hangus dan progres direset.'),
                  actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('Tutup'))]));
              },style:ElevatedButton.styleFrom(backgroundColor:const Color(0xFFC2185B),foregroundColor:Colors.white,
                shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(20))),
                child:const Text('Klaim'))]),
          ]));
      }
      Widget judulBagian(String t,String sub){
        return Padding(padding:const EdgeInsets.only(top:14,bottom:10),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text(t,style:const TextStyle(fontSize:17,fontWeight:FontWeight.bold,color:Color(0xFFC2185B))),
          Text(sub,style:const TextStyle(fontSize:12.5,color:Color(0xFF607D8B)))]));
      }
      final tugasBaru=[
        kartu('Live Jam Ke-1','Live total 1 jam, wajah terlihat jelas','3.000 Poin',0,'0 / 60 menit'),
        kartu('Live Jam Ke-2','Live total 2 jam, wajah terlihat jelas','7.000 Poin',0,'0 / 120 menit'),
        kartu('5 Tiket Check-in','Kumpulkan 5 tiket check-in penonton','4.000 Poin',0,'0 / 5 tiket'),
        kartu('10 Tiket Check-in','Kumpulkan 10 tiket check-in penonton','Total 8.000 Poin',0,'0 / 10 tiket'),
        kartu('Bonus Gift 10.000','Pendapatan Gift hari ini mencapai 10.000 Poin','5.000 Poin',0,'0 / 10.000 Poin'),
        kartu('Bonus Gift 25.000','Pendapatan Gift hari ini mencapai 25.000 Poin','12.000 Poin',0,'0 / 25.000 Poin'),
      ];
      final tugasReguler=[
        kartu('Live Jam Ke-1','Live total 1 jam, syarat Gift hari ini minimal 8.000 Poin','1.000 Poin',0,'0 / 60 menit'),
        kartu('Live Jam Ke-2','Live total 2 jam, syarat Gift hari ini minimal 8.000 Poin','3.000 Poin',0,'0 / 120 menit'),
        kartu('5 Tiket Check-in','Kumpulkan 5 tiket check-in penonton','2.000 Poin',0,'0 / 5 tiket'),
        kartu('10 Tiket Check-in','Kumpulkan 10 tiket check-in penonton','Total 5.000 Poin',0,'0 / 10 tiket'),
        kartu('Bonus Gift 25.000','Pendapatan Gift hari ini mencapai 25.000 Poin','8.000 Poin',0,'0 / 25.000 Poin'),
      ];
      final level=[
        ['S','1.500.000','20.000','3 jam'],['A','750.000','12.000','3 jam'],['B','400.000','8.000','3 jam'],
        ['C','200.000','5.000','3 jam'],['D','100.000','3.000','2 jam'],['E','50.000','2.000','2 jam'],
        ['F','Di bawah 50.000','1.000','2 jam'],
      ];
      return ListView(padding:const EdgeInsets.all(14),children:[
        Container(padding:const EdgeInsets.all(14),decoration:BoxDecoration(
          gradient:const LinearGradient(colors:[Color(0xFFC2185B),Color(0xFFF06292)]),
          borderRadius:BorderRadius.circular(16)),
          child:const Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text('Reward Host',style:TextStyle(color:Colors.white,fontSize:19,fontWeight:FontWeight.bold)),
            SizedBox(height:4),
            Text('Host baru raih hingga 210.000 Poin di minggu pertama. Klaim sebelum pukul 00.00 WIB, lewat hangus.',
              style:TextStyle(color:Colors.white,fontSize:12.5)),
          ])),
        const SizedBox(height:12),
        Row(children:[
          for(int i=0;i<3;i++) Expanded(child:Padding(padding:EdgeInsets.only(right:i<2?8:0),
            child:ElevatedButton(onPressed:()=>setS(()=>mode=i),
              style:ElevatedButton.styleFrom(
                backgroundColor:mode==i?const Color(0xFFC2185B):Colors.white,
                foregroundColor:mode==i?Colors.white:const Color(0xFFC2185B),
                shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(20),
                  side:const BorderSide(color:Color(0xFFC2185B)))),
              child:Text(['Host Baru','Host Reguler','Level'][i],style:const TextStyle(fontSize:12.5))))),
        ]),
        if(mode==0) ...[
          judulBagian('Host Baru, 7 Hari Pertama','Maksimal 30.000 Poin per hari. Cair penuh bila Gift hari ini minimal 25.000 Poin, di bawah itu cair 50%.'),
          ...tugasBaru,
        ],
        if(mode==1) ...[
          judulBagian('Host Reguler','Maksimal 17.000 Poin per hari setelah masa Host Baru selesai.'),
          ...tugasReguler,
        ],
        if(mode==2) ...[
          judulBagian('Level Host','Dari total Gift 7 hari terakhir. Insentif Level menggantikan insentif live per jam, maksimal 35% dari Gift hari ini.'),
          for(final l in level)
            kartu('Level ${l[0]}','Target 7 hari ${l[1]} Poin, maksimal ${l[3]} per hari','${l[2]} Poin/jam',0,'0 / ${l[1]} Poin'),
        ],
        judulBagian('Tugas Party dan PK','Hadiah Party dan PK dihitung per hari dan direset pukul 00.00 WIB.'),
        kartu('Live Party 1 Jam','Live Party minimal 1 jam','Lucky Gift',0,'0 / 60 menit'),
        kartu('Selesaikan PK Acak','100 Poin per PK, maksimal 1.000 Poin per hari','100 Poin',0,'0 / 10 PK'),
        kartu('Menangkan PK Acak','200 Poin per kemenangan, maksimal 600 Poin per hari','200 Poin',0,'0 / 3 kemenangan'),
        kartu('Skor PK 10.000','Capai skor PK 10.000 hari ini','1.000 Poin',0,'0 / 10.000 skor'),
        const SizedBox(height:6),
        const Text('Gift dari akun sendiri, akun satu Agency untuk manipulasi, dan akun satu perangkat tidak dihitung. Wajah wajib terlihat selama Live, durasi yang dihentikan sistem tidak dihitung.',
          style:TextStyle(fontSize:12,color:Color(0xFF607D8B))),
      ]);
    });
  });
}

'''

if 'panelTugasPolicy' in s:
    print('panel sudah ada, tidak diubah')
else:
    i=s.find('Widget pusatRewardPage()')
    if i<0:
        raise SystemExit('pusatRewardPage tidak ketemu')
    # cari akhir fungsi dengan hitung kurung kurawal
    j=s.find('{',i); depth=0; k=j
    while k<len(s):
        if s[k]=='{': depth+=1
        elif s[k]=='}':
            depth-=1
            if depth==0: break
        k+=1
    lama=s[i:k+1]
    pathlib.Path('tools/pusat_reward_lama_backup.txt').write_text(lama)
    baru="Widget pusatRewardPage(){return panelTugasPolicy();}"
    s=s[:i]+dart+baru+s[k+1:]
    p.write_text(s)
    print('ok panel tugas reward host terpasang, fungsi lama dibackup ke tools/pusat_reward_lama_backup.txt')
