import 'package:flutter/material.dart';
import '../../core/models/wisata_model.dart';

class WisataDetailPage extends StatelessWidget {
  final WisataModel wisata;
  final bool isSelected;
  final VoidCallback onTogglePilih;

  const WisataDetailPage({
    super.key,
    required this.wisata,
    required this.isSelected,
    required this.onTogglePilih,
  });

  // Info tambahan statis berdasarkan nama wisata
  Map<String, String> _getInfoLengkap(String namaWisata) {
    final nama = namaWisata.toLowerCase();
    if (nama.contains('sikunir')) {
      return {
        'jamBuka':
            '04.00 – 17.00 WIB (Paling ramai saat Golden Sunrise 04.30–06.00)',
        'tentang':
            'Bukit Sikunir terletak di Desa Sembungan (desa tertinggi di Pulau Jawa). Tempat ini terkenal sebagai spot terbaik menikmati matahari terbit keemasan dengan latar belakang Gunung Sindoro, Sumbing, Merbabu, dan Merapi.',
        'fasilitas':
            'Area parkir luas, warung makan, musala, toilet, dan jalur trekking tangga.',
        'asset': 'assets/images/bukit_sikunir.jpg',
      };
    } else if (nama.contains('arjuna')) {
      return {
        'jamBuka': '07.00 – 17.00 WIB',
        'tentang':
            'Kompleks Candi Arjuna adalah peninggalan sejarah Hindu kuno abad ke-8 yang terletak di dataran tinggi Dieng. Area ini menawarkan arsitektur candi klasik yang terawat dengan latar padang rumput hijau dan kabut tipis khas pegunungan.',
        'fasilitas':
            'Lahan parkir, pusat informasi, toilet, area foto, dan pemandu sejarah.',
        'asset': 'assets/images/candi_arjuna.jpg',
      };
    } else if (nama.contains('sikidang')) {
      return {
        'jamBuka': '07.00 – 17.00 WIB',
        'tentang':
            'Kawah Sikidang merupakan kawah vulkanik aktif dengan aktivitas lumpur belerang yang terus berpindah-pindah tempat seperti kijang. Dilengkapi jembatan kayu ikonik yang aman bagi wisatawan untuk menikmati pemandangan kawah dari dekat.',
        'fasilitas':
            'Jembatan kayu, parkir, toko suvenir, wahana foto, toilet, dan masker belerang.',
        'asset': 'assets/images/kawah_sikidang.jpg',
      };
    } else if (nama.contains('telaga warna')) {
      return {
        'jamBuka': '07.00 – 17.00 WIB',
        'tentang':
            'Telaga Warna adalah telaga vulkanik unik di Dieng yang airnya dapat berubah-ubah warna (hijau, kuning, hingga biru kehijauan) akibat pantulan cahaya matahari dan kandungan belerang yang tinggi di dalam air.',
        'fasilitas':
            'Gardu pandang, jalur jalan kaki, parkir, musala, toilet, dan warung.',
        'asset': 'assets/images/telaga_warna.jpg',
      };
    }
    return {
      'jamBuka': '07.00 – 17.00 WIB',
      'tentang': wisata.deskripsi,
      'fasilitas': 'Area parkir, toilet, dan warung wisata.',
      'asset': 'assets/images/dieng_hero.jpg',
    };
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

  Widget _buildHeaderImage(String assetPath) {
    return Image.asset(
      assetPath,
      height: 240,
      width: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) {
        if (wisata.gambar.trim().isNotEmpty &&
            wisata.gambar.trim().startsWith('http')) {
          return Image.network(
            wisata.gambar.trim(),
            height: 240,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => _placeholderGambar(),
          );
        }
        return _placeholderGambar();
      },
    );
  }

  Widget _placeholderGambar() {
    return Container(
      height: 240,
      color: Colors.grey.shade200,
      child: const Center(
        child: Icon(Icons.landscape, size: 64, color: Colors.grey),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final info = _getInfoLengkap(wisata.namaWisata);

    return Scaffold(
      appBar: AppBar(
        title: Text(wisata.namaWisata),
        backgroundColor: const Color(0xFF1B4332),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeaderImage(info['asset']!),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          wisata.namaWisata,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1B4332),
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFD8F3DC),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          wisata.kategori,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1B4332),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${_formatRupiah(wisata.harga)} / orang',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1B4332),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Divider(),
                  const SizedBox(height: 12),

                  // Jam Operasional
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.access_time, color: Color(0xFF1B4332)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Jam Operasional',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 2),
                            Text(info['jamBuka']!),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Tentang Wisata
                  const Text(
                    'Tentang Wisata',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1B4332),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    info['tentang']!,
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.5,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Fasilitas
                  const Text(
                    'Fasilitas Tersedia',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1B4332),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    info['fasilitas']!,
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.5,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            height: 48,
            child: ElevatedButton.icon(
              onPressed: () {
                onTogglePilih();
                Navigator.pop(context);
              },
              icon: Icon(
                isSelected ? Icons.remove_circle_outline : Icons.check_circle,
              ),
              label: Text(
                isSelected ? 'Batalkan Pilihan' : 'Pilih Wisata Ini',
                style: const TextStyle(fontSize: 16),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    isSelected ? Colors.red.shade700 : const Color(0xFF1B4332),
                foregroundColor: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}