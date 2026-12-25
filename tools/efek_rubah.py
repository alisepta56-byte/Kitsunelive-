import pathlib
p = pathlib.Path('lib/main.dart')
s = p.read_text()

dart = r'''
class _BannerRubah extends StatefulWidget {
  final Widget child;
  const _BannerRubah({required this.child});
  @override State<_BannerRubah> createState() => _BannerRubahState();
}
class _BannerRubahState extends State<_BannerRubah>
    with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 900))
    ..repeat(reverse: true);
  @override void dispose() { c.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: c,
      builder: (_, __) {
        final t = c.value;
        return Stack(clipBehavior: Clip.none, children: [
          Transform.scale(scale: 1 + 0.03 * t, child: widget.child),
          Positioned(right: -4, top: -38 - 6 * t,
            child: Transform.rotate(angle: -0.08 + 0.16 * t,
              child: Image.asset('assets/images/lucky_rubah.webp',
                  height: 62, fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const SizedBox()))),
          Positioned(left: -6, top: -20 - 10 * t,
            child: Opacity(opacity: 0.55 + 0.45 * t,
              child: Image.asset('assets/images/gift_bola_api.webp',
                  height: 34, fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const SizedBox()))),
        ]);
      },
    );
  }
}
class _Kitsunebi extends StatefulWidget {
  const _Kitsunebi();
  @override State<_Kitsunebi> createState() => _KitsunebiState();
}
class _KitsunebiState extends State<_Kitsunebi>
    with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(
      vsync: this, duration: const Duration(seconds: 3))..repeat();
  @override void dispose() { c.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) {
    return LayoutBuilder(builder: (_, box) {
      return AnimatedBuilder(
        animation: c,
        builder: (_, __) {
          final items = <Widget>[];
          for (var i = 0; i < 16; i++) {
            final pr = (c.value + i / 16) % 1.0;
            final x = (i * 73 % 100) / 100 * box.maxWidth;
            final api = i.isEven;
            items.add(Positioned(
              left: x + 18 * (pr - 0.5) * (api ? 1 : -1),
              top: api ? 470 - 260 * pr : 170 + 300 * pr,
              child: Opacity(
                opacity: (1 - (pr - 0.5).abs() * 2).clamp(0.0, 1.0),
                child: Transform.rotate(angle: pr * 6.28,
                  child: Image.asset(
                    api ? 'assets/images/gift_bola_api.webp'
                        : 'assets/images/gift_sakura.webp',
                    width: api ? 26 : 30, height: api ? 26 : 30,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const SizedBox())),
              ),
            ));
          }
          return Stack(children: items);
        },
      );
    });
  }
}
'''
if '_BannerRubah' not in s:
    s = s.replace('class EditProfilPage', dart + '\nclass EditProfilPage', 1)

lama = "if(luckyBanner!=null)Positioned(top:210,left:8,right:16,child:Container("
baru = ("if(luckyBanner!=null)const Positioned.fill(child:IgnorePointer(child:_Kitsunebi())),"
        "if(luckyBanner!=null)Positioned(top:210,left:8,right:16,child:_BannerRubah(child:Container(")
assert lama in s, 'banner tidak ketemu'
s = s.replace(lama, baru, 1)

# tutup kurung ekstra di akhir banner, sebelum giftAnim
tanda = "]))),\nif(giftAnim!=null&&luckyBanner==null)"
if tanda not in s:
    tanda = "]))), if(giftAnim!=null&&luckyBanner==null)"
assert tanda in s, 'akhir banner tidak ketemu'
s = s.replace(tanda, "]))))," + tanda[6:], 1)

# angka Mendapat menghitung naik
lama2 = "Text('Mendapat $luckyWin',maxLines:1,softWrap:false,style:const TextStyle(color:Colors.brown,fontSize:12,fontWeight:FontWeight.bold))"
baru2 = ("TweenAnimationBuilder<int>(key:ValueKey(luckyWin),"
         "tween:IntTween(begin:(luckyWin*0.7).round(),end:luckyWin),"
         "duration:const Duration(milliseconds:600),curve:Curves.easeOut,"
         "builder:(_,v,__)=>Text('Mendapat $v',maxLines:1,softWrap:false,"
         "style:const TextStyle(color:Colors.brown,fontSize:12,fontWeight:FontWeight.bold)))")
assert lama2 in s, 'teks Mendapat tidak ketemu'
s = s.replace(lama2, baru2, 1)

p.write_text(s)
print('efek rubah terpasang')
