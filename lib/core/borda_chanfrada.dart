import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

/// Contorno de campo de texto com os cantos chanfrados das caixas da ficha.
/// Funciona como o [OutlineInputBorder]: abre um vão no topo para o rótulo.
class BordaChanfradaDeCampo extends InputBorder {
  final double chanfro;
  final double vao;

  const BordaChanfradaDeCampo({
    super.borderSide = const BorderSide(),
    this.chanfro = 8,
    this.vao = 4,
  });

  @override
  bool get isOutline => true;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(borderSide.width);

  @override
  BordaChanfradaDeCampo copyWith({BorderSide? borderSide, double? chanfro}) =>
      BordaChanfradaDeCampo(borderSide: borderSide ?? this.borderSide, chanfro: chanfro ?? this.chanfro, vao: vao);

  @override
  ShapeBorder scale(double t) =>
      BordaChanfradaDeCampo(borderSide: borderSide.scale(t), chanfro: chanfro * t, vao: vao * t);

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) => a is BordaChanfradaDeCampo
      ? BordaChanfradaDeCampo(
          borderSide: BorderSide.lerp(a.borderSide, borderSide, t),
          chanfro: lerpDouble(a.chanfro, chanfro, t)!,
          vao: vao,
        )
      : super.lerpFrom(a, t);

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) => b is BordaChanfradaDeCampo
      ? BordaChanfradaDeCampo(
          borderSide: BorderSide.lerp(borderSide, b.borderSide, t),
          chanfro: lerpDouble(chanfro, b.chanfro, t)!,
          vao: vao,
        )
      : super.lerpTo(b, t);

  Path _contorno(Rect r) {
    final c = math.min(chanfro, r.shortestSide / 2);
    return Path()
      ..moveTo(r.left + c, r.top)
      ..lineTo(r.right - c, r.top)
      ..lineTo(r.right, r.top + c)
      ..lineTo(r.right, r.bottom - c)
      ..lineTo(r.right - c, r.bottom)
      ..lineTo(r.left + c, r.bottom)
      ..lineTo(r.left, r.bottom - c)
      ..lineTo(r.left, r.top + c)
      ..close();
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) => _contorno(rect.deflate(borderSide.width));

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) => _contorno(rect);

  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    double? gapStart,
    double gapExtent = 0.0,
    double gapPercentage = 0.0,
    TextDirection? textDirection,
  }) {
    if (borderSide.style == BorderStyle.none) return;
    final r = rect.deflate(borderSide.width / 2);
    final c = math.min(chanfro, r.shortestSide / 2);
    final tinta = borderSide.toPaint();
    if (gapStart == null || gapExtent <= 0 || gapPercentage == 0) {
      canvas.drawPath(_contorno(r), tinta);
      return;
    }
    // Vão no topo para o rótulo flutuante, como no contorno padrão.
    final extensao = lerpDouble(0, gapExtent + vao * 2, gapPercentage)!;
    final inicio = textDirection == TextDirection.rtl ? gapStart + vao - extensao : gapStart - vao;
    // Como no OutlineInputBorder, o início do vão já vem em coordenadas do campo.
    final xInicio = math.max(0.0, inicio).clamp(r.left + c, r.right - c);
    final xFim = (xInicio + extensao).clamp(r.left + c, r.right - c);
    final caminho = Path()
      ..moveTo(xFim, r.top)
      ..lineTo(r.right - c, r.top)
      ..lineTo(r.right, r.top + c)
      ..lineTo(r.right, r.bottom - c)
      ..lineTo(r.right - c, r.bottom)
      ..lineTo(r.left + c, r.bottom)
      ..lineTo(r.left, r.bottom - c)
      ..lineTo(r.left, r.top + c)
      ..lineTo(r.left + c, r.top)
      ..lineTo(xInicio, r.top);
    canvas.drawPath(caminho, tinta);
  }

  @override
  bool operator ==(Object other) =>
      other is BordaChanfradaDeCampo && other.borderSide == borderSide && other.chanfro == chanfro && other.vao == vao;

  @override
  int get hashCode => Object.hash(borderSide, chanfro, vao);
}
