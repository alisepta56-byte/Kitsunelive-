import 'package:supabase_flutter/supabase_flutter.dart';
import 'game.dart' as g;

import 'dart:async';
import 'package:flutter/material.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: 'https://dxgccarbzmnrldtkpyoe.supabase.co', anonKey: 'sb_publishable_zPidsMExl837ql8wuf3GVQ_ro21R_iQ');
  runApp(const KitsuneApp());
}

const bg = Color(0xFF12071F);
const card = Color(0xFF1E0B33);
const purple = Color(0xFF8B3DFF);
const orange = Color(0xFFFF7A18);
const gold = Color(0xFFFFC24B);

class KitsuneApp extends StatelessWidget {
  const KitsuneApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Kitsune Live',
        theme: ThemeData.dark().copyWith(scaffoldBackgroundColor: bg),
        home: const MainPage(),
      );
}

class MainPage extends StatefulWidget {
  const MainPage({super.key});
  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int tab = 4;
  int diamond = 12480;
  int point = 3276;

  void toast(String s) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(s), duration: const Duration(seconds: 2)));

  void open(String title, [String body = '']) => title=='Game' ? Navigator.push(context, MaterialPageRoute(builder: (_) => const GameHubPage())) : Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => SimplePage(title: title, body: body)),
      );

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(open: open, toast: toast),
      ExplorePage(open: open, toast: toast),python3 - << 'PY'
      import pathlib,re
      p=pathlib.Path('lib/main.dart');s=p.read_text()
      s=re.sub(r"l=='Game' \? Navigator\.push\(context, MaterialPageRoute\(builder: \(_\) => const GameHubPage\(\)\)\) : ",'',s)
      s=s.replace("void open(String title, [String body = '']) => Navigator.push(",
      "void open(String title, [String body = '']) => title=='Game' ? Navigator.push(context, MaterialPageRoute(builder: (_) => const GameHubPage())) : Navigator.push(",1)
      if "export 'game.dart'" not in s:
       s=s.replace("import 'game.dart' as g;","import 'game.dart' as g;\nexport 'game.dart';",1)
       p.write_text(s)
       q=pathlib.Path('lib/game.dart');t=q.read_text().splitlines()
       print(364,t[363])
       t[363]=t[363].replace('])));}',']]))));}')
       q.write_text('\n'.join(t)+'\n')
       print('OK')
       PY
       git add lib/main.dart lib/game.dart; git commit -m "fix game context kurung"; git push
      GoLivePage(toast: toast),
      ChatPage(toast: toast),
      ProfilePage(
        diamond: diamond,
        point: point,
        open: open,
        toast: toast,
        addDiamond: () => setState(() => diamond += 1000),
        addPoint: () => setState(() => point += 500),
      ),
    ];
    return Scaffold(
      body: pages[tab],
      bottomNavigationBar: Container(
        color: Colors.white,
        padding: const EdgeInsets.only(top: 6, bottom: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            nav(0, Icons.home, 'Home'),
            nav(1, Icons.explore, 'Jelajah'),
            GestureDetector(
              onTap: () => setState(() => tab = 2),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Container(
                  width: 58, height: 58,
                  decoration: const BoxDecoration(color: orange, shape: BoxShape.circle),
                  child: const Icon(Icons.videocam, color: Colors.white, size: 30),
                ),
                const Text('GO LIVE', style: TextStyle(color: Colors.grey, fontSize: 11)),
              ]),
            ),
            nav(3, Icons.chat_bubble_outline, 'Pesan'),
            nav(4, Icons.pets, 'Profil'),
          ],
        ),
      ),
    );
  }

  Widget nav(int i, IconData icon, String label) {
    final active = tab == i;
    return GestureDetector(
      onTap: () => setState(() => tab = i),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, color: active ? const Color(0xFFE91E63) : Colors.grey, size: 28),
        Text(label, style: TextStyle(color: active ? const Color(0xFFE91E63) : Colors.grey, fontSize: 11)),
      ]),
    );
  }
}

Widget foxImage(String asset, {double? h, BoxFit fit = BoxFit.cover}) => Image.asset(
      asset, height: h, width: double.infinity, fit: fit,
      errorBuilder: (_, __, ___) => Container(
        height: h,
        decoration: const BoxDecoration(
          gradient: LinearGradient(colors: [Color(0xFF2A0A4A), Color(0xFF6A1B9A), orange]),
        ),
        child: const Center(child: Icon(Icons.pets, color: gold, size: 64)),
      ),
    );

class ProfilePage extends StatelessWidget {
  final int diamond, point;
  final void Function(String, [String]) open;
  final void Function(String) toast;
  final VoidCallback addDiamond, addPoint;
  const ProfilePage({super.key, required this.diamond, required this.point,
      required this.open, required this.toast, required this.addDiamond, required this.addPoint});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        Stack(children: [
          SizedBox(height: 170, child: foxImage('assets/kitsune_banner.jpg', h: 170)),
          Container(height: 170, color: Colors.black.withOpacity(0.35)),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(
                  width: 86, height: 86,
                  decoration: BoxDecoration(shape: BoxShape.circle,
                      border: Border.all(color: gold, width: 3)),
                  child: ClipOval(child: foxImage('assets/kitsune_avatar.jpg', h: 86)),
                ),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: const [
                    Text('KITSUNE', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, fontStyle: FontStyle.italic)),
                    SizedBox(width: 6),
                    Icon(Icons.verified, color: Color(0xFFFF4FA3), size: 20),
                  ]),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: purple)),
                    child: const Text('ID: 6666'),
                  ),
                  const SizedBox(height: 6),
                  Wrap(spacing: 6, children: [
                    badge('Lv.32', purple), badge('VIP 5', gold), badge('59', orange),
                  ]),
                ])),
                OutlinedButton(
                  onPressed: () => open('Edit Profil', 'Ubah nama, foto, dan bio kamu di sini.'),
                  style: OutlinedButton.styleFrom(foregroundColor: Colors.white),
                  child: const Text('Edit Profil'),
                ),
              ]),
            ),
          ),
        ]),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Column(children: [
            Row(children: [
              stat(Icons.people, '1.2K', 'Teman'),
              stat(Icons.favorite, '8.6K', 'Favorit'),
              stat(Icons.star, '25.4K', 'Penggemar'),
              stat(Icons.remove_red_eye, '128K', 'Pengunjung'),
            ]),
            const SizedBox(height: 12),
            banner('assets/kitsune_banner.jpg', 'VIP', 'KITSUNE VIP',
                'Nikmati fitur eksklusif & lencana spesial', 'Aktif'),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: saldo(Icons.diamond, 'Berlian', '$diamond', addDiamond)),
              const SizedBox(width: 10),
              Expanded(child: saldo(Icons.monetization_on, 'Poin', '$point', addPoint)),
            ]),
            const SizedBox(height: 12),
            banner('assets/kitsune_agency.jpg', 'REKRUT AGENSI', '',
                'Ajak host favoritmu & raih komisi hingga 30%', 'Gabung Sekarang'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: boxDeco(),
              child: Column(children: [
                Row(children: [
                  menu(Icons.card_giftcard, 'Hadiah'), menu(Icons.emoji_events, 'Peringkat'),
                  menu(Icons.mail, 'Undang'), menu(Icons.sports_esports, 'Game'),
                ]),
                const SizedBox(height: 16),
                Row(children: [
                  menu(Icons.shopping_bag, 'Toko'), menu(Icons.shield, 'Guardian'),
                  menu(Icons.groups, 'Klub'), menu(Icons.local_fire_department, 'Event'),
                ]),
              ]),
            ),
            const SizedBox(height: 12),
            Container(
              decoration: boxDeco(),
              child: Column(children: [
                item(Icons.workspace_premium, 'Level', 'Lv.32'),
                item(Icons.chair, 'Dekorku', 'Tema: Api Ungu'),
                item(Icons.person, 'Agen Saya', 'Agensi Nine Tails 30%'),
                item(Icons.mic, 'Pusat Host', 'Lihat Statistik'),
                item(Icons.help, 'Bantuan', ''),
                item(Icons.verified_user, 'Verifikasi', 'Terverifikasi'),
                item(Icons.settings, 'Pengaturan', ''),
                item(Icons.language, 'Bahasa', 'Indonesia'),
                item(Icons.notifications, 'Notifikasi', ''),
                item(Icons.lock, 'Privasi', ''),
                item(Icons.info, 'Tentang Kitsune', ''),
                item(Icons.logout, 'Keluar', ''),
              ]),
            ),
            const SizedBox(height: 24),
          ]),
        ),
      ],
    );
  }

  BoxDecoration boxDeco() => BoxDecoration(color: card, borderRadius: BorderRadius.circular(16),
      border: Border.all(color: purple.withOpacity(0.5)));

  Widget badge(String t, Color c) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(color: c.withOpacity(0.25), borderRadius: BorderRadius.circular(8),
            border: Border.all(color: c)),
        child: Text(t, style: TextStyle(color: c, fontWeight: FontWeight.bold, fontSize: 12)),
      );

  Widget stat(IconData i, String n, String l) => Expanded(
        child: GestureDetector(
          onTap: () => open(l, 'Daftar $l kamu tampil di sini.'),
          child: Column(children: [
            Icon(i, color: const Color(0xFFC77DFF)),
            Text(n, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            Text(l, style: const TextStyle(color: Colors.white60, fontSize: 12)),
          ]),
        ),
      );

  Widget banner(String asset, String title, String sub, String desc, String btn) => GestureDetector(
        onTap: () => open(title, desc),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(children: [
            foxImage(asset, h: 110),
            Container(height: 110,
                decoration: const BoxDecoration(gradient: LinearGradient(
                    colors: [Colors.black87, Colors.transparent]))),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: gold)),
                if (sub.isNotEmpty) Text(sub, style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(desc, style: const TextStyle(fontSize: 12)),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(color: orange, borderRadius: BorderRadius.circular(20)),
                  child: Text(btn, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                ),
              ]),
            ),
          ]),
        ),
      );

  Widget saldo(IconData i, String l, String n, VoidCallback add) => Container(
        padding: const EdgeInsets.all(12),
        decoration: boxDeco(),
        child: Row(children: [
          Icon(i, color: gold, size: 34),
          const SizedBox(width: 8),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l, style: const TextStyle(color: Colors.white70, fontSize: 12)),
            Text(n, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          ])),
          GestureDetector(
            onTap: () { add(); toast('$l bertambah'); },
            child: Container(width: 34, height: 34,
                decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: gold)),
                child: const Icon(Icons.add, color: gold)),
          ),
        ]),
      );

  Widget menu(IconData i, String l) => Expanded(
        child: GestureDetector(
          onTap: () => open(l, 'Halaman $l Kitsune Live.'),
          child: Column(children: [
            Container(width: 54, height: 54,
                decoration: BoxDecoration(shape: BoxShape.circle, color: purple.withOpacity(0.25),
                    border: Border.all(color: purple)),
                child: Icon(i, color: gold, size: 27)),
            const SizedBox(height: 5),
            Text(l, style: const TextStyle(fontSize: 12)),
          ]),
        ),
      );

  Widget item(IconData i, String l, String r) => ListTile(
        leading: Icon(i, color: const Color(0xFFC77DFF)),
        title: Text(l),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          Text(r, style: const TextStyle(color: Colors.white54, fontSize: 12)),
          const Icon(Icons.chevron_right, color: Colors.white38),
        ]),
        onTap: () => open(l, r),
      );
}

class HomePage extends StatelessWidget {
  final void Function(String, [String]) open;
  final void Function(String) toast;
  const HomePage({super.key, required this.open, required this.toast});
  @override
  Widget build(BuildContext context) => SafeArea(
        child: ListView(padding: const EdgeInsets.all(12), children: [
          const Text('KITSUNE LIVE', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: gold)),
          const SizedBox(height: 10),
          Wrap(spacing: 8, children: [
            for (final c in ['Populer', 'Baru', 'Musik', 'Game', 'Ngobrol'])
              ActionChip(label: Text(c), onPressed: () => toast('Kategori $c')),
          ]),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 0.78,
            children: [
              for (int i = 1; i <= 6; i++)
                GestureDetector(
                  onTap: () => open('Live Host $i', 'Ruang live host $i. Komentar dan hadiah ada di sini.'),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Stack(fit: StackFit.expand, children: [
                      foxImage(i.isOdd ? 'assets/kitsune_avatar.jpg' : 'assets/kitsune_banner.jpg'),
                      Positioned(left: 8, top: 8, child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(6)),
                        child: const Text('LIVE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                      )),
                      Positioned(left: 8, bottom: 8, child: Text('Host Kitsune $i\n${i * 12}K penonton',
                          style: const TextStyle(fontWeight: FontWeight.bold, shadows: [Shadow(blurRadius: 6)]))),
                    ]),
                  ),
                ),
            ],
          ),
        ]),
      );
}

class ExplorePage extends StatelessWidget {
  final void Function(String, [String]) open;
  final void Function(String) toast;
  const ExplorePage({super.key, required this.open, required this.toast});
  @override
  Widget build(BuildContext context) => SafeArea(
        child: ListView(padding: const EdgeInsets.all(12), children: [
          const TextField(decoration: InputDecoration(hintText: 'Cari host...',
              prefixIcon: Icon(Icons.search), border: OutlineInputBorder())),
          const SizedBox(height: 12),
          for (int i = 1; i <= 8; i++)
            ListTile(
              leading: CircleAvatar(backgroundImage: const AssetImage('assets/kitsune_avatar.jpg'),
                  onBackgroundImageError: (_, __) {}),
              title: Text('Host Kitsune $i'),
              subtitle: Text('Lv.${20 + i} - ${i * 10}K pengikut'),
              trailing: ElevatedButton(onPressed: () => toast('Mengikuti Host $i'),
                  child: const Text('Ikuti')),
              onTap: () => open('Host Kitsune $i', 'Profil host ini.'),
            ),
        ]),
      );
}

class GoLivePage extends StatefulWidget {
  final void Function(String) toast;
  const GoLivePage({super.key, required this.toast});
  @override
  State<GoLivePage> createState() => _GoLivePageState();
}

class _GoLivePageState extends State<GoLivePage> {
  bool live = false, mic = true, cam = true;
  int sec = 0, viewers = 0;
  Timer? timer;
  @override
  void dispose() { timer?.cancel(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Stack(fit: StackFit.expand, children: [
        foxImage('assets/kitsune_avatar.jpg'),
        Container(color: Colors.black.withOpacity(0.35)),
        SafeArea(child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            Text(live ? 'LIVE  ${sec ~/ 60}:${(sec % 60).toString().padLeft(2, '0')}  -  $viewers penonton'
                      : 'Persiapan Live',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const Spacer(),
            if (!live) const TextField(decoration: InputDecoration(hintText: 'Judul live kamu...',
                filled: true, fillColor: Colors.black54, border: OutlineInputBorder())),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              IconButton(onPressed: () => setState(() => mic = !mic),
                  icon: Icon(mic ? Icons.mic : Icons.mic_off, color: Colors.white)),
              IconButton(onPressed: () => setState(() => cam = !cam),
                  icon: Icon(cam ? Icons.videocam : Icons.videocam_off, color: Colors.white)),
            ]),
            SizedBox(width: double.infinity, child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: live ? Colors.red : orange,
                  padding: const EdgeInsets.symmetric(vertical: 16)),
              onPressed: () => setState(() {
                live = !live;
                if (live) {
                  sec = 0; viewers = 12;
                  timer = Timer.periodic(const Duration(seconds: 1), (_) =>
                      setState(() { sec++; viewers += 3; }));
                } else {
                  timer?.cancel();
                  widget.toast('Live selesai. Penonton $viewers');
                }
              }),
              child: Text(live ? 'Akhiri Live' : 'Mulai Live',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            )),
          ]),
        )),
      ]);
}

class ChatPage extends StatelessWidget {
  final void Function(String) toast;
  const ChatPage({super.key, required this.toast});
  @override
  Widget build(BuildContext context) => SafeArea(
        child: ListView(children: [
          const Padding(padding: EdgeInsets.all(14),
              child: Text('Pesan', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold))),
          for (int i = 1; i <= 8; i++)
            ListTile(
              leading: const CircleAvatar(child: Icon(Icons.pets)),
              title: Text('Host Kitsune $i'),
              subtitle: const Text('Halo, mampir ke live aku ya'),
              trailing: i <= 2
                  ? const CircleAvatar(radius: 11, backgroundColor: Colors.red,
                      child: Text('1', style: TextStyle(fontSize: 11, color: Colors.white)))
                  : const Text('21.0', style: TextStyle(color: Colors.white54)),
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => RoomChat(name: 'Host Kitsune $i'))),
            ),
        ]),
      );
}

class RoomChat extends StatefulWidget {
  final String name;
  const RoomChat({super.key, required this.name});
  @override
  State<RoomChat> createState() => _RoomChatState();
}

class _RoomChatState extends State<RoomChat> {
  final ctrl = TextEditingController();
  final msgs = <(String, bool)>[('Halo, mampir ke live aku ya', false)];
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(widget.name), backgroundColor: card),
        body: Column(children: [
          Expanded(child: ListView(padding: const EdgeInsets.all(12), children: [
            for (final m in msgs)
              Align(
                alignment: m.$2 ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: m.$2 ? purple : card,
                      borderRadius: BorderRadius.circular(16)),
                  child: Text(m.$1),
                ),
              ),
          ])),
          Padding(padding: const EdgeInsets.all(10), child: Row(children: [
            Expanded(child: TextField(controller: ctrl,
                decoration: const InputDecoration(hintText: 'Tulis pesan...',
                    border: OutlineInputBorder()))),
            IconButton(icon: const Icon(Icons.send, color: orange), onPressed: () {
              if (ctrl.text.trim().isEmpty) return;
              setState(() { msgs.add((ctrl.text.trim(), true)); ctrl.clear(); });
              Future.delayed(const Duration(seconds: 1), () {
                if (mounted) setState(() => msgs.add(('Siap, ditunggu di live ya', false)));
              });
            }),
          ])),
        ]),
      );
}

class SimplePage extends StatelessWidget {
  final String title, body;
  const SimplePage({super.key, required this.title, required this.body});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(title), backgroundColor: card),
        body: ListView(children: [
          foxImage('assets/kitsune_banner.jpg', h: 200),
          Padding(padding: const EdgeInsets.all(16),
              child: Text(body.isEmpty ? title : body, style: const TextStyle(fontSize: 16))),
        ]),
      );
}
class GameHubPage extends StatelessWidget {
 const GameHubPage({super.key});
 @override
 Widget build(BuildContext context) {
  Widget b(String t, Widget w) => Padding(
   padding: const EdgeInsets.all(8),
   child: ElevatedButton(
    onPressed: () => Navigator.push(context,
     MaterialPageRoute(builder: (_) => w)),
    child: Text(t)));
  return Scaffold(
   backgroundColor: bg,
   appBar: AppBar(backgroundColor: bg,
    title: const Text('Semua Game Kitsune')),
   body: ListView(children: [
    b('Slot Tiger', const g.SlotPage()),
    b('Jungle', const g.JunglePage()),
    b('Tukar Poin', const g.TukarPage()),
    b('Panel Game', const g.SlotPanel()),
    b('VIP', const g.VipPage()),
   ]));
 }
}
