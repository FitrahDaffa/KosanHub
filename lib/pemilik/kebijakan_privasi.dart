import 'package:flutter/material.dart';
import 'package:flutter_application_1/pemilik/pemilik_navigation_bar.dart';

class KebijakanPrivasi extends StatelessWidget {
  const KebijakanPrivasi({super.key});

  @override
  Widget build(BuildContext context) {
    return PemilikScaffold(
      selectedIndex: 4,
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        toolbarHeight: 62,
        title: const Text('Kebijakan & privasi'),
        backgroundColor: const Color(0xFF2F80ED),
        foregroundColor: Colors.white,
        elevation: 0,
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 19,
          fontWeight: FontWeight.w800,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
        children: const [
          Text(
            'Ringkasan privasi',
            style: TextStyle(
              color: Color(0xFF101F50),
              fontSize: 21,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 5),
          Text(
            'Informasi tentang data yang digunakan KosanHub.',
            style: TextStyle(color: Color(0xFF8291AF), fontSize: 12),
          ),
          SizedBox(height: 14),
          _PrivacySection(
            title: 'Data akun dan aplikasi',
            body:
                'Nama, email, nomor HP, data kos, data penghuni, pesan chat, dan pilihan notifikasi disimpan di perangkat ini. Password disimpan dalam bentuk hash, bukan teks biasa.',
          ),
          _PrivacySection(
            title: 'Penyimpanan data',
            body:
                'Data akun, kos, penghuni, dan chat belum disinkronkan ke server aplikasi. Data bisa hilang jika aplikasi dihapus atau data aplikasi dibersihkan. Keluar dari akun tidak menghapus data.',
          ),
          _PrivacySection(
            title: 'Peta dan lokasi',
            body:
                'Saat memilih lokasi kos, aplikasi memuat peta OpenStreetMap dan mencari alamat dari titik yang dipilih.',
          ),
        ],
      ),
    );
  }
}

class _PrivacySection extends StatelessWidget {
  final String title;
  final String body;

  const _PrivacySection({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFFE8EDF5)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Color(0xFF101F50),
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              body,
              style: const TextStyle(
                color: Color(0xFF8998B5),
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
