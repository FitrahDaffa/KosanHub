import 'package:flutter/material.dart';
import 'package:flutter_application_1/pemilik/data/kosan_data.dart';
import 'package:flutter_application_1/pemilik/data/database_helper.dart';
import 'package:flutter_application_1/pemilik/pemilik_navigation_bar.dart';

class Penghuni extends StatefulWidget {
  final String? idKos;

  const Penghuni({super.key, this.idKos});

  @override
  State<Penghuni> createState() => _PenghuniState();
}

class _PenghuniState extends State<Penghuni> {
  late Future<List<DataPenghuni>> _data;
  bool _kosLoaded = false;

  @override
  void initState() {
    super.initState();
    _muatData();
    _muatKos();
  }

  Future<void> _muatKos() async {
    final kos = await DatabaseHelper.instance.getKos();
    if (!mounted) return;
    if (kos.isNotEmpty) { daftarKos..clear()..addAll(kos); }
    setState(() => _kosLoaded = true);
  }

  void _muatData() {
    _data = DatabaseHelper.instance.getPenghuni(idKos: widget.idKos);
  }

  void _segarkan() => setState(_muatData);

  @override
  Widget build(BuildContext context) {
    final kosDipilih = widget.idKos == null ? null : cariKos(widget.idKos!);
    return PemilikScaffold(
      selectedIndex: 3,
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        toolbarHeight: 62,
        title: Text(
          kosDipilih == null ? 'Penghuni' : kosDipilih.nama,
        ),
        backgroundColor: const Color(0xFF2F80ED),
        foregroundColor: Colors.white,
        elevation: 0,
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 19,
          fontWeight: FontWeight.w800,
        ),
      ),
      body: FutureBuilder<List<DataPenghuni>>(
        future: _data,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Data penghuni gagal dimuat: ${snapshot.error}'),
              ),
            );
          }
          if (!snapshot.hasData || !_kosLoaded) {
            return const Center(child: CircularProgressIndicator());
          }
          final penghuni = snapshot.data!;
          final aktif = penghuni.where((item) => item.status == 'Aktif').length;
          final cuti = penghuni.where((item) => item.status == 'Cuti').length;
          final keluar = penghuni.where((item) => item.status == 'Keluar').length;
          return RefreshIndicator(
            onRefresh: () async => _segarkan(),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 26),
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Kelola penghuni',
                        style: TextStyle(
                          color: Color(0xFF101F50),
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: _tampilkanForm,
                      icon: const Icon(Icons.person_add_alt_1_rounded, size: 17),
                      label: const Text('Tambah'),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF2F80ED),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 13,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  kosDipilih == null
                      ? 'Pantau status penghuni di semua kos.'
                      : 'Penghuni di ${kosDipilih.nama}.',
                  style: const TextStyle(
                    color: Color(0xFF8291AF),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _PenghuniStat(
                        label: 'Aktif',
                        value: '$aktif',
                        color: const Color(0xFF19A878),
                        icon: Icons.check_circle_outline_rounded,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _PenghuniStat(
                        label: 'Cuti',
                        value: '$cuti',
                        color: const Color(0xFFE7A33E),
                        icon: Icons.pause_circle_outline_rounded,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _PenghuniStat(
                        label: 'Keluar',
                        value: '$keluar',
                        color: const Color(0xFFE15D66),
                        icon: Icons.logout_rounded,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                if (widget.idKos == null)
                  ...daftarKos.map(
                    (kos) => _BagianKos(
                      kos: kos,
                      penghuni: penghuni
                          .where((item) => item.idKos == kos.id)
                          .toList(),
                      onHapus: _hapus,
                      onEditStatus: _editStatus,
                    ),
                  )
                else if (penghuni.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 32),
                    child: Center(
                      child: Text('Belum ada penghuni di kos ini.'),
                    ),
                  )
                else
                  ...penghuni.map(
                    (item) => _BarisPenghuni(penghuni: item, onHapus: _hapus, onEditStatus: _editStatus),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _hapus(DataPenghuni penghuni) async {
    if (penghuni.id == null) return;
    await DatabaseHelper.instance.hapusPenghuni(penghuni.id!);
    _segarkan();
  }

  Future<void> _editStatus(DataPenghuni penghuni) async {
    final status = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text('Ubah status ${penghuni.nama}'),
        children: ['Aktif', 'Cuti', 'Keluar'].map((value) => SimpleDialogOption(
          onPressed: () => Navigator.pop(context, value),
          child: Text(value),
        )).toList(),
      ),
    );
    if (status != null && penghuni.id != null) {
      await DatabaseHelper.instance.updateStatus(penghuni.id!, status);
      _segarkan();
    }
  }

  Future<void> _tampilkanForm() async {
    final namaController = TextEditingController();
    final kamarController = TextEditingController();
    var kosId = widget.idKos ?? daftarKos.first.id;
    final formKey = GlobalKey<FormState>();
    final berhasil = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Tambah Penghuni'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: namaController,
                  decoration: const InputDecoration(labelText: 'Nama penghuni'),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Nama wajib diisi' : null,
                ),
                DropdownButtonFormField<String>(
                  initialValue: kosId,
                  decoration: const InputDecoration(labelText: 'Kos'),
                  items: daftarKos
                      .map(
                        (kos) => DropdownMenuItem(
                          value: kos.id,
                          child: Text(kos.nama),
                        ),
                      )
                      .toList(),
                  onChanged: widget.idKos == null
                      ? (value) {
                          if (value != null) {
                            setDialogState(() => kosId = value);
                          }
                        }
                      : null,
                ),
                TextFormField(
                  controller: kamarController,
                  decoration: const InputDecoration(labelText: 'Nomor kamar'),
                  validator: (v) => v == null || v.trim().isEmpty
                      ? 'Nomor kamar wajib diisi'
                      : null,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(dialogContext, true);
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
    if (berhasil == true) {
      final kos = cariKos(kosId);
      final penghuniKos = await DatabaseHelper.instance.getPenghuni(idKos: kosId);
      final kamarTerisi = penghuniKos
          .where((item) => item.status == 'Aktif')
          .map((item) => item.kamar.trim().toLowerCase())
          .toSet()
          .length;
      if (kos != null && kamarTerisi >= kos.jumlahKamar) {
        if (mounted) {
          await showDialog<void>(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Kos telah penuh'),
              content: Text('${kos.nama} sudah mencapai kapasitas ${kos.jumlahKamar} kamar.'),
              actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Tutup'))],
            ),
          );
        }
        namaController.dispose();
        kamarController.dispose();
        return;
      }
      await DatabaseHelper.instance.tambahPenghuni(
        DataPenghuni(
          nama: namaController.text.trim(),
          idKos: kosId,
          kamar: kamarController.text.trim(),
          status: 'Aktif',
        ),
      );
      _segarkan();
    }
    namaController.dispose();
    kamarController.dispose();
  }
}

class _BagianKos extends StatelessWidget {
  final DataKos kos;
  final List<DataPenghuni> penghuni;
  final ValueChanged<DataPenghuni> onHapus;
  final ValueChanged<DataPenghuni> onEditStatus;

  const _BagianKos({
    required this.kos,
    required this.penghuni,
    required this.onHapus,
    required this.onEditStatus,
  });

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0xFFE3EAF2)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 13, 12, 10),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF2FF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.apartment_rounded,
                  color: Color(0xFF2F80ED),
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  kos.nama,
                  style: const TextStyle(
                    color: Color(0xFF101F50),
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5FA),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${penghuni.length} penghuni',
                  style: const TextStyle(
                    color: Color(0xFF8998B5),
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1, indent: 14, endIndent: 14),
        if (penghuni.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 14, vertical: 17),
            child: Text(
              'Belum ada penghuni di kos ini.',
              style: TextStyle(color: Color(0xFF8291AF), fontSize: 12),
            ),
          )
        else
          ...penghuni.map(
            (orang) => _BarisPenghuni(
              penghuni: orang,
              onHapus: onHapus,
              onEditStatus: onEditStatus,
            ),
          ),
      ],
    ),
  );
}

class _BarisPenghuni extends StatelessWidget {
  final DataPenghuni penghuni;
  final ValueChanged<DataPenghuni> onHapus;
  final ValueChanged<DataPenghuni> onEditStatus;

  const _BarisPenghuni({required this.penghuni, required this.onHapus, required this.onEditStatus});

  @override
  Widget build(BuildContext context) {
    final statusColor = penghuni.status == 'Aktif'
        ? const Color(0xFF138A60)
        : penghuni.status == 'Cuti'
            ? const Color(0xFFB97911)
            : const Color(0xFFC44A53);
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      leading: CircleAvatar(
        radius: 20,
        backgroundColor: statusColor.withValues(alpha: 0.1),
        child: Icon(Icons.person_rounded, color: statusColor, size: 20),
      ),
      title: Text(
        penghuni.nama,
        style: const TextStyle(
          color: Color(0xFF101F50),
          fontWeight: FontWeight.w700,
          fontSize: 13,
        ),
      ),
      subtitle: Text(
        'Kamar ${penghuni.kamar}',
        style: const TextStyle(color: Color(0xFF8291AF), fontSize: 11),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              penghuni.status,
              style: TextStyle(
                color: statusColor,
                fontSize: 9,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'Opsi penghuni',
            icon: const Icon(Icons.more_vert_rounded, size: 20),
            onSelected: (value) {
              if (value == 'status') onEditStatus(penghuni);
              if (value == 'hapus') onHapus(penghuni);
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'status', child: Text('Ubah status')),
              PopupMenuItem(value: 'hapus', child: Text('Hapus penghuni')),
            ],
          ),
        ],
      ),
    );
  }
}

class _PenghuniStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  const _PenghuniStat({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFE3EAF2)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 17),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    color: Color(0xFF101F50),
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  label,
                  style: const TextStyle(
                    color: Color(0xFF8291AF),
                    fontSize: 10,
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
