import 'package:flutter/material.dart';
import 'package:flutter_application_1/pemilik/data/database_helper.dart';
import 'package:flutter_application_1/pemilik/pemilik_navigation_bar.dart';
import 'package:flutter_application_1/pemilik/widgets/account_info_item.dart';

class InformasiAkun extends StatelessWidget {
  const InformasiAkun({super.key});

  static const _canvas = Color(0xFFF3F4F6);

  @override
  Widget build(BuildContext context) {
    final account = DatabaseHelper.instance.currentAccount;
    final name = account?['nama'] as String? ?? 'Budi Santoso';
    final email =
        account?['email'] as String? ?? 'budi.santoso@example.com';
    final phone = account?['phone'] as String? ?? '';
    final role = account?['role'] == 'pencari' ? 'Pencari Kos' : 'Pemilik Kos';

    return PemilikScaffold(
      selectedIndex: 4,
      backgroundColor: _canvas,
      appBar: AppBar(
        toolbarHeight: 62,
        title: const Text('Informasi akun'),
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
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 26),
        children: [
          const Text(
            'Informasi profil',
            style: TextStyle(
              color: Color(0xFF101F50),
              fontSize: 23,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Informasi akun yang digunakan untuk mengelola KosanHub.',
            style: TextStyle(color: Color(0xFF8291AF), fontSize: 12),
          ),
          const SizedBox(height: 18),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(17),
              border: Border.all(color: const Color(0xFFE8EDF5)),
            ),
            child: Column(
              children: [
                AccountInfoItem(
                  icon: Icons.person_outline_rounded,
                  label: 'Nama lengkap',
                  value: name,
                ),
                AccountInfoItem(
                  icon: Icons.email_outlined,
                  label: 'Email',
                  value: email,
                ),
                AccountInfoItem(
                  icon: Icons.phone_outlined,
                  label: 'Nomor telepon',
                  value: phone.isEmpty ? 'Belum ditambahkan' : phone,
                ),
                AccountInfoItem(
                  icon: Icons.badge_outlined,
                  label: 'Peran akun',
                  value: role,
                  showDivider: false,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
