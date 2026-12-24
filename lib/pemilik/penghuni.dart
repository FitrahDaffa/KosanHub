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
      backgroundColor: const Color(0xFFF3F7FF),
      appBar: AppBar(
        title: Text(
          kosDipilih == null ? 'Penghuni' : 'Penghuni ${kosDipilih.nama}',
        ),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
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
          return RefreshIndicator(
            onRefresh: () async => _segarkan(),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Daftar Penghuni',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: _tampilkanForm,
                      icon: const Icon(Icons.add),
                      label: const Text('Tambah'),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text('Data tersimpan di database perangkat.'),
                const SizedBox(height: 16),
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
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: Row(
            children: [
              const Icon(Icons.apartment, color: Colors.blue),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  kos.nama,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              Text('${penghuni.length} orang'),
            ],
          ),
        ),
        if (penghuni.isEmpty)
          const ListTile(title: Text('Belum ada penghuni.'))
        else
          ...penghuni.map(
            (orang) => _BarisPenghuni(penghuni: orang, onHapus: onHapus, onEditStatus: onEditStatus),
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
  Widget build(BuildContext context) => ListTile(
    leading: const CircleAvatar(
      backgroundColor: Color(0xFFE7F0FF),
      child: Icon(Icons.person, color: Colors.blue),
    ),
    title: Text(penghuni.nama),
    subtitle: Text('Kamar ${penghuni.kamar}'),
    trailing: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          penghuni.status,
          style: TextStyle(
            color: penghuni.status == 'Aktif' ? Colors.green : Colors.orange,
          ),
        ),
        IconButton(
          tooltip: 'Edit status penghuni',
          icon: const Icon(Icons.edit_outlined),
          onPressed: () => onEditStatus(penghuni),
        ),
        IconButton(
          tooltip: 'Hapus penghuni',
          icon: const Icon(Icons.delete_outline),
          onPressed: () => onHapus(penghuni),
        ),
      ],
    ),
  );
}
