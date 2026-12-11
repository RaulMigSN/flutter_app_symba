import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_app_symba/core/database/app_database.dart';
import 'package:flutter_app_symba/core/di/providers.dart';
import 'package:flutter_app_symba/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Avança o relógio sem exigir que tudo pare (há indicadores de carregamento).
Future<void> esperar(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('cria um personagem e percorre a ficha num celular', (tester) async {
    // Tela de celular (360×780), onde o app é usado.
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        bancoProvider.overrideWithValue(db),
        // Leitura síncrona: IO real não termina dentro do relógio falso do teste.
        leitorDeAssetProvider.overrideWithValue((c) async => File(c).readAsStringSync()),
      ],
      child: const SymbaApp(),
    ));
    await esperar(tester);
    expect(find.text('Nenhum personagem ainda.\nCrie o primeiro para abrir a ficha.'), findsOneWidget);

    // Criação: nome e atributos padrão (8 × 10 = 80) já são válidos.
    await tester.tap(find.text('Novo personagem'));
    await esperar(tester);
    await tester.enterText(find.widgetWithText(TextField, 'Nome'), 'Tilda');
    await tester.pump();
    await tester.scrollUntilVisible(find.text('Criar personagem'), 200,
        scrollable: find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first);
    await tester.tap(find.text('Criar personagem'));
    await esperar(tester);

    // Abre direto na ficha.
    expect(find.text('Tilda'), findsWidgets);
    expect(find.byType(PageView), findsOneWidget);

    for (final aba in ['Atributos', 'Habilidades', 'Armas', 'Itens', 'Artefatos']) {
      await tester.drag(find.byType(PageView), const Offset(-400, 0));
      await esperar(tester);
      expect(tester.takeException(), isNull, reason: 'página $aba');
    }

    // Volta para a lista, que mostra o personagem salvo.
    await tester.pageBack();
    await esperar(tester);
    expect(find.text('Tilda'), findsOneWidget);

    // Encerra os streams do drift antes de fechar o banco.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
