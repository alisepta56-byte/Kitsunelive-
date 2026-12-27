import pathlib
p=pathlib.Path('lib/admin_dashboard.dart'); s=p.read_text()
def ganti(a,b):
    global s
    if b.strip()[:40] in s: print('sudah ada:', b.strip()[:40]); return
    if a not in s: print('TIDAK KETEMU:', a[:60]); return
    s=s.replace(a,b,1); print('ok:', b.strip()[:40])

ganti("bool loading = true; bool simpan = false;",
      "bool loading = true; bool simpan = false; Timer? timer; int? terpilih;")
ganti("@override void initState() { super.initState(); muat(); }\n  @override void dispose() { idCtrl.dispose();",
      "@override void initState() { super.initState(); muat(); timer = Timer.periodic(const Duration(seconds: 10), (_) => muatDiam()); }\n  @override void dispose() { timer?.cancel(); idCtrl.dispose();")
ganti("  Future<void> aktifkan() async {",
"""  Future<void> muatDiam() async {
    try {
      final hasil = await db.rpc('admin_jackpot_info');
      if (mounted) setState(() => data = Map<String,dynamic>.from(hasil as Map));
    } catch (_) {}
  }
  Future<void> aktifkan() async {""")
ganti("final id = int.tryParse(idCtrl.text.trim());",
      "final id = terpilih ?? int.tryParse(idCtrl.text.trim());")
ganti("  Future<void> hapus(int id) async {",
"""  Future<void> jadwalTerpilih() async {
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
  Future<void> hapus(int id) async {""")
ganti("final jadwal = (data?['jadwal'] as List?) ?? [];",
      "final jadwal = (data?['jadwal'] as List?) ?? [];\n    final pengguna = (data?['pengguna'] as List?) ?? [];")
ganti("            const Text('Atur Target Jackpot'",
"""            const Text('Pilih User', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const Text('Centang satu, ID-nya langsung kepakai. Saldo di kanan.'),
            if (pengguna.isEmpty) const Text('Belum ada user.'),
            ...pengguna.map((e) { final u = Map<String,dynamic>.from(e as Map);
              final uid = u['id'] as int;
              return Card(child: CheckboxListTile(
                value: terpilih == uid,
                onChanged: (v) => setState(() {
                  terpilih = v == true ? uid : null;
                  if (terpilih != null) idCtrl.text = '$uid';
                }),
                title: Text('ID $uid - ${u['nama'] ?? ''}'),
                subtitle: Text(u['is_bot'] == true ? 'Akun jadwal' : 'User'),
                secondary: Text('${u['diamond'] ?? 0}',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.deepPurple)),
              )); }),
            const SizedBox(height: 16),
            const Text('Atur Target Jackpot'""")
ganti("child: Text(simpan ? 'Menyimpan...' : 'Buat ID Akun')),",
"""child: Text(simpan ? 'Menyimpan...' : 'Buat ID Akun')),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: simpan ? null : jadwalTerpilih,
              child: const Text('Pasang Jadwal ke ID Terpilih')),""")
p.write_text(s)
print('selesai')
