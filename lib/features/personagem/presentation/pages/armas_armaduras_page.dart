import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../compendio/domain/entities/item.dart';
import '../../../compendio/presentation/criar_item_page.dart';
import '../../domain/entities/personagem.dart';
import '../../domain/entities/posses.dart';
import '../../domain/rules/regras_symbaroum.dart';
import '../controllers/ficha_controller.dart';
import '../widgets/componentes.dart';
import 'inventario_comum.dart';

/// Armas, escudos e armaduras. Equipar segue as regras do domínio
/// (duas mãos, uma armadura) em vez de um limite fixo no widget.
class ArmasArmadurasPage extends ConsumerWidget {
  final Personagem personagem;
  const ArmasArmadurasPage({required this.personagem, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = personagem;
    final acoes = ref.read(fichaAcoesProvider(p.id));
    final armas = p.inventario.where((i) => i.item is Arma).toList();
    final armaduras = p.inventario.where((i) => i.item is Armadura).toList();

    // Mesma caixa das listas de Itens, Habilidades e Artefatos.
    Widget linha(ItemDoInventario i) => BotaoDeLista(
      titulo: i.item.nome,
      subtitulo: switch (i.item) {
        // Lembra o jogador de onde vem o dado maior.
        Arma a when p.passosDeDano(a).isNotEmpty => resumoDoItem(a).replaceFirst(
          'Dano ${a.dano}',
          'Dano ${p.danoDe(a)} (${[for (final (h, n) in p.passosDeDano(a)) '$h +$n ${n == 1 ? 'passo' : 'passos'}'].join(', ')})',
        ),
        final item => resumoDoItem(item),
      },
      fim: IconButton(
        tooltip: i.equipado ? 'Desequipar' : 'Equipar',
        icon: Icon(
          i.equipado ? Icons.check_circle : Icons.radio_button_unchecked,
          color: i.equipado ? Colors.green : null,
        ),
        onPressed: () => mostrarResultado(context, acoes.equipar(i.id, equipar: !i.equipado)),
      ),
      onPressed: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ItemDetalhesPage(personagemId: p.id, itemDoInventarioId: i.id),
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: TituloDaFicha(nome: p.nome, aba: AbasDaFicha.armas),
        actions: [
          IconButton(
            tooltip: 'Qualidades',
            icon: const Icon(Icons.help_outline),
            onPressed: () => _explicarQualidades(context, p),
          ),
        ],
      ),
      floatingActionButton: BotaoAdicionar(
        dica: 'Adicionar arma ou armadura',
        onPressed: () => adicionarDoCatalogo(
          context,
          ref,
          p,
          filtro: (i) => i is Arma || i is Armadura,
          tiposCriaveis: const [TipoDeItem.arma, TipoDeItem.armadura],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 96),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Row(
              children: [
                MinorAttributeField(label: 'Defesa', value: '${p.defesa}'),
                const SizedBox(width: 8),
                MinorAttributeField(
                  label: 'Mãos ocupadas',
                  value: '${p.maosOcupadas}/${RegrasSymbaroum.maosDisponiveis}',
                ),
              ],
            ),
          ),
          PainelDeSecao(
            titulo: 'Armas (${armas.length})',
            icone: Icons.gavel,
            vazio: 'Nenhuma arma. Toque em + para adicionar.',
            children: armas.map(linha).toList(),
          ),
          PainelDeSecao(
            titulo: 'Armaduras (${armaduras.length})',
            icone: Icons.shield_outlined,
            vazio: 'Nenhuma armadura. Ela soma Proteção e pode atrapalhar (Obstrutiva).',
            children: armaduras.map(linha).toList(),
          ),
        ],
      ),
    );
  }

  /// A tela de ajuda que o código antigo deixou planejada.
  void _explicarQualidades(BuildContext context, Personagem p) {
    final vistas = <String, Qualidade>{
      for (final i in p.inventario)
        for (final q in i.item.qualidades) q.id: q,
    };
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        builder: (context, scroll) => ListView(
          controller: scroll,
          children: [
            const ListTile(title: Text('Qualidades dos seus itens')),
            if (vistas.isEmpty) const ListTile(title: Text('Nenhum item com qualidades.')),
            ...comDivisores([
              for (final q in vistas.values) ListTile(title: Text(q.nome), subtitle: Text(q.descricao)),
            ], recuo: 16),
          ],
        ),
      ),
    );
  }
}
