import 'package:flutter/material.dart';
import 'package:flutter_application_1/login.dart';
import 'package:flutter_application_1/pemilik/data/kosan_data.dart';
import 'package:flutter_application_1/pemilik/data/database_helper.dart';
import 'package:flutter_application_1/pemilik/bantuan_panduan.dart';
import 'package:flutter_application_1/pemilik/informasi_akun.dart';
import 'package:flutter_application_1/pemilik/keamanan.dart';
import 'package:flutter_application_1/pemilik/kebijakan_privasi.dart';
import 'package:flutter_application_1/pemilik/notifikasi.dart';
import 'package:flutter_application_1/pemilik/pemilik_navigation_bar.dart';

class Akun extends StatelessWidget {
  const Akun({super.key});

  static const _blue = Color(0xFF2F80ED);
  static const _ink = Color(0xFF101F50);
  static const _muted = Color(0xFF8291AF);
  static const _canvas = Color(0xFFF3F4F6);

  void _openAccountInfo(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const InformasiAkun()),
    );
  }

  void _openSecurity(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const Keamanan()),
    );
  }

  void _openNotifications(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const NotifikasiPemilik()),
    );
  }

  void _openHelp(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const BantuanPanduan()),
    );
  }

  void _openPrivacy(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const KebijakanPrivasi()),
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final keluar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        content: const Text('Anda perlu masuk kembali untuk mengelola kos.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (keluar == true && context.mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const Login()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final account = DatabaseHelper.instance.currentAccount;
    final accountName = account?['nama'] as String? ?? 'Budi Santoso';
    final accountEmail =
        account?['email'] as String? ?? 'budi.santoso@example.com';

    return PemilikScaffold(
      selectedIndex: 4,
      backgroundColor: _canvas,
      appBar: AppBar(
        toolbarHeight: 62,
        title: const Text('Akun'),
        backgroundColor: const Color(0xFF2F80ED),
        foregroundColor: Colors.white,
        elevation: 0,
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          const Text(
            'Profil pemilik',
            style: TextStyle(
              color: _ink,
              fontSize: 23,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Kelola informasi akun dan preferensi Anda.',
            style: TextStyle(color: _muted, fontSize: 13),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(19),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF2F80ED), Color(0xFF438FF0)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x222878E5),
                  blurRadius: 16,
                  offset: Offset(0, 7),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.7),
                      width: 1.5,
                    ),
                  ),
                  child: const Icon(
                    Icons.person_rounded,
                    color: Colors.white,
                    size: 34,
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        accountName,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Pemilik Kos',
                        style: TextStyle(
                          color: Color(0xFFE4EEFF),
                          fontSize: 11,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        accountEmail,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Informasi akun',
                  onPressed: () => _openAccountInfo(context),
                  icon: const Icon(
                    Icons.info_outline_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const _SectionHeading('Ringkasan akun'),
          const SizedBox(height: 9),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(17),
              border: Border.all(color: const Color(0xFFE8EDF5)),
            ),
            child: Row(
              children: [
                _AccountStat(
                  icon: Icons.apartment_rounded,
                  value: '${jumlahKos()}',
                  label: 'Kos',
                  color: _blue,
                ),
                const _StatDivider(),
                FutureBuilder<List<DataPenghuni>>(
                  future: DatabaseHelper.instance.getPenghuni(),
                  builder: (context, snapshot) => _AccountStat(
                    icon: Icons.people_alt_rounded,
                    value: '${snapshot.data?.length ?? 0}',
                    label: 'Penghuni',
                    color: const Color(0xFF18A77A),
                  ),
                ),
                const _StatDivider(),
                _AccountStat(
                  icon: Icons.campaign_rounded,
                  value: '${jumlahPromosiAktif()}',
                  label: 'Promosi aktif',
                  color: const Color(0xFF8A5BE8),
                ),
              ],
            ),
          ),
          const SizedBox(height: 19),
          const _SectionHeading('Pengaturan akun'),
          const SizedBox(height: 9),
          _AccountMenuCard(
            children: [
              _AccountMenuItem(
                icon: Icons.person_outline_rounded,
                title: 'Informasi akun',
                subtitle: 'Nama, email, dan nomor telepon',
                color: _blue,
                onTap: () => _openAccountInfo(context),
              ),
              _AccountMenuItem(
                icon: Icons.lock_outline_rounded,
                title: 'Keamanan',
                subtitle: 'Kata sandi dan keamanan akun',
                color: const Color(0xFF8A5BE8),
                onTap: () => _openSecurity(context),
              ),
              _AccountMenuItem(
                icon: Icons.notifications_none_rounded,
                title: 'Notifikasi',
                subtitle: 'Atur pemberitahuan aplikasi',
                color: const Color(0xFFF09B38),
                showDivider: false,
                onTap: () => _openNotifications(context),
              ),
            ],
          ),
          const SizedBox(height: 17),
          const _SectionHeading('Bantuan'),
          const SizedBox(height: 9),
          _AccountMenuCard(
            children: [
              _AccountMenuItem(
                icon: Icons.help_outline_rounded,
                title: 'Bantuan & panduan',
                subtitle: 'Pelajari cara menggunakan KosanHub',
                color: const Color(0xFF18A77A),
                onTap: () => _openHelp(context),
              ),
              _AccountMenuItem(
                icon: Icons.privacy_tip_outlined,
                title: 'Kebijakan & privasi',
                subtitle: 'Informasi kebijakan penggunaan',
                color: const Color(0xFF8998B5),
                showDivider: false,
                onTap: () => _openPrivacy(context),
              ),
            ],
          ),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: () => _confirmLogout(context),
            icon: const Icon(Icons.logout_rounded, size: 18),
            label: const Text('Keluar dari akun'),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFFD84C4C),
              side: const BorderSide(color: Color(0xFFF0CACA)),
              backgroundColor: const Color(0xFFFFF8F8),
              padding: const EdgeInsets.symmetric(vertical: 14),
              textStyle: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Center(
            child: Text(
              'KosanHub · Versi 1.0.0',
              style: TextStyle(color: _muted, fontSize: 10),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  final String title;

  const _SectionHeading(this.title);

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        color: Akun._ink,
        fontSize: 16,
        fontWeight: FontWeight.w800,
      ),
    );
  }
}

class _AccountStat extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _AccountStat({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 5),
          Text(
            value,
            style: const TextStyle(
              color: Akun._ink,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Akun._muted, fontSize: 10),
          ),
        ],
      ),
    );
  }
}

class _StatDivider extends StatelessWidget {
  const _StatDivider();

  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 42, color: const Color(0xFFE9EDF4));
  }
}

class _AccountMenuCard extends StatelessWidget {
  final List<Widget> children;

  const _AccountMenuCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE8EDF5)),
      ),
      child: Column(children: children),
    );
  }
}

class _AccountMenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;
  final bool showDivider;

  const _AccountMenuItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          onTap: onTap,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          leading: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          title: Text(
            title,
            style: const TextStyle(
              color: Akun._ink,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          subtitle: Text(
            subtitle,
            style: const TextStyle(color: Akun._muted, fontSize: 11),
          ),
          trailing: const Icon(
            Icons.chevron_right_rounded,
            color: Akun._muted,
            size: 20,
          ),
        ),
        if (showDivider)
          const Divider(height: 1, indent: 62, endIndent: 13),
      ],
    );
  }
}
