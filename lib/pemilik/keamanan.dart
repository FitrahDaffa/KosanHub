import 'package:flutter/material.dart';
import 'package:flutter_application_1/pemilik/data/database_helper.dart';
import 'package:flutter_application_1/pemilik/pemilik_navigation_bar.dart';

class Keamanan extends StatefulWidget {
  const Keamanan({super.key});

  @override
  State<Keamanan> createState() => _KeamananState();
}

class _KeamananState extends State<Keamanan> {
  static const _blue = Color(0xFF2F80ED);
  static const _ink = Color(0xFF101F50);
  static const _muted = Color(0xFF8291AF);

  final _formKey = GlobalKey<FormState>();
  final _currentPassword = TextEditingController();
  final _newPassword = TextEditingController();
  final _confirmPassword = TextEditingController();
  bool _saving = false;
  bool _showCurrent = false;
  bool _showNew = false;
  bool _showConfirm = false;

  @override
  void dispose() {
    _currentPassword.dispose();
    _newPassword.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  Future<void> _changePassword() async {
    if (!_formKey.currentState!.validate()) return;

    final accountId = DatabaseHelper.instance.currentAccount?['id'] as int?;
    if (accountId == null) {
      _showMessage('Akun ini belum tersimpan di database.');
      return;
    }

    setState(() => _saving = true);
    try {
      final changed = await DatabaseHelper.instance.gantiPassword(
        accountId: accountId,
        passwordLama: _currentPassword.text,
        passwordBaru: _newPassword.text,
      );
      if (!mounted) return;

      if (!changed) {
        _showMessage('Password lama salah.');
        return;
      }

      _currentPassword.clear();
      _newPassword.clear();
      _confirmPassword.clear();
      _showMessage('Password berhasil diganti.');
    } catch (_) {
      if (mounted) _showMessage('Password gagal diganti. Coba lagi.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PemilikScaffold(
      selectedIndex: 4,
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        toolbarHeight: 62,
        title: const Text('Keamanan'),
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
            'Ganti password',
            style: TextStyle(
              color: _ink,
              fontSize: 21,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Masukkan password lama, lalu buat password baru.',
            style: TextStyle(color: _muted, fontSize: 12),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(17),
              border: Border.all(color: const Color(0xFFE8EDF5)),
            ),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  _PasswordField(
                    controller: _currentPassword,
                    label: 'Password lama',
                    visible: _showCurrent,
                    onToggle: () => setState(() => _showCurrent = !_showCurrent),
                    validator: (value) => value == null || value.isEmpty
                        ? 'Password lama wajib diisi.'
                        : null,
                  ),
                  const SizedBox(height: 13),
                  _PasswordField(
                    controller: _newPassword,
                    label: 'Password baru',
                    visible: _showNew,
                    onToggle: () => setState(() => _showNew = !_showNew),
                    validator: (value) => (value?.length ?? 0) < 8
                        ? 'Password baru minimal 8 karakter.'
                        : null,
                  ),
                  const SizedBox(height: 13),
                  _PasswordField(
                    controller: _confirmPassword,
                    label: 'Konfirmasi password baru',
                    visible: _showConfirm,
                    onToggle: () =>
                        setState(() => _showConfirm = !_showConfirm),
                    validator: (value) => value != _newPassword.text
                        ? 'Konfirmasi password belum cocok.'
                        : null,
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FilledButton(
                      onPressed: _saving ? null : _changePassword,
                      style: FilledButton.styleFrom(
                        backgroundColor: _blue,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _saving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Simpan password baru',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PasswordField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final bool visible;
  final VoidCallback onToggle;
  final String? Function(String?) validator;

  const _PasswordField({
    required this.controller,
    required this.label,
    required this.visible,
    required this.onToggle,
    required this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: !visible,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: const Icon(Icons.lock_outline_rounded),
        suffixIcon: IconButton(
          tooltip: visible ? 'Sembunyikan password' : 'Tampilkan password',
          onPressed: onToggle,
          icon: Icon(
            visible ? Icons.visibility_off_outlined : Icons.visibility_outlined,
          ),
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
