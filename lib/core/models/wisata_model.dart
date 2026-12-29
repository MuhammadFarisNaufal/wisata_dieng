class WisataModel {
  final int id;
  final String namaWisata;
  final String kategori;
  final int harga;
  final String deskripsi;
  final String gambar;

  WisataModel({
    required this.id,
    required this.namaWisata,
    required this.kategori,
    required this.harga,
    required this.deskripsi,
    required this.gambar,
  });

  factory WisataModel.fromJson(Map<String, dynamic> json) {
    return WisataModel(
      id: json['id'] as int,
      namaWisata: json['nama_wisata'] as String,
      kategori: json['kategori'] as String,
      harga: json['harga'] as int,
      deskripsi: (json['deskripsi'] ?? '') as String,
      gambar: (json['gambar'] ?? '') as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nama_wisata': namaWisata,
      'kategori': kategori,
      'harga': harga,
      'deskripsi': deskripsi,
      'gambar': gambar,
    };
  }
}