import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AnalisisBulananPage extends StatefulWidget {
  const AnalisisBulananPage({super.key});

  @override
  State<AnalisisBulananPage> createState() => _AnalisisBulananPageState();
}

class _AnalisisBulananPageState extends State<AnalisisBulananPage> {
  final SupabaseClient _supabase = Supabase.instance.client;
  bool _isLoading = true;
  String? _errorMsg;
  List _rekapBulanan = [];

  @override
  void initState() {
    super.initState();
    _loadAnalisis();
  }

  Future<void> _loadAnalisis() async {
    setState(() {
      _isLoading = true;
      _errorMsg = null;
    });

    try {
      final response = await _supabase
          .from('booking')
          .select('tanggal_kunjungan, jumlah_orang, total_harga, status')
          .neq('status', 'Dibatalkan')
          .order('tanggal_kunjungan', ascending: false);

      final Map grouped = {};

      for (final row in response) {
        final tgl = (row['tanggal_kunjungan'] ?? '').toString();
        if (tgl.length < 7) continue;
        final bulanKey = tgl.substring(0, 7);

        final jumlahOrang = (row['jumlah_orang'] as num?)?.toInt() ?? 0;
        final totalHarga = (row['total_harga'] as num?)?.toInt() ?? 0;

        grouped.putIfAbsent(
          bulanKey,
          () => {
            'bulan': bulanKey,
            'total_transaksi': 0,
            'total_pengunjung': 0,
            'total_pendapatan': 0,
          },
        );

        grouped[bulanKey]['total_transaksi'] =
            (grouped[bulanKey]['total_transaksi'] as int) + 1;
        grouped[bulanKey]['total_pengunjung'] =
            (grouped[bulanKey]['total_pengunjung'] as int) + jumlahOrang;
        grouped[bulanKey]['total_pendapatan'] =
            (grouped[bulanKey]['total_pendapatan'] as int) + totalHarga;
      }

      final hasil = grouped.values.toList()
        ..sort((a, b) => (b['bulan'] as String).compareTo(a['bulan'] as String));

      if (!mounted) return;
      setState(() => _rekapBulanan = hasil);
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorMsg = 'Gagal memuat analisis bulanan: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _formatBulan(String ym) {
    const namaBulan = [
      '',
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    final parts = ym.split('-');
    if (parts.length != 2) return ym;
    final tahun = parts[0];
    final bulanIdx = int.tryParse(parts[1]) ?? 0;
    if (bulanIdx < 1 || bulanIdx > 12) return ym;
    return '${namaBulan[bulanIdx]} $tahun';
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

  Map _rekomendasiDss(int pengunjung) {
    if (pengunjung >= 50) {
      return {
        'label': 'Musim Ramai (High Season)',
        'warna': const Color(0xFF1B4332),
        'bg': const Color(0xFFD8F3DC),
        'saran':
            'Tambahkan jadwal pemandu cadangan dan siapkan loket check-in tambahan agar tidak terjadi antrean.',
      };
    } else if (pengunjung >= 20) {
      return {
        'label': 'Kunjungan Stabil (Normal)',
        'warna': Colors.orange.shade900,
        'bg': Colors.orange.shade50,
        'saran':
            'Pertahankan jumlah pemandu aktif saat ini dan dorong promosi paket wisata edukasi di akhir pekan.',
      };
    } else {
      return {
        'label': 'Musim Sepi (Low Season)',
        'warna': Colors.red.shade900,
        'bg': Colors.red.shade50,
        'saran':
            'Berikan promo diskon rombongan, optimalkan konten media sosial, dan jadwalkan perawatan fasilitas wisata.',
      };
    }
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
                onPressed: _loadAnalisis,
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (_rekapBulanan.isEmpty) {
      return const Center(
        child: Text('Belum ada data transaksi untuk dianalisis.'),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadAnalisis,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _rekapBulanan.length,
        itemBuilder: (context, index) {
          final item = _rekapBulanan[index];
          final pengunjung = item['total_pengunjung'] as int;
          final pendapatan = item['total_pendapatan'] as int;
          final transaksi = item['total_transaksi'] as int;
          final dss = _rekomendasiDss(pengunjung);

          return Card(
            margin: const EdgeInsets.only(bottom: 14),
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _formatBulan(item['bulan'] as String),
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: dss['bg'] as Color,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          dss['label'] as String,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: dss['warna'] as Color,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: _infoTile('Transaksi', '$transaksi'),
                      ),
                      Expanded(
                        child: _infoTile('Wisatawan', '$pengunjung org'),
                      ),
                      Expanded(
                        child: _infoTile('Pendapatan', _formatRupiah(pendapatan)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: dss['bg'] as Color,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Rekomendasi DSS:',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: dss['warna'] as Color,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          dss['saran'] as String,
                          style: const TextStyle(fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _infoTile(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.black54),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1B4332),
          ),
        ),
      ],
    );
  }
}