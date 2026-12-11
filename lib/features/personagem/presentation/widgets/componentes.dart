import 'package:flutter/material.dart';

import '../../../../core/resultado.dart';

/// Caixa de atributo (ASTUTO 13). Largura vem de quem a posiciona.
class AttributeCard extends StatelessWidget {
  final String name;
  final int value;

  const AttributeCard({required this.name, required this.value, super.key});

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    return Column(
      children: [
        Text(name, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Container(
          height: 64,
          decoration: BoxDecoration(
            color: cores.surfaceContainerHighest,
            border: Border.all(color: cores.outlineVariant),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text('$value', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }
}

/// Campo pequeno com rótulo e valor (Máxima 10). Use dentro de um Row.
class MinorAttributeField extends StatelessWidget {
  final String label;
  final String value;
  final Color? destaque;
  final VoidCallback? onTap;

  const MinorAttributeField({
    required this.label,
    required this.value,
    this.destaque,
    this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    return Expanded(
      child: Column(
        children: [
          Text(label, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Material(
            color: destaque?.withValues(alpha: .15) ?? cores.surfaceContainerHigh,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
              side: BorderSide(color: destaque ?? cores.outlineVariant),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: onTap,
              child: SizedBox(
                height: 50,
                child: Center(
                  child: Text(value,
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: destaque)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Rótulo em negrito com o texto embaixo; esconde-se se vazio e [ocultarVazio].
class CampoRotulado extends StatelessWidget {
  final String rotulo;
  final String texto;
  final bool ocultarVazio;

  const CampoRotulado(this.rotulo, this.texto, {this.ocultarVazio = false, super.key});

  @override
  Widget build(BuildContext context) {
    if (ocultarVazio && texto.trim().isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(rotulo, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 4),
          Text(texto.trim().isEmpty ? '—' : texto, style: const TextStyle(fontSize: 16)),
        ],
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
                    if (subtitulo != null)
                      Text(subtitulo!, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              if (detalhe != null)
                Text(detalhe!, style: const TextStyle(fontWeight: FontWeight.bold)),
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

  const CartaoDeTexto({
    required this.titulo,
    required this.texto,
    this.esquerda,
    this.direita,
    super.key,
  });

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
                    children: [Text(esquerda ?? '', style: rotulo), Text(direita ?? '', style: rotulo)],
                  ),
                ),
              Text(titulo, style: tema.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Expanded(
                child: SingleChildScrollView(
                  child: Text(texto.trim().isEmpty ? 'Sem descrição. Consulte o livro.' : texto,
                      style: tema.bodyLarge),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Mostra a falha de uma regra (ou uma mensagem de sucesso) num SnackBar.
Future<bool> mostrarResultado(BuildContext context, Future<Resultado> acao, {String? sucesso}) async {
  final r = await acao;
  if (!context.mounted) return r.ok;
  final mensageiro = ScaffoldMessenger.of(context);
  mensageiro.hideCurrentSnackBar();
  if (r case Falha(:final mensagem)) {
    mensageiro.showSnackBar(SnackBar(content: Text(mensagem)));
  } else if (sucesso != null) {
    mensageiro.showSnackBar(SnackBar(content: Text(sucesso)));
  }
  return r.ok;
}
