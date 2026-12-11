import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'features/personagem/presentation/pages/personagens_page.dart';

void main() {
  runApp(const ProviderScope(child: SymbaApp()));
}

class SymbaApp extends StatelessWidget {
  const SymbaApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Symba',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF3F5A3A)),
          useMaterial3: true,
        ),
        darkTheme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF3F5A3A), brightness: Brightness.dark),
          useMaterial3: true,
        ),
        home: const PersonagensPage(),
      );
}
