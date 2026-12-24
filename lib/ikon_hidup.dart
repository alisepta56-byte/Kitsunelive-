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
class GambarHidup extends StatefulWidget{
  final String asset;final double? h;
  const GambarHidup(this.asset,{super.key,this.h});
  @override State<GambarHidup> createState()=>_GambarHidupState();
}
class _GambarHidupState extends State<GambarHidup> with SingleTickerProviderStateMixin{
  late final AnimationController c;
  @override void initState(){super.initState();
    c=AnimationController(vsync:this,duration:const Duration(seconds:6))..repeat(reverse:true);
  }
  @override void dispose(){c.dispose();super.dispose();}
  @override Widget build(BuildContext context)=>ClipRect(child:SizedBox(height:widget.h,width:double.infinity,child:AnimatedBuilder(animation:c,builder:(_,__)=>Transform.translate(
    offset:Offset(-10+20*c.value,0),
    child:Transform.scale(scale:1.12+0.08*c.value,
      child:Image.asset(widget.asset,height:widget.h,width:double.infinity,fit:BoxFit.cover,
        errorBuilder:(_,__,___)=>Container(height:widget.h,decoration:const BoxDecoration(gradient:LinearGradient(colors:[Color(0xFF2A0A4A),Color(0xFFFF2E7E),Color(0xFFFF7A18)])))))))));
}
