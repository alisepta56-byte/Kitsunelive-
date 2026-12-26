import pathlib
p=pathlib.Path('lib/main.dart');s=p.read_text()
def rep(a,b):
    global s;assert s.count(a)==1,(a[:60],s.count(a));s=s.replace(a,b)
rep("import 'package:image_picker/image_picker.dart';",
"import 'package:image_picker/image_picker.dart';\nimport 'package:flutter/rendering.dart';\nimport 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';")
rep("Timer? timerMasuk;Timer? timerPeti;int jumlahCekin=0;bool sudahCekin=false;",
"Timer? timerMasuk;Timer? timerPeti;int jumlahCekin=0;bool sudahCekin=false;final kunciLayar=GlobalKey();Timer? timerWajah;DateTime? wajahHilangSejak;bool peringatan5=false;bool roomDimatikan=false;int menitSesi=0;bool sedangCekWajah=false;FaceDetector? detektorWajah;")
p.write_text(s)
q=pathlib.Path('pubspec.yaml');t=q.read_text()
assert 'google_mlkit_face_detection' not in t
q.write_text(t.replace("  livekit_client: 2.3.4\n","  livekit_client: 2.3.4\n  google_mlkit_face_detection: ^0.13.2\n"))
print('BAGIAN 1 OK')
