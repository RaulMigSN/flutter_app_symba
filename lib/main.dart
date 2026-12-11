import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/tema.dart';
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
    theme: TemaSymbaroum.claro(),
    darkTheme: TemaSymbaroum.escuro(),
    home: const PersonagensPage(),
  );
}
