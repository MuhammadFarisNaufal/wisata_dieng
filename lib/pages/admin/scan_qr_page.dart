import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../core/models/booking_model.dart';
import '../../core/services/supabase_service.dart';

class ScanQrPage extends StatefulWidget {
  const ScanQrPage({super.key});

  @override
  State<ScanQrPage> createState() => _ScanQrPageState();
}

class _ScanQrPageState extends State<ScanQrPage> {
  final SupabaseService _service = SupabaseService();
  final _kodeCtrl = TextEditingController();
  bool _isLoading = false;
  BookingModel? _hasilBooking;
  String? _pesanHasil;
  bool _berhasil = false;

  @override
  void dispose() {
    _kodeCtrl.dispose();
    super.dispose();
  }

  Future<void> _validasiQr() async {
    final kode = _kodeCtrl.text.trim();
    if (kode.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Masukkan kode QR terlebih dahulu')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _hasilBooking = null;
      _pesanHasil = null;
    });

    try {
      final res = await _service.validasiDanCheckInQr(kode);
      if (!mounted) return;

      if (res == null) {
        setState(() {
          _berhasil = false;
          _pesanHasil = 'Kode QR "$kode" tidak ditemukan di database.';
        });
      } else if (res.status == 'Check-in') {
        setState(() {
          _berhasil = true;
          _hasilBooking = res;
          _pesanHasil = 'Validasi berhasil! Status tiket sekarang: Check-in.';
        });
      } else {
        setState(() {
          _berhasil = false;
          _hasilBooking = res;
          _pesanHasil =
              'Tiket tidak bisa di-check-in. Status saat ini: ${res.status}.';
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _berhasil = false;
        _pesanHasil = 'Gagal memvalidasi QR: $e';
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _bukaKameraScanner() async {
    final String? hasilScan = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (context) => const _KameraScannerScreen(),
      ),
    );

    if (hasilScan != null && hasilScan.isNotEmpty) {
      _kodeCtrl.text = hasilScan;
      await _validasiQr();
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(
            Icons.qr_code_scanner,
            size: 72,
            color: Color(0xFF1B4332),
          ),
          const SizedBox(height: 12),
          const Text(
            'Validasi & Check-in E-Ticket QR',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          const Text(
            'Pindai QR Code dengan kamera atau masukkan kode QR secara manual (contoh: DIENG-1734567890).',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.black54),
          ),
          const SizedBox(height: 20),

          // Tombol Buka Kamera Scanner
          SizedBox(
            height: 48,
            child: ElevatedButton.icon(
              onPressed: _isLoading ? null : _bukaKameraScanner,
              icon: const Icon(Icons.camera_alt),
              label: const Text('Scan QR dengan Kamera'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2D6A4F),
                foregroundColor: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Row(
            children: [
              Expanded(child: Divider()),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  'atau input manual',
                  style: TextStyle(color: Colors.black54, fontSize: 12),
                ),
              ),
              Expanded(child: Divider()),
            ],
          ),
          const SizedBox(height: 16),

          // Input Manual
          TextField(
            controller: _kodeCtrl,
            decoration: const InputDecoration(
              labelText: 'Kode QR E-Ticket',
              prefixIcon: Icon(Icons.confirmation_number_outlined),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 48,
            child: ElevatedButton.icon(
              onPressed: _isLoading ? null : _validasiQr,
              icon: const Icon(Icons.verified),
              label: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text('Validasi & Check-in'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1B4332),
                foregroundColor: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 24),
          if (_pesanHasil != null)
            Card(
              color: _berhasil ? const Color(0xFFD8F3DC) : Colors.red.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _pesanHasil!,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: _berhasil
                            ? const Color(0xFF1B4332)
                            : Colors.red.shade900,
                      ),
                    ),
                    if (_hasilBooking != null) ...[
                      const Divider(height: 20),
                      Text('Kode QR: ${_hasilBooking!.kodeQr}'),
                      Text('Pemesan: ${_hasilBooking!.namaPemesan}'),
                      Text('Wisata: ${_hasilBooking!.daftarWisata}'),
                      Text('Pemandu: ${_hasilBooking!.namaPemandu ?? '-'}'),
                      Text(
                        'Jadwal: ${_hasilBooking!.tanggalKunjungan} • ${_hasilBooking!.jamKunjungan}',
                      ),
                      Text('Jumlah: ${_hasilBooking!.jumlahOrang} orang'),
                      Text('Status: ${_hasilBooking!.status}'),
                    ],
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Layar kamera terpisah untuk memindai QR Code
class _KameraScannerScreen extends StatefulWidget {
  const _KameraScannerScreen();

  @override
  State<_KameraScannerScreen> createState() => _KameraScannerScreenState();
}

class _KameraScannerScreenState extends State<_KameraScannerScreen> {
  final MobileScannerController _controller = MobileScannerController();
  bool _sudahTerbaca = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Arahkan ke QR E-Ticket'),
        backgroundColor: const Color(0xFF1B4332),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.flash_on),
            onPressed: () => _controller.toggleTorch(),
          ),
          IconButton(
            icon: const Icon(Icons.cameraswitch),
            onPressed: () => _controller.switchCamera(),
          ),
        ],
      ),
      body: MobileScanner(
        controller: _controller,
        onDetect: (BarcodeCapture capture) {
          if (_sudahTerbaca) return;
          final String? rawValue = capture.barcodes.firstOrNull?.rawValue;
          if (rawValue != null && rawValue.isNotEmpty) {
            _sudahTerbaca = true;
            Navigator.pop(context, rawValue);
          }
        },
      ),
    );
  }
}