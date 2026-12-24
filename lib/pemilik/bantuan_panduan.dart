import 'package:flutter/material.dart';
import 'package:flutter_application_1/pemilik/pemilik_navigation_bar.dart';

class BantuanPanduan extends StatelessWidget {
  const BantuanPanduan({super.key});

  @override
  Widget build(BuildContext context) {
    return PemilikScaffold(
      selectedIndex: 4,
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        toolbarHeight: 62,
        title: const Text('Bantuan & panduan'),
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
        children: [
          const Text(
            'Panduan penggunaan',
            style: TextStyle(
              color: Color(0xFF101F50),
              fontSize: 21,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Jawaban singkat untuk fitur pemilik kos.',
            style: TextStyle(color: Color(0xFF8291AF), fontSize: 12),
          ),
          const SizedBox(height: 14),
          const _GuideCard(
            question: 'Bagaimana menambahkan kos?',
            answer:
                'Buka tab Kos, pilih Tambah Kos, lalu isi nama, lokasi, alamat, dan jumlah kamar.',
          ),
          const _GuideCard(
            question: 'Bagaimana menambahkan penghuni?',
            answer:
                'Buka tab Penghuni, tekan Tambah, pilih kos dan isi nama serta nomor kamar.',
          ),
          const _GuideCard(
            question: 'Bagaimana memakai chat grup?',
            answer:
                'Buka tab Chat Grup, pilih kos, lalu kirim pesan dari kolom di bagian bawah.',
          ),
          const _GuideCard(
            question: 'Bagaimana mengganti password?',
            answer:
                'Buka tab Akun, pilih Keamanan, lalu masukkan password lama dan password baru.',
          ),
          const _GuideCard(
            question: 'Bagaimana menjadi pemilik kos?',
            answer:
                'Akun pencari kos dapat memilih Upgrade di halaman Profil.',
          ),
        ],
      ),
    );
  }
}

class _GuideCard extends StatelessWidget {
  final String question;
  final String answer;

  const _GuideCard({required this.question, required this.answer});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 9),
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFFE8EDF5)),
      ),
      child: ExpansionTile(
        iconColor: const Color(0xFF2F80ED),
        collapsedIconColor: const Color(0xFF8291AF),
        title: Text(
          question,
          style: const TextStyle(
            color: Color(0xFF101F50),
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              answer,
              style: const TextStyle(
                color: Color(0xFF8998B5),
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
