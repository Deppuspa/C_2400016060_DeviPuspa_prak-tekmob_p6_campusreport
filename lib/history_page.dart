import 'package:flutter/material.dart';
import 'dart:io';
import 'database_helper.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {

  List<Map<String, dynamic>> _laporanList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _muatLaporan();
  }

  Future<void> _muatLaporan() async {
    final data = await DatabaseHelper.getAllLaporan();
    setState(() {
      _laporanList = data;
      _isLoading = false;
    });
  }

 
  Future<void> _hapusLaporan(int id) async {

    
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text(
          'Hapus Laporan?',
          style: TextStyle(color: Color(0xFF2E7D52)),
        ),
        content: const Text('Laporan ini akan dihapus secara permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Batal',
              style: TextStyle(color: Colors.grey),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'Hapus',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );

    if (konfirmasi == true) {
      await DatabaseHelper.deleteLaporan(id);
      await _muatLaporan();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Laporan berhasil dihapus.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F8F4),
      appBar: AppBar(
        backgroundColor: const Color(0xFF4CAF7D),
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Riwayat Laporan',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),

      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF4CAF7D)),
            )
          : _laporanList.isEmpty
              ? const Center(
                  child: Text(
                    'Belum ada laporan yang tersimpan.',
                    style: TextStyle(color: Color(0xFF2E7D52)),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _laporanList.length,
                  itemBuilder: (context, index) {
                    final laporan = _laporanList[index];

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: laporan['foto_path'] != null &&
                                      File(laporan['foto_path']).existsSync()
                                  ? Image.file(
                                      File(laporan['foto_path']),
                                      width: 70, height: 70,
                                      fit: BoxFit.cover,
                                    )
                                  : Container(
                                      width: 70, height: 70,
                                      color: const Color(0xFFE8F5E9),
                                      child: const Icon(
                                        Icons.image_not_supported,
                                        color: Color(0xFF4CAF7D),
                                      ),
                                    ),
                            ),
                            const SizedBox(width: 12),

                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          laporan['judul'] ?? '-',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                            color: Color(0xFF2E7D52),
                                          ),
                                        ),
                                      ),

                                      IconButton(
                                        icon: const Icon(
                                          Icons.delete_outline,
                                          color: Colors.redAccent,
                                        ),
                                        tooltip: 'Hapus laporan ini',
                                        onPressed: () =>
                                            _hapusLaporan(laporan['id']),
                                      ),
                                    ],
                                  ),

                                  Text(
                                    laporan['deskripsi'] ?? '-',
                                    style: const TextStyle(fontSize: 13),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      const Icon(Icons.location_on,
                                          size: 13, color: Color(0xFF4CAF7D)),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        child: Text(
                                          'Lat: ${laporan['latitude']?.toStringAsFixed(4)}, '
                                          'Long: ${laporan['longitude']?.toStringAsFixed(4)}',
                                          style: const TextStyle(
                                              fontSize: 12, color: Colors.grey),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    laporan['tanggal']?.substring(0, 16) ?? '-',
                                    style: const TextStyle(
                                        fontSize: 11, color: Colors.grey),
                                  ),
                                ],
                              ),
                            ),

                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}