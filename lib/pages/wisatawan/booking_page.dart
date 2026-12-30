import 'package:flutter/material.dart';
import '../../core/models/pemandu_model.dart';
import '../../core/models/user_model.dart';
import '../../core/models/wisata_model.dart';
import '../../core/services/supabase_service.dart';
import 'eticket_page.dart';

class BookingPage extends StatefulWidget {
  final UserModel user;
  final List<WisataModel> wisataList;

  const BookingPage({
    super.key,
    required this.user,
    required this.wisataList,
  });

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  final SupabaseService _service = SupabaseService();

  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  String _selectedJam = '08:00:00';
  int _jumlahOrang = 1;
  String _metodePembayaran = 'QRIS';

  List<PemanduModel> _pemanduTersedia = [];
  PemanduModel? _selectedPemandu;
  bool _loadingPemandu = false;
  bool _isSubmitting = false;

  final List<String> _jamList = const [
    '08:00:00',
    '10:00:00',
    '13:00:00',
    '15:00:00',
  ];

  final List<String> _metodeList = const [
    'QRIS',
    'Transfer Bank',
    'E-Wallet',
  ];

  String get _formattedDate {
    final y = _selectedDate.year.toString().padLeft(4, '0');
    final m = _selectedDate.month.toString().padLeft(2, '0');
    final d = _selectedDate.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  // Total harga seluruh wisata terpilih per 1 orang
  int get _subtotalPerOrang {
    return widget.wisataList.fold(0, (sum, w) => sum + w.harga);
  }

  // Total akhir = subtotal semua wisata x jumlah wisatawan
  int get _totalHarga => _subtotalPerOrang * _jumlahOrang;

  // Gabungan nama seluruh wisata untuk disimpan ke kolom daftar_wisata
  String get _daftarWisataText {
    return widget.wisataList.map((w) => w.namaWisata).join(', ');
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
  void initState() {
    super.initState();
    _cekPemanduTersedia();
  }

  Future<void> _cekPemanduTersedia() async {
    setState(() {
      _loadingPemandu = true;
      _selectedPemandu = null;
    });
    try {
      final list = await _service.getPemanduTersedia(
        tanggal: _formattedDate,
        jam: _selectedJam,
      );
      if (!mounted) return;
      setState(() {
        _pemanduTersedia = list;
        if (list.isNotEmpty) {
          _selectedPemandu = list.first;
        }
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memuat pemandu: $e'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } finally {
      if (mounted) setState(() => _loadingPemandu = false);
    }
  }

  Future<void> _pilihTanggal() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() => _selectedDate = picked);
      _cekPemanduTersedia();
    }
  }

  Future<void> _prosesBooking() async {
    if (_selectedPemandu == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tidak ada pemandu tersedia pada jadwal tersebut.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final booking = await _service.buatBooking(
        userId: widget.user.id,
        pemanduId: _selectedPemandu!.id,
        namaPemesan: widget.user.nama,
        namaPemandu: _selectedPemandu!.namaPemandu,
        daftarWisata: _daftarWisataText,
        tanggalKunjungan: _formattedDate,
        jamKunjungan: _selectedJam,
        jumlahOrang: _jumlahOrang,
        totalHarga: _totalHarga,
        metodePembayaran: _metodePembayaran,
      );
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => EticketPage(booking: booking),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal membuat pemesanan: $e'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pesan Tiket Wisata'),
        backgroundColor: const Color(0xFF1B4332),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Daftar Semua Wisata yang Dipilih
            Card(
              color: const Color(0xFFD8F3DC),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${widget.wisataList.length} Destinasi Wisata Dipilih',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1B4332),
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...widget.wisataList.map(
                      (w) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '• ${w.namaWisata}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF1B4332),
                                    ),
                                  ),
                                  Text(
                                    '  Kategori: ${w.kategori}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF1B4332),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '${_formatRupiah(w.harga)} / orang',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF1B4332),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Divider(color: Color(0xFF1B4332)),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Subtotal per orang',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1B4332),
                          ),
                        ),
                        Text(
                          _formatRupiah(_subtotalPerOrang),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1B4332),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Tanggal Kunjungan
            const Text(
              'Tanggal Kunjungan',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: _pilihTanggal,
              child: InputDecorator(
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.calendar_today),
                ),
                child: Text(_formattedDate),
              ),
            ),
            const SizedBox(height: 16),

            // Jam Kunjungan
            const Text(
              'Jam Kunjungan',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _selectedJam,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.access_time),
              ),
              items: _jamList
                  .map(
                    (jam) => DropdownMenuItem(
                      value: jam,
                      child: Text(jam.substring(0, 5)),
                    ),
                  )
                  .toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() => _selectedJam = val);
                  _cekPemanduTersedia();
                }
              },
            ),
            const SizedBox(height: 16),

            // Pilih Pemandu (Anti-Bentrok)
            const Text(
              'Pilih Pemandu Tersedia',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            if (_loadingPemandu)
              const Padding(
                padding: EdgeInsets.all(12),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_pemanduTersedia.isEmpty)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  border: Border.all(color: Colors.red.shade200),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Semua pemandu sudah penuh pada jadwal ini. Silakan pilih tanggal atau jam lain.',
                  style: TextStyle(color: Colors.red),
                ),
              )
            else
              DropdownButtonFormField<PemanduModel>(
                initialValue: _selectedPemandu,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person_pin),
                ),
                items: _pemanduTersedia
                    .map(
                      (p) => DropdownMenuItem(
                        value: p,
                        child: Text(p.namaPemandu),
                      ),
                    )
                    .toList(),
                onChanged: (val) => setState(() => _selectedPemandu = val),
              ),
            const SizedBox(height: 16),

            // Jumlah Orang
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Jumlah Wisatawan',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Row(
                  children: [
                    IconButton(
                      onPressed: _jumlahOrang > 1
                          ? () => setState(() => _jumlahOrang--)
                          : null,
                      icon: const Icon(Icons.remove_circle_outline),
                    ),
                    Text(
                      '$_jumlahOrang',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      onPressed: () => setState(() => _jumlahOrang++),
                      icon: const Icon(Icons.add_circle_outline),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Metode Pembayaran
            const Text(
              'Metode Pembayaran',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _metodePembayaran,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.payment),
              ),
              items: _metodeList
                  .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => _metodePembayaran = val);
              },
            ),
            const SizedBox(height: 24),

            // Ringkasan Total
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total Pembayaran',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Text(
                  _formatRupiah(_totalHarga),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1B4332),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Tombol Bayar & Terbitkan E-Ticket
            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: (_isSubmitting || _pemanduTersedia.isEmpty)
                    ? null
                    : _prosesBooking,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1B4332),
                  foregroundColor: Colors.white,
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'Bayar & Buat E-Ticket QR',
                        style: TextStyle(fontSize: 16),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}