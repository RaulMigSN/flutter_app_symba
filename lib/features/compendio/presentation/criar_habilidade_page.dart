import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/providers.dart';
import '../../../core/id_do_nome.dart';
import '../domain/entities/enums.dart';
import '../domain/entities/habilidade.dart';
import 'compendio_providers.dart';

/// Cadastra à mão uma habilidade, poder, ritual, traço, dádiva ou fardo no
/// catálogo do aparelho. O id sai do nome, como no catálogo: "Atirador"
/// vira `atirador` e ativa os mesmos efeitos automáticos da ficha.
class CriarHabilidadePage extends ConsumerStatefulWidget {
  const CriarHabilidadePage({super.key});

  @override
  ConsumerState<CriarHabilidadePage> createState() => _CriarHabilidadePageState();
}

class _CriarHabilidadePageState extends ConsumerState<CriarHabilidadePage> {
  TipoHabilidade _tipo = TipoHabilidade.habilidade;
  final _nome = TextEditingController();
  final _descricao = TextEditingController();
  final _fonte = TextEditingController();
  final _pagina = TextEditingController();
  final _tradicoes = <Tradicao>{};
  final _textos = {for (final n in NivelHabilidade.values) n: TextEditingController()};
  final _acoes = {for (final n in NivelHabilidade.values) n: TipoAcao.passiva};
  String? _erro;

  @override
  void initState() {
    super.initState();
    _nome.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    for (final c in [_nome, _descricao, _fonte, _pagina, ..._textos.values]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _comTradicao => _tipo == TipoHabilidade.poderMistico || _tipo == TipoHabilidade.ritual;

  /// Rituais, dádivas e fardos têm um texto só, guardado como Novato.
  List<NivelHabilidade> get _niveis => _tipo.niveis ? NivelHabilidade.values : const [NivelHabilidade.novato];

  Future<void> _salvar() async {
    final nome = _nome.text.trim();
    final id = idDoNome(nome);
    if (id.isEmpty) return setState(() => _erro = 'Dê um nome à entrada.');
    final pagina = _pagina.text.trim();
    if (pagina.isNotEmpty && int.tryParse(pagina) == null) {
      return setState(() => _erro = 'A página precisa ser um número.');
    }
    final fonte = _fonte.text.trim();
    final habilidade = Habilidade(
      id: id,
      nome: nome,
      tipo: _tipo,
      descricaoGeral: _descricao.text.trim(),
      tradicoes: _comTradicao ? _tradicoes.toList() : const [],
      fonte: fonte.isEmpty ? null : fonte,
      pagina: int.tryParse(pagina),
      descricoes: [
        for (final n in _niveis)
          if (_textos[n]!.text.trim() case final texto when texto.isNotEmpty)
            DescricaoNivel(nivel: n, acao: _acoes[n]!, texto: texto),
      ],
    );
    await ref.read(compendioRepositoryProvider).salvarHabilidade(habilidade);
    recarregarCatalogo(ref);
    if (mounted) Navigator.pop(context, habilidade);
  }

  @override
  Widget build(BuildContext context) {
    final existentes = ref.watch(habilidadesDoCatalogoProvider).valueOrNull ?? const [];
    final id = idDoNome(_nome.text);
    // Mesma regra da importação: o mesmo id, ou o mesmo nome e tipo, é a mesma entrada.
    final jaExiste =
        existentes.where((h) => h.id == id || (h.tipo == _tipo && idDoNome(h.nome) == id)).firstOrNull;
    InputDecoration deco(String r, {String? ajuda}) => InputDecoration(labelText: r, helperText: ajuda);
    const espaco = SizedBox(height: 12);

    return Scaffold(
      appBar: AppBar(title: const Text('Nova entrada do catálogo')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<TipoHabilidade>(
            isExpanded: true,
            initialValue: _tipo,
            decoration: deco('Tipo'),
            items: [for (final t in TipoHabilidade.values) DropdownMenuItem(value: t, child: Text(t.rotulo))],
            onChanged: (t) => setState(() => _tipo = t!),
          ),
          espaco,
          TextField(
            controller: _nome,
            autofocus: true,
            decoration: deco(
              'Nome',
              ajuda: jaExiste == null
                  ? 'Use o nome do livro para os efeitos automáticos da ficha valerem.'
                  : 'Já existe "${jaExiste.nome}" no catálogo: salvar substitui.',
            ),
          ),
          espaco,
          if (_comTradicao) ...[
            Text('Tradições', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final t in Tradicao.values)
                  FilterChip(
                    label: Text(t.rotulo),
                    selected: _tradicoes.contains(t),
                    onSelected: (s) => setState(() => s ? _tradicoes.add(t) : _tradicoes.remove(t)),
                  ),
              ],
            ),
            espaco,
          ],
          Row(
            children: [
              Expanded(child: TextField(controller: _fonte, decoration: deco('Livro', ajuda: 'Ex.: LB, GAJ'))),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _pagina,
                  keyboardType: TextInputType.number,
                  decoration: deco('Página', ajuda: 'Opcional'),
                ),
              ),
            ],
          ),
          espaco,
          TextField(
            controller: _descricao,
            minLines: 2,
            maxLines: null,
            decoration: deco('Descrição', ajuda: 'Um resumo com suas palavras.'),
          ),
          for (final n in _niveis) ...[
            const SizedBox(height: 20),
            Text(_tipo.niveis ? n.rotulo : 'Efeito', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 6),
            DropdownButtonFormField<TipoAcao>(
              isExpanded: true,
              initialValue: _acoes[n],
              decoration: deco('Ação'),
              items: [for (final a in TipoAcao.values) DropdownMenuItem(value: a, child: Text(a.rotulo))],
              onChanged: (a) => setState(() => _acoes[n] = a!),
            ),
            espaco,
            TextField(controller: _textos[n], minLines: 2, maxLines: null, decoration: deco('O que faz')),
          ],
          if (_erro != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(_erro!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ),
          const SizedBox(height: 16),
          FilledButton(onPressed: _salvar, child: const Text('Salvar no catálogo')),
        ],
      ),
    );
  }
}
