import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Desenho original do ícone do app: um S de traço largo, com espinhos
// dourados, sobre o verde musgo do tema. Para gerar de novo:
//   flutter test tool/icone --update-goldens
// e copie icone.png e icone_frente.png para assets/icone/. Depois:
//   dart run flutter_launcher_icons
const fundo = Color(0xFF1F2A23);
const ouroClaro = Color(0xFFE6C878);
const ouro = Color(0xFFC9AE62);
const ouroEscuro = Color(0xFF8C7535);
const sombra = Color(0xFF0E140F);

Path eixoDoS() => Path()
  ..moveTo(690, 322)
  ..cubicTo(664, 246, 586, 222, 512, 222)
  ..cubicTo(420, 222, 340, 268, 340, 352)
  ..cubicTo(340, 440, 420, 472, 512, 506)
  ..cubicTo(610, 542, 684, 580, 684, 668)
  ..cubicTo(684, 756, 604, 802, 512, 802)
  ..cubicTo(428, 802, 362, 776, 334, 702);

class PintorDoS extends CustomPainter {
  final bool comFundo;
  final double escala;
  PintorDoS({required this.comFundo, required this.escala});

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 1024;
    canvas.scale(s);
    if (comFundo) {
      final r = const Rect.fromLTWH(0, 0, 1024, 1024);
      canvas.drawRect(
        r,
        Paint()
          ..shader = ui.Gradient.radial(
            const Offset(512, 470),
            640,
            [const Color(0xFF2B3A30), fundo, const Color(0xFF151D17)],
            [0, .6, 1],
          ),
      );
    }
    canvas.translate(512, 512);
    canvas.scale(escala);
    canvas.translate(-512, -512);

    const largura = 118.0;
    final eixo = eixoDoS();
    final metrica = eixo.computeMetrics().first;
    final centro = const Offset(512, 512);

    // Espinhos: saem do lado de fora das curvas, inclinados como os de uma roseira.
    final espinhos = Path();
    for (final t in [.07, .17, .27, .73, .83, .93, .985]) {
      final tg = metrica.getTangentForOffset(metrica.length * t)!;
      final d = tg.vector;
      var n = Offset(-d.dy, d.dx);
      if ((n.dx * (tg.position.dx - centro.dx) + n.dy * (tg.position.dy - centro.dy)) < 0) n = -n;
      final base = tg.position + n * (largura / 2 - 6);
      final tamanho = t > .98 ? 62.0 : 78.0;
      final ponta = base + n * tamanho - d * 30;
      espinhos
        ..moveTo(base.dx - d.dx * 26, base.dy - d.dy * 26)
        ..quadraticBezierTo(
          base.dx + n.dx * tamanho * .55 + d.dx * 2,
          base.dy + n.dy * tamanho * .55 + d.dy * 2,
          ponta.dx,
          ponta.dy,
        )
        ..quadraticBezierTo(
          base.dx + n.dx * tamanho * .35 + d.dx * 16,
          base.dy + n.dy * tamanho * .35 + d.dy * 16,
          base.dx + d.dx * 24,
          base.dy + d.dy * 24,
        )
        ..close();
    }

    // Remates em cunha nas duas pontas do S.
    Path cunha(double t, double lado) {
      final tg = metrica.getTangentForOffset(metrica.length * t)!;
      final d = tg.vector;
      final n = Offset(-d.dy, d.dx);
      final p = tg.position;
      return Path()
        ..moveTo(p.dx + n.dx * 64, p.dy + n.dy * 64)
        ..lineTo(p.dx - n.dx * 64, p.dy - n.dy * 64)
        ..lineTo(p.dx - n.dx * 64 + d.dx * 34 * lado, p.dy - n.dy * 64 + d.dy * 34 * lado)
        ..lineTo(p.dx + n.dx * 64 + d.dx * 34 * lado, p.dy + n.dy * 64 + d.dy * 34 * lado)
        ..close();
    }

    final contorno = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = largura + 16
      ..strokeCap = StrokeCap.butt
      ..color = sombra;
    final ouroTraco = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = largura
      ..strokeCap = StrokeCap.butt
      ..shader = ui.Gradient.linear(const Offset(300, 200), const Offset(720, 820), [ouroClaro, ouro, ouroEscuro], [0, .5, 1]);
    final ouroCheio = Paint()
      ..shader = ui.Gradient.linear(const Offset(300, 200), const Offset(720, 820), [ouroClaro, ouro, ouroEscuro], [0, .5, 1]);
    final borda = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeJoin = StrokeJoin.round
      ..color = sombra;

    final pontas = Path()
      ..addPath(cunha(0, 1), Offset.zero)
      ..addPath(cunha(1, -1), Offset.zero);

    // Sombra suave embaixo de tudo.
    canvas.save();
    canvas.translate(10, 14);
    canvas.drawPath(eixo, contorno..color = sombra.withValues(alpha: .55));
    canvas.drawPath(espinhos, Paint()..color = sombra.withValues(alpha: .55));
    canvas.restore();

    canvas.drawPath(espinhos, borda);
    canvas.drawPath(pontas, borda);
    canvas.drawPath(eixo, contorno..color = sombra);
    canvas.drawPath(espinhos, ouroCheio);
    canvas.drawPath(pontas, ouroCheio);
    canvas.drawPath(eixo, ouroTraco);
    // Filete escuro no meio do traço, como gravado em metal.
    canvas.drawPath(
      eixo,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..color = ouroEscuro.withValues(alpha: .7),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

void main() {
  for (final (nome, comFundo, escala) in [
    ('icone', true, .82),
    ('icone_frente', false, 1.1),
  ]) {
    testWidgets(nome, (t) async {
      t.view.physicalSize = const Size(1024, 1024);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(RepaintBoundary(
        child: CustomPaint(size: const Size(1024, 1024), painter: PintorDoS(comFundo: comFundo, escala: escala)),
      ));
      await expectLater(find.byType(RepaintBoundary).first, matchesGoldenFile('$nome.png'));
    });
  }
}
