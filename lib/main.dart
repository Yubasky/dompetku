import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/theme_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await initializeDateFormatting('id_ID');
    await initializeDateFormatting('en_US');
    Intl.defaultLocale = 'id_ID';

    final configError = await _initBackend();
    if (configError != null) {
      runApp(ConfigErrorApp(message: configError));
      return;
    }

    final themeProvider = ThemeProvider();
    await themeProvider.load();
    final authProvider = AuthProvider();

    runApp(
      DompetKuApp(authProvider: authProvider, themeProvider: themeProvider),
    );
  } catch (e) {
    runApp(ConfigErrorApp(message: 'Gagal memulai aplikasi:\n$e'));
  }
}

/// Muat `.env` lalu inisialisasi Supabase. Mengembalikan pesan error bila gagal.
Future<String?> _initBackend() async {
  try {
    await dotenv.load(fileName: '.env');
  } catch (_) {
    return 'File .env tidak ditemukan.\n'
        'Salin .env.example menjadi .env lalu isi SUPABASE_URL dan SUPABASE_ANON_KEY.';
  }

  final url = (dotenv.env['SUPABASE_URL'] ?? '').trim();
  final key = (dotenv.env['SUPABASE_ANON_KEY'] ?? '').trim();
  final isPlaceholder = url.isEmpty ||
      key.isEmpty ||
      url.contains('your-project') ||
      url.contains('PROJECT_REF') ||
      key.contains('your-anon-key');
  if (isPlaceholder) {
    return 'SUPABASE_URL / SUPABASE_ANON_KEY di file .env belum diisi.\n'
        'Ambil dari Supabase Dashboard > Project Settings > API (gunakan anon key).';
  }

  try {
    await Supabase.initialize(url: url, publishableKey: key);
  } catch (_) {
    return 'Gagal menginisialisasi Supabase. Periksa nilai SUPABASE_URL dan SUPABASE_ANON_KEY.';
  }
  return null;
}

/// Layar petunjuk bila konfigurasi `.env` belum benar
class ConfigErrorApp extends StatelessWidget {
  final String message;

  const ConfigErrorApp({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      theme: AppTheme.lightTheme,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('id', 'ID')],
      home: Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.settings_suggest_rounded, size: 64),
                  const SizedBox(height: 16),
                  const Text(
                    'Konfigurasi belum lengkap',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 12),
                  Text(message, textAlign: TextAlign.center),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
