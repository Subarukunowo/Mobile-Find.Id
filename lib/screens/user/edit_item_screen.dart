import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../model/item.dart';
import '../../services/item_service.dart';

class EditItemScreen extends StatefulWidget {
  final Item item;

  const EditItemScreen({Key? key, required this.item}) : super(key: key);

  @override
  State<EditItemScreen> createState() => _EditItemScreenState();
}

class _EditItemScreenState extends State<EditItemScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _namaController;
  late TextEditingController _deskripsiController;
  String? _status;

  File? _pickedImage;
  LatLng? _pickedLocation;

  @override
  void initState() {
    super.initState();
    _namaController = TextEditingController(text: widget.item.namaBarang);
    _deskripsiController =
        TextEditingController(text: widget.item.deskripsi ?? '');
    _status = widget.item.status;

    if (widget.item.latitude != null && widget.item.longitude != null) {
      _pickedLocation = LatLng(widget.item.latitude!, widget.item.longitude!);
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    _deskripsiController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _pickedImage = File(picked.path);
      });
    }
  }

  Future<void> _saveItem() async {
    if (!_formKey.currentState!.validate()) return;

    final updatedItem = Item(
      id: widget.item.id,
      namaBarang: _namaController.text.trim(),
      deskripsi: _deskripsiController.text.trim(),
      latitude: _pickedLocation?.latitude,
      longitude: _pickedLocation?.longitude,
      status: _status ?? 'lost',
      foto: widget.item.foto, // kalau user tidak ganti gambar
      userId: widget.item.userId,
    );

    final success = await ItemService.updateItem(
      widget.item.id,
      updatedItem,
      image: _pickedImage,
    );

    if (success && mounted) {
      Navigator.pop(context, updatedItem);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Item berhasil diperbarui ✅")),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Gagal memperbarui item ❌")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121814), // 🔥 latar belakang jadi hitam
      appBar: AppBar(
        title: const Text("Edit Item"),
        backgroundColor: const Color(0xFF1B4D1B), // supaya nyatu dengan tema hitam
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveItem,
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _namaController,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: "Nama Barang",
                  labelStyle: TextStyle(color: Colors.white70),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.white70),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.greenAccent),
                  ),
                ),
                validator: (value) =>
                    value == null || value.isEmpty ? "Nama wajib diisi" : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _deskripsiController,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: "Deskripsi",
                  labelStyle: TextStyle(color: Colors.white70),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.white70),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.greenAccent),
                  ),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _status,
                dropdownColor: Colors.grey[900],
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: "Status",
                  labelStyle: TextStyle(color: Colors.white70),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.white70),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.greenAccent),
                  ),
                ),
                items: const [
                  DropdownMenuItem(value: "lost", child: Text("Lost")),
                  DropdownMenuItem(value: "found", child: Text("Found")),
                ],
                onChanged: (val) => setState(() => _status = val),
              ),
              const SizedBox(height: 16),
              Text("Foto",
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(color: Colors.white)),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: _pickImage,
                child: _pickedImage != null
                    ? Image.file(_pickedImage!, height: 200, fit: BoxFit.cover)
                    : (widget.item.foto != null && widget.item.foto!.isNotEmpty
                        ? Image.network(widget.item.fotoUrl,
                            height: 200, fit: BoxFit.cover)
                        : Container(
                            height: 200,
                            color: Colors.grey[800],
                            child: const Icon(Icons.camera_alt,
                                size: 50, color: Colors.white70),
                          )),
              ),
              const SizedBox(height: 20),
              Text("Lokasi",
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(color: Colors.white)),
              const SizedBox(height: 8),
              SizedBox(
                height: 250,
                child: FlutterMap(
                  options: MapOptions(
                    initialCenter: _pickedLocation ?? LatLng(-6.2000, 106.8167),
                    initialZoom: 13,
                    onTap: (tapPos, point) {
                      setState(() => _pickedLocation = point);
                    },
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.yourcompany.lostandfound',
                    ),
                    if (_pickedLocation != null)
                      MarkerLayer(
                        markers: [
                          Marker(
                            width: 40,
                            height: 40,
                            point: _pickedLocation!,
                            child: const Icon(
                              Icons.location_on,
                              size: 36,
                              color: Colors.redAccent,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              if (_pickedLocation != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    "Lokasi: ${_pickedLocation!.latitude.toStringAsFixed(4)}, ${_pickedLocation!.longitude.toStringAsFixed(4)}",
                    style: const TextStyle(color: Colors.white70),
                  ),
                ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _saveItem,
                icon: const Icon(Icons.save),
                label: const Text("Simpan"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
