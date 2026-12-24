import 'package:flutter/material.dart';
import 'package:flutter_application_1/pemilik/data/database_helper.dart';
import 'package:flutter_application_1/pemilik/pemilik_navigation_bar.dart';

class NotifikasiPemilik extends StatefulWidget {
  final int selectedIndex;

  const NotifikasiPemilik({super.key, this.selectedIndex = 4});

  @override
  State<NotifikasiPemilik> createState() => _NotifikasiPemilikState();
}

class _NotifikasiPemilikState extends State<NotifikasiPemilik> {
  late Future<Map<String, bool>> _preferences;
  late Future<List<Map<String, Object?>>> _notifications;

  int get _accountId =>
      DatabaseHelper.instance.currentAccount?['id'] as int? ?? -1;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  void _loadPreferences() {
    _preferences = DatabaseHelper.instance.getNotificationPreferences(_accountId);
    _notifications = DatabaseHelper.instance.getNotifications();
  }

  Future<void> _setPreference(String key, bool enabled) async {
    final current = await _preferences;
    if (!mounted) return;
    final updated = Map<String, bool>.from(current)..[key] = enabled;
    setState(() => _preferences = Future.value(updated));

    try {
      await DatabaseHelper.instance.setNotificationPreference(
        accountId: _accountId,
        key: key,
        enabled: enabled,
      );
    } catch (_) {
      if (!mounted) return;
      setState(_loadPreferences);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pengaturan gagal disimpan.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PemilikScaffold(
      selectedIndex: widget.selectedIndex,
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        toolbarHeight: 62,
        title: const Text('Notifikasi'),
        backgroundColor: const Color(0xFF2F80ED),
        foregroundColor: Colors.white,
        elevation: 0,
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 19,
          fontWeight: FontWeight.w800,
        ),
      ),
      body: FutureBuilder<Map<String, bool>>(
        future: _preferences,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Pengaturan gagal dimuat.'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final values = snapshot.data!;
          final notificationsEnabled = values['notifikasi_aktif'] ?? true;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
            children: [
              const Text(
                'Preferensi notifikasi',
                style: TextStyle(
                  color: Color(0xFF101F50),
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Pilih informasi yang ingin ditampilkan aplikasi.',
                style: TextStyle(color: Color(0xFF8291AF), fontSize: 12),
              ),
              const SizedBox(height: 15),
              _NotificationCard(
                children: [
                  _NotificationOption(
                    icon: Icons.notifications_active_outlined,
                    title: 'Notifikasi aplikasi',
                    subtitle: 'Matikan untuk menonaktifkan semua notifikasi.',
                    value: notificationsEnabled,
                    onChanged: (value) =>
                        _setPreference('notifikasi_aktif', value),
                  ),
                  _NotificationOption(
                    icon: Icons.person_add_alt_1_rounded,
                    title: 'Penghuni baru',
                    subtitle: 'Saat penghuni ditambahkan ke kos.',
                    value: notificationsEnabled &&
                        (values['penghuni_baru'] ?? true),
                    onChanged: notificationsEnabled
                        ? (value) => _setPreference('penghuni_baru', value)
                        : null,
                  ),
                  _NotificationOption(
                    icon: Icons.forum_outlined,
                    title: 'Chat grup',
                    subtitle: 'Pemberitahuan aktivitas grup penghuni.',
                    value: notificationsEnabled &&
                        (values['chat_grup'] ?? true),
                    onChanged: notificationsEnabled
                        ? (value) => _setPreference('chat_grup', value)
                        : null,
                  ),
                  _NotificationOption(
                    icon: Icons.apartment_outlined,
                    title: 'Perubahan data kos',
                    subtitle: 'Saat informasi atau status kos berubah.',
                    value: notificationsEnabled &&
                        (values['perubahan_kos'] ?? true),
                    showDivider: false,
                    onChanged: notificationsEnabled
                        ? (value) => _setPreference('perubahan_kos', value)
                        : null,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Text(
                'Aktivitas terbaru',
                style: TextStyle(
                  color: Color(0xFF101F50),
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              FutureBuilder<List<Map<String, Object?>>>(
                future: _notifications,
                builder: (context, notificationSnapshot) {
                  if (notificationSnapshot.hasError) {
                    return const Text('Notifikasi gagal dimuat.');
                  }
                  if (!notificationSnapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final notifications = notificationSnapshot.data!;
                  if (notifications.isEmpty) {
                    return const _EmptyNotifications();
                  }
                  return _NotificationCard(
                    children: [
                      for (var index = 0;
                          index < notifications.length;
                          index++)
                        _NotificationMessage(
                          notification: notifications[index],
                          showDivider: index < notifications.length - 1,
                          onTap: () async {
                            final id = notifications[index]['id'] as int;
                            await DatabaseHelper.instance.markNotificationRead(id);
                            if (mounted) setState(_loadPreferences);
                          },
                        ),
                    ],
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

class _EmptyNotifications extends StatelessWidget {
  const _EmptyNotifications();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFE8EDF5)),
      ),
      child: const Text(
        'Belum ada aktivitas. Notifikasi baru akan muncul di sini.',
        style: TextStyle(color: Color(0xFF8291AF), fontSize: 12),
      ),
    );
  }
}

class _NotificationMessage extends StatelessWidget {
  final Map<String, Object?> notification;
  final bool showDivider;
  final VoidCallback onTap;

  const _NotificationMessage({
    required this.notification,
    required this.showDivider,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isRead = notification['is_read'] == 1;
    return Column(
      children: [
        ListTile(
          onTap: onTap,
          leading: CircleAvatar(
            backgroundColor: isRead
                ? const Color(0xFFF0F3F8)
                : const Color(0xFFEAF2FF),
            child: Icon(
              notification['category'] == 'penghuni_baru'
                  ? Icons.person_add_alt_1_rounded
                  : Icons.notifications_active_outlined,
              color: const Color(0xFF2F80ED),
            ),
          ),
          title: Text(
            notification['title'] as String,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          ),
          subtitle: Text(notification['body'] as String),
          trailing: isRead
              ? null
              : const Icon(Icons.circle, color: Color(0xFF2F80ED), size: 10),
        ),
        if (showDivider) const Divider(height: 1, indent: 70, endIndent: 12),
      ],
    );
  }
}

class _NotificationCard extends StatelessWidget {
  final List<Widget> children;

  const _NotificationCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8EDF5)),
      ),
      child: Column(children: children),
    );
  }
}

class _NotificationOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final bool showDivider;
  final ValueChanged<bool>? onChanged;

  const _NotificationOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SwitchListTile.adaptive(
          value: value,
          onChanged: onChanged,
          secondary: Icon(icon, color: const Color(0xFF2F80ED)),
          title: Text(
            title,
            style: const TextStyle(
              color: Color(0xFF101F50),
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
          subtitle: Text(subtitle, style: const TextStyle(fontSize: 11)),
          activeTrackColor: const Color(0xFF2F80ED),
        ),
        if (showDivider)
          const Divider(height: 1, indent: 58, endIndent: 14),
      ],
    );
  }
}
