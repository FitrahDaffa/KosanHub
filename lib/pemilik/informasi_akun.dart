import 'package:flutter/material.dart';
import 'package:flutter_application_1/pemilik/data/penghuni_database.dart';
import 'package:flutter_application_1/pemilik/pemilik_navigation_bar.dart';
import 'package:flutter_application_1/pemilik/widgets/account_info_item.dart';

class InformasiAkun extends StatelessWidget {
  const InformasiAkun({super.key});

  static const _canvas = Color(0xFFF5F6FA);

  @override
  Widget build(BuildContext context) {
    final account = PenghuniDatabase.instance.currentAccount;
    final name = account?['nama'] as String? ?? 'Budi Santoso';
    final email =
        account?['email'] as String? ?? 'budi.santoso@example.com';
    final phone = account?['phone'] as String? ?? '';
    final role = account?['role'] == 'pencari' ? 'Pencari Kos' : 'Pemilik Kos';

    return PemilikScaffold(
      selectedIndex: 4,
      backgroundColor: _canvas,
      appBar: AppBar(
        title: const Text('Informasi akun'),
        backgroundColor: const Color(0xFF2878E5),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 26),
        children: [
          const Text(
            'Data pemilik',
            style: TextStyle(
              color: Color(0xFF17243A),
              fontSize: 21,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Informasi akun yang digunakan untuk mengelola KosanHub.',
            style: TextStyle(color: Color(0xFF788397), fontSize: 12),
          ),
          const SizedBox(height: 16),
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
