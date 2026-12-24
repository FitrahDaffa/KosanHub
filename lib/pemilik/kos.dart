import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geocoding/geocoding.dart';
import 'package:flutter_application_1/pemilik/data/kosan_data.dart';
import 'package:flutter_application_1/pemilik/data/database_helper.dart';
import 'package:flutter_application_1/pemilik/pemilik_navigation_bar.dart';
import 'package:flutter_application_1/pemilik/penghuni.dart';
import 'package:flutter_application_1/pemilik/widgets/kos_card.dart';
import 'package:flutter_application_1/pemilik/widgets/tenant_summary.dart';
import 'package:latlong2/latlong.dart';

class Kos extends StatefulWidget {
  const Kos({super.key});

  @override
  State<Kos> createState() => _KosState();
}

class _KosState extends State<Kos> {
  final _searchController = TextEditingController();
  bool _loadingKos = true;
  String _query = '';

  @override
  void initState() { super.initState(); _loadKos(); }
  Future<void> _loadKos() async {
    try { final kos = await DatabaseHelper.instance.getKos(); if (kos.isNotEmpty) { daftarKos..clear()..addAll(kos); } }
    finally { if (mounted) setState(() => _loadingKos = false); }
  }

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
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        toolbarHeight: 62,
        title: const Text('Kos & kamar'),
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
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 26),
        children: [
          Container(
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF2F80ED), Color(0xFF2F80ED)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              children: [
                CircleAvatar(
                  radius: 23,
                  backgroundColor: Color(0x33FFFFFF),
                  child: Icon(Icons.apartment_rounded, color: Colors.white),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Kelola properti',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'Atur kos, kamar, dan informasi penghuni.',
                        style: TextStyle(
                          color: Color(0xFFE4EEFF),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          TenantSummary(jumlahKosOverride: jumlahKos()),
          const SizedBox(height: 19),
          LayoutBuilder(
            builder: (context, constraints) {
              final title = const Text(
                'Daftar Kos',
                style: TextStyle(
                  color: Color(0xFF101F50),
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              );
              final search = _buildSearchField();
              final addButton = ElevatedButton.icon(
                onPressed: _showAddKosDialog,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Tambah kos'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2F80ED),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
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
          else if (_loadingKos)
            const Center(child: CircularProgressIndicator())
          else
            ..._filteredKos.map(
              (kos) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: KosCard(
                  kos: kos,
                  onEdit: () => _editKos(kos),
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
    showDialog<DataKos>(
      context: context,
      builder: (_) => const _AddKosDialog(),
    ).then((kos) async {
      if (kos != null && mounted) {
        await DatabaseHelper.instance.tambahKos(kos);
        setState(() => tambahKos(kos));
      }
    });
  }

  Future<void> _editKos(DataKos kos) async {
    final updated = await showDialog<DataKos>(
      context: context,
      builder: (_) => _EditKosDialog(kos: kos),
    );
    if (updated == null || !mounted) return;
    await DatabaseHelper.instance.updateKos(updated);
    final index = daftarKos.indexWhere((item) => item.id == updated.id);
    if (index != -1) daftarKos[index] = updated;
    setState(() {});
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      onChanged: (value) => setState(() => _query = value.trim().toLowerCase()),
      decoration: InputDecoration(
        hintText: 'Cari nama atau alamat kos',
        prefixIcon: const Icon(Icons.search, color: Color(0xFF748AB4)),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFE0E6EF)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF2F80ED), width: 1.4),
        ),
      ),
    );
  }
}

class _AddKosDialog extends StatefulWidget {
  const _AddKosDialog();

  @override
  State<_AddKosDialog> createState() => _AddKosDialogState();
}

class _EditKosDialog extends StatefulWidget {
  final DataKos kos;
  const _EditKosDialog({required this.kos});
  @override
  State<_EditKosDialog> createState() => _EditKosDialogState();
}

class _EditKosDialogState extends State<_EditKosDialog> {
  static const _initialPosition = LatLng(-6.9147, 107.6098);
  late final _nama = TextEditingController(text: widget.kos.nama);
  late final _alamat = TextEditingController(text: widget.kos.alamat);
  late final _kamar = TextEditingController(text: widget.kos.jumlahKamar.toString());
  LatLng? _selectedPosition;
  bool _resolving = false;
  late String _status = widget.kos.statusTampilan;

  Future<void> _selectLocation(LatLng position) async {
    setState(() { _selectedPosition = position; _resolving = true; });
    try {
      final places = await placemarkFromCoordinates(position.latitude, position.longitude);
      if (!mounted) return;
      if (places.isNotEmpty) {
        final place = places.first;
        final address = [place.street, place.subLocality, place.locality, place.subAdministrativeArea, place.administrativeArea]
            .whereType<String>().map((part) => part.trim()).where((part) => part.isNotEmpty).toSet().join(', ');
        _alamat.text = address.isEmpty ? '${position.latitude.toStringAsFixed(5)}, ${position.longitude.toStringAsFixed(5)}' : address;
      } else {
        _alamat.text = '${position.latitude.toStringAsFixed(5)}, ${position.longitude.toStringAsFixed(5)}';
      }
    } catch (_) {
      if (mounted) _alamat.text = '${position.latitude.toStringAsFixed(5)}, ${position.longitude.toStringAsFixed(5)}';
    } finally { if (mounted) setState(() => _resolving = false); }
  }

  @override
  void dispose() { _nama.dispose(); _alamat.dispose(); _kamar.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Edit Kos'),
    content: SizedBox(width: 360, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
      TextField(controller: _nama, decoration: const InputDecoration(labelText: 'Nama kos')),
      ClipRRect(borderRadius: BorderRadius.circular(8), child: SizedBox(height: 180, child: FlutterMap(
        options: MapOptions(initialCenter: _initialPosition, initialZoom: 14, onTap: (_, point) => _selectLocation(point)),
        children: [
          TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'com.example.flutter_application_1'),
          if (_selectedPosition != null) MarkerLayer(markers: [Marker(point: _selectedPosition!, width: 40, height: 40, child: const Icon(Icons.location_pin, color: Colors.pink, size: 40))]),
          ExpandableAttributionLayer(
            expandedBuilder: (_) => const Text('© OpenStreetMap contributors'),
          ),
        ],
      ))),
      const Align(alignment: Alignment.centerLeft, child: Text('Ketuk peta untuk memperbarui alamat', style: TextStyle(fontSize: 12, color: Colors.black54))),
      TextField(controller: _alamat, decoration: InputDecoration(labelText: 'Alamat', suffixIcon: _resolving ? const Padding(padding: EdgeInsets.all(12), child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))) : null)),
      TextField(controller: _kamar, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Jumlah kamar')),
      DropdownButtonFormField<String>(
        initialValue: _status,
        decoration: const InputDecoration(labelText: 'Status kos'),
        items: const ['Aktif', 'Renovasi', 'Tidak Aktif'].map((value) => DropdownMenuItem(value: value, child: Text(value))).toList(),
        onChanged: (value) { if (value != null) setState(() => _status = value); },
      ),
    ]))),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
      FilledButton(onPressed: () {
        final nama = _nama.text.trim();
        final alamat = _alamat.text.trim();
        final kamar = int.tryParse(_kamar.text.trim());
        if (nama.isEmpty || alamat.isEmpty || kamar == null || kamar < 1) return;
        Navigator.pop(context, DataKos(id: widget.kos.id, nama: nama, alamat: alamat, jumlahKamar: kamar, aktif: _status == 'Aktif', status: _status, warna: widget.kos.warna));
      }, child: const Text('Simpan')),
    ],
  );
}

class _AddKosDialogState extends State<_AddKosDialog> {
  static const _initialPosition = LatLng(-6.9147, 107.6098);
  final _mapController = MapController();
  final _namaController = TextEditingController();
  final _alamatController = TextEditingController();
  final _jumlahKamarController = TextEditingController();
  LatLng? _selectedPosition;
  bool _isResolvingAddress = false;

  @override
  void dispose() {
    _namaController.dispose();
    _alamatController.dispose();
    _jumlahKamarController.dispose();
    super.dispose();
  }

  Future<void> _selectLocation(LatLng position) async {
    setState(() {
      _selectedPosition = position;
      _isResolvingAddress = true;
    });
    try {
      final placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );
      if (!mounted) return;
      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        final address = [
          place.street,
          place.subLocality,
          place.locality,
          place.subAdministrativeArea,
          place.administrativeArea,
        ].whereType<String>().map((part) => part.trim())
            .where((part) => part.isNotEmpty).toSet().join(', ');
        _alamatController.text = address.isEmpty
            ? '${position.latitude.toStringAsFixed(5)}, ${position.longitude.toStringAsFixed(5)}'
            : address;
      } else {
        _alamatController.text = '${position.latitude.toStringAsFixed(5)}, ${position.longitude.toStringAsFixed(5)}';
      }
    } catch (_) {
      if (mounted) {
        _alamatController.text = '${position.latitude.toStringAsFixed(5)}, ${position.longitude.toStringAsFixed(5)}';
      }
    } finally {
      if (mounted) setState(() => _isResolvingAddress = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Tambah Kos'),
      content: SizedBox(
        width: 360,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  height: 180,
                  child: FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(
                      initialCenter: _initialPosition,
                      initialZoom: 14,
                      onTap: (_, position) => _selectLocation(position),
                    ),
                    children: [
                      TileLayer(
                        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.example.flutter_application_1',
                      ),
                      if (_selectedPosition != null)
                        MarkerLayer(markers: [
                          Marker(
                            point: _selectedPosition!,
                            width: 40,
                            height: 40,
                            child: const Icon(Icons.location_pin, color: Colors.pink, size: 40),
                          ),
                        ]),
                      ExpandableAttributionLayer(
                        expandedBuilder: (_) =>
                            const Text('© OpenStreetMap contributors'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 6),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text('Ketuk peta untuk memilih lokasi kos', style: TextStyle(fontSize: 12, color: Colors.black54)),
              ),
              const SizedBox(height: 8),
              TextField(controller: _namaController, decoration: const InputDecoration(labelText: 'Nama kos')),
              TextField(
                controller: _alamatController,
                readOnly: false,
                decoration: InputDecoration(
                  labelText: 'Alamat',
                  suffixIcon: _isResolvingAddress
                      ? const Padding(padding: EdgeInsets.all(12), child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)))
                      : null,
                ),
              ),
              TextField(controller: _jumlahKamarController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Jumlah kamar')),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
        ElevatedButton(
          onPressed: () {
            final nama = _namaController.text.trim();
            final alamat = _alamatController.text.trim();
            final kamar = int.tryParse(_jumlahKamarController.text.trim());
            if (nama.isEmpty || alamat.isEmpty || kamar == null || kamar < 1) return;
            Navigator.pop(context, DataKos(
              id: DateTime.now().microsecondsSinceEpoch.toString(),
              nama: nama,
              alamat: alamat,
              jumlahKamar: kamar,
              warna: const [Color(0xFFB7D7F5), Color(0xFFE8F2FF)],
            ));
          },
          child: const Text('Tambah'),
        ),
      ],
    );
  }
}
