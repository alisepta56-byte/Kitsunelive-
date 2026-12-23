import pathlib
p = pathlib.Path('android/app/build.gradle.kts')
s = p.read_text()
buang = ['lip_sync','clear_vision','spatial_audio','face_capture','segmentation','content_inspect','video_quality_analyzer','video_av1_encoder']
isi = '                "lib/x86_64/**",\n                "lib/armeabi-v7a/**",\n' + ',\n'.join('                "**/libagora_%s_extension.so"' % b for b in buang)
blok = '    packaging {\n        jniLibs {\n            excludes += listOf(\n' + isi + '\n            )\n        }\n    }\n'
assert 'compileSdk = 36' in s
if 'lip_sync' not in s:
    s = s.replace('    compileSdk = 36\n', '    compileSdk = 36\n' + blok, 1)
    p.write_text(s)
print('apk dikecilkan')
