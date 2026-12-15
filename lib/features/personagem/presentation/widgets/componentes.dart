import 'package:flutter/material.dart';

import '../../../../core/movimento.dart';
import '../../../../core/resultado.dart';
import 'ficha_visual.dart';

/// Os itens de uma lista com um divisor fino entre cada um, para as linhas
/// não ficarem separadas só por espaço em branco.
List<Widget> comDivisores(Iterable<Widget> itens, {double recuo = 0}) => [
      for (final (i, w) in itens.indexed) ...[
        if (i > 0) Divider(height: 1, indent: recuo, endIndent: recuo),
        w,
      ],
    ];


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

  /// Toque na caixa inteira; o efeito respeita os cantos chanfrados.
  final VoidCallback? onTap;

  const CaixaChanfrada({
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(12, 8, 12, 10),
    this.cor,
    this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    return SizedBox(
      width: double.infinity,
      child: Material(
        color: cor ?? cores.surfaceContainerLowest,
        clipBehavior: Clip.antiAlias,
        shape: BeveledRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: cores.outline, width: 1),
        ),
        child: InkWell(onTap: onTap, child: Padding(padding: padding, child: child)),
      ),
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

/// Nome de cada aba da ficha: o mesmo na barra de baixo, no título e para
/// o leitor de tela.
abstract final class AbasDaFicha {
  static const ficha = 'Ficha';
  static const atributos = 'Atributos';
  static const habilidades = 'Habilidades';
  static const armas = 'Armas';
  static const itens = 'Itens';
  static const artefatos = 'Artefatos';
  static const notas = 'Notas';
}

/// Título das abas da ficha: o nome do personagem e, embaixo, a aba.
/// Assim o jogador sempre sabe de quem é a ficha aberta.
class TituloDaFicha extends StatelessWidget {
  final String nome;
  final String aba;
  const TituloDaFicha({required this.nome, required this.aba, super.key});

  @override
  Widget build(BuildContext context) {
    final cor = Theme.of(context).appBarTheme.foregroundColor;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(nome, maxLines: 1, overflow: TextOverflow.ellipsis),
        Text(
          aba.toUpperCase(),
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                letterSpacing: 1.4,
                color: cor?.withValues(alpha: .75),
              ),
        ),
      ],
    );
  }
}

/// O botão de adicionar de toda aba da ficha: só o "+", no mesmo lugar. O
/// título da aba já diz o que ele adiciona; a [dica] aparece ao segurar o
/// botão e é lida pelo leitor de tela.
class BotaoAdicionar extends StatelessWidget {
  final String dica;
  final VoidCallback onPressed;
  const BotaoAdicionar({required this.dica, required this.onPressed, super.key});

  @override
  Widget build(BuildContext context) =>
      FloatingActionButton(tooltip: dica, onPressed: onPressed, child: const Icon(Icons.add));
}

/// Seção da ficha num container próprio: faixa de título no topo e o
/// conteúdo embaixo. Separa os grupos (armas, armaduras, dádivas…) para a
/// tela não virar um texto corrido.
class PainelDeSecao extends StatelessWidget {
  final String titulo;
  final IconData? icone;

  /// Botão no canto da faixa, como o "+" de Dádivas.
  final Widget? acao;

  /// Mostrado quando [children] está vazio.
  final String? vazio;
  final List<Widget> children;
  final EdgeInsetsGeometry margem;
  final EdgeInsetsGeometry preenchimento;

  const PainelDeSecao({
    required this.titulo,
    this.icone,
    this.acao,
    this.vazio,
    this.children = const [],
    this.margem = const EdgeInsets.fromLTRB(16, 8, 16, 8),
    this.preenchimento = const EdgeInsets.symmetric(vertical: 6),
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final cores = tema.colorScheme;
    return Padding(
      padding: margem,
      child: Material(
        color: cores.surfaceContainerLow,
        clipBehavior: Clip.antiAlias,
        shape: BeveledRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: cores.outline),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              color: cores.surfaceContainerHigh,
              constraints: const BoxConstraints(minHeight: 40),
              padding: EdgeInsets.fromLTRB(14, 4, acao == null ? 14 : 4, 4),
              child: Row(
                children: [
                  if (icone != null) ...[
                    Icon(icone, size: 18, color: cores.secondary),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: Text(
                      titulo.toUpperCase(),
                      style: tema.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.1,
                        color: cores.secondary,
                      ),
                    ),
                  ),
                  ?acao,
                ],
              ),
            ),
            Divider(height: 1, thickness: 1, color: cores.outline),
            if (children.isEmpty && vazio != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                child: Text(vazio!, style: tema.textTheme.bodyMedium),
              )
            else
              Padding(
                padding: preenchimento,
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
              ),
          ],
        ),
      ),
    );
  }
}
