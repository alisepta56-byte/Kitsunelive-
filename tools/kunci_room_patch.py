import pathlib,sys
p=pathlib.Path('lib/main.dart')
s=p.read_text()
if 'kunciRoom' in s:
    print('Sudah pernah dipatch');sys.exit()
def ganti(s,a,b,label,n=1):
    c=s.count(a)
    if c!=n:
        print('GAGAL',label,'ketemu',c);sys.exit(1)
    return s.replace(a,b)
s=ganti(s,"String status='Menyambungkan ke server live...';","String get kunciRoom=>widget.host.ownerId!=null?'Host${widget.host.ownerId}':widget.host.name;String status='Menyambungkan ke server live...';",'kunciRoom')
s=ganti(s,"'host':widget.host.name","'host':kunciRoom",'hadir kirim')
s=ganti(s,'kehadiran?host=eq.${Uri.encodeComponent(widget.host.name)}','kehadiran?host=eq.${Uri.encodeComponent(kunciRoom)}','hadir hitung')
s=ganti(s,'chat_room?room=eq.${Uri.encodeComponent(widget.host.name)}','chat_room?room=eq.${Uri.encodeComponent(kunciRoom)}','muat chat')
s=ganti(s,"if(row['room']?.toString()==widget.host.name)return;","if(row['room']?.toString()==kunciRoom)return;",'banner sendiri')
s=ganti(s,".channel('gift-room-${widget.host.name}-$userIdKu')",".channel('gift-room-$kunciRoom-$userIdKu')",'channel gift')
s=ganti(s,'value:widget.host.name,','value:kunciRoom,','filter gift')
s=ganti(s,"'room':widget.host.name,","'room':kunciRoom,",'kirim room',2)
p.write_text(s)
print('OK kunci room')
