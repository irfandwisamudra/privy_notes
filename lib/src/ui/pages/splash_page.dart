import 'package:flutter/material.dart';
import '../../common/storage_service.dart';
import '../../data/api_client.dart';
import '../../common/ui_helpers.dart';
import 'login_page.dart';
import '../pages/home_page.dart';

class SplashPage extends StatefulWidget {
  static const routeName = '/';
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  final _storage = StorageService();
  final _api = ApiClient();

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    try {
      final token = await _storage.getToken();
      if (token == null) {
        if (!mounted) return;
        Navigator.pushReplacementNamed(context, LoginPage.routeName);
        return;
      }
      await _api.getMe(token); // validate token
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, HomePage.routeName);
    } catch (e) {
      if (!mounted) return;
      showSnack(context, 'Silakan login kembali');
      Navigator.pushReplacementNamed(context, LoginPage.routeName);
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
