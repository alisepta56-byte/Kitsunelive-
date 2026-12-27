import pathlib
p=pathlib.Path('lib/admin_dashboard.dart'); s=p.read_text()
for a,b in [
 ("('Lucky Gift Jackpot', Icons.card_giftcard, null)","('Lucky Gift Jackpot', Icons.card_giftcard, const AdminJackpotPage())"),
 ("('Penarikan', Icons.payments, null)","('Penarikan', Icons.payments, const AdminPenarikanPage())"),
 ("('Laporan', Icons.bar_chart, null)","('Laporan', Icons.bar_chart, const AdminLaporanPage())"),
]:
    print(a[:30], s.count(a)); s=s.replace(a,b,1)
p.write_text(s)
