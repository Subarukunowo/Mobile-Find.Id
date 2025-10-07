import 'dart:convert';
import 'package:http/http.dart' as http;

class LocationService {
  static Future<String> getCityFromLatLng(double latitude, double longitude) async {
    print("DEBUG >> Masuk ke getCityFromLatLng dengan lat=$latitude, lng=$longitude");

    try {
      // URL Nominatim (OpenStreetMap)
      final url = 'https://nominatim.openstreetmap.org/reverse?format=json&lat=$latitude&lon=$longitude';

      // Wajib: sertakan User-Agent yang valid
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'User-Agent': 'MyLostAndFoundApp/1.0 (risethunder7@gmail.com)',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        // Ambil kota (city/town/village) dari address
        final address = data['address'] as Map<String, dynamic>?;
        if (address != null) {
          // Coba ambil dalam urutan prioritas
          String? city = address['city'] ??
                         address['town'] ??
                         address['village'] ??
                         address['county'] ??
                         address['state'] ??
                         address['country'];

          if (city != null && city.isNotEmpty) {
            print("DEBUG >> Kota dari OSM: $city");
            return city;
          }
        }

        // Fallback: tampilkan alamat lengkap jika ada
        final displayName = data['display_name'] as String?;
        if (displayName != null && displayName.isNotEmpty) {
          // Ambil bagian pertama sebelum koma (biasanya kota)
          final firstPart = displayName.split(',').first.trim();
          print("DEBUG >> Fallback ke display_name: $firstPart");
          return firstPart;
        }

        print("DEBUG >> Tidak ada data lokasi ditemukan di OSM");
        return "Lokasi tidak ditemukan";
      } else {
        print("DEBUG >> OSM response error: ${response.statusCode}");
        return "Gagal mengambil lokasi (status: ${response.statusCode})";
      }
    } catch (e) {
      print("DEBUG >> ERROR reverse geocoding (OSM): $e");
      return "Error: ${e.toString()}";
    }
  }
}