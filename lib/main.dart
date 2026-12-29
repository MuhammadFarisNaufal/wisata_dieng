import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/app_theme.dart';
import 'core/supabase_config.dart';
import 'pages/wisatawan/katalog_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi format tanggal Indonesia (Sen, Sel, Rab, dst.)
  await initializeDateFormatting('id_ID', null);

  // Inisialisasi koneksi Supabase
  await Supabase.initialize(
    url: SupabaseConfig.url,
    anonKey: SupabaseConfig.anonKey,
  );

  runApp(const WisataDiengApp());
}

class WisataDiengApp extends StatelessWidget {
  const WisataDiengApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Wisata Dieng Kulon',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const KatalogPage(),
    );
  }
}