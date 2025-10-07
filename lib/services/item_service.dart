import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path/path.dart';
import 'auth_services.dart';
import '../model/item.dart';

class ItemService {
  static const String baseUrl = 'http://192.168.1.4:8000/api';

  // =======================
  // GET ALL ITEMS
  // =======================
  static Future<List<Item>> getItems() async {
    final url = Uri.parse('$baseUrl/items');
    try {
      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer ${AuthService.token}',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        final List data = decoded is List ? decoded : decoded['data'];
        return data.map((e) => Item.fromJson(e)).toList();
      } else {
        throw Exception('Failed to load items: ${response.statusCode}');
      }
    } catch (e) {
      print("❌ Error GET items: $e");
      rethrow;
    }
  }

  // =======================
  // GET ITEM BY ID
  // =======================
  static Future<Item> getItem(int id) async {
    final url = Uri.parse('$baseUrl/items/$id');
    try {
      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer ${AuthService.token}',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        final data = decoded['data'] ?? decoded;
        return Item.fromJson(data);
      } else {
        throw Exception('Failed to load item: ${response.statusCode}');
      }
    } catch (e) {
      print("❌ Error GET item $id: $e");
      rethrow;
    }
  }

  // =======================
  // CREATE ITEM + UPLOAD IMAGE
  // =======================
  static Future<bool> createItem(Item item, {File? image}) async {
    try {
      var uri = Uri.parse('$baseUrl/items');
      var request = http.MultipartRequest('POST', uri);
      request.headers['Authorization'] = 'Bearer ${AuthService.token}';
      request.headers['Accept'] = 'application/json';

      // Fields
      request.fields['nama_barang'] = item.namaBarang;
      request.fields['deskripsi'] = item.deskripsi ?? '';
      request.fields['latitude'] = item.latitude?.toString() ?? '';
      request.fields['longitude'] = item.longitude?.toString() ?? '';
      request.fields['status'] = item.status;

      // File
      if (image != null) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'foto',
            image.path,
            filename: basename(image.path),
          ),
        );
      }

      var response = await request.send();
      var respStr = await response.stream.bytesToString();
      print("⬅️ CREATE Status: ${response.statusCode}");
      print("⬅️ CREATE Response: $respStr");

      return response.statusCode == 201;
    } catch (e, stacktrace) {
      print("❌ Error CREATE item: $e");
      print("📌 Stacktrace: $stacktrace");
      return false;
    }
  }

  // =======================
  // UPDATE ITEM + UPLOAD IMAGE
  // =======================
  static Future<bool> updateItem(int id, Item item, {File? image}) async {
    try {
      var uri = Uri.parse('$baseUrl/items/$id');
      var request = http.MultipartRequest('POST', uri); 
      request.headers['Authorization'] = 'Bearer ${AuthService.token}';
      request.headers['Accept'] = 'application/json';

      // Laravel terima POST + _method=PUT
      request.fields['_method'] = 'PUT';
      request.fields['nama_barang'] = item.namaBarang;
      request.fields['deskripsi'] = item.deskripsi ?? '';
      request.fields['latitude'] = item.latitude?.toString() ?? '';
      request.fields['longitude'] = item.longitude?.toString() ?? '';
      request.fields['status'] = item.status;

      if (image != null) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'foto',
            image.path,
            filename: basename(image.path),
          ),
        );
      }

      var response = await request.send();
      var respStr = await response.stream.bytesToString();
      print("⬅️ UPDATE Status: ${response.statusCode}");
      print("⬅️ UPDATE Response: $respStr");

      return response.statusCode == 200;
    } catch (e, stacktrace) {
      print("❌ Error UPDATE item $id: $e");
      print("📌 Stacktrace: $stacktrace");
      return false;
    }
  }

  // =======================
  // DELETE ITEM
  // =======================
  static Future<bool> deleteItem(int id) async {
    final url = Uri.parse('$baseUrl/items/$id');
    try {
      final response = await http.delete(
        url,
        headers: {
          'Authorization': 'Bearer ${AuthService.token}',
          'Accept': 'application/json',
        },
      );

      print("⬅️ DELETE Status: ${response.statusCode}");
      print("⬅️ DELETE Response: ${response.body}");

      return response.statusCode == 200;
    } catch (e) {
      print("❌ Error DELETE item $id: $e");
      return false;
    }
  }
}
