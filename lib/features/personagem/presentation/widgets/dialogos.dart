import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/dinheiro.dart';

/// Uma opção de [escolherOpcao].
typedef Opcao<T> = ({T valor, String titulo, String? detalhe, IconData? icone});

/// Escolha entre poucas opções: sempre numa folha que sobe de baixo.
/// (Digitar ou confirmar fica nos diálogos abaixo.)
Future<T?> escolherOpcao<T>(BuildContext context, String titulo, List<Opcao<T>> opcoes, {String? ajuda}) =>
    showModalBottomSheet<T>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ListTile(
                title: Text(titulo, style: Theme.of(context).textTheme.titleMedium),
                subtitle: ajuda == null ? null : Text(ajuda),
              ),
              for (final o in opcoes)
                ListTile(
                  leading: o.icone == null ? null : Icon(o.icone),
                  title: Text(o.titulo),
                  subtitle: o.detalhe == null ? null : Text(o.detalhe!),
                  onTap: () => Navigator.pop(context, o.valor),
                ),
            ],
          ),
        ),
      ),
    );

/// Pede um número inteiro positivo.
Future<int?> pedirNumero(BuildContext context, String titulo, {String? ajuda, int inicial = 1}) {
  final controle = TextEditingController(text: '$inicial');
  return showDialog<int>(
    context: context,
    builder: (context) {
      void confirmar() {
        final n = int.tryParse(controle.text);
        if (n != null && n > 0) Navigator.pop(context, n);
      }

      return AlertDialog(
        title: Text(titulo),
        content: TextField(
          controller: controle,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(helperText: ajuda, border: const OutlineInputBorder()),
          onSubmitted: (_) => confirmar(),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          FilledButton(onPressed: confirmar, child: const Text('OK')),
        ],
      );
    },
  );
}

/// Pede um texto (uma ou várias linhas).
Future<String?> pedirTexto(
  BuildContext context,
  String titulo, {
  String inicial = '',
  String? rotulo,
  int linhas = 1,
}) {
  final controle = TextEditingController(text: inicial);
  return showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(titulo),
      content: TextField(
        controller: controle,
        autofocus: true,
        minLines: linhas,
        maxLines: linhas == 1 ? 1 : null,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(labelText: rotulo, border: const OutlineInputBorder()),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
        FilledButton(onPressed: () => Navigator.pop(context, controle.text), child: const Text('OK')),
      ],
    ),
  );
}

/// Pede um valor em táleres, xelins e ortegas.
Future<Dinheiro?> pedirDinheiro(BuildContext context, String titulo) {
  final campos = [for (var i = 0; i < 3; i++) TextEditingController()];
  const rotulos = ['Táleres', 'Xelins', 'Ortegas'];
  return showDialog<Dinheiro>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(titulo),
      content: Row(
        children: [
          for (var i = 0; i < 3; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: campos[i],
                autofocus: i == 0,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(labelText: rotulos[i], border: const OutlineInputBorder()),
              ),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
        FilledButton(
          onPressed: () {
            int v(int i) => int.tryParse(campos[i].text) ?? 0;
            final valor = Dinheiro.de(taleres: v(0), xelins: v(1), ortegas: v(2));
            if (valor.ortegas > 0) Navigator.pop(context, valor);
          },
          child: const Text('OK'),
        ),
      ],
    ),
  );
}

Future<bool> confirmar(
  BuildContext context,
  String titulo,
  String mensagem, {
  String acao = 'Confirmar',
}) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(titulo),
      content: Text(mensagem),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
        FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(acao)),
      ],
    ),
  );
  return r ?? false;
}

/// Pede um valor de Vitalidade e o motivo (ex.: "Machado do troll").
Future<(int, String)?> pedirMudancaDeVida(
  BuildContext context,
  String titulo, {
  String? ajuda,
  int inicial = 1,
  bool aceitaZero = false,
}) {
  final valor = TextEditingController(text: '$inicial');
  final motivo = TextEditingController();
  return showDialog<(int, String)>(
    context: context,
    builder: (context) {
      void confirmar() {
        final n = int.tryParse(valor.text);
        if (n != null && (n > 0 || (aceitaZero && n == 0))) Navigator.pop(context, (n, motivo.text.trim()));
      }

      return AlertDialog(
        title: Text(titulo),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: valor,
              autofocus: true,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(helperText: ajuda, border: const OutlineInputBorder()),
              onSubmitted: (_) => confirmar(),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: motivo,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Motivo (opcional)',
                hintText: 'Ex.: golpe do troll, poção de cura',
                border: OutlineInputBorder(),
              ),
              onSubmitted: (_) => confirmar(),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          FilledButton(onPressed: confirmar, child: const Text('OK')),
        ],
      );
    },
  );
}
