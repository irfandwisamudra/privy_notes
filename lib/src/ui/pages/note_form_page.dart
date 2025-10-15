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
  final _title = TextEditingController();
  final _body = TextEditingController();
  bool _loading = false;

  final _api = ApiClient();
  final _storage = StorageService();

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final token = await _storage.getToken();
      if (token == null) throw Exception('Silakan login ulang');
      await _api.createNote(token, title: _title.text.trim(), body: _body.text.trim());
      if (!mounted) return;
      showSnack(context, 'Catatan dibuat');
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
      appBar: AppBar(title: const Text('Catatan Baru')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: pagePadding(context),
          child: Form(
            key: _form,
            child: Column(
              children: [
                TextFormField(
                  controller: _title,
                  decoration: const InputDecoration(labelText: 'Judul'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Judul wajib diisi' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _body,
                  minLines: 6,
                  maxLines: 12,
                  decoration: const InputDecoration(labelText: 'Isi catatan'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Isi catatan wajib diisi' : null,
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: primaryButtonStyle(context),
                    onPressed: _loading ? null : _save,
                    icon: _loading
                        ? const SizedBox(
                        width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.save),
                    label: const Text('Simpan'),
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
