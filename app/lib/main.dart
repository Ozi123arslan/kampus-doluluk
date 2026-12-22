import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:material_ui/material_ui.dart';

import 'core/theme.dart';
import 'data/local_cache.dart';
import 'firebase_options.dart';
import 'viewmodels/providers.dart';
import 'views/main_shell.dart';

/// Uygulamanın giriş noktası.
/// 1) Flutter motorunu hazırlar, 2) Firebase'e bağlanır,
/// 3) telefondaki Hive kutusunu açar,
/// 4) Riverpod'un ProviderScope'u ile uygulamayı başlatır.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // Çevrimdışı kayıt işini Hive yapıyor; Firestore'un kendi önbelleği kapalı.
  FirebaseFirestore.instance.settings = const Settings(persistenceEnabled: false);

  await Hive.initFlutter();
  final cache = LocalCache(await Hive.openBox<String>('cache'));

  runApp(
    ProviderScope(
      overrides: [localCacheProvider.overrideWithValue(cache)],
      child: const KampusDolulukApp(),
    ),
  );
}

class KampusDolulukApp extends StatelessWidget {
  const KampusDolulukApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kampüs Doluluk',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const MainShell(),
    );
  }
}
