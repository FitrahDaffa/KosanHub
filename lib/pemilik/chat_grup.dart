import 'package:flutter/material.dart';
import 'package:flutter_application_1/pemilik/data/database_helper.dart';
import 'package:flutter_application_1/pemilik/data/kosan_data.dart';
import 'package:flutter_application_1/pemilik/pemilik_navigation_bar.dart';

class ChatGrup extends StatelessWidget {
  const ChatGrup({super.key});

  static const _blue = Color(0xFF2F80ED);
  static const _ink = Color(0xFF101F50);

  @override
  Widget build(BuildContext context) {
    return PemilikScaffold(
      selectedIndex: 2,
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        toolbarHeight: 62,
        title: const Text('Chat Grup'),
        backgroundColor: const Color(0xFF2F80ED),
        foregroundColor: Colors.white,
        elevation: 0,
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 19,
          fontWeight: FontWeight.w800,
        ),
      ),
      body: FutureBuilder<List<DataKos>>(
        future: DatabaseHelper.instance.getKos(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Daftar kos gagal dimuat.'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final kos = snapshot.data!;
          if (kos.isEmpty) {
            return const Center(child: Text('Belum ada kos untuk dibuat grup.'));
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 26),
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF2FF),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFD7E6FF)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.forum_rounded, color: _blue, size: 25),
                    SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Komunikasi penghuni',
                            style: TextStyle(
                              color: _ink,
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(height: 3),
                          Text(
                            'Pilih kos untuk membuka ruang chat grup.',
                            style: TextStyle(
                              color: Color(0xFF8998B5),
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 15),
              for (final item in kos)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _KosGroupTile(kos: item),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _KosGroupTile extends StatelessWidget {
  final DataKos kos;

  const _KosGroupTile({required this.kos});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<DataPenghuni>>(
      future: DatabaseHelper.instance.getPenghuni(idKos: kos.id),
      builder: (context, snapshot) {
        final penghuniAktif = snapshot.data
                ?.where((item) => item.status == 'Aktif')
                .length ??
            0;
        return Card(
          elevation: 0,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
            side: const BorderSide(color: Color(0xFFE3EAF4)),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 6,
            ),
            leading: CircleAvatar(
              backgroundColor: const Color(0xFFEAF2FF),
              child: Icon(Icons.groups_rounded, color: Colors.blue.shade700),
            ),
            title: Text(
              kos.nama,
              style: const TextStyle(
                color: Color(0xFF101F50),
                fontWeight: FontWeight.w700,
              ),
            ),
            subtitle: Text(
              snapshot.hasData
                  ? '$penghuniAktif penghuni aktif'
                  : 'Memuat penghuni...',
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => PercakapanGrup(kos: kos)),
            ),
          ),
        );
      },
    );
  }
}

class PercakapanGrup extends StatefulWidget {
  final DataKos kos;

  const PercakapanGrup({super.key, required this.kos});

  @override
  State<PercakapanGrup> createState() => _PercakapanGrupState();
}

class _PercakapanGrupState extends State<PercakapanGrup> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  late Future<List<Map<String, Object?>>> _messages;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _loadMessages();
  }

  void _loadMessages() {
    _messages = DatabaseHelper.instance.getPesanGrup(widget.kos.id);
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final message = _messageController.text.trim();
    if (message.isEmpty || _sending) return;

    setState(() => _sending = true);
    try {
      final sender = DatabaseHelper.instance.currentAccount?['nama'] as String? ??
          'Pemilik';
      await DatabaseHelper.instance.kirimPesanGrup(
        kosId: widget.kos.id,
        sender: sender,
        message: message,
      );
      if (!mounted) return;
      _messageController.clear();
      setState(_loadMessages);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
          );
        }
      });
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pesan gagal dikirim.')),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PemilikScaffold(
      selectedIndex: 2,
      backgroundColor: const Color(0xFFF3F6FA),
      appBar: AppBar(
        toolbarHeight: 64,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.kos.nama, style: const TextStyle(fontSize: 17)),
            const Text('Grup penghuni', style: TextStyle(fontSize: 11)),
          ],
        ),
        backgroundColor: const Color(0xFF2F80ED),
        foregroundColor: Colors.white,
        elevation: 0,
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.w800,
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: FutureBuilder<List<Map<String, Object?>>>(
              future: _messages,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text('Pesan gagal dimuat.'));
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final messages = snapshot.data!;
                if (messages.isEmpty) {
                  return const Center(
                    child: Text('Belum ada pesan. Mulai percakapan grup.'),
                  );
                }
                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(14),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final item = messages[index];
                    return Align(
                      alignment: Alignment.centerRight,
                      child: Container(
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.sizeOf(context).width * 0.78,
                        ),
                        margin: const EdgeInsets.only(bottom: 9),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2F80ED),
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x1A18314F),
                              blurRadius: 10,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item['sender'] as String,
                              style: const TextStyle(
                                color: Color(0xFFDCEAFF),
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              item['message'] as String,
                              style: const TextStyle(color: Colors.white),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              _formatTime(item['created_at'] as String?),
                              style: const TextStyle(
                                color: Color(0xFFDCEAFF),
                                fontSize: 9,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 9, 12, 9),
              color: Colors.white,
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      minLines: 1,
                      maxLines: 4,
                      textInputAction: TextInputAction.newline,
                      decoration: InputDecoration(
                        hintText: 'Tulis pesan untuk grup...',
                        filled: true,
                        fillColor: const Color(0xFFF3F6FA),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(22),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: _sending ? null : _sendMessage,
                    tooltip: 'Kirim pesan',
                    icon: _sending
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.send_rounded),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(String? raw) {
    if (raw == null) return '';
    final time = DateTime.tryParse(raw);
    if (time == null) return raw;
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }
}
