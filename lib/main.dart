import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/preferencias.dart';
import 'core/tema.dart';
import 'features/personagem/presentation/pages/personagens_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Lidas antes da primeira tela, para abrir já no tema escolhido.
  final preferencias = await SharedPreferences.getInstance();
  runApp(ProviderScope(
    overrides: [preferenciasProvider.overrideWithValue(preferencias)],
    child: const SymbaApp(),
  ));
}

class SymbaApp extends ConsumerWidget {
  const SymbaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp(
        title: 'Ficha Symbaroum',
        debugShowCheckedModeBanner: false,
        theme: TemaSymbaroum.claro(),
        darkTheme: TemaSymbaroum.escuro(),
        themeMode: ref.watch(modoDoTemaProvider),
        home: const PersonagensPage(),
      );
}
