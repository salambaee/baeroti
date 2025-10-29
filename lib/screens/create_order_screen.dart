import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../services/location_service.dart';
import 'package:geolocator/geolocator.dart';

class CreateOrderScreen extends StatefulWidget {
  final Map<String, dynamic> product;
  CreateOrderScreen({required this.product});

  @override
  _CreateOrderScreenState createState() => _CreateOrderScreenState();
}

class _CreateOrderScreenState extends State<CreateOrderScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _quantityController = TextEditingController(text: "1");
  final db = DatabaseHelper();
  Position? _currentPosition;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Pesan ${widget.product['name']}"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Text(
                widget.product['description'] ?? "",
                style: TextStyle(fontSize: 16),
              ),
              SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: "Nama Pelanggan",
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                value!.isEmpty ? "Nama wajib diisi" : null,
              ),
              SizedBox(height: 12),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: "No HP",
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 12),
              TextFormField(
                controller: _quantityController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: "Jumlah",
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                int.tryParse(value ?? "") == null ? "Masukkan angka" : null,
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: _submitOrder,
                child: Text("Buat Pesanan"),
              )
            ],
          ),
        ),
      ),
    );
  }

  Future<Position?> _getLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('GPS tidak aktif')),
      );
      return null;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Izin lokasi ditolak')),
        );
        return null;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Izin lokasi ditolak permanen')),
      );
      return null;
    }

    // Ambil posisi
    return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);
  }

  void _submitOrder() async {
    if (_formKey.currentState!.validate()) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => Center(child: CircularProgressIndicator()),
      );

      Position? position = await _getLocation();

      Navigator.pop(context); // hilangkan loading

      if (position == null) {
        // ScaffoldMessenger.of(context).showSnackBar(
        //   SnackBar(content: Text("Tidak bisa mendapatkan lokasi")),
        // );
        return;
      }

      String latitude = '${position.latitude}';
      String longitude = '${position.longitude}';

      await db.insertOrder({
        'customerName': _nameController.text,
        'customerPhone': _phoneController.text,
        'latitude': latitude,
        'longitude': longitude,
        'quantity': int.parse(_quantityController.text),
        'product_id': widget.product['id'],
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Pesanan berhasil dibuat!")),
      );

      Navigator.pop(context);
    }
  }
}
