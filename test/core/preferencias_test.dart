import 'package:flutter/material.dart';
import 'package:flutter_app_symba/core/preferencias.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('o tema escolhido fica salvo no celular', () async {
    SharedPreferences.setMockInitialValues({'modo_do_tema': 'dark'});
    final prefs = await SharedPreferences.getInstance();
    final c = ProviderContainer(overrides: [preferenciasProvider.overrideWithValue(prefs)]);
    addTearDown(c.dispose);

    expect(c.read(modoDoTemaProvider), ThemeMode.dark);
    await c.read(modoDoTemaProvider.notifier).definir(ThemeMode.light);
    expect(c.read(modoDoTemaProvider), ThemeMode.light);
    expect(prefs.getString('modo_do_tema'), 'light');
  });

  test('sem nada salvo, segue o celular', () {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    expect(c.read(modoDoTemaProvider), ThemeMode.system);
  });
}
