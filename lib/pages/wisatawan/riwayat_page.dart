import 'package:flutter/material.dart';
import '../../core/models/booking_model.dart';
import '../../core/models/user_model.dart';
import '../../core/services/supabase_service.dart';
import 'eticket_page.dart';

class RiwayatPage extends StatefulWidget {
  final UserModel user;

  const RiwayatPage({super.key, required this.user});

  @override
  State<RiwayatPage> createState() => _RiwayatPageState();
}

class _RiwayatPageState extends State<RiwayatPage> {
  final SupabaseService _service = SupabaseService();
  List<BookingModel> _riwayat = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRiwayat();
  }

  Future<void> _loadRiwayat() async {
    setState(() => _isLoading = true);
    try {
      final data = await _service.getRiwayatUser(widget.user.id);
      if (!mounted) return;
      setState(() => _riwayat = data);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memuat riwayat: $e'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _konfirmasiBatal(BookingModel booking) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Batalkan Tiket?'),
        content: Text(
          'Yakin ingin membatalkan pemesanan ${booking.daftarWisata} pada ${booking.tanggalKunjungan}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Tidak'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Ya, Batalkan'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _service.batalkanBooking(booking.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tiket berhasil dibatalkan.')),
      );
      _loadRiwayat();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Pemesanan'),
        backgroundColor: const Color(0xFF1B4332),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _riwayat.isEmpty
              ? const Center(
                  child: Text('Belum ada riwayat pemesanan tiket.'),
                )
              : RefreshIndicator(
                  onRefresh: _loadRiwayat,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _riwayat.length,
                    itemBuilder: (context, index) {
                      final b = _riwayat[index];
                      final bisaBatal = b.status == 'Lunas';

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      b.daftarWisata,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    b.status,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: b.status == 'Dibatalkan'
                                          ? Colors.red
                                          : const Color(0xFF1B4332),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text('Tanggal: ${b.tanggalKunjungan} • Jam: ${b.jamKunjungan}'),
                              Text('Pemandu: ${b.namaPemandu} • ${b.jumlahOrang} orang'),
                              Text(
                                'Total: Rp ${b.totalHarga}',
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  if (bisaBatal)
                                    TextButton(
                                      onPressed: () => _konfirmasiBatal(b),
                                      child: const Text(
                                        'Batalkan',
                                        style: TextStyle(color: Colors.red),
                                      ),
                                    ),
                                  const SizedBox(width: 8),
                                  ElevatedButton.icon(
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => EticketPage(booking: b),
                                        ),
                                      );
                                    },
                                    icon: const Icon(Icons.qr_code),
                                    label: const Text('E-Ticket'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF1B4332),
                                      foregroundColor: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}