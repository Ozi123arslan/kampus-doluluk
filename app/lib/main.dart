import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme.dart';
import 'firebase_options.dart';
import 'views/venue_list_screen.dart';

/// Uygulamanın giriş noktası.
/// 1) Flutter motorunu hazırlar, 2) Firebase'e bağlanır,
/// 3) Riverpod'un ProviderScope'u ile uygulamayı başlatır.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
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
