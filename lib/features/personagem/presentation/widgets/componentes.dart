import 'package:flutter/material.dart';

import '../../../../core/movimento.dart';
import '../../../../core/resultado.dart';
import 'ficha_visual.dart';

/// Campo pequeno com rótulo e valor (Máxima 10). Use dentro de um Row.
class MinorAttributeField extends StatelessWidget {
  final String label;
  final String value;
  final Color? destaque;
  final VoidCallback? onTap;

  const MinorAttributeField({required this.label, required this.value, this.destaque, this.onTap, super.key});

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    return Expanded(
      child: Column(
        children: [
          Text(label.toUpperCase(), textAlign: TextAlign.center, style: EstiloFicha.rotulo(context)),
          const SizedBox(height: 4),
          Material(
            color: destaque?.withValues(alpha: .15) ?? cores.surfaceContainerHighest,
            shape: BeveledRectangleBorder(
              borderRadius: BorderRadius.circular(9),
              side: BorderSide(color: destaque ?? cores.outline, width: 1.2),
            ),
            child: InkWell(
              onTap: onTap,
              child: SizedBox(
                height: 56,
                child: Center(
                  child: ValorAnimado(value, estilo: EstiloFicha.valor.copyWith(color: destaque)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Campo da ficha numa caixa de cantos chanfrados: rótulo pequeno em
/// maiúsculas no topo, como na ficha impressa, e o valor embaixo.
class CampoRotulado extends StatelessWidget {
  final String rotulo;
  final String texto;
  final bool ocultarVazio;
  final bool direita;

  const CampoRotulado(this.rotulo, this.texto, {this.ocultarVazio = false, this.direita = false, super.key});

  @override
  Widget build(BuildContext context) {
    if (ocultarVazio && texto.trim().isEmpty) return const SizedBox.shrink();
    final tema = Theme.of(context);
    final alinhamento = direita ? CrossAxisAlignment.end : CrossAxisAlignment.start;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: CaixaChanfrada(
        child: Column(
          crossAxisAlignment: alinhamento,
          children: [
            Text(
              rotulo.toUpperCase(),
              textAlign: direita ? TextAlign.right : TextAlign.left,
              style: tema.textTheme.labelSmall?.copyWith(
                letterSpacing: 1,
                color: tema.colorScheme.secondary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              texto.trim().isEmpty ? '—' : texto,
              textAlign: direita ? TextAlign.right : TextAlign.left,
              style: tema.textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}

/// Moldura de cantos cortados usada nos campos da ficha.
class CaixaChanfrada extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? cor;

  const CaixaChanfrada({
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(12, 8, 12, 10),
    this.cor,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: ShapeDecoration(
        color: cor ?? cores.surfaceContainerLowest,
        shape: BeveledRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: cores.outline, width: 1),
        ),
      ),
      child: child,
    );
  }
}

class TituloSecao extends StatelessWidget {
  final String texto;
  final Widget? acao;
  const TituloSecao(this.texto, {this.acao, super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 24, bottom: 8),
    child: Row(
      children: [
        Expanded(
          child: Text(texto, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ),
        ?acao,
      ],
    ),
  );
}

/// Botão de lista no estilo das telas originais: nome à esquerda, detalhe à direita.
class BotaoDeLista extends StatelessWidget {
  final String titulo;
  final String? detalhe;
  final String? subtitulo;
  final VoidCallback? onPressed;
  final Widget? fim;

  const BotaoDeLista({
    required this.titulo,
    this.detalhe,
    this.subtitulo,
    this.onPressed,
    this.fim,
    super.key,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
    child: ElevatedButton(
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        alignment: Alignment.centerLeft,
      ),
      onPressed: onPressed,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titulo, style: const TextStyle(fontSize: 16)),
                if (subtitulo != null) Text(subtitulo!, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          if (detalhe != null) Text(detalhe!, style: const TextStyle(fontWeight: FontWeight.bold)),
          ?fim,
        ],
      ),
    ),
  );
}

/// Cartão de texto rolável usado nos detalhes (descrição, níveis, poderes).
class CartaoDeTexto extends StatelessWidget {
  final String? esquerda;
  final String? direita;
  final String titulo;
  final String texto;

  const CartaoDeTexto({required this.titulo, required this.texto, this.esquerda, this.direita, super.key});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    final rotulo = tema.labelLarge?.copyWith(fontWeight: FontWeight.bold, fontSize: 14);
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (esquerda != null || direita != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(esquerda ?? '', style: rotulo),
                      Text(direita ?? '', style: rotulo),
                    ],
                  ),
                ),
              Text(titulo, style: tema.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Expanded(
                child: SingleChildScrollView(
                  child: Text(
                    texto.trim().isEmpty ? 'Sem descrição. Consulte o livro.' : texto,
                    style: tema.bodyLarge,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// O único jeito de avisar o jogador: um aviso por vez, o novo substitui
/// o anterior em vez de entrar na fila.
void avisar(BuildContext context, String mensagem) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(mensagem)));
}

/// Mostra a falha de uma regra (ou uma mensagem de sucesso) com [avisar].
Future<bool> mostrarResultado(BuildContext context, Future<Resultado> acao, {String? sucesso}) async {
  final r = await acao;
  if (!context.mounted) return r.ok;
  if (r case Falha(:final mensagem)) {
    avisar(context, mensagem);
  } else if (sucesso != null) {
    avisar(context, sucesso);
  }
  return r.ok;
}
