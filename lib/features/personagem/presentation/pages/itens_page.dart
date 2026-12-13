import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../compendio/domain/entities/item.dart';
import '../../../compendio/presentation/criar_item_page.dart';
import '../../domain/entities/personagem.dart';
import '../controllers/ficha_controller.dart';
import '../widgets/componentes.dart';
import '../widgets/dialogos.dart';
import 'inventario_comum.dart';

/// Itens comuns e elixires, dinheiro e outras riquezas
/// (antiga CharacterCommonItems).
class ItensPage extends ConsumerStatefulWidget {
  final Personagem personagem;
  const ItensPage({required this.personagem, super.key});

  @override
  ConsumerState<ItensPage> createState() => _ItensPageState();
}

class _ItensPageState extends ConsumerState<ItensPage> {
  late final _riquezas = TextEditingController(text: widget.personagem.perfil.outrasRiquezas);
  final _foco = FocusNode();

  @override
  void initState() {
    super.initState();
    // Salva "Outras riquezas" ao sair do campo.
    _foco.addListener(() {
      if (!_foco.hasFocus) _salvarRiquezas();
    });
  }

  @override
  void dispose() {
    _foco.dispose();
    _riquezas.dispose();
    super.dispose();
  }

  void _salvarRiquezas() {
    final p = widget.personagem;
    if (_riquezas.text == p.perfil.outrasRiquezas) return;
    ref.read(fichaAcoesProvider(p.id)).editarDados(perfil: p.perfil.copyWith(outrasRiquezas: _riquezas.text));
  }

  Future<void> _dinheiro({required bool receber}) async {
    final acoes = ref.read(fichaAcoesProvider(widget.personagem.id));
    final valor = await pedirDinheiro(context, receber ? 'Receber' : 'Gastar');
    if (valor != null && mounted) {
      await mostrarResultado(context, receber ? acoes.receber(valor) : acoes.gastar(valor));
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.personagem;
    final itens = p.inventario.where((i) => i.item is Elixir || i.item is ItemComum).toList()
      ..sort((a, b) => a.item.nome.compareTo(b.item.nome));
    final d = p.dinheiro;

    final cores = Theme.of(context).colorScheme;

    // O dinheiro fica no topo, como resumo: assim o botão flutuante de
    // adicionar não cobre nada, igual nas outras abas.
    final dinheiro = Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: CaixaChanfrada(
        cor: cores.surfaceContainer,
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                for (final (rotulo, valor) in [
                  ('Táleres', d.taleres),
                  ('Xelins', d.xelins),
                  ('Ortegas', d.ortegasAvulsas),
                ])
                  Expanded(
                    child: Column(
                      children: [
                        Text('$valor', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                        Text(rotulo),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(onPressed: () => _dinheiro(receber: false), child: const Text('Gastar')),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(onPressed: () => _dinheiro(receber: true), child: const Text('Receber')),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _riquezas,
              focusNode: _foco,
              minLines: 1,
              maxLines: 4,
              decoration: const InputDecoration(labelText: 'Outras riquezas'),
            ),
          ],
        ),
      ),
    );

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(
          title: TituloDaFicha(nome: p.nome, aba: AbasDaFicha.itens),
        ),
        floatingActionButton: BotaoAdicionar(
          dica: 'Adicionar item',
          onPressed: () => adicionarDoCatalogo(
            context,
            ref,
            p,
            filtro: (i) => i is Elixir || i is ItemComum,
            tiposCriaveis: const [TipoDeItem.comum, TipoDeItem.elixir],
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.only(bottom: 96),
          children: [
            dinheiro,
            PainelDeSecao(
              titulo: 'Equipamento (${itens.length})',
              icone: Icons.backpack_outlined,
              vazio: 'Nenhum item. Toque em + para comprar ou incluir um.',
              children: [
                for (final i in itens)
                  BotaoDeLista(
                    titulo: i.item.nome,
                    detalhe: i.quantidade > 1 ? '× ${i.quantidade}' : null,
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ItemDetalhesPage(personagemId: p.id, itemDoInventarioId: i.id),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
