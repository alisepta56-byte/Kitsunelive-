import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AdminDashboard extends StatelessWidget {
  final VoidCallback? onAgencyTap;

  const AdminDashboard({super.key, this.onAgencyTap});

  @override
  Widget build(BuildContext context) {
    final menu = [
      ('Top Up Manual', Icons.diamond, const AdminTopUpPage()),
      ('Lucky Gift Jackpot', Icons.card_giftcard, const AdminJackpotPage()),
      ('Pengguna', Icons.people, const AdminDataPage(mode: 'pengguna')),
      ('Saldo & Diamond', Icons.account_balance_wallet, const AdminDataPage(mode: 'saldo')),
      ('Penarikan', Icons.payments, const AdminPenarikanPage()),
      ('Host & Agency', Icons.groups, null),
      ('Laporan', Icons.bar_chart, const AdminLaporanPage()),
      ('Riwayat Top Up', Icons.history, const AdminRiwayatTopUpPage()),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7FB),
      appBar: AppBar(
        title: const Text('Dashboard Admin'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: menu.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.25,
        ),
        itemBuilder: (context, i) {
          final item = menu[i];
          return Card(
            color: Colors.white,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
              if (item.$1 == 'Host & Agency') {
                onAgencyTap?.call();
              } else if (item.$3 != null) {
                Navigator.push(context,
                    MaterialPageRoute(builder: (_) => item.$3!));
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${item.$1} belum dipasang.')));
              }
            },
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(item.$2, size: 34, color: Colors.deepPurple),
                  const SizedBox(height: 10),
                  Text(item.$1,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E), fontSize: 15)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class AdminTopUpPage extends StatefulWidget {
  const AdminTopUpPage({super.key});

  @override
  State<AdminTopUpPage> createState() => _AdminTopUpPageState();
}

class _AdminTopUpPageState extends State<AdminTopUpPage> {
  final cari = TextEditingController();
  final jumlah = TextEditingController();
  final alasan = TextEditingController();
  List<Map<String, dynamic>> hasil = [];
  Map<String, dynamic>? pilihan;
  bool loading = false;

  final db = Supabase.instance.client;

  Future<void> cariPengguna() async {
    setState(() => loading = true);
    try {
      final data = await db.rpc(
        'cari_pengguna_topup',
        params: {'p_cari': cari.text.trim()},
      );
      hasil = (data as List).map((e) {
        final row = Map<String, dynamic>.from(e);
        row['id'] = row['user_id'];
        return row;
      }).toList();
    } catch (e) {
      pesan('Pencarian gagal: $e');
    }
    if (mounted) setState(() => loading = false);
  }

  void pesan(String teks) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(teks)),
    );
  }

  Future<void> prosesTopUp() async {
    final userId = int.tryParse('${pilihan?['id']}');
    final nilai = int.tryParse(jumlah.text.trim());
    if (userId == null || nilai == null || nilai <= 0 ||
        alasan.text.trim().isEmpty) {
      pesan('Pilih pengguna, isi jumlah diamond dan alasan.');
      return;
    }

    setState(() => loading = true);
    try {
      final random = Random.secure();
      final bytes = List<int>.generate(16, (_) => random.nextInt(256));
      bytes[6] = (bytes[6] & 0x0f) | 0x40;
      bytes[8] = (bytes[8] & 0x3f) | 0x80;
      final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
      final requestId = '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
          '${hex.substring(12, 16)}-${hex.substring(16, 20)}-'
          '${hex.substring(20, 32)}';
      final hasilRpc = await db.rpc(
        'tambah_diamond_admin',
        params: {
          'p_user_id': userId,
          'p_jumlah': nilai,
          'p_alasan': alasan.text.trim(),
          'p_request_id': requestId,
        },
      );
      pesan('Top up berhasil: $hasilRpc');
      jumlah.clear();
      alasan.clear();
      await cariPengguna();
    } catch (e) {
      pesan('Top up gagal: $e');
    }
    if (mounted) setState(() => loading = false);
  }

  @override
  void dispose() {
    cari.dispose();
    jumlah.dispose();
    alasan.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Top Up Manual Admin')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: cari,
            decoration: const InputDecoration(
              labelText: 'Cari ID atau nama pengguna',
              border: OutlineInputBorder(),
            ),
            onSubmitted: (_) => cariPengguna(),
          ),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: loading ? null : cariPengguna,
            child: const Text('Cari Pengguna'),
          ),
          if (loading) const Center(child: CircularProgressIndicator()),
          ...hasil.map((u) => Card(
                child: ListTile(
                  title: Text('${(u['nama'] ?? '').toString().isEmpty ? 'ID ${u['id']}' : u['nama']}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  subtitle: Text(
                    'ID: ${u['id']} • Diamond: ${u['diamond']}', style: const TextStyle(color: Colors.white70),
                  ),
                  trailing: pilihan?['id'] == u['id']
                      ? const Icon(Icons.check_circle, color: Colors.green)
                      : const Icon(Icons.chevron_right),
                  onTap: () => setState(() => pilihan = u),
                ),
              )),
          if (pilihan != null) ...[
            const SizedBox(height: 16),
            Text('Pengguna dipilih: ${pilihan!['nama']}'),
            Text('ID: ${pilihan!['id']}'),
            TextField(
              controller: jumlah,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Jumlah diamond',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: alasan,
              decoration: const InputDecoration(
                labelText: 'Alasan top up',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 14),
            ElevatedButton(
              onPressed: loading ? null : prosesTopUp,
              child: const Text('Tambah Diamond'),
            ),
          ],
        ],
      ),
    );
  }
}


class AdminDataPage extends StatefulWidget {
  final String mode;
  const AdminDataPage({super.key, required this.mode});

  @override
  State<AdminDataPage> createState() => _AdminDataPageState();
}

class _AdminDataPageState extends State<AdminDataPage> {
  final cari = TextEditingController();
  final db = Supabase.instance.client;
  List<Map<String, dynamic>> data = [];
  bool loading = false;
  String? error;

  Future<void> muat() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final hasil = await db.rpc(
        'cari_pengguna_topup',
        params: {'p_cari': cari.text.trim()},
      );
      data = (hasil as List)
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    } catch (e) {
      error = e.toString();
    }
    if (mounted) setState(() => loading = false);
  }

  @override
  void dispose() {
    cari.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.mode == 'pengguna'
            ? 'Data Pengguna'
            : 'Saldo & Diamond'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: cari,
              decoration: InputDecoration(
                labelText: 'Cari ID atau nama pengguna',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: loading ? null : muat,
                ),
              ),
              onSubmitted: (_) => muat(),
            ),
          ),
          if (loading) const LinearProgressIndicator(),
          if (error != null)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text('Gagal: $error',
                  style: const TextStyle(color: Colors.red)),
            ),
          Expanded(
            child: data.isEmpty && !loading
                ? const Center(child: Text('Cari pengguna untuk melihat data.'))
                : ListView.builder(
                    itemCount: data.length,
                    itemBuilder: (context, i) {
                      final u = data[i];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 5),
                        child: ListTile(
                          leading: const Icon(Icons.person,
                              color: Colors.deepPurple),
                          title: Text('${(u['nama'] ?? '').toString().isEmpty ? 'ID ${u['id']}' : u['nama']}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          subtitle: Text(
                            'ID: ${u['id']} • Diamond: ${u['diamond'] ?? 0}', style: const TextStyle(color: Colors.white70),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}


class AdminRiwayatTopUpPage extends StatefulWidget {
  const AdminRiwayatTopUpPage({super.key});

  @override
  State<AdminRiwayatTopUpPage> createState() =>
      _AdminRiwayatTopUpPageState();
}

class _AdminRiwayatTopUpPageState extends State<AdminRiwayatTopUpPage> {
  final db = Supabase.instance.client;
  List<Map<String, dynamic>> riwayat = [];
  bool loading = false;
  String? error;

  @override
  void initState() {
    super.initState();
    muatRiwayat();
  }

  Future<void> muatRiwayat() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final hasil = await db.rpc(
        'riwayat_topup_manual',
        params: {'p_user_id': null},
      );
      riwayat = (hasil as List)
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    } catch (e) {
      error = e.toString();
    }
    if (mounted) setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Top Up'),
        actions: [
          IconButton(
            onPressed: loading ? null : muatRiwayat,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : error != null
              ? Center(child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text('Gagal memuat riwayat: $error'),
                ))
              : riwayat.isEmpty
                  ? const Center(child: Text('Belum ada riwayat top up.'))
                  : ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: riwayat.length,
                      itemBuilder: (context, i) {
                        final item = riwayat[i];
                        return Card(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: item.entries.map((e) {
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 3),
                                  child: Text(
                                    '${e.key}: ${e.value ?? "-"}',
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        );
                      },
                    ),
    );
  }
}





class AdminJackpotPage extends StatefulWidget {
  const AdminJackpotPage({super.key});
  @override State<AdminJackpotPage> createState() => _AdminJackpotPageState();
}
class _AdminJackpotPageState extends State<AdminJackpotPage> {
  final db = Supabase.instance.client;
  final idCtrl = TextEditingController(); final cariCtrl = TextEditingController(); String cariJp = '';
  final namaCtrl = TextEditingController();
  final saldoCtrl = TextEditingController(text: '100000');
  final menitNaikCtrl = TextEditingController(text: '5');
  final naikCtrl = TextEditingController(text: '100000');
  final menitTurunCtrl = TextEditingController(text: '10');
  final turunCtrl = TextEditingController(text: '80000');
  final menitCtrl = TextEditingController(text: '5');
  int hadiah = 50000;
  Map<String,dynamic>? data; String? error; bool loading = true; bool simpan = false; Timer? timer; int? terpilih;
  @override void initState() { super.initState(); muat(); timer = Timer.periodic(const Duration(seconds: 10), (_) => muatDiam()); }
  @override void dispose() { timer?.cancel(); idCtrl.dispose(); cariCtrl.dispose(); menitCtrl.dispose(); namaCtrl.dispose(); saldoCtrl.dispose(); menitNaikCtrl.dispose(); naikCtrl.dispose(); menitTurunCtrl.dispose(); turunCtrl.dispose(); super.dispose(); }
  Future<void> muat() async {
    setState(() { loading = true; error = null; });
    try {
      final hasil = await db.rpc('admin_jackpot_info');
      data = Map<String,dynamic>.from(hasil as Map);
    } catch (e) { error = e.toString(); }
    if (mounted) setState(() => loading = false);
  }
  Future<void> muatDiam() async {
    try {
      final hasil = await db.rpc('admin_jackpot_info');
      if (mounted) setState(() => data = Map<String,dynamic>.from(hasil as Map));
    } catch (_) {}
  }
  Future<void> aktifkan() async {
    final id = terpilih ?? int.tryParse(idCtrl.text.trim());
    final menit = int.tryParse(menitCtrl.text.trim());
    if (id == null || menit == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ID dan menit harus angka.')));
      return;
    }
    setState(() => simpan = true);
    try {
      await db.rpc('admin_jp_target_set',
        params: {'p_user': id, 'p_menit': menit, 'p_hadiah': hadiah});
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('ID $id akan dapat jackpot $hadiah dalam $menit menit.')));
      await muat();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal: $e')));
    }
    if (mounted) setState(() => simpan = false);
  }
  Future<void> buatId() async {
    setState(() => simpan = true);
    try {
      final hasil = await db.rpc('admin_buat_id_jadwal', params: {
        'p_nama': namaCtrl.text.trim(),
        'p_saldo_awal': int.tryParse(saldoCtrl.text.trim()) ?? 0,
        'p_menit_naik': int.tryParse(menitNaikCtrl.text.trim()) ?? 0,
        'p_naik': int.tryParse(naikCtrl.text.trim()) ?? 0,
        'p_menit_turun': int.tryParse(menitTurunCtrl.text.trim()) ?? 0,
        'p_turun': int.tryParse(turunCtrl.text.trim()) ?? 0,
      });
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('ID baru dibuat: $hasil')));
      await muat();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal: $e')));
    }
    if (mounted) setState(() => simpan = false);
  }
  Future<void> jadwalTerpilih() async {
    if (terpilih == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Centang user-nya dulu.')));
      return;
    }
    setState(() => simpan = true);
    try {
      await db.rpc('admin_jadwal_id', params: {
        'p_user': terpilih,
        'p_menit_naik': int.tryParse(menitNaikCtrl.text.trim()) ?? 0,
        'p_naik': int.tryParse(naikCtrl.text.trim()) ?? 0,
        'p_menit_turun': int.tryParse(menitTurunCtrl.text.trim()) ?? 0,
        'p_turun': int.tryParse(turunCtrl.text.trim()) ?? 0,
      });
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Jadwal dipasang ke ID $terpilih.')));
      await muat();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal: $e')));
    }
    if (mounted) setState(() => simpan = false);
  }
  Future<void> cepatNaik(int id) async {
    setState(() => simpan = true);
    try {
      await db.rpc('admin_jadwal_id', params: {
        'p_user': id,
        'p_menit_naik': int.tryParse(menitNaikCtrl.text.trim()) ?? 5,
        'p_naik': int.tryParse(naikCtrl.text.trim()) ?? 100000,
        'p_menit_turun': 0, 'p_turun': 0,
      });
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('ID $id naik JP ${naikCtrl.text} dalam ${menitNaikCtrl.text} menit.')));
      await muat();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal: $e')));
    }
    if (mounted) setState(() => simpan = false);
  }
  Future<void> cepatTurun(int id) async {
    setState(() => simpan = true);
    try {
      await db.rpc('admin_jp_target_set',
        params: {'p_user': id, 'p_menit': 5, 'p_hadiah': hadiah});
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('ID $id JP $hadiah turun otomatis 5 menit lagi.')));
      await muat();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal: $e')));
    }
    if (mounted) setState(() => simpan = false);
  }
  Future<void> hapus(int id) async {
    try {
      await db.rpc('admin_jp_target_hapus', params: {'p_user': id});
      await muat();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal: $e')));
    }
  }
  @override Widget build(BuildContext context) {
    final tanda = (data?['tanda'] as List?) ?? [];
    final terakhir = (data?['terakhir'] as List?) ?? [];
    final jadwal = (data?['jadwal'] as List?) ?? [];
    final pengguna = ((data?['pengguna'] as List?) ?? []).where((e) {
      if (cariJp.isEmpty) return true;
      final u = Map<String,dynamic>.from(e as Map);
      return '${u['id']}'.contains(cariJp) ||
          '${u['nama'] ?? ''}'.toLowerCase().contains(cariJp.toLowerCase());
    }).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Lucky Gift Jackpot'),
        actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: muat)]),
      body: loading ? const Center(child: CircularProgressIndicator())
        : error != null ? Center(child: Text('Gagal: $error'))
        : ListView(padding: const EdgeInsets.all(16), children: [
            Card(color: Colors.deepPurple, child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(children: [
                const Text('Pool Jackpot', style: TextStyle(color: Colors.white70)),
                Text('${data?['pool'] ?? 0}',
                  style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
              ]))),
            const SizedBox(height: 16),
            const Text('Pilih User', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const Text('Centang satu, ID-nya langsung kepakai. Saldo di kanan.'),
            const SizedBox(height: 8),
            TextField(controller: cariCtrl, keyboardType: TextInputType.text,
              onChanged: (v) => setState(() => cariJp = v.trim()),
              decoration: const InputDecoration(
                labelText: 'Cari ID / Nama', prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder())),
            if (pengguna.isEmpty) const Text('Belum ada user.'),
            ...pengguna.map((e) { final u = Map<String,dynamic>.from(e as Map);
              final uid = u['id'] as int;
              return Card(child: Column(children: [CheckboxListTile(
                value: terpilih == uid,
                onChanged: (v) => setState(() {
                  terpilih = v == true ? uid : null;
                  if (terpilih != null) idCtrl.text = '$uid';
                }),
                title: Text('ID $uid - ${u['nama'] ?? ''}'),
                subtitle: Text(u['is_bot'] == true ? 'Akun jadwal' : 'User'),
                secondary: Text('${u['diamond'] ?? 0}',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.deepPurple)),
              ),
            Padding(padding: const EdgeInsets.fromLTRB(12, 0, 12, 12), child: Row(children: [Expanded(child: ElevatedButton(onPressed: simpan ? null : () => cepatNaik(uid), style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white), child: const Text('Naik JP'))), const SizedBox(width: 8), Expanded(child: ElevatedButton(onPressed: simpan ? null : () => cepatTurun(uid), style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white), child: const Text('Turun JP 5 Menit')))])),
            ])); }),
            const SizedBox(height: 16),
            const Text('Atur Target Jackpot', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(controller: idCtrl, keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'ID Target', border: OutlineInputBorder())),
            const SizedBox(height: 8),
            TextField(controller: menitCtrl, keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Turun dalam berapa menit', border: OutlineInputBorder())),
            const SizedBox(height: 8),
            DropdownButtonFormField<int>(
              value: hadiah,
              decoration: const InputDecoration(labelText: 'Nominal Jackpot', border: OutlineInputBorder()),
              items: [0,50000,100000,200000,500000,1000000,5000000]
                .map((n) => DropdownMenuItem(value: n, child: Text(n == 0 ? '0 - Normal, Lucky saja' : '$n'))).toList(),
              onChanged: (v) => setState(() => hadiah = v ?? 50000),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: simpan ? null : aktifkan,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple, foregroundColor: Colors.white),
              child: Text(simpan ? 'Menyimpan...' : 'Aktifkan Target')),

            const SizedBox(height: 16),
            const Text('Buat ID Akun Jadwal', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(controller: namaCtrl,
              decoration: const InputDecoration(labelText: 'Nama akun baru', border: OutlineInputBorder())),
            const SizedBox(height: 8),
            TextField(controller: saldoCtrl, keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Saldo awal', border: OutlineInputBorder())),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(child: TextField(controller: menitNaikCtrl, keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Naik dalam menit', border: OutlineInputBorder()))),
              const SizedBox(width: 8),
              Expanded(child: TextField(controller: naikCtrl, keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Nominal naik', border: OutlineInputBorder()))),
            ]),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(child: TextField(controller: menitTurunCtrl, keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Turun sesudah menit', border: OutlineInputBorder()))),
              const SizedBox(width: 8),
              Expanded(child: TextField(controller: turunCtrl, keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Nominal turun', border: OutlineInputBorder()))),
            ]),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: simpan ? null : buatId,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple, foregroundColor: Colors.white),
              child: Text(simpan ? 'Menyimpan...' : 'Buat ID Akun')),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: simpan ? null : jadwalTerpilih,
              child: const Text('Pasang Jadwal ke ID Terpilih')),
            const SizedBox(height: 16),
            const Text('Akun Ditandai', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            if (tanda.isEmpty) const Text('Belum ada akun ditandai.'),
            ...tanda.map((e) { final t = Map<String,dynamic>.from(e as Map);
              final targetAt = t['target_at'];
              return Card(child: ListTile(
                leading: const Icon(Icons.flag, color: Colors.deepPurple),
                title: Text('ID ${t['user_id']} - ${t['nama'] ?? ''}'),
                subtitle: Text(targetAt != null
                  ? 'TARGET ${t['hadiah_target']} turun: $targetAt'
                  : 'Belanja ${t['belanja'] ?? 0} dari ${t['target']} - sisa ${t['sisa'] ?? 0} (${t['persen'] ?? 0}%)'),
                isThreeLine: true,
                trailing: IconButton(icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => hapus(t['user_id'] as int)),
              )); }),

            const SizedBox(height: 16),
            const Text('ID Akun Jadwal', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            if (jadwal.isEmpty) const Text('Belum ada ID akun jadwal.'),
            ...jadwal.map((e) { final t = Map<String,dynamic>.from(e as Map);
              return Card(child: ListTile(
                leading: const Icon(Icons.schedule, color: Colors.deepPurple),
                title: Text('ID ${t['user_id']} - ${t['nama']} - Saldo ${t['diamond']}'),
                subtitle: Text('Naik ${t['naik_nominal']} jam ${t['naik_at']} ${t['naik_selesai'] == true ? '(sudah)' : ''}\nTurun ${t['turun_nominal']} jam ${t['turun_at']} ${t['turun_selesai'] == true ? '(sudah)' : ''}'),
                isThreeLine: true,
              )); }),
            const SizedBox(height: 16),
            const Text('Jackpot Terakhir', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            if (terakhir.isEmpty) const Text('Belum ada jackpot keluar.'),
            ...terakhir.map((e) { final t = Map<String,dynamic>.from(e as Map);
              return Card(child: ListTile(
                leading: const Icon(Icons.card_giftcard, color: Colors.deepPurple),
                title: Text('${t['jackpot_tingkat']} - ${t['jackpot_menang']}'),
                subtitle: Text('Pemenang ID ${t['pemenang']} - Pengirim ID ${t['pengirim']}'),
              )); }),
          ]),
    );
  }
}

class AdminPenarikanPage extends StatefulWidget {
  const AdminPenarikanPage({super.key});
  @override State<AdminPenarikanPage> createState() => _AdminPenarikanPageState();
}
class _AdminPenarikanPageState extends State<AdminPenarikanPage> {
  final db = Supabase.instance.client;
  List<Map<String, dynamic>> data = [];
  String? error;
  bool loading = true;
  final Set<int> proses = {};

  @override
  void initState() { super.initState(); muat(); }

  String formatAngka(dynamic v) {
    final s = '${(v as num?)?.toInt() ?? 0}';
    return s.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (x) => '.');
  }

  Future<void> muat() async {
    if (mounted) setState(() { loading = true; error = null; });
    try {
      final hasil = await db.rpc('admin_penarikan_list');
      data = (hasil as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } catch (e) { error = e.toString(); }
    if (mounted) setState(() => loading = false);
  }

  Future<void> ubahStatus(Map<String, dynamic> t, String status) async {
    final id = (t['id'] as num).toInt();
    if (proses.contains(id)) return;
    final dibayar = status == 'dibayar';
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(dibayar ? 'Sudah ditransfer?' : 'Tolak penarikan?'),
        content: Text(dibayar
            ? 'Pastikan uangnya sudah benar-benar terkirim ke ${t['metode']} ${t['nomor']} atas nama ${t['nama_penerima']}. Host langsung dapat Notifikasi Sistem.'
            : 'Penarikan ID ${t['user_id']} ditolak dan poinnya dikembalikan ke saldo host. Host langsung dapat Notifikasi Sistem.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: dibayar ? Colors.green : Colors.red),
            onPressed: () => Navigator.pop(c, true),
            child: Text(dibayar ? 'Ya, Sudah Transfer' : 'Ya, Tolak', style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => proses.add(id));
    try {
      await db.rpc('admin_penarikan_status', params: {'p_id': id, 'p_status': status});
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(dibayar
              ? 'Berhasil. Notifikasi Sistem terkirim ke host.'
              : 'Ditolak. Poin dikembalikan, notifikasi terkirim ke host.'),
        ));
      }
      await muat();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal: $e')));
    } finally {
      if (mounted) setState(() => proses.remove(id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Penarikan'),
        actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: muat)]),
      body: loading ? const Center(child: CircularProgressIndicator())
        : error != null ? Center(child: Text('Gagal: $error'))
        : data.isEmpty ? const Center(child: Text('Belum ada penarikan.'))
        : ListView.builder(itemCount: data.length, itemBuilder: (context, i) {
            final t = data[i];
            final id = (t['id'] as num).toInt();
            final status = '${t['status'] ?? ''}';
            final selesai = ['dibayar', 'selesai', 'berhasil', 'ditolak'].contains(status);
            final jumlah = (t['jumlah'] as num?)?.toInt() ?? 0;
            final waktu = '${t['created_at']}'.replaceFirst('T', ' ').split('.').first;
            return Card(margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              child: ListTile(
                leading: Icon(Icons.payments, color: status == 'ditolak' ? Colors.red : Colors.deepPurple),
                title: Text('${formatAngka(jumlah)} poin (Rp${formatAngka(jumlah ~/ 4)}) - $status',
                  style: TextStyle(fontWeight: FontWeight.w900,
                    color: status == 'ditolak' ? Colors.red : (selesai ? Colors.green : null))),
                subtitle: Text('ID ${t['user_id']} ${t['nama'] ?? ''} - ${t['metode']} ${t['nomor']}\n${t['nama_penerima']} - $waktu'),
                isThreeLine: true,
                trailing: selesai
                  ? Icon(status == 'ditolak' ? Icons.cancel : Icons.check_circle,
                      color: status == 'ditolak' ? Colors.red : Colors.green)
                  : proses.contains(id)
                    ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
                    : Row(mainAxisSize: MainAxisSize.min, children: [
                        IconButton(icon: const Icon(Icons.check_circle, color: Colors.green),
                          onPressed: () => ubahStatus(t, 'dibayar')),
                        IconButton(icon: const Icon(Icons.cancel, color: Colors.red),
                          onPressed: () => ubahStatus(t, 'ditolak')),
                      ]),
              ));
          }),
    );
  }
}

class AdminLaporanPage extends StatefulWidget {
  const AdminLaporanPage({super.key});
  @override State<AdminLaporanPage> createState() => _AdminLaporanPageState();
}
class _AdminLaporanPageState extends State<AdminLaporanPage> {
  final db = Supabase.instance.client;
  Map<String,dynamic>? data; String? error; bool loading = true;
  @override void initState() { super.initState(); muat(); }
  Future<void> muat() async {
    setState(() { loading = true; error = null; });
    try {
      final hasil = await db.rpc('admin_laporan');
      data = Map<String,dynamic>.from(hasil as Map);
    } catch (e) { error = e.toString(); }
    if (mounted) setState(() => loading = false);
  }
  @override Widget build(BuildContext context) {
    final baris = [
      ('Top Up Hari Ini', 'topup_hari_ini'),
      ('Top Up Bulan Ini', 'topup_bulan_ini'),
      ('Volume Lucky Hari Ini', 'lucky_hari_ini'),
      ('Volume Lucky Bulan Ini', 'lucky_bulan_ini'),
      ('Volume Gift Bulan Ini', 'gift_bulan_ini'),
      ('Pool Jackpot', 'pool_jackpot'),
      ('Penarikan Pending', 'penarikan_pending'),
      ('Total Pengguna', 'total_pengguna'),
      ('Total Host', 'total_host'),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Laporan'),
        actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: muat)]),
      body: loading ? const Center(child: CircularProgressIndicator())
        : error != null ? Center(child: Text('Gagal: $error'))
        : ListView(padding: const EdgeInsets.all(16), children: [
            ...baris.map((b) => Card(child: ListTile(
              title: Text(b.$1),
              trailing: Text('${data?[b.$2] ?? 0}',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ))),
          ]),
    );
  }
}
