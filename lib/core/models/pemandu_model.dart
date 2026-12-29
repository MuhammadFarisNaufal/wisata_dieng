class PemanduModel {
  final int id;
  final String namaPemandu;
  final String noHp;
  final String spesialisasi;
  final String status; // 'Tersedia' | 'Bertugas' | 'Nonaktif'

  PemanduModel({
    required this.id,
    required this.namaPemandu,
    required this.noHp,
    required this.spesialisasi,
    required this.status,
  });

  factory PemanduModel.fromJson(Map<String, dynamic> json) {
    return PemanduModel(
      id: json['id'] as int,
      namaPemandu: json['nama_pemandu'] as String,
      noHp: json['no_hp'] as String,
      spesialisasi: (json['spesialisasi'] ?? '') as String,
      status: (json['status'] ?? 'Tersedia') as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nama_pemandu': namaPemandu,
      'no_hp': noHp,
      'spesialisasi': spesialisasi,
      'status': status,
    };
  }
}