import 'dart:math';
import 'package:flutter/material.dart';
class IkonHidup extends StatefulWidget{
  final IconData ikon;final Color warna;final double ukuran;
  const IkonHidup(this.ikon,{super.key,this.warna=const Color(0xFFFF2E7E),this.ukuran=24});
  @override State<IkonHidup> createState()=>_IkonHidupState();
}
class _IkonHidupState extends State<IkonHidup> with SingleTickerProviderStateMixin{
  late final AnimationController c;
  @override void initState(){super.initState();
    final fase=(widget.ikon.codePoint%10)/10;
    c=AnimationController(vsync:this,duration:Duration(milliseconds:800+(widget.ikon.codePoint%5)*150),value:fase)..repeat(reverse:true);
  }
  @override void dispose(){c.dispose();super.dispose();}
  @override Widget build(BuildContext context)=>AnimatedBuilder(animation:c,builder:(_,__)=>Transform.translate(
    offset:Offset(0,-2.5*sin(c.value*pi)),
    child:Transform.scale(scale:1+0.16*sin(c.value*pi),
      child:Icon(widget.ikon,color:widget.warna,size:widget.ukuran,shadows:[Shadow(color:widget.warna.withOpacity(0.35+0.55*c.value),blurRadius:6+12*c.value)]))));
}
