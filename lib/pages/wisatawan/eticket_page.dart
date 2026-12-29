import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../core/models/booking_model.dart';

class EticketPage extends StatelessWidget {
  final BookingModel booking;

  const EticketPage({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('E-Ticket Digital'),
        backgroundColor: const Color(0xFF1B4332),
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'E-TICKET WISATA DIENG KULON',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1B4332),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: booking.status == 'Dibatalkan'
                          ? Colors.red.shade100
                          : const Color(0xFFD8F3DC),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      booking.status,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: booking.status == 'Dibatalkan'
                            ? Colors.red.shade900
                            : const Color(0xFF1B4332),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  QrImageView(
                    data: booking.kodeQr,
                    version: QrVersions.auto,
                    size: 200,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    booking.kodeQr,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                  const Divider(height: 32),
                  _rowDetail('Pemesan', booking.namaPemesan),
                  _rowDetail('Wisata', booking.daftarWisata),
                  _rowDetail('Pemandu', booking.namaPemandu ?? '-'),
                  _rowDetail('Tanggal', booking.tanggalKunjungan),
                  _rowDetail('Jam', booking.jamKunjungan),
                  _rowDetail('Jumlah Orang', '${booking.jumlahOrang} orang'),
                  _rowDetail('Pembayaran', booking.metodePembayaran),
                  _rowDetail('Total Harga', 'Rp ${booking.totalHarga}'),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1B4332),
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Selesai'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _rowDetail(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.black54)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}