import 'package:flutter/material.dart';
import '../../../model/item.dart';
import '../../../services/location_services.dart';
import 'edit_item_screen.dart';

class DetailItemScreen extends StatefulWidget {
  final Item item;

  const DetailItemScreen({super.key, required this.item});

  @override
  State<DetailItemScreen> createState() => _DetailItemScreenState();
}

class _DetailItemScreenState extends State<DetailItemScreen> {
  late Item item; // ⬅️ jadikan state biar bisa diupdate
  String? address;

  @override
  void initState() {
    super.initState();
    item = widget.item;
    _loadAddress();
  }

  Future<void> _loadAddress() async {
    final lat = item.latitude;
    final lng = item.longitude;

    if (lat != null && lng != null) {
      final result = await LocationService.getCityFromLatLng(lat, lng);
      if (mounted) setState(() => address = result);
    } else {
      if (mounted) setState(() => address = "Lokasi tidak tersedia");
    }
  }

  void _goToEdit() async {
    final updated = await Navigator.push<Item>(
      context,
      MaterialPageRoute(
        builder: (_) => EditItemScreen(item: item),
      ),
    );

    if (updated != null) {
      setState(() {
        item = updated; // ⬅️ langsung pakai item baru
      });
      _loadAddress(); // refresh alamat sesuai latitude/longitude baru
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121814),
      appBar: AppBar(
        title: Text(
          item.namaBarang,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF234D20),
        elevation: 0,
        actions: [
          TextButton(
            onPressed: _goToEdit,
            child: const Text(
              "Edit",
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 📌 Foto barang
            if (item.foto != null && item.foto!.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.network(
                  item.fotoUrl,
                  height: 220,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    height: 220,
                    color: Colors.grey.shade300,
                    child: const Icon(
                      Icons.broken_image,
                      size: 80,
                      color: Colors.grey,
                    ),
                  ),
                ),
              ),

            const SizedBox(height: 20),

            // 📌 Card info detail barang
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.namaBarang,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF234D20),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      item.deskripsi ?? "Tidak ada deskripsi",
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    const Divider(height: 24),
                    Row(
                      children: [
                        const Icon(Icons.info, color: Colors.green),
                        const SizedBox(width: 8),
                        Text(
                          "Status: ${item.status}",
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.location_on, color: Colors.red),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            "Lokasi: ${address ?? 'Memuat lokasi...'}",
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
