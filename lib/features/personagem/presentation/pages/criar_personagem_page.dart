import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/resultado.dart';
import '../../../compendio/domain/entities/enums.dart';
import '../../../compendio/presentation/compendio_providers.dart';
import '../../domain/rules/regras_symbaroum.dart';
import '../widgets/componentes.dart';
import '../../domain/entities/atributos.dart';
import '../../domain/entities/raca_e_arquetipo.dart';
import '../controllers/ficha_controller.dart';

/// Criação de personagem: dados básicos e distribuição dos 80 pontos
/// de atributo (5 a 15, só um 15), conforme o Livro Básico.
class CriarPersonagemPage extends ConsumerStatefulWidget {
  const CriarPersonagemPage({super.key});

  @override
  ConsumerState<CriarPersonagemPage> createState() => _CriarPersonagemPageState();
}

class _CriarPersonagemPageState extends ConsumerState<CriarPersonagemPage> {
  final _nome = TextEditingController();
  final _ocupacao = TextEditingController();
  Raca _raca = Raca.ambriano;
  Arquetipo? _arquetipo;
  bool _salvando = false;

  /// A dádiva escolhida, quando a raça dá uma à escolha.
  String? _escolhaRacial;

  /// Traços da raça que o jogador decidiu comprar (10 XP cada).
  final _opcionaisRaciais = <String>{};

  // Todos em 10 já somam 80.
  final _valores = <String, int>{
    'Astuto': 10,
    'Discreto': 10,
    'Persuasivo': 10,
    'Preciso': 10,
    'Rápido': 10,
    'Resoluto': 10,
    'Vigilante': 10,
    'Vigoroso': 10,
  };

  Atributos get _atributos {
    final v = _valores.values.toList();
    return Atributos(
      astuto: v[0],
      discreto: v[1],
      persuasivo: v[2],
      preciso: v[3],
      rapido: v[4],
      resoluto: v[5],
      vigilante: v[6],
      vigoroso: v[7],
    );
  }

  @override
  void dispose() {
    _nome.dispose();
    _ocupacao.dispose();
    super.dispose();
  }

  Future<void> _criar() async {
    setState(() => _salvando = true);
    final catalogo = {for (final h in await ref.read(habilidadesDoCatalogoProvider.future)) h.id: h};
    final concessao = RegrasSymbaroum.concessoesDaRaca(_raca);
    final ids = [
      ...concessao.fixas,
      if (concessao.escolhaEntre.isNotEmpty) _escolhaRacial ?? concessao.escolhaEntre.first,
    ];
    final r = await ref.read(novoPersonagemProvider)(
      nome: _nome.text,
      raca: _raca,
      atributos: _atributos,
      ocupacao: _ocupacao.text.trim(),
      arquetipo: _arquetipo,
      concessoesRaciais: [for (final id in ids) ?catalogo[id]],
      opcionaisRaciais: [for (final id in _opcionaisRaciais) ?catalogo[id]],
    );
    if (!mounted) return;
    setState(() => _salvando = false);
    switch (r) {
      case Sucesso(:final valor):
        Navigator.pop(context, valor.id);
      case Falha(:final mensagem):
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(mensagem)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final problemas = _atributos.validarCriacao();
    final soma = _valores.values.fold(0, (a, b) => a + b);
    final cores = Theme.of(context).colorScheme;
    final podeCriar = problemas.isEmpty && _nome.text.trim().isNotEmpty && !_salvando;
    const espaco = SizedBox(height: 12);

    return Scaffold(
      appBar: AppBar(title: const Text('Novo personagem')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _nome,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Nome', border: OutlineInputBorder()),
            onChanged: (_) => setState(() {}),
          ),
          espaco,
          DropdownButtonFormField<Raca>(
            isExpanded: true,
            initialValue: _raca,
            decoration: const InputDecoration(labelText: 'Raça', border: OutlineInputBorder()),
            items: [for (final r in Raca.values) DropdownMenuItem(value: r, child: Text(r.rotulo))],
            onChanged: (r) => setState(() {
              _raca = r!;
              _escolhaRacial = null;
              _opcionaisRaciais.clear();
            }),
          ),
          _ConcessoesDaRaca(
            raca: _raca,
            escolha: _escolhaRacial,
            onEscolher: (id) => setState(() => _escolhaRacial = id),
            opcionais: _opcionaisRaciais,
            onAlternarOpcional: (id) => setState(
              () => _opcionaisRaciais.contains(id) ? _opcionaisRaciais.remove(id) : _opcionaisRaciais.add(id),
            ),
          ),
          espaco,
          TextField(
            controller: _ocupacao,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Ocupação',
              hintText: 'Ex.: Caçador de bruxas',
              border: OutlineInputBorder(),
            ),
          ),
          espaco,
          DropdownButtonFormField<Arquetipo?>(
            isExpanded: true,
            initialValue: _arquetipo,
            decoration: const InputDecoration(labelText: 'Arquétipo', border: OutlineInputBorder()),
            items: [
              const DropdownMenuItem(value: null, child: Text('Nenhum')),
              for (final a in Arquetipo.values) DropdownMenuItem(value: a, child: Text(a.rotulo)),
            ],
            onChanged: (a) => setState(() => _arquetipo = a),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(child: Text('Atributos', style: Theme.of(context).textTheme.titleMedium)),
              Text(
                '$soma / 80',
                style: TextStyle(fontWeight: FontWeight.bold, color: soma == 80 ? cores.primary : cores.error),
              ),
            ],
          ),
          const SizedBox(height: 4),
          for (final nome in _valores.keys)
            Row(
              children: [
                Expanded(child: Text(nome, style: const TextStyle(fontSize: 16))),
                IconButton(
                  tooltip: 'Diminuir $nome',
                  icon: const Icon(Icons.remove_circle_outline),
                  onPressed: _valores[nome]! > 5
                      ? () => setState(() => _valores[nome] = _valores[nome]! - 1)
                      : null,
                ),
                SizedBox(
                  width: 32,
                  child: Text(
                    '${_valores[nome]}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  tooltip: 'Aumentar $nome',
                  icon: const Icon(Icons.add_circle_outline),
                  onPressed: _valores[nome]! < 15
                      ? () => setState(() => _valores[nome] = _valores[nome]! + 1)
                      : null,
                ),
              ],
            ),
          for (final p in problemas)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(p, style: TextStyle(color: cores.error)),
            ),
          const SizedBox(height: 16),
          Text(
            'Começa com 50 de Experiência para aprender habilidades e 5 táleres.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          FilledButton(onPressed: podeCriar ? _criar : null, child: const Text('Criar personagem')),
        ],
      ),
    );
  }
}

/// O que a raça dá de graça (traços, dádivas e fardos), a dádiva à escolha
/// e os traços que o jogador pode comprar.
class _ConcessoesDaRaca extends ConsumerWidget {
  final Raca raca;
  final String? escolha;
  final ValueChanged<String> onEscolher;
  final Set<String> opcionais;
  final ValueChanged<String> onAlternarOpcional;

  const _ConcessoesDaRaca({
    required this.raca,
    required this.escolha,
    required this.onEscolher,
    required this.opcionais,
    required this.onAlternarOpcional,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final concessao = RegrasSymbaroum.concessoesDaRaca(raca);
    if (concessao.vazia) return const SizedBox(height: 12);
    final catalogo = {
      for (final h in ref.watch(habilidadesDoCatalogoProvider).valueOrNull ?? const []) h.id: h,
    };
    String nome(String id) => catalogo[id]?.nome ?? id;
    String tipo(String id) => switch (catalogo[id]?.tipo) {
          TipoHabilidade.fardo => 'fardo, +5 XP',
          TipoHabilidade.dadiva => 'dádiva',
          _ => 'traço',
        };
    final rotulo = Theme.of(context).textTheme.labelSmall?.copyWith(
          letterSpacing: 1,
          fontWeight: FontWeight.w700,
          color: Theme.of(context).colorScheme.secondary,
        );
    final custoOpcionais = opcionais.length * RegrasSymbaroum.custoParaAprender(TipoHabilidade.traco);
    final selecionada = escolha ?? concessao.escolhaEntre.firstOrNull;

    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 12),
      child: CaixaChanfrada(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (concessao.fixas.isNotEmpty || concessao.escolhaEntre.isNotEmpty) ...[
              Text('A RAÇA DÁ DE GRAÇA', style: rotulo),
              const SizedBox(height: 6),
            ],
            for (final id in concessao.fixas) Text('• ${nome(id)} (${tipo(id)})'),
            if (concessao.escolhaEntre.isNotEmpty) ...[
              const Text('Escolha uma dádiva:'),
              Wrap(
                spacing: 8,
                children: [
                  for (final id in concessao.escolhaEntre)
                    ChoiceChip(
                      label: Text(nome(id)),
                      selected: selecionada == id,
                      onSelected: (_) => onEscolher(id),
                    ),
                ],
              ),
            ],
            if (concessao.opcionais.isNotEmpty) ...[
              if (concessao.fixas.isNotEmpty || concessao.escolhaEntre.isNotEmpty) const SizedBox(height: 12),
              Text('PODE COMPRAR COMO HABILIDADE (10 XP)', style: rotulo),
              const SizedBox(height: 4),
              Wrap(
                spacing: 8,
                children: [
                  for (final id in concessao.opcionais)
                    FilterChip(
                      label: Text(nome(id)),
                      tooltip: catalogo[id]?.descricaoGeral,
                      selected: opcionais.contains(id),
                      onSelected: (_) => onAlternarOpcional(id),
                    ),
                ],
              ),
              Text(
                'Experiência inicial: ${RegrasDaCampanha.xpInicial - custoOpcionais} de '
                '${RegrasDaCampanha.xpInicial} sobram para as habilidades.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
