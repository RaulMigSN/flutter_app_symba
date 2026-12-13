import 'package:flutter/material.dart';

import '../../../../core/movimento.dart';
import '../../../compendio/domain/entities/enums.dart';

/// Tipografia única dos números e rótulos da ficha, para que o losango,
/// os atributos e os campos menores tenham o mesmo tamanho.
abstract final class EstiloFicha {
  static const valor = TextStyle(fontSize: 24, fontWeight: FontWeight.bold, height: 1.1);

  static TextStyle rotulo(BuildContext context) => TextStyle(
    fontSize: 9.5,
    fontWeight: FontWeight.w700,
    letterSpacing: .6,
    height: 1.15,
    color: Theme.of(context).colorScheme.onSurfaceVariant,
  );
}

/// O losango em X da ficha oficial: Limiar de Dor em cima, Vitalidade
/// Máxima à esquerda, Corrupção Permanente à direita e Limiar de
/// Corrupção embaixo.
class LosangoVitalidade extends StatelessWidget {
  final int vitalidadeMaxima;
  /// Nulo para quem não usa Limiar de Dor (morto-vivo).
  final int? limiarDeDor;
  final int corrupcaoPermanente;
  final int limiarDeCorrupcao;
  final bool marcado;

  const LosangoVitalidade({
    required this.vitalidadeMaxima,
    required this.limiarDeDor,
    required this.corrupcaoPermanente,
    required this.limiarDeCorrupcao,
    this.marcado = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final rotulo = EstiloFicha.rotulo(context);
    const valor = EstiloFicha.valor;

    Widget quadrante(String r, int? v, {Color? cor, bool rotuloEmCima = false}) {
      final textoValor = ValorAnimado(v == null ? '—' : '$v', estilo: valor.copyWith(color: cor));
      final textoRotulo = Text(r, textAlign: TextAlign.center, style: rotulo);
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: rotuloEmCima ? [textoRotulo, textoValor] : [textoValor, textoRotulo],
      );
    }

    return Semantics(
      label:
          'Vitalidade máxima $vitalidadeMaxima, limiar de dor ${limiarDeDor ?? 'nenhum'}, '
          'corrupção permanente $corrupcaoPermanente, limiar de corrupção $limiarDeCorrupcao',
      excludeSemantics: true,
      child: AspectRatio(
        aspectRatio: 1.35,
        child: CustomPaint(
          painter: _LosangoPainter(linha: cores.onSurface, fundo: cores.surfaceContainerHighest),
          child: LayoutBuilder(
            builder: (context, c) {
              final w = c.maxWidth, h = c.maxHeight;
              // O X divide o losango em quatro losangos menores; cada valor vai
              // no centro do seu, numa caixa que cabe dentro dele.
              Widget em(double cx, double cy, Widget filho) => Positioned(
                left: cx - w / 8,
                width: w / 4,
                top: cy - h / 8,
                height: h / 4,
                child: Center(
                  child: FittedBox(fit: BoxFit.scaleDown, child: filho),
                ),
              );
              return Stack(
                children: [
                  em(w / 2, h / 4, quadrante('LIMIAR\nDE DOR', limiarDeDor, rotuloEmCima: true)),
                  em(w / 4, h / 2, quadrante('VITALIDADE\nMÁXIMA', vitalidadeMaxima)),
                  em(
                    w * 3 / 4,
                    h / 2,
                    quadrante(
                      'CORRUPÇÃO\nPERMANENTE',
                      corrupcaoPermanente,
                      cor: marcado ? cores.error : null,
                    ),
                  ),
                  em(w / 2, h * 3 / 4, quadrante('LIMIAR DE\nCORRUPÇÃO', limiarDeCorrupcao)),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _LosangoPainter extends CustomPainter {
  final Color linha;
  final Color fundo;
  _LosangoPainter({required this.linha, required this.fundo});

  @override
  void paint(Canvas canvas, Size s) {
    final losango = Path()
      ..moveTo(s.width / 2, 0)
      ..lineTo(s.width, s.height / 2)
      ..lineTo(s.width / 2, s.height)
      ..lineTo(0, s.height / 2)
      ..close();
    canvas.drawPath(losango, Paint()..color = fundo);
    final traco = Paint()
      ..color = linha
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawPath(losango, traco);
    // O X: cada diagonal liga o meio de um lado ao meio do lado oposto.
    canvas.drawLine(Offset(s.width * .25, s.height * .25), Offset(s.width * .75, s.height * .75), traco);
    canvas.drawLine(
      Offset(s.width * .75, s.height * .25),
      Offset(s.width * .25, s.height * .75),
      traco..strokeWidth = 3,
    );
  }

  @override
  bool shouldRepaint(_LosangoPainter old) => old.linha != linha || old.fundo != fundo;
}

/// Caixa de atributo com cantos chanfrados e moldura dupla, como na ficha.
class CaixaDeAtributo extends StatelessWidget {
  final String nome;
  final int valor;

  const CaixaDeAtributo({required this.nome, required this.valor, super.key});

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    BeveledRectangleBorder borda(double raio, double largura) => BeveledRectangleBorder(
      borderRadius: BorderRadius.circular(raio),
      side: BorderSide(color: cores.onSurface, width: largura),
    );
    return Semantics(
      label: '$nome $valor',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: ShapeDecoration(shape: borda(12, 0.8)),
        child: Container(
          height: 84,
          decoration: ShapeDecoration(color: cores.surfaceContainerHighest, shape: borda(9, 1.2)),
          child: Column(
            children: [
              Expanded(
                child: Center(child: ValorAnimado('$valor', estilo: EstiloFicha.valor)),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 8, left: 2, right: 2),
                // Tamanho fixo: o mesmo para os oito nomes (PERSUASIVO é o maior).
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(nome, maxLines: 1, softWrap: false, style: EstiloFicha.rotulo(context)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Os três losangos N A M da ficha, preenchidos até o nível alcançado.
class NiveisNAM extends StatelessWidget {
  final NivelHabilidade nivel;
  const NiveisNAM(this.nivel, {super.key});

  @override
  Widget build(BuildContext context) {
    final cor = Theme.of(context).colorScheme.primary;
    return Semantics(
      label: nivel.rotulo,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final n in NivelHabilidade.values)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Column(
                children: [
                  Transform.rotate(
                    angle: 0.785398,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: n.index <= nivel.index ? cor : null,
                        border: Border.all(color: cor, width: 1.5),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    n.rotulo[0],
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: cor),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
