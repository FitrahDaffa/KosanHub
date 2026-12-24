import 'package:flutter/material.dart';
import 'package:flutter_application_1/pemilik/data/kosan_data.dart';
import 'package:flutter_application_1/pemilik/data/penghuni_database.dart';
import 'package:flutter_application_1/pemilik/pemilik_navigation_bar.dart';

class Dashboard extends StatelessWidget {
  const Dashboard({super.key});

  static const _ink = Color(0xFF17243A);
  static const _muted = Color(0xFF788397);
  static const _blue = Color(0xFF2878E5);
  static const _canvas = Color(0xFFF5F6FA);

  void _openRoute(BuildContext context, String route) {
    Navigator.pushReplacementNamed(context, route);
  }

  void _showUnavailable(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$feature belum tersedia.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final kamar = jumlahKamar();
    final terisi = jumlahKamarTerisi();
    final persentaseTerisi = kamar == 0 ? 0 : (terisi * 100 / kamar).round();

    return PemilikScaffold(
      selectedIndex: 0,
      backgroundColor: _canvas,
      appBar: AppBar(
        toolbarHeight: 48,
        title: const Text('KosanHub'),
        backgroundColor: _blue,
        foregroundColor: Colors.white,
        elevation: 0,
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
        actions: [
          IconButton(
            tooltip: 'Notifikasi',
            onPressed: () => _showUnavailable(context, 'Notifikasi'),
            icon: const Icon(Icons.notifications_none_rounded, size: 21),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 23),
            decoration: const BoxDecoration(
              color: _blue,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Halo, Pemilik! 👋',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Pantau kos dan penghuni Anda hari ini.',
                            style: TextStyle(
                              color: Color(0xFFDCEAFF),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 36,
                      height: 36,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.person_rounded, color: _blue),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    onTap: () => _openRoute(context, '/pemilik/kos'),
                    borderRadius: BorderRadius.circular(14),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.search, color: _muted, size: 19),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Text(
                              'Cari data kos atau penghuni...',
                              style: TextStyle(color: _muted, fontSize: 12),
                            ),
                          ),
                          Icon(Icons.tune_rounded, color: _blue, size: 19),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(15, 15, 15, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _CategoryShortcut(
                        title: 'Data Kos',
                        icon: Icons.location_on_rounded,
                        onTap: () => _openRoute(context, '/pemilik/kos'),
                      ),
                    ),
                    Expanded(
                      child: _CategoryShortcut(
                        title: 'Kamar',
                        icon: Icons.bed_rounded,
                        onTap: () => _openRoute(context, '/pemilik/kos'),
                      ),
                    ),
                    Expanded(
                      child: _CategoryShortcut(
                        title: 'Promosi',
                        icon: Icons.campaign_rounded,
                        onTap: () => _openRoute(context, '/pemilik/pemasaran'),
                      ),
                    ),
                    Expanded(
                      child: _CategoryShortcut(
                        title: 'Penghuni',
                        icon: Icons.people_alt_rounded,
                        onTap: () => _openRoute(context, '/pemilik/penghuni'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                Container(
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F1FF),
                    borderRadius: BorderRadius.circular(17),
                    border: Border.all(color: const Color(0xFFD9E8FF)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.8),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.dashboard_customize_rounded,
                          color: _blue,
                          size: 21,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Ringkasan hunian',
                              style: TextStyle(
                                color: _ink,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(height: 3),
                            Text(
                              'Kamar terisi dan kosong dalam satu tempat.',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: _muted, fontSize: 10),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        onPressed: () => _openRoute(context, '/pemilik/kos'),
                        style: FilledButton.styleFrom(
                          backgroundColor: _blue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 9,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          textStyle: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        child: const Text('Lihat kos'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Ringkasan kos',
                  style: TextStyle(
                    color: _ink,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 9),
                Row(
                  children: [
                    Expanded(
                      child: _CompactStat(
                        title: 'Total kos',
                        value: '${jumlahKos()}',
                        icon: Icons.apartment_rounded,
                        color: const Color(0xFF3979E8),
                      ),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: _CompactStat(
                        title: 'Kamar',
                        value: '$kamar',
                        icon: Icons.door_front_door_rounded,
                        color: const Color(0xFF18A77A),
                      ),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: _CompactStat(
                        title: 'Terisi',
                        value: '$terisi',
                        detail: '$persentaseTerisi%',
                        icon: Icons.people_alt_rounded,
                        color: const Color(0xFF2878E5),
                      ),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: _CompactStat(
                        title: 'Kosong',
                        value: '${jumlahKamarKosong()}',
                        detail: '${100 - persentaseTerisi}%',
                        icon: Icons.bed_outlined,
                        color: const Color(0xFF8A5BE8),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _IncomeCard(onTap: () => _showUnavailable(context, 'Pembayaran')),
                const SizedBox(height: 19),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Aktivitas terbaru',
                        style: TextStyle(
                          color: _ink,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => _openRoute(context, '/pemilik/penghuni'),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const Text(
                        'Lihat semua  ›',
                        style: TextStyle(
                          color: _blue,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE8EDF5)),
                  ),
                  child: const Column(
                    children: [
                      _ActivityTile(
                        icon: Icons.payments_outlined,
                        title: 'Pembayaran Kamar A1',
                        subtitle: 'Budi Santoso · 2 jam lalu',
                        trailing: 'Rp 750.000',
                        color: Color(0xFF2878E5),
                      ),
                      Divider(height: 1, indent: 13, endIndent: 13),
                      _ActivityTile(
                        icon: Icons.person_add_alt_1_rounded,
                        title: 'Penghuni baru',
                        subtitle: 'Siti Nurhaliza · Kamar B3',
                        trailing: 'Baru',
                        color: Color(0xFF18A77A),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryShortcut extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  const _CategoryShortcut({
    required this.title,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Halo, Pemilik!',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const Text('Berikut ringkasan kos Anda hari ini.'),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(child: FutureBuilder<List<DataKos>>(future: PenghuniDatabase.instance.getKos(), builder: (context, snapshot) => SummaryCard(title: 'Total Kos', value: '${snapshot.data?.length ?? jumlahKos()}'))),
            const SizedBox(width: 10),
            Expanded(child: SummaryCard(title: 'Total Kamar', value: '${jumlahKamar()}')),
          ],
        ),
        Row(
          children: [
            Expanded(child: FutureBuilder<List<DataPenghuni>>(
              future: PenghuniDatabase.instance.getPenghuni(),
              builder: (context, snapshot) {
                final occupied = snapshot.data?.where((e) => e.status == 'Aktif').map((e) => '${e.idKos}:${e.kamar.trim().toLowerCase()}').toSet().length ?? 0;
                return SummaryCard(title: 'Kamar Terisi', value: '$occupied');
              },
            )),
            const SizedBox(width: 10),
            Expanded(child: FutureBuilder<List<DataPenghuni>>(
              future: PenghuniDatabase.instance.getPenghuni(),
              builder: (context, snapshot) {
                final occupied = snapshot.data?.where((e) => e.status == 'Aktif').map((e) => '${e.idKos}:${e.kamar.trim().toLowerCase()}').toSet().length ?? 0;
                return SummaryCard(title: 'Kamar Kosong', value: '${(jumlahKamar() - occupied).clamp(0, jumlahKamar())}');
              },
            )),
          ],
        ),
        const SizedBox(height: 16),
        const Card(
          child: ListTile(
            leading: Icon(Icons.account_balance_wallet, color: Colors.blue),
            title: Text('Pendapatan Bulan Ini'),
            subtitle: Text(
              'Rp 7.500.000',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            child: Icon(icon, color: Dashboard._blue, size: 20),
          ),
          const SizedBox(height: 5),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Dashboard._muted,
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _CompactStat extends StatelessWidget {
  final String title;
  final String value;
  final String? detail;
  final IconData icon;
  final Color color;

  const _CompactStat({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    this.detail,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 78),
      padding: const EdgeInsets.fromLTRB(8, 8, 6, 7),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFFE8EDF5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(height: 4),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Dashboard._muted, fontSize: 10),
          ),
          const SizedBox(height: 1),
          Row(
            children: [
              Text(
                value,
                style: const TextStyle(
                  color: Dashboard._ink,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (detail != null) ...[
                const SizedBox(width: 2),
                Flexible(
                  child: Text(
                    '($detail)',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: color,
                      fontSize: 8,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _IncomeCard extends StatelessWidget {
  final VoidCallback onTap;

  const _IncomeCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: const Color(0xFFE8EDF5)),
          ),
          child: const Row(
            children: [
              Icon(Icons.account_balance_wallet_rounded,
                  color: Dashboard._blue, size: 22),
              SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pendapatan bulan ini',
                      style: TextStyle(color: Dashboard._muted, fontSize: 10),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Rp 7.500.000',
                      style: TextStyle(
                        color: Dashboard._ink,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.trending_up_rounded,
                  color: Dashboard._blue, size: 16),
              SizedBox(width: 4),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '+12%',
                    style: TextStyle(
                      color: Color(0xFF16845E),
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'dari bulan lalu',
                    style: TextStyle(color: Dashboard._muted, fontSize: 8),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String trailing;
  final Color color;

  const _ActivityTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.trailing,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 15),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Dashboard._ink,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Dashboard._muted,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Text(
            trailing,
            style: TextStyle(
              color: trailing == 'Baru' ? Dashboard._blue : color,
              fontSize: 9,
              fontWeight: FontWeight.w700,
            ),
          ),
          const Icon(Icons.chevron_right_rounded,
              size: 15, color: Dashboard._muted),
        ],
      ),
    );
  }
}
