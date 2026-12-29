import 'package:flutter/material.dart';
import '../../core/models/user_model.dart';
import '../../core/models/wisata_model.dart';
import '../../core/services/supabase_service.dart';
import '../admin/admin_home_page.dart';
import '../auth/login_page.dart';
import '../pengelola/pengelola_home_page.dart';
import 'booking_page.dart';
import 'riwayat_page.dart';
import 'wisata_detail_page.dart';

class KatalogPage extends StatefulWidget {
  const KatalogPage({super.key});

  @override
  State<KatalogPage> createState() => _KatalogPageState();
}

class _KatalogPageState extends State<KatalogPage> {
  final _service = SupabaseService();
  final List _kategoriList = const [
    'Semua',
    'Alam',
    'Budaya',
    'Kawah',
    'Telaga',
  ];

  String _selectedKategori = 'Semua';
  bool _isLoading = true;
  String? _errorMsg;
  List _daftarWisata = [];

  // Menyimpan daftar ID wisata yang dipilih (multiple choice)
  final Set<int> _selectedIds = {};

  UserModel? _currentUser;

  @override
  void initState() {
    super.initState();
    _loadWisata();
  }

  Future<void> _loadWisata() async {
    setState(() {
      _isLoading = true;
      _errorMsg = null;
    });
    try {
      final data = await _service.getWisata(kategori: _selectedKategori);
      if (!mounted) return;
      setState(() => _daftarWisata = data);
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorMsg = 'Gagal memuat wisata: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  List<WisataModel> get _wisataTerpilih {
    return _daftarWisata
        .whereType<WisataModel>()
        .where((w) => _selectedIds.contains(w.id))
        .toList();
  }

  int get _totalHargaTerpilih {
    return _wisataTerpilih.fold(0, (sum, w) => sum + w.harga);
  }

  void _togglePilih(WisataModel wisata) {
    setState(() {
      if (_selectedIds.contains(wisata.id)) {
        _selectedIds.remove(wisata.id);
      } else {
        _selectedIds.add(wisata.id);
      }
    });
  }

  Future<UserModel?> _tampilkanLoginOverlay() async {
    final user = await showModalBottomSheet<UserModel>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const LoginPage(isOverlay: true),
    );

    if (user != null && mounted) {
      setState(() => _currentUser = user);
      if (user.role == 'admin_pokdarwis') {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => AdminHomePage(user: user)),
        );
      } else if (user.role == 'pengelola_usaha') {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => PengelolaHomePage(user: user)),
        );
      }
    }
    return user;
  }

  Future<void> _handleLanjutBooking() async {
    final terpilih = _wisataTerpilih;
    if (terpilih.isEmpty) return;

    UserModel? user = _currentUser;

    // Jika belum login, munculkan overlay login terlebih dahulu
    if (user == null) {
      user = await _tampilkanLoginOverlay();
      if (user == null || !mounted) return;
      if (user.role != 'wisatawan') return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BookingPage(
          user: user!,
          wisataList: terpilih,
        ),
      ),
    );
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

  // Pencocokan gambar lokal dari folder assets/images/ berdasarkan nama wisata
  String _getAssetPath(String namaWisata) {
    final nama = namaWisata.toLowerCase();
    if (nama.contains('sikidang')) return 'assets/images/kawah_sikidang.jpg';
    if (nama.contains('sikunir')) return 'assets/images/bukit_sikunir.jpg';
    if (nama.contains('arjuna')) return 'assets/images/candi_arjuna.jpg';
    if (nama.contains('telaga warna')) return 'assets/images/telaga_warna.jpg';
    return 'assets/images/dieng_hero.jpg';
  }

  Widget _buildGambar(WisataModel wisata) {
    final assetPath = _getAssetPath(wisata.namaWisata);

    return Image.asset(
      assetPath,
      height: 160,
      width: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) {
        if (wisata.gambar.trim().isNotEmpty &&
            wisata.gambar.trim().startsWith('http')) {
          return Image.network(
            wisata.gambar.trim(),
            height: 160,
            width: double.infinity,
            fit: BoxFit.cover,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return Container(
                height: 160,
                color: Colors.grey.shade200,
                child: const Center(child: CircularProgressIndicator()),
              );
            },
            errorBuilder: (_, _, _) => _placeholderGambar(),
          );
        }
        return _placeholderGambar();
      },
    );
  }

  Widget _placeholderGambar() {
    return Container(
      height: 160,
      color: Colors.grey.shade200,
      child: const Center(
        child: Icon(Icons.landscape, size: 48, color: Colors.grey),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final jumlahDipilih = _selectedIds.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Wisata Dieng Kulon'),
        backgroundColor: const Color(0xFF1B4332),
        foregroundColor: Colors.white,
        actions: [
          if (_currentUser != null && _currentUser!.role == 'wisatawan')
            IconButton(
              icon: const Icon(Icons.history),
              tooltip: 'Riwayat Tiket',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => RiwayatPage(user: _currentUser!),
                  ),
                );
              },
            ),
          IconButton(
            icon: Icon(_currentUser == null ? Icons.login : Icons.logout),
            tooltip: _currentUser == null ? 'Masuk' : 'Keluar',
            onPressed: () async {
              if (_currentUser == null) {
                await _tampilkanLoginOverlay();
              } else {
                setState(() => _currentUser = null);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Berhasil keluar akun.')),
                );
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter Kategori
          SizedBox(
            height: 52,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              itemCount: _kategoriList.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final kat = _kategoriList[index] as String;
                final isSelected = kat == _selectedKategori;
                return ChoiceChip(
                  label: Text(kat),
                  selected: isSelected,
                  selectedColor: const Color(0xFF1B4332),
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : Colors.black87,
                  ),
                  onSelected: (_) {
                    setState(() => _selectedKategori = kat);
                    _loadWisata();
                  },
                );
              },
            ),
          ),
          const Divider(height: 1),
          // Daftar Destinasi (Multiple Choice + Klik Kartu untuk Detail)
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _errorMsg != null
                    ? Center(child: Text(_errorMsg!))
                    : _daftarWisata.isEmpty
                        ? const Center(child: Text('Belum ada data wisata.'))
                        : RefreshIndicator(
                            onRefresh: _loadWisata,
                            child: ListView.builder(
                              padding: const EdgeInsets.all(14),
                              itemCount: _daftarWisata.length,
                              itemBuilder: (context, index) {
                                final wisata =
                                    _daftarWisata[index] as WisataModel;
                                final isSelected =
                                    _selectedIds.contains(wisata.id);

                                return Card(
                                  margin: const EdgeInsets.only(bottom: 14),
                                  clipBehavior: Clip.antiAlias,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    side: BorderSide(
                                      color: isSelected
                                          ? const Color(0xFF1B4332)
                                          : Colors.transparent,
                                      width: 2,
                                    ),
                                  ),
                                  child: InkWell(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => WisataDetailPage(
                                            wisata: wisata,
                                            isSelected: isSelected,
                                            onTogglePilih: () =>
                                                _togglePilih(wisata),
                                          ),
                                        ),
                                      );
                                    },
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        Stack(
                                          children: [
                                            _buildGambar(wisata),
                                            Positioned(
                                              top: 10,
                                              right: 10,
                                              child: CircleAvatar(
                                                radius: 16,
                                                backgroundColor: isSelected
                                                    ? const Color(0xFF1B4332)
                                                    : Colors.white70,
                                                child: Icon(
                                                  isSelected
                                                      ? Icons.check
                                                      : Icons.add,
                                                  size: 20,
                                                  color: isSelected
                                                      ? Colors.white
                                                      : const Color(0xFF1B4332),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.all(14),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Expanded(
                                                    child: Text(
                                                      wisata.namaWisata,
                                                      style: const TextStyle(
                                                        fontSize: 17,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                    ),
                                                  ),
                                                  Text(
                                                    _formatRupiah(wisata.harga),
                                                    style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: Color(0xFF1B4332),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 6),
                                              Text(
                                                wisata.deskripsi,
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  color: Colors.black54,
                                                ),
                                              ),
                                              const SizedBox(height: 12),
                                              SizedBox(
                                                width: double.infinity,
                                                child: OutlinedButton.icon(
                                                  onPressed: () =>
                                                      _togglePilih(wisata),
                                                  icon: Icon(
                                                    isSelected
                                                        ? Icons.check_circle
                                                        : Icons.add_circle_outline,
                                                  ),
                                                  label: Text(
                                                    isSelected
                                                        ? 'Terpilih (Ketuk untuk Batal)'
                                                        : 'Pilih Wisata',
                                                  ),
                                                  style:
                                                      OutlinedButton.styleFrom(
                                                    backgroundColor: isSelected
                                                        ? const Color(0xFFD8F3DC)
                                                        : null,
                                                    foregroundColor:
                                                        const Color(0xFF1B4332),
                                                    side: const BorderSide(
                                                      color: Color(0xFF1B4332),
                                                    ),
                                                  ),
                                                ),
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
                          ),
          ),
        ],
      ),
      // Bar Ringkasan & Tombol Lanjut Booking di bawah layar
      bottomNavigationBar: jumlahDipilih == 0
          ? null
          : SafeArea(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 8,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$jumlahDipilih Wisata Dipilih',
                            style: const TextStyle(
                              fontSize: 13,
                              color: Colors.black54,
                            ),
                          ),
                          Text(
                            _formatRupiah(_totalHargaTerpilih),
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1B4332),
                            ),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: _handleLanjutBooking,
                      icon: const Icon(Icons.confirmation_number),
                      label: const Text('Lanjut Booking'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1B4332),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}