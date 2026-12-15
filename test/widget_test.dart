import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_app_symba/core/database/app_database.dart';
import 'package:flutter_app_symba/core/di/providers.dart';
import 'package:flutter_app_symba/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixtures/catalogo_de_teste.dart';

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
        // Catálogo de teste, como se viesse embutido no app.
        leitorDeAssetProvider.overrideWithValue(lerCatalogoDeTeste),
      ],
      child: const SymbaApp(),
    ));
    await esperar(tester);
    expect(find.text('Nenhum personagem ainda'), findsOneWidget);

    // Passo a passo: sem nome não avança; atributos padrão (8 × 10 = 80) já valem.
    await tester.tap(find.text('Criar meu primeiro personagem'));
    await esperar(tester);
    expect(find.text('Passo 1 de 5 · Conceito'), findsOneWidget);
    expect(find.text('Dê um nome ao personagem para continuar.'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextField, 'Nome'), 'Tilda');
    await tester.pump();
    for (final proximo in ['Raça', 'Arquétipo', 'Atributos', 'Revisão']) {
      await tester.tap(find.text('Próximo: $proximo'));
      await esperar(tester);
      expect(find.textContaining(proximo), findsWidgets);
    }
    await tester.tap(find.text('Criar personagem'));
    await esperar(tester);

    // Abre direto na ficha.
    expect(find.text('Tilda'), findsWidgets);
    expect(find.byType(PageView), findsOneWidget);

    for (final aba in ['Atributos', 'Habilidades', 'Armas', 'Itens', 'Artefatos']) {
      await tester.drag(find.byType(PageView), const Offset(-400, 0));
      await esperar(tester);
      expect(tester.takeException(), isNull, reason: 'página $aba');
      if (aba == 'Atributos') {
        // Atalhos de combate: −1 e +1 de Vitalidade, sem diálogo.
        expect(find.byTooltip('Recuperar 1 de Vitalidade'), findsOneWidget);
        await tester.tap(find.byTooltip('Perder 1 de Vitalidade'));
        await esperar(tester);
        expect(find.text('9'), findsOneWidget);
        await tester.tap(find.byTooltip('Recuperar 1 de Vitalidade'));
        await esperar(tester);
        expect(find.text('9'), findsNothing);
      }
    }

    // Volta para a lista, que mostra o personagem salvo.
    await tester.pageBack();
    await esperar(tester);
    expect(find.text('Tilda'), findsOneWidget);

    // Segurar o cartão abre as opções; excluir pede confirmação.
    await tester.longPress(find.text('Tilda'));
    await esperar(tester);
    await tester.tap(find.text('Excluir personagem'));
    await esperar(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Excluir'));
    await esperar(tester);
    expect(find.text('Nenhum personagem ainda'), findsOneWidget);

    // Encerra os streams do drift antes de fechar o banco.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('app sem catálogo: cadastra uma habilidade à mão pelo Catálogo', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        bancoProvider.overrideWithValue(db),
        leitorDeAssetProvider.overrideWithValue(lerSemCatalogo),
      ],
      child: const SymbaApp(),
    ));
    await esperar(tester);

    await tester.tap(find.byTooltip('Catálogo'));
    await esperar(tester);
    expect(find.textContaining('O catálogo está vazio'), findsOneWidget);

    await tester.tap(find.text('Cadastrar habilidade'));
    await esperar(tester);
    await tester.enterText(find.widgetWithText(TextField, 'Nome'), 'Atirador');
    await tester.pump();
    await tester.enterText(find.widgetWithText(TextField, 'O que faz').first, 'Dano um passo acima.');
    await tester.dragUntilVisible(find.text('Salvar no catálogo'), find.byType(ListView), const Offset(0, -300));
    await tester.tap(find.text('Salvar no catálogo'));
    await esperar(tester);

    // De volta ao Catálogo, com a habilidade contada.
    expect(find.text('Habilidades, poderes, traços, dádivas e fardos'), findsOneWidget);
    final salva = (await db.select(db.entradasDoCatalogo).get()).single;
    expect((salva.id, salva.origem), ('atirador', 'manual'));

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
