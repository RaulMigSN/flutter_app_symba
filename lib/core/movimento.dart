import 'package:flutter/material.dart';

/// O padrão de movimento do app. Toda animação usa uma destas durações e
/// curvas, para que telas, abas, valores e avisos se movam do mesmo jeito.
///
/// - [curto]: o próprio dado muda (um número, um estado, um selo).
/// - [medio]: o conteúdo de uma área troca (abas da ficha, carregando → pronto,
///   passos do tutorial).
/// - Telas novas usam a transição do tema ([transicoes]), sempre a mesma.
/// - Escolha entre opções abre de baixo (folha); digitar ou confirmar abre
///   um diálogo no centro.
abstract final class Movimento {
  static const curto = Duration(milliseconds: 150);
  static const medio = Duration(milliseconds: 250);

  /// Para movimentos que entram ou trocam de lugar.
  static const curva = Curves.easeOutCubic;

  /// Uma só transição de tela em todas as plataformas. No iOS fica a do
  /// sistema, para o gesto de voltar deslizando continuar funcionando.
  static const transicoes = PageTransitionsTheme(
    builders: {
      TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
      TargetPlatform.fuchsia: FadeForwardsPageTransitionsBuilder(),
      TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
      TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
      TargetPlatform.macOS: FadeForwardsPageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
    },
  );
}

/// Troca de conteúdo com esmaecimento ([Movimento.medio]). Use quando uma
/// área inteira muda: carregando → pronto, um passo por outro.
class TrocaSuave extends StatelessWidget {
  final Widget child;
  const TrocaSuave({required this.child, super.key});

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
        duration: Movimento.medio,
        switchInCurve: Movimento.curva,
        switchOutCurve: Movimento.curva,
        child: child,
      );
}

/// Um valor que muda (Vitalidade, Experiência, um atributo): o novo entra
/// esmaecendo em [Movimento.curto]. A chave é o próprio texto.
class ValorAnimado extends StatelessWidget {
  final String texto;
  final TextStyle? estilo;
  final TextAlign? alinhamento;
  const ValorAnimado(this.texto, {this.estilo, this.alinhamento, super.key});

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
        duration: Movimento.curto,
        switchInCurve: Movimento.curva,
        switchOutCurve: Movimento.curva,
        transitionBuilder: (filho, animacao) => FadeTransition(
          opacity: animacao,
          child: ScaleTransition(scale: Tween(begin: .85, end: 1.0).animate(animacao), child: filho),
        ),
        child: Text(texto, key: ValueKey(texto), style: estilo, textAlign: alinhamento),
      );
}
