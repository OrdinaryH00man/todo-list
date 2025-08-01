class Kegiatan {
  final int? id;
  final String nama;
  final String? deskripsi;
  final DateTime createdAt;
  final DateTime? jadwal;

  Kegiatan({
    this.id,
    required this.nama,
    this.deskripsi,
    required this.createdAt,
    this.jadwal,
  });

  factory Kegiatan.fromMap(Map<String, dynamic> map) {
    return Kegiatan(
      id: map['id'] as int?,
      nama: map['nama'] as String,
      deskripsi: map['deskripsi'] as String?,
      createdAt: DateTime.parse(map['createdAt'] as String),
      jadwal: map['jadwal'] != null ? DateTime.tryParse(map['jadwal']) : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'nama': nama,
      'deskripsi': deskripsi,
      'createdAt': createdAt.toIso8601String(),
      'jadwal': jadwal?.toIso8601String(),
    };
  }
}
