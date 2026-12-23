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
      ('Lucky Gift Jackpot', Icons.card_giftcard, null),
      ('Pengguna', Icons.people, const AdminDataPage(mode: 'pengguna')),
      ('Saldo & Diamond', Icons.account_balance_wallet, const AdminDataPage(mode: 'saldo')),
      ('Penarikan', Icons.payments, null),
      ('Host & Agency', Icons.groups, null),
      ('Laporan', Icons.bar_chart, null),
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
                      style: const TextStyle(fontWeight: FontWeight.bold)),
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
