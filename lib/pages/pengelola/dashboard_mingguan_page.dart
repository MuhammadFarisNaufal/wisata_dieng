import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DashboardMingguanPage extends StatefulWidget {
  const DashboardMingguanPage({super.key});

  @override
  State<DashboardMingguanPage> createState() => _DashboardMingguanPageState();
}

class _DashboardMingguanPageState extends State<DashboardMingguanPage> {
  final SupabaseClient _supabase = Supabase.instance.client;
  bool _isLoading = true;
  String? _errorMsg;

  int _totalTransaksi = 0;
  int _totalPengunjung = 0;
  int _totalPendapatan = 0;
  List _harian = [];

  @override
  void initState() {
    super.initState();
    _loadMingguan();
  }

  String _toIsoDate(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Future<void> _loadMingguan() async {
    setState(() {
      _isLoading = true;
      _errorMsg = null;
    });

    try {
      final now = DateTime.now();
      final start = now.subtract(const Duration(days: 6));
      final startStr = _toIsoDate(start);

      final response = await _supabase
          .from('booking')
          .select('tanggal_kunjungan, jumlah_orang, total_harga, status')
          .neq('status', 'Dibatalkan')
          .gte('tanggal_kunjungan', startStr);

      final Map pengunjungPerHari = {};
      for (int i = 0; i < 7; i++) {
        final d = start.add(Duration(days: i));
        pengunjungPerHari[_toIsoDate(d)] = 0;
      }

      int transaksi = 0;
      int pengunjung = 0;
      int pendapatan = 0;

      for (final row in response) {
        final tgl = (row['tanggal_kunjungan'] ?? '').toString();
        final jml = (row['jumlah_orang'] as num?)?.toInt() ?? 0;
        final harga = (row['total_harga'] as num?)?.toInt() ?? 0;

        transaksi++;
        pengunjung += jml;
        pendapatan += harga;

        if (pengunjungPerHari.containsKey(tgl)) {
          pengunjungPerHari[tgl] = (pengunjungPerHari[tgl] ?? 0) + jml;
        }
      }

      final listHarian = pengunjungPerHari.entries
          .map((e) => {'tanggal': e.key, 'pengunjung': e.value})
          .toList();

      if (!mounted) return;
      setState(() {
        _totalTransaksi = transaksi;
        _totalPengunjung = pengunjung;
        _totalPendapatan = pendapatan;
        _harian = listHarian;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorMsg = 'Gagal memuat dashboard mingguan: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _formatRupiah(int angka) {
    final str = angka.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) buffer.write('.');
      buffer.write(str[i]);
    }
    return 'Rp $buffer';
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMsg != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_errorMsg!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _loadMingguan,
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    int maxVal = 1;
    for (final el in _harian) {
      final v = el['pengunjung'] as int;
      if (v > maxVal) maxVal = v;
    }

    return RefreshIndicator(
      onRefresh: _loadMingguan,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Ringkasan 7 Hari Terakhir',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _statCard(
                    'Transaksi',
                    '$_totalTransaksi',
                    Icons.receipt_long,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _statCard(
                    'Wisatawan',
                    '$_totalPengunjung',
                    Icons.groups,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _statCard(
              'Total Pendapatan',
              _formatRupiah(_totalPendapatan),
              Icons.payments,
            ),
            const SizedBox(height: 20),
            const Text(
              'Grafik Kunjungan Harian',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  height: 200,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: _harian.map((item) {
                      final val = item['pengunjung'] as int;
                      final tgl = item['tanggal'] as String;
                      final labelTgl = tgl.substring(8, 10);
                      final tinggi = (val / maxVal) * 130;

                      return Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            '$val',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            width: 24,
                            height: tinggi < 4 ? 4 : tinggi,
                            decoration: BoxDecoration(
                              color: val > 0
                                  ? const Color(0xFF1B4332)
                                  : Colors.grey.shade300,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            labelTgl,
                            style: const TextStyle(fontSize: 11),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statCard(String label, String value, IconData icon) {
    return Card(
      color: const Color(0xFFD8F3DC),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFF1B4332), size: 30),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF1B4332),
                    ),
                  ),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1B4332),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}