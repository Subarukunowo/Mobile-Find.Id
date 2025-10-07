class Item {
  final int id;
  final int userId;
  final String namaBarang;
  final String? deskripsi;
  final double? latitude;
  final double? longitude;
  final String status;
  final String? foto;

  Item({
    required this.id,
    required this.userId,
    required this.namaBarang,
    this.deskripsi,
    this.latitude,
    this.longitude,
    required this.status,
    this.foto,
  });

  factory Item.fromJson(Map<String, dynamic> json) {
    return Item(
      id: json['id'] != null ? int.tryParse(json['id'].toString()) ?? 0 : 0,
      userId: json['user_id'] != null ? int.tryParse(json['user_id'].toString()) ?? 0 : 0,
      namaBarang: json['nama_barang']?.toString() ?? '',
      deskripsi: json['deskripsi']?.toString(),
      latitude: json['latitude'] != null
          ? double.tryParse(json['latitude'].toString())
          : null,
      longitude: json['longitude'] != null
          ? double.tryParse(json['longitude'].toString())
          : null,
      status: json['status']?.toString() ?? '',
      foto: json['foto']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'nama_barang': namaBarang,
      'deskripsi': deskripsi,
      'latitude': latitude,
      'longitude': longitude,
      'status': status,
      'foto': foto,
    };
  }

 String get fotoUrl {
  final fotoValue = foto; // simpan ke variabel lokal non-null-aware

  // Jika null atau kosong
  if (fotoValue == null || fotoValue.isEmpty) {
    return "http://192.168.1.4:8000/storage/images/default.jpg";
  }

  // Cek isi string tanpa !
  if (fotoValue.startsWith("http")) {
    return fotoValue;
  }

  if (fotoValue.startsWith("storage/")) {
    return "http://192.168.1.4:8000/$fotoValue";
  }

  return "http://192.168.1.4:8000/storage/images/$fotoValue";
}
}