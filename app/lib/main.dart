import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme.dart';
import 'firebase_options.dart';
import 'repositories/venue_repository.dart';
import 'views/venue_list_screen.dart';

/// Uygulamanın giriş noktası.
/// 1) Flutter motorunu hazırlar, 2) Firebase'e bağlanır,
/// 3) Firestore'da mekan yoksa 8 mekanı yükler,
/// 4) Riverpod'un ProviderScope'u ile uygulamayı başlatır.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  try {
    await VenueRepository(FirebaseFirestore.instance).seedIfEmpty();
  } catch (e) {
    debugPrint('Mekanlar yüklenemedi: $e');
  }
  runApp(const ProviderScope(child: KampusDolulukApp()));
}

class KampusDolulukApp extends StatelessWidget {
  const KampusDolulukApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kampüs Doluluk',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const VenueListScreen(),
    );
  }
}
