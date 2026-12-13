import 'package:flutter/material.dart';

import 'borda_chanfrada.dart';
import 'movimento.dart';

/// Cores tiradas dos livros: verde-floresta da capa, pergaminho das
/// páginas, marrom quase preto do texto e o dourado envelhecido da ficha.
abstract final class CoresSymbaroum {
  static const floresta = Color(0xFF3E5246);
  static const florestaEscura = Color(0xFF1F2A23);
  static const pergaminho = Color(0xFFEFE8D6);
  static const pergaminhoEscuro = Color(0xFFE2D8C0);
  static const pergaminhoBorda = Color(0xFFCFC3A5);
  static const tinta = Color(0xFF241C14);
  static const ouro = Color(0xFF8C7535);
  static const ouroClaro = Color(0xFFC9AE62);
  static const sangue = Color(0xFF8B2E24);
}

abstract final class TemaSymbaroum {
  static ThemeData claro() {
    final cores = ColorScheme.fromSeed(seedColor: CoresSymbaroum.floresta).copyWith(
      primary: CoresSymbaroum.floresta,
      onPrimary: CoresSymbaroum.pergaminho,
      primaryContainer: const Color(0xFFCAD6C6),
      onPrimaryContainer: CoresSymbaroum.florestaEscura,
      secondary: CoresSymbaroum.ouro,
      onSecondary: Colors.white,
      secondaryContainer: const Color(0xFFE9DDB4),
      onSecondaryContainer: CoresSymbaroum.tinta,
      surface: CoresSymbaroum.pergaminho,
      onSurface: CoresSymbaroum.tinta,
      onSurfaceVariant: const Color(0xFF574C3E),
      surfaceContainerLowest: const Color(0xFFF7F2E6),
      surfaceContainerLow: const Color(0xFFF2ECDD),
      surfaceContainer: CoresSymbaroum.pergaminhoEscuro,
      surfaceContainerHigh: const Color(0xFFE6DDC8),
      surfaceContainerHighest: const Color(0xFFDDD2B9),
      outline: const Color(0xFF7D705C),
      outlineVariant: CoresSymbaroum.pergaminhoBorda,
      error: CoresSymbaroum.sangue,
    );
    return _base(cores);
  }

  static ThemeData escuro() {
    final cores = ColorScheme.fromSeed(seedColor: CoresSymbaroum.floresta, brightness: Brightness.dark)
        .copyWith(
          primary: const Color(0xFFA9C2AE),
          onPrimary: CoresSymbaroum.florestaEscura,
          secondary: CoresSymbaroum.ouroClaro,
          onSecondary: CoresSymbaroum.tinta,
          surface: const Color(0xFF161B17),
          onSurface: const Color(0xFFE8E0CC),
          surfaceContainer: const Color(0xFF212822),
          surfaceContainerHigh: const Color(0xFF2A322B),
          surfaceContainerHighest: const Color(0xFF333C34),
          outline: const Color(0xFF8E8571),
          outlineVariant: const Color(0xFF4A4A3E),
          error: const Color(0xFFE08A7E),
        );
    return _base(cores);
  }

  static ThemeData _base(ColorScheme cores) {
    final escuro = cores.brightness == Brightness.dark;
    final barra = escuro ? const Color(0xFF0E120F) : CoresSymbaroum.florestaEscura;
    const tituloBarra = Color(0xFFEFE8D6);
    final tema = ThemeData(
      useMaterial3: true,
      colorScheme: cores,
      scaffoldBackgroundColor: cores.surface,
      // Barra escura com o título centralizado, como os cabeçalhos dos livros.
      appBarTheme: AppBarTheme(
        backgroundColor: barra,
        foregroundColor: tituloBarra,
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: tituloBarra),
        actionsIconTheme: const IconThemeData(color: tituloBarra),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: barra,
        indicatorColor: CoresSymbaroum.ouro.withValues(alpha: .45),
        indicatorShape: const BeveledRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(8))),
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(
            color: s.contains(WidgetState.selected)
                ? CoresSymbaroum.ouroClaro
                : tituloBarra.withValues(alpha: .75),
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: s.contains(WidgetState.selected) ? CoresSymbaroum.ouroClaro : tituloBarra,
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: cores.primary,
        foregroundColor: cores.onPrimary,
        shape: const BeveledRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
      ),
      // Botões com cantos chanfrados, no espírito das caixas da ficha.
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: cores.surfaceContainerLowest,
          foregroundColor: cores.onSurface,
          elevation: 0,
          side: BorderSide(color: cores.outline),
          shape: const BeveledRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: cores.primary,
          side: BorderSide(color: cores.outline),
          shape: const BeveledRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(8))),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: const BeveledRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(8))),
        ),
      ),
      cardTheme: CardThemeData(
        color: cores.surfaceContainerLowest,
        elevation: 0,
        shape: BeveledRectangleBorder(
          borderRadius: const BorderRadius.all(Radius.circular(14)),
          side: BorderSide(color: cores.outline),
        ),
      ),
      // Todo container segue as caixas da ficha: cantos chanfrados e contorno fino.
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cores.surfaceContainerLowest,
        border: BordaChanfradaDeCampo(borderSide: BorderSide(color: cores.outline)),
        enabledBorder: BordaChanfradaDeCampo(borderSide: BorderSide(color: cores.outline)),
        focusedBorder: BordaChanfradaDeCampo(borderSide: BorderSide(color: cores.primary, width: 2)),
        errorBorder: BordaChanfradaDeCampo(borderSide: BorderSide(color: cores.error)),
        focusedErrorBorder: BordaChanfradaDeCampo(borderSide: BorderSide(color: cores.error, width: 2)),
        disabledBorder: BordaChanfradaDeCampo(borderSide: BorderSide(color: cores.outlineVariant)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: cores.surfaceContainerLow,
        shape: BeveledRectangleBorder(
          borderRadius: const BorderRadius.all(Radius.circular(16)),
          side: BorderSide(color: cores.outline),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: cores.surfaceContainerLow,
        showDragHandle: true,
        shape: BeveledRectangleBorder(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          side: BorderSide(color: cores.outline),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: const BeveledRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(6))),
        side: BorderSide(color: cores.outline),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          side: BorderSide(color: cores.outline),
          shape: const BeveledRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(8))),
        ),
      ),
      expansionTileTheme: const ExpansionTileThemeData(
        shape: Border(),
        collapsedShape: Border(),
      ),
      popupMenuTheme: PopupMenuThemeData(
        shape: BeveledRectangleBorder(
          borderRadius: const BorderRadius.all(Radius.circular(8)),
          side: BorderSide(color: cores.outline),
        ),
      ),
      dividerTheme: DividerThemeData(color: cores.outlineVariant),
      pageTransitionsTheme: Movimento.transicoes,
      // Avisos flutuam acima da barra de abas e somem sozinhos.
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: BeveledRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(8))),
      ),
    );
    // O título herda a fonte do tema (e da plataforma), só muda peso e cor.
    return tema.copyWith(
      appBarTheme: tema.appBarTheme.copyWith(
        titleTextStyle: tema.textTheme.titleLarge?.copyWith(
          fontSize: 19,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.2,
          color: tituloBarra,
        ),
      ),
    );
  }
}
