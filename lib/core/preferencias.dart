import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Preferências do app, guardadas no próprio celular. O `main` lê antes de
/// abrir a primeira tela (para o tema não piscar) e sobrescreve este provider.
/// Nos testes fica nulo: as escolhas valem só enquanto o app está aberto.
final preferenciasProvider = Provider<SharedPreferences?>((ref) => null);

/// Claro, escuro ou o mesmo do celular.
final modoDoTemaProvider = NotifierProvider<ModoDoTema, ThemeMode>(ModoDoTema.new);

class ModoDoTema extends Notifier<ThemeMode> {
  static const _chave = 'modo_do_tema';

  @override
  ThemeMode build() {
    final salvo = ref.watch(preferenciasProvider)?.getString(_chave);
    return ThemeMode.values.where((m) => m.name == salvo).firstOrNull ?? ThemeMode.system;
  }

  Future<void> definir(ThemeMode modo) async {
    state = modo;
    await ref.read(preferenciasProvider)?.setString(_chave, modo.name);
  }
}

extension RotuloDoModo on ThemeMode {
  String get rotulo => switch (this) {
        ThemeMode.system => 'Igual ao celular',
        ThemeMode.light => 'Claro',
        ThemeMode.dark => 'Escuro',
      };

  IconData get icone => switch (this) {
        ThemeMode.system => Icons.brightness_auto_outlined,
        ThemeMode.light => Icons.light_mode_outlined,
        ThemeMode.dark => Icons.dark_mode_outlined,
      };
}
