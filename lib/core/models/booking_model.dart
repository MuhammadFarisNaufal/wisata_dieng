class BookingModel {
  final int id;
  final int userId;
  final int? pemanduId;
  final String kodeQr;
  final String namaPemesan;
  final String? namaPemandu;
  final String daftarWisata;
  final String tanggalKunjungan; // Format: YYYY-MM-DD
  final String jamKunjungan;     // Format: HH:mm:ss
  final int jumlahOrang;
  final int totalHarga;
  final String metodePembayaran;
  final String status; // 'Menunggu Pembayaran' | 'Lunas' | 'Check-in' | 'Dibatalkan'

  BookingModel({
    required this.id,
    required this.userId,
    this.pemanduId,
    required this.kodeQr,
    required this.namaPemesan,
    this.namaPemandu,
    required this.daftarWisata,
    required this.tanggalKunjungan,
    required this.jamKunjungan,
    required this.jumlahOrang,
    required this.totalHarga,
    required this.metodePembayaran,
    required this.status,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      id: json['id'] as int,
      userId: json['user_id'] as int,
      pemanduId: json['pemandu_id'] as int?,
      kodeQr: json['kode_qr'] as String,
      namaPemesan: json['nama_pemesan'] as String,
      namaPemandu: json['nama_pemandu'] as String?,
      daftarWisata: json['daftar_wisata'] as String,
      tanggalKunjungan: json['tanggal_kunjungan'].toString(),
      jamKunjungan: json['jam_kunjungan'].toString(),
      jumlahOrang: json['jumlah_orang'] as int,
      totalHarga: json['total_harga'] as int,
      metodePembayaran: json['metode_pembayaran'] as String,
      status: json['status'] as String,
    );
  }
}