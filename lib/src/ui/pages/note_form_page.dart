import 'package:flutter/material.dart';
import '../../common/ui_helpers.dart';
import '../../data/api_client.dart';
import '../../common/storage_service.dart';

class NoteFormPage extends StatefulWidget {
  static const routeName = '/note/new';
  const NoteFormPage({super.key});

  @override
  State<NoteFormPage> createState() => _NoteFormPageState();
}

class _NoteFormPageState extends State<NoteFormPage> {
  final _form = GlobalKey<FormState>();
  final _judul = TextEditingController();
  final _isi = TextEditingController();
  bool _loading = false;

  final _api = ApiClient();
  final _storage = StorageService();

  @override
  void dispose() {
    _judul.dispose();
    _isi.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final token = await _storage.getToken();
      if (token == null) throw Exception('Silakan masuk kembali.');
      await _api.createNote(token, title: _judul.text.trim(), body: _isi.text.trim());
      if (!mounted) return;
      showSnack(context, 'Catatan berhasil dibuat');
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      showSnack(context, e.toString(), error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Catatan Baru'),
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
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: pagePadding(context),
          child: ResponsiveCenter(
            maxContentWidth: 720,
            child: Form(
              key: _form,
              child: Column(
                children: [
                  TextFormField(
                    controller: _judul,
                    decoration: const InputDecoration(labelText: 'Judul'),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Judul wajib diisi' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _isi,
                    minLines: 8,
                    maxLines: 20,
                    decoration: const InputDecoration(
                      labelText: 'Isi catatan',
                      alignLabelWithHint: true,
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Isi catatan wajib diisi' : null,
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: outlineButtonStyle(context),
                          onPressed: _loading ? null : () => Navigator.pop(context),
                          child: const Text('Batal'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          style: primaryButtonStyle(context),
                          onPressed: _loading ? null : _simpan,
                          child: _loading
                              ? const SizedBox(
                              width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                              : const Text('Simpan'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
