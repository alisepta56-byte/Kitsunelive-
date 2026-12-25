import pathlib
p = pathlib.Path('lib/main.dart'); s = p.read_text()

s = s.replace("bool micOn=true;",
  "bool micOn=true;double bHalus=0.5;double bCerah=0.5;double bMerah=0.1;", 1)

metode = """Widget sliderBeauty(String label,double nilai,ValueChanged<double> onUbah)=>Row(children:[SizedBox(width:90,child:Text(label,style:const TextStyle(color:Colors.white))),Expanded(child:Slider(value:nilai,min:0,max:1,activeColor:const Color(0xFFEC407A),onChanged:onUbah)),SizedBox(width:32,child:Text('${(nilai*100).round()}',style:const TextStyle(color:Colors.white)))]);Future<void> terapkanBeauty(RtcEngine e)async{try{await e.setBeautyEffectOptions(enabled:true,options:BeautyOptions(lighteningLevel:bCerah,smoothnessLevel:bHalus,rednessLevel:bMerah,sharpnessLevel:0.3));}catch(_){}}"""
if 'Widget sliderBeauty' not in s:
    s = s.replace("void menuBeauty(){", metode + "void menuBeauty(){", 1)

p.write_text(s)
print('beauty diperbaiki')
