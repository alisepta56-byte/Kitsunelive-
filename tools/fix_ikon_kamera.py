import pathlib
p=pathlib.Path('lib/ikon_hidup.dart');s=p.read_text()
s=s.replace("final String asset;final double ukuran;final IconData cadangan;",
            "final String asset;final double ukuran;final IconData cadangan;final Color warna;")
s=s.replace("const IkonGambar(this.asset,{super.key,this.ukuran=28,this.cadangan=Icons.star});",
            "const IkonGambar(this.asset,{super.key,this.ukuran=28,this.cadangan=Icons.star,this.warna=const Color(0xFFFF5CA8)});")
s=s.replace("Icon(widget.cadangan,color:const Color(0xFFFF5CA8)",
            "Icon(widget.cadangan,color:widget.warna")
p.write_text(s)
p=pathlib.Path('lib/main.dart');s=p.read_text()
s=s.replace("IkonGambar(ikonProfil(l),ukuran:26)",
            "IkonGambar(ikonProfil(l),ukuran:26,cadangan:i,warna:warnaIkon(l))")
s=s.replace("RTCVideoViewObjectFit.RTCVideoViewObjectFitCover",
            "RTCVideoViewObjectFit.RTCVideoViewObjectFitContain")
p.write_text(s);print('ikon dan kamera beres')
