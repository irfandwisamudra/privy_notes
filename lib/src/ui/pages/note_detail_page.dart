import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../common/ui_helpers.dart';
import '../../data/api_client.dart';
import '../../data/models.dart';
import '../../common/storage_service.dart';

class NoteDetailArgs {
  final String noteId;
  NoteDetailArgs({required this.noteId});
}

class NoteDetailPage extends StatefulWidget {
  static const routeName = '/note/detail';
  final NoteDetailArgs args;
  const NoteDetailPage({super.key, required this.args});

  @override
  State<NoteDetailPage> createState() => _NoteDetailPageState();
}

class _NoteDetailPageState extends State<NoteDetailPage> {
  final _api = ApiClient();
  final _storage = StorageService();
  Note? _note;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final token = await _storage.getToken();
      if (token == null) throw Exception('Silakan login ulang');
      final note = await _api.getNoteById(token, widget.args.noteId);
      if (!mounted) return;
      setState(() => _note = note);
    } catch (e) {
      if (!mounted) return;
      showSnack(context, e.toString(), error: true);
      Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _doArchiveToggle() async {
    if (_note == null) return;
    try {
      final token = await _storage.getToken();
      if (token == null) throw Exception('Silakan login ulang');
      if (_note!.archived) {
        await _api.unarchive(token, _note!.id);
        showSnack(context, 'Catatan dipulihkan');
      } else {
        await _api.archive(token, _note!.id);
        showSnack(context, 'Catatan diarsipkan');
      }
      await _load();
    } catch (e) {
      showSnack(context, e.toString(), error: true);
    }
  }

  Future<void> _doDelete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus catatan?'),
        content: const Text('Tindakan ini tidak bisa dibatalkan.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          FilledButton.tonal(onPressed: () => Navigator.pop(context, true), child: const Text('Hapus')),
        ],
      ),
    );
    if (ok != true || _note == null) return;
    try {
      final token = await _storage.getToken();
      if (token == null) throw Exception('Silakan login ulang');
      await _api.delete(token, _note!.id);
      if (!mounted) return;
      showSnack(context, 'Catatan dihapus');
      Navigator.pop(context);
    } catch (e) {
      showSnack(context, e.toString(), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final note = _note;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Catatan'),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF3B82F6), Color(0xFF6366F1)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        foregroundColor: Colors.white,
        backgroundColor: Colors.transparent,
        actions: [
          if (note != null)
            IconButton(
              tooltip: note.archived ? 'Unarchive' : 'Archive',
              onPressed: _doArchiveToggle,
              icon: Icon(note.archived ? Icons.unarchive : Icons.archive_outlined),
            ),
          if (note != null)
            IconButton(
              tooltip: 'Hapus',
              onPressed: _doDelete,
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : note == null
            ? emptyState('Tidak ditemukan', 'Catatan mungkin sudah dihapus.')
            : Padding(
          padding: pagePadding(context),
          child: ResponsiveCenter(
            maxContentWidth: 820,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  note.title,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.access_time, size: 16, color: Colors.grey.shade600),
                    const SizedBox(width: 6),
                    Text(
                      DateFormat('dd MMM yyyy, HH:mm').format(note.createdAt),
                      style: TextStyle(color: Colors.grey.shade700),
                    ),
                  ],
                ),
                const Divider(height: 24),
                Expanded(
                  child: SingleChildScrollView(
                    child: Text(
                      note.body,
                      style: const TextStyle(fontSize: 16, height: 1.5),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
