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

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        // O botão fica na barra do topo: um botão flutuante cobriria o rodapé do dinheiro.
        appBar: AppBar(
          title: const Text('Equipamentos Comuns'),
          actions: [
            IconButton(
              tooltip: 'Adicionar item',
              icon: const Icon(Icons.add),
              onPressed: () => adicionarDoCatalogo(context, ref, p,
                  filtro: (i) => i is Elixir || i is ItemComum,
                  tiposCriaveis: const [TipoDeItem.comum, TipoDeItem.elixir]),
            ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: itens.isEmpty
                  ? const Center(child: Text('Nenhum item. Toque em + no topo para adicionar.'))
                  : ListView.builder(
                      padding: const EdgeInsets.only(top: 8, bottom: 16),
                      itemCount: itens.length,
                      itemBuilder: (context, index) {
                        final i = itens[index];
                        return BotaoDeLista(
                          titulo: i.item.nome,
                          detalhe: i.quantidade > 1 ? '× ${i.quantidade}' : null,
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => ItemDetalhesPage(personagemId: p.id, itemDoInventarioId: i.id)),
                          ),
                        );
                      },
                    ),
            ),
            Material(
              color: Theme.of(context).colorScheme.surfaceContainer,
              child: SafeArea(
                top: false,
                child: Padding(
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
                            child: OutlinedButton(
                                onPressed: () => _dinheiro(receber: false), child: const Text('Gastar')),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton(
                                onPressed: () => _dinheiro(receber: true), child: const Text('Receber')),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _riquezas,
                        focusNode: _foco,
                        minLines: 2,
                        maxLines: 4,
                        decoration: const InputDecoration(
                          labelText: 'Outras riquezas',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
