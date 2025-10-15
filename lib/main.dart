import 'package:flutter/material.dart';
import 'src/ui/pages/splash_page.dart';
import 'src/ui/pages/login_page.dart';
import 'src/ui/pages/register_page.dart';
import 'src/ui/pages/home_page.dart';
import 'src/ui/pages/note_detail_page.dart';
import 'src/ui/pages/note_form_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PrivyNotesApp());
}

class PrivyNotesApp extends StatelessWidget {
  const PrivyNotesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Privy Notes',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF3B82F6), // blue-500
        visualDensity: VisualDensity.standard,
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      routes: {
        SplashPage.routeName: (_) => const SplashPage(),
        LoginPage.routeName: (_) => const LoginPage(),
        RegisterPage.routeName: (_) => const RegisterPage(),
        HomePage.routeName: (_) => const HomePage(),
      },
      onGenerateRoute: (settings) {
        if (settings.name == NoteDetailPage.routeName) {
          final args = settings.arguments as NoteDetailArgs;
          return MaterialPageRoute(
            builder: (_) => NoteDetailPage(args: args),
          );
        }
        if (settings.name == NoteFormPage.routeName) {
          return MaterialPageRoute<bool>(
            builder: (_) => const NoteFormPage(),
          );
        }
        return null;
      },
      initialRoute: SplashPage.routeName,
    );
  }
}
