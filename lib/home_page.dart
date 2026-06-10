import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:io';
import 'database_helper.dart';
import 'history_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _judulController = TextEditingController();
  final TextEditingController _deskripsiController = TextEditingController();

  File? _imageFile;        
  Position? _currentPosition; 
  bool _isLoading = false;  

  Future<void> _takePicture() async {
    final ImagePicker picker = ImagePicker();
    final XFile? photo = await picker.pickImage(source: ImageSource.camera);

    if (photo != null) {
      setState(() {
        _imageFile = File(photo.path);
      });
      await _getLocation();
    }
  }


  Future<void> _getLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _showSnackbar('Layanan lokasi/GPS tidak aktif.');
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _showSnackbar('Izin akses lokasi ditolak oleh pengguna.');
          return;
        }
      }

      final position = await Geolocator.getCurrentPosition();
      setState(() {
        _currentPosition = position;
      });
    } catch (e) {
      _showSnackbar('Gagal mendapatkan lokasi: $e');
    }
  }

  Future<void> _submitLaporan() async {
    if (_judulController.text.isEmpty || _deskripsiController.text.isEmpty) {
      _showSnackbar('Judul dan deskripsi tidak boleh kosong!');
      return;
    }

    if (_imageFile == null) {
      _showSnackbar('Harap ambil foto terlebih dahulu!');
      return;
    }

    if (_currentPosition == null) {
      _showSnackbar('Lokasi GPS belum tersedia. Coba ambil foto ulang.');
      return;
    }

    setState(() => _isLoading = true);

    try {
      await DatabaseHelper.insertLaporan({
        'judul': _judulController.text,
        'deskripsi': _deskripsiController.text,
        'latitude': _currentPosition!.latitude,
        'longitude': _currentPosition!.longitude,
        'foto_path': _imageFile!.path,
        'tanggal': DateTime.now().toString(),
      });

      _showSnackbar('Laporan berhasil disimpan!');
      _resetForm();
    } catch (e) {
      _showSnackbar('Gagal menyimpan laporan: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _resetForm() {
    _judulController.clear();
    _deskripsiController.clear();
    setState(() {
      _imageFile = null;
      _currentPosition = null;
    });
  }

  void _showSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F8F4), 
      appBar: AppBar(
        backgroundColor: const Color(0xFF4CAF7D), 
        title: const Text(
          'CampusReport',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.history, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HistoryPage()),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Buat Laporan Baru',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2E7D52),
              ),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: _judulController,
              decoration: InputDecoration(
                labelText: 'Judul Laporan',
                labelStyle: const TextStyle(color: Color(0xFF4CAF7D)),
                prefixIcon: const Icon(Icons.title, color: Color(0xFF4CAF7D)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF4CAF7D)),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _deskripsiController,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: 'Deskripsi Kejadian',
                labelStyle: const TextStyle(color: Color(0xFF4CAF7D)),
                prefixIcon: const Icon(Icons.description, color: Color(0xFF4CAF7D)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF4CAF7D)),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _takePicture,
                icon: const Icon(Icons.camera_alt, color: Color(0xFF4CAF7D)),
                label: const Text(
                  'Ambil Foto Bukti',
                  style: TextStyle(color: Color(0xFF4CAF7D)),
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  side: const BorderSide(color: Color(0xFF4CAF7D)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),

            if (_imageFile != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  _imageFile!,
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),

            if (_currentPosition != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF4CAF7D)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.location_on, color: Color(0xFF4CAF7D)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Lat: ${_currentPosition!.latitude.toStringAsFixed(6)}\n'
                        'Long: ${_currentPosition!.longitude.toStringAsFixed(6)}',
                        style: const TextStyle(
                          color: Color(0xFF2E7D52),
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 20),


            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isLoading ? null : _submitLaporan,
                icon: _isLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.send, color: Colors.white),
                label: Text(
                  _isLoading ? 'Menyimpan...' : 'Kirim Laporan',
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4CAF7D),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}