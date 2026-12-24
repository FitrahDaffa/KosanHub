import 'package:flutter/material.dart';
import 'package:flutter_application_1/pemilik/data/kosan_data.dart';
import 'package:flutter_application_1/pemilik/pemilik_navigation_bar.dart';
import 'package:flutter_application_1/pemilik/penghuni.dart';
import 'package:flutter_application_1/pemilik/widgets/kos_card.dart';
import 'package:flutter_application_1/pemilik/widgets/tenant_summary.dart';

class Kos extends StatefulWidget {
  const Kos({super.key});

  @override
  State<Kos> createState() => _KosState();
}

class _KosState extends State<Kos> {
  final _searchController = TextEditingController();
  String _query = '';

  List<DataKos> get _filteredKos => daftarKos
      .where(
        (kos) =>
            kos.nama.toLowerCase().contains(_query) ||
            kos.alamat.toLowerCase().contains(_query),
      )
      .toList();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PemilikScaffold(
      selectedIndex: 1,
      backgroundColor: const Color(0xFFF3F7FF),
      appBar: AppBar(
        title: const Text('Daftar Kos'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          const TenantSummary(),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, constraints) {
              final title = const Text(
                'Daftar Kos',
                style: TextStyle(
                  color: Color(0xFF123A83),
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              );
              final search = _buildSearchField();
              final addButton = ElevatedButton.icon(
                onPressed: _showAddKosDialog,
                icon: const Icon(Icons.add),
                label: const Text('Tambah Kos'),
              );

              if (constraints.maxWidth > 600) {
                return Row(
                  children: [
                    title,
                    const Spacer(),
                    addButton,
                    const SizedBox(width: 12),
                    SizedBox(width: 330, child: search),
                  ],
                );
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: title),
                      addButton,
                    ],
                  ),
                  const SizedBox(height: 10),
                  search,
                ],
              );
            },
          ),
          const SizedBox(height: 12),
          if (_filteredKos.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 36),
              child: Center(child: Text('Kos tidak ditemukan.')),
            )
          else
            ..._filteredKos.map(
              (kos) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: KosCard(
                  kos: kos,
                  onViewTenants: () => Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => Penghuni(idKos: kos.id)),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 4),
          const GroupChatCard(),
        ],
      ),
    );
  }

  void _showAddKosDialog() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFFF8FAFE),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
        contentPadding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
        actionsPadding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
        title: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: const Color(0xFFE7F0FF),
                borderRadius: BorderRadius.circular(13),
              ),
              child: const Icon(
                Icons.apartment_rounded,
                color: Color(0xFF2878E5),
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tambah kos',
                    style: TextStyle(
                      color: Color(0xFF17243A),
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 3),
                  Text(
                    'Lengkapi informasi kos Anda.',
                    style: TextStyle(
                      color: Color(0xFF788397),
                      fontSize: 11,
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: 360,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Lokasi kos',
                  style: TextStyle(
                    color: Color(0xFF17243A),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: SizedBox(
                    height: 142,
                    width: double.infinity,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          'lib/gambar demo/maps.png',
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(
                            color: const Color(0xFFE5F0FF),
                            alignment: Alignment.center,
                            child: const Icon(
                              Icons.map_outlined,
                              color: Color(0xFF2878E5),
                              size: 34,
                            ),
                          ),
                        ),
                        Positioned(
                          left: 9,
                          bottom: 9,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.94),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.location_on_rounded,
                                  color: Color(0xFF2878E5),
                                  size: 15,
                                ),
                                SizedBox(width: 5),
                                Text(
                                  'Pratinjau area kos',
                                  style: TextStyle(
                                    color: Color(0xFF17243A),
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Informasi kos',
                  style: TextStyle(
                    color: Color(0xFF17243A),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  textCapitalization: TextCapitalization.words,
                  decoration: _kosInputDecoration(
                    'Nama kos',
                    Icons.home_work_outlined,
                    hint: 'Contoh: Kos Melati',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  textCapitalization: TextCapitalization.sentences,
                  maxLines: 2,
                  minLines: 1,
                  decoration: _kosInputDecoration(
                    'Alamat lengkap',
                    Icons.location_on_outlined,
                    hint: 'Nama jalan, nomor, dan kota',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  keyboardType: TextInputType.number,
                  decoration: _kosInputDecoration(
                    'Jumlah kamar',
                    Icons.door_front_door_outlined,
                    hint: 'Contoh: 12 kamar',
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          SizedBox(
            height: 44,
            child: OutlinedButton(
              onPressed: () => Navigator.pop(dialogContext),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF526176),
                side: const BorderSide(color: Color(0xFFDCE3EE)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Batal'),
            ),
          ),
          const SizedBox(width: 5),
          SizedBox(
            height: 44,
            child: FilledButton.icon(
              onPressed: () => Navigator.pop(dialogContext),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF2878E5),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Tambah kos'),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _kosInputDecoration(
    String label,
    IconData icon, {
    String? hint,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, size: 19, color: const Color(0xFF748AB4)),
      filled: true,
      fillColor: Colors.white,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
      labelStyle: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
      hintStyle: const TextStyle(color: Color(0xFFA0A9B8), fontSize: 11),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE0E6EF)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF2878E5), width: 1.4),
      ),
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      onChanged: (value) => setState(() => _query = value.trim().toLowerCase()),
      decoration: InputDecoration(
        hintText: 'Cari nama kos...',
        prefixIcon: const Icon(Icons.search, color: Color(0xFF748AB4)),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: const BorderSide(color: Color(0xFFD9E8FF)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: const BorderSide(color: Colors.blue),
        ),
      ),
    );
  }
}
