import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../compendio/domain/entities/item.dart';
import '../../../compendio/presentation/compendio_providers.dart';
import '../../../compendio/presentation/criar_item_page.dart';
import '../../../compendio/presentation/escolher_do_catalogo_page.dart';
import '../../domain/entities/personagem.dart';
import '../../domain/entities/posses.dart';
import '../controllers/ficha_controller.dart';
import '../widgets/componentes.dart';
import '../widgets/dialogos.dart';

String grupoDoItem(Item i) => switch (i) {
      Arma a => 'Armas · ${a.categoria.rotulo}',
      Armadura a => 'Armaduras · ${a.peso.rotulo}',
      Elixir _ => 'Elixires',
      ItemComum _ => 'Itens comuns',
    };

String resumoDoItem(Item i) {
  final partes = <String>[
    switch (i) {
      Arma a => 'Dano ${a.dano}',
      Armadura a => 'Proteção ${a.protecao} · Obstrutiva −${a.obstrutiva}',
      Elixir e => e.efeito,
      ItemComum _ => '',
    },
    if (i.qualidades.isNotEmpty)
      i.qualidades.where((q) => q.id != 'obstrutiva').map((q) => q.nome).join(', '),
    if (i.preco.ortegas > 0) i.preco.formatar(),
    if (i.personalizado) 'personalizado',
  ];
  return partes.where((t) => t.isNotEmpty).join(' · ');
}

/// Escolhe no catálogo (filtrado por [filtro]) ou cria um item, pergunta
/// quantidade e se paga, e adiciona ao inventário.
Future<void> adicionarDoCatalogo(
  BuildContext context,
  WidgetRef ref,
  Personagem p, {
  required bool Function(Item) filtro,
  required List<TipoDeItem> tiposCriaveis,
}) async {
  final catalogo = (await ref.read(itensDoCatalogoProvider.future)).where(filtro).toList();
  if (!context.mounted) return;
  final escolhido = await Navigator.push<Item>(
    context,
    MaterialPageRoute(
      builder: (context) => EscolherDoCatalogoPage<Item>(
        titulo: 'Adicionar',
        opcoes: catalogo,
        nome: (i) => i.nome,
        grupo: grupoDoItem,
        detalhe: resumoDoItem,
        acaoExtra: OutlinedButton.icon(
          icon: const Icon(Icons.edit_note),
          label: const Text('Criar item personalizado'),
          onPressed: () async {
            final criado = await Navigator.push<Item>(
              context,
              MaterialPageRoute(
                  builder: (_) => CriarItemPage(tipoInicial: tiposCriaveis.first, tipos: tiposCriaveis)),
            );
            if (criado != null && context.mounted) Navigator.pop(context, criado);
          },
        ),
      ),
    ),
  );
  if (escolhido == null || !context.mounted) return;

  var quantidade = 1;
  if (!escolhido.equipavel) {
    final n = await pedirNumero(context, 'Quantidade de ${escolhido.nome}');
    if (n == null || !context.mounted) return;
    quantidade = n;
  }
  var pagar = false;
  if (escolhido.preco.ortegas > 0) {
    final total = (escolhido.preco * quantidade).formatar();
    final escolha = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Adicionar ${escolhido.nome}'),
        content: Text('Custa $total. Descontar do dinheiro do personagem?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Não, só adicionar')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Comprar')),
        ],
      ),
    );
    if (escolha == null || !context.mounted) return;
    pagar = escolha;
  }
  await mostrarResultado(
    context,
    ref.read(fichaAcoesProvider(p.id)).adicionarItem(escolhido, quantidade: quantidade, pagar: pagar),
    sucesso: '${escolhido.nome} adicionado.',
  );
}

/// Detalhes de um item do inventário (antiga CharacterItemsDetails).
class ItemDetalhesPage extends ConsumerWidget {
  final String personagemId;
  final String itemDoInventarioId;
  const ItemDetalhesPage({required this.personagemId, required this.itemDoInventarioId, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(fichaProvider(personagemId)).valueOrNull;
    final ItemDoInventario? i = p?.inventario.where((x) => x.id == itemDoInventarioId).firstOrNull;
    if (p == null || i == null) {
      return Scaffold(appBar: AppBar(), body: const Center(child: Text('Item não está mais no inventário.')));
    }
    final item = i.item;
    final acoes = ref.read(fichaAcoesProvider(p.id));
    final texto = [
      if (item is Elixir && item.efeito.isNotEmpty) 'Efeito: ${item.efeito}',
      if (item.descricao.isNotEmpty) item.descricao,
      for (final q in item.qualidades) '${q.nome}: ${q.descricao}',
    ].join('\n\n');

    return Scaffold(
      appBar: AppBar(
        title: Text(item.nome),
        actions: [
          IconButton(
            tooltip: 'Remover do inventário',
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              if (await confirmar(context, 'Remover ${item.nome}?', 'O item sai do inventário.',
                      acao: 'Remover') &&
                  context.mounted) {
                await mostrarResultado(context, acoes.removerItem(i.id));
                if (context.mounted) Navigator.pop(context);
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: CartaoDeTexto(
              esquerda: resumoDoItem(item).split(' · ').first,
              direita: i.quantidade > 1 ? '× ${i.quantidade}' : null,
              titulo: 'Descrição',
              texto: texto,
            ),
          ),
          if (!item.equipavel)
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: FilledButton.tonalIcon(
                  icon: const Icon(Icons.remove),
                  label: Text(item is Elixir ? 'Usar um' : 'Remover um'),
                  onPressed: () => mostrarResultado(context, acoes.removerItem(i.id, quantidade: 1)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
