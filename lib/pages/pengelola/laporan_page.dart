import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class LaporanPage extends StatefulWidget {
  const LaporanPage({super.key});

  @override
  State<LaporanPage> createState() => _LaporanPageState();
}

class _LaporanPageState extends State<LaporanPage> {
  final SupabaseClient _supabase = Supabase.instance.client;
  final List _statusOptions = const [
    'Semua',
    'Lunas',
    'Check-in',
    'Dibatalkan',
  ];

  String _selectedStatus = 'Semua';
  DateTime? _tglMulai;
  DateTime? _tglAkhir;

  bool _isLoading = true;
  List _laporan = [];

  @override
  void initState() {
    super.initState();
    _loadLaporan();
  }

  String _toIsoDate(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Future<void> _loadLaporan() async {
    setState(() => _isLoading = true);
    try {
      var query = _supabase.from('booking').select();

      if (_selectedStatus != 'Semua') {
        query = query.eq('status', _selectedStatus);
      }
      if (_tglMulai != null) {
        query = query.gte('tanggal_kunjungan', _toIsoDate(_tglMulai!));
      }
      if (_tglAkhir != null) {
        query = query.lte('tanggal_kunjungan', _toIsoDate(_tglAkhir!));
      }

      final response =
          await query.order('tanggal_kunjungan', ascending: false);

      if (!mounted) return;
      setState(() {
        _laporan = List.from(response);
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memuat laporan: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _pilihTanggalMulai() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _tglMulai ?? DateTime.now(),
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() => _tglMulai = picked);
      _loadLaporan();
    }
  }

  Future<void> _pilihTanggalAkhir() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _tglAkhir ?? DateTime.now(),
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() => _tglAkhir = picked);
      _loadLaporan();
    }
  }

  void _salinCsv() {
    if (_laporan.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak ada data untuk diekspor.')),
      );
      return;
    }

    final buffer = StringBuffer();
    buffer.writeln(
      'Kode QR,Pemesan,Wisata,Pemandu,Tanggal,Jam,Jumlah Orang,Total Harga,Status',
    );
    for (final row in _laporan) {
      buffer.writeln(
        '${row['kode_qr']},${row['nama_pemesan']},"${row['daftar_wisata']}",${row['nama_pemandu'] ?? '-'},${row['tanggal_kunjungan']},${row['jam_kunjungan']},${row['jumlah_orang']},${row['total_harga']},${row['status']}',
      );
    }

    Clipboard.setData(ClipboardData(text: buffer.toString()));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Laporan CSV disalin ke clipboard! Siap di-paste ke Excel / Google Sheets.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField(
                      initialValue: _selectedStatus,
                      decoration: const InputDecoration(
                        labelText: 'Status',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      items: _statusOptions
                          .map(
                            (s) => DropdownMenuItem(value: s, child: Text(s)),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) {
                          setState(() => _selectedStatus = v as String);
                          _loadLaporan();
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: _salinCsv,
                    icon: const Icon(Icons.download),
                    label: const Text('CSV'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1B4332),
                      foregroundColor: Colors.white,
                      minimumSize: const Size(90, 46),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pilihTanggalMulai,
                      icon: const Icon(Icons.calendar_today, size: 16),
                      label: Text(
                        _tglMulai == null
                            ? 'Tgl Mulai'
                            : _toIsoDate(_tglMulai!),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pilihTanggalAkhir,
                      icon: const Icon(Icons.calendar_today, size: 16),
                      label: Text(
                        _tglAkhir == null
                            ? 'Tgl Akhir'
                            : _toIsoDate(_tglAkhir!),
                      ),
                    ),
                  ),
                  if (_tglMulai != null || _tglAkhir != null)
                    IconButton(
                      icon: const Icon(Icons.clear, color: Colors.red),
                      onPressed: () {
                        setState(() {
                          _tglMulai = null;
                          _tglAkhir = null;
                        });
                        _loadLaporan();
                      },
                    ),
                ],
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _laporan.isEmpty
                  ? const Center(child: Text('Data laporan tidak ditemukan.'))
                  : RefreshIndicator(
                      onRefresh: _loadLaporan,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(14),
                        itemCount: _laporan.length,
                        itemBuilder: (context, index) {
                          final row = _laporan[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: ListTile(
                              title: Text(
                                '${row['nama_pemesan']} — ${row['daftar_wisata']}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Text(
                                '${row['tanggal_kunjungan']} • ${row['jumlah_orang']} org • Rp ${row['total_harga']}',
                              ),
                              trailing: Text(
                                '${row['status']}',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: row['status'] == 'Dibatalkan'
                                      ? Colors.red
                                      : const Color(0xFF1B4332),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
        ),
      ],
    );
  }
}