import 'package:flutter/material.dart';
import '../../common/storage_service.dart';
import '../../data/api_client.dart';
import '../../data/models.dart';
import '../../common/ui_helpers.dart';
import '../widgets/note_card.dart';
import 'login_page.dart';
import 'note_detail_page.dart';
import 'note_form_page.dart';

class HomePage extends StatefulWidget {
  static const routeName = '/home';
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _api = ApiClient();
  final _storage = StorageService();

  int _tabIndex = 0;
  bool _loading = true;
  List<Note> _notes = [];
  String? _token;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      _token ??= await _storage.getToken();
      if (_token == null) {
        if (!mounted) return;
        Navigator.pushReplacementNamed(context, LoginPage.routeName);
        return;
      }
      final items = _tabIndex == 0
          ? await _api.getNotes(_token!)
          : await _api.getArchivedNotes(_token!);
      if (!mounted) return;
      setState(() => _notes = items);
    } catch (e) {
      if (!mounted) return;
      showSnack(context, e.toString(), error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _logout() async {
    await _storage.clearToken();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, LoginPage.routeName);
  }

  void _toCreate() async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => const NoteFormPage(),
        settings: const RouteSettings(name: NoteFormPage.routeName),
      ),
    );
    if (created == true) _load();
  }

  void _openDetail(Note note) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => NoteDetailPage(
          args: NoteDetailArgs(noteId: note.id),
        ),
        settings: const RouteSettings(name: NoteDetailPage.routeName),
      ),
    );
    _load();
  }

  Future<void> _toggleArchive(Note n) async {
    try {
      if (_token == null) _token = await _storage.getToken();
      if (_token == null) throw Exception('Silakan masuk kembali.');
      if (n.archived) {
        await _api.unarchive(_token!, n.id);
        showSnack(context, 'Catatan dipulihkan');
      } else {
        await _api.archive(_token!, n.id);
        showSnack(context, 'Catatan diarsipkan');
      }
      _load();
    } catch (e) {
      showSnack(context, e.toString(), error: true);
    }
  }

  Future<void> _delete(Note n) async {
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
    if (ok != true) return;
    try {
      if (_token == null) _token = await _storage.getToken();
      if (_token == null) throw Exception('Silakan masuk kembali.');
      await _api.delete(_token!, n.id);
      showSnack(context, 'Catatan dihapus');
      _load();
    } catch (e) {
      showSnack(context, e.toString(), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = _tabIndex == 0 ? 'Catatan' : 'Arsip';
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text('$title'),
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
          IconButton(onPressed: _load, icon: const Icon(Icons.refresh)),
          PopupMenuButton<String>(
            onSelected: (v) {
              if (v == 'logout') _logout();
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'logout', child: Text('Keluar')),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
          onRefresh: _load,
          child: ResponsiveCenter(
            maxContentWidth: 820,
            child: _notes.isEmpty
                ? emptyState(
              _tabIndex == 0 ? 'Belum ada catatan' : 'Belum ada arsip',
              _tabIndex == 0
                  ? 'Buat catatan baru dengan tombol + di kanan bawah.'
                  : 'Pindahkan catatan ke arsip untuk melihatnya di sini.',
              icon: Icons.note_add,
            )
                : ListView.builder(
              padding: const EdgeInsets.only(top: 8, bottom: 90),
              itemCount: _notes.length,
              itemBuilder: (_, i) => NoteCard(
                note: _notes[i],
                onTap: () => _openDetail(_notes[i]),
                onArchiveToggle: () => _toggleArchive(_notes[i]),
                onDelete: () => _delete(_notes[i]),
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: _tabIndex == 0
          ? FloatingActionButton.extended(
        onPressed: _toCreate,
        tooltip: 'Catatan baru',
        icon: const Icon(Icons.add),
        label: const Text('Catatan'),
      )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) {
          if (_tabIndex != i) {
            setState(() => _tabIndex = i);
            _load();
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.notes_outlined),
            selectedIcon: Icon(Icons.notes),
            label: 'Catatan',
          ),
          NavigationDestination(
            icon: Icon(Icons.archive_outlined),
            selectedIcon: Icon(Icons.archive),
            label: 'Arsip',
          ),
        ],
      ),
    );
  }
}
