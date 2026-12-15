import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/dado.dart';
import '../../../core/di/providers.dart';
import '../../../core/dinheiro.dart';
import '../domain/entities/enums.dart';
import '../domain/entities/item.dart';
import 'compendio_providers.dart';

enum TipoDeItem {
  arma('Arma'),
  armadura('Armadura'),
  elixir('Elixir'),
  comum('Item comum', curto: 'Comum');

  final String rotulo;

  /// Para o seletor de tipo, onde quatro rótulos dividem a largura da tela.
  final String curto;
  const TipoDeItem(this.rotulo, {String? curto}) : curto = curto ?? rotulo;
}

/// Cria um item personalizado, salva no catálogo local e o devolve.
class CriarItemPage extends ConsumerStatefulWidget {
  final TipoDeItem tipoInicial;
  final List<TipoDeItem> tipos;

  /// Aberto pela ficha: o item criado também entra no personagem. Pela tela
  /// Catálogo, ele só vai para o catálogo.
  final bool paraOPersonagem;

  const CriarItemPage({
    this.tipoInicial = TipoDeItem.comum,
    this.tipos = TipoDeItem.values,
    this.paraOPersonagem = true,
    super.key,
  });

  @override
  ConsumerState<CriarItemPage> createState() => _CriarItemPageState();
}

class _CriarItemPageState extends ConsumerState<CriarItemPage> {
  late TipoDeItem _tipo = widget.tipoInicial;
  final _nome = TextEditingController();
  final _descricao = TextEditingController();
  final _efeito = TextEditingController();
  final _dano = TextEditingController(text: '1D8');
  final _preco = TextEditingController();
  CategoriaArma _categoria = CategoriaArma.umaMao;
  PesoArmadura _peso = PesoArmadura.leve;
  final _qualidades = <String>{};
  String? _erro;

  @override
  void dispose() {
    for (final c in [_nome, _descricao, _efeito, _dano, _preco]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _salvar(List<Qualidade> todas) async {
    final nome = _nome.text.trim();
    if (nome.isEmpty) return setState(() => _erro = 'Dê um nome ao item.');
    final dano = Dado.tentarLer(_dano.text);
    if (_tipo == TipoDeItem.arma && dano == null) {
      return setState(() => _erro = 'Dano inválido. Use algo como 1D8 ou 1D6+1.');
    }
    final id = 'pers_${ref.read(geradorDeIdProvider).novo()}';
    final preco = Dinheiro.de(taleres: int.tryParse(_preco.text) ?? 0);
    final quals = todas.where((q) => _qualidades.contains(q.id)).toList();
    final descricao = _descricao.text.trim();
    final Item item = switch (_tipo) {
      TipoDeItem.arma => Arma(
          id: id, nome: nome, descricao: descricao, preco: preco, qualidades: quals,
          personalizado: true, categoria: _categoria, dano: dano!),
      TipoDeItem.armadura => Armadura(
          id: id, nome: nome, descricao: descricao, preco: preco, qualidades: quals,
          personalizado: true, peso: _peso),
      TipoDeItem.elixir => Elixir(
          id: id, nome: nome, descricao: descricao, preco: preco, personalizado: true,
          efeito: _efeito.text.trim()),
      TipoDeItem.comum =>
        ItemComum(id: id, nome: nome, descricao: descricao, preco: preco, personalizado: true),
    };
    await ref.read(compendioRepositoryProvider).salvarItemPersonalizado(item);
    ref.invalidate(itensDoCatalogoProvider);
    if (mounted) Navigator.pop(context, item);
  }

  @override
  Widget build(BuildContext context) {
    final qualidades = ref.watch(qualidadesDoCatalogoProvider).valueOrNull ?? const [];
    final comQualidades = _tipo == TipoDeItem.arma || _tipo == TipoDeItem.armadura;
    InputDecoration deco(String r, {String? ajuda}) =>
        InputDecoration(labelText: r, helperText: ajuda);
    const espaco = SizedBox(height: 12);

    return Scaffold(
      appBar: AppBar(title: const Text('Novo item')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (widget.tipos.length > 1) ...[
            // Sem o sinal de marcado e com pouca margem: os quatro tipos cabem
            // na largura do celular sem quebrar as palavras ao meio.
            SegmentedButton<TipoDeItem>(
              showSelectedIcon: false,
              style: const ButtonStyle(
                padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 4)),
                visualDensity: VisualDensity.compact,
              ),
              segments: [
                for (final t in widget.tipos)
                  ButtonSegment(value: t, label: Text(t.curto, softWrap: false, overflow: TextOverflow.fade)),
              ],
              selected: {_tipo},
              onSelectionChanged: (s) => setState(() => _tipo = s.single),
            ),
            espaco,
          ],
          TextField(controller: _nome, autofocus: true, decoration: deco('Nome')),
          espaco,
          if (_tipo == TipoDeItem.arma) ...[
            DropdownButtonFormField<CategoriaArma>(
              isExpanded: true,
              initialValue: _categoria,
              decoration: deco('Categoria'),
              items: [
                for (final c in CategoriaArma.values)
                  DropdownMenuItem(value: c, child: Text('${c.rotulo} (${c.maos} mão${c.maos == 1 ? '' : 's'})')),
              ],
              onChanged: (c) => setState(() => _categoria = c!),
            ),
            espaco,
            TextField(controller: _dano, decoration: deco('Dano', ajuda: 'Ex.: 1D8, 1D6+1')),
            espaco,
          ],
          if (_tipo == TipoDeItem.armadura) ...[
            DropdownButtonFormField<PesoArmadura>(
              isExpanded: true,
              initialValue: _peso,
              decoration: deco('Peso'),
              items: [
                for (final p in PesoArmadura.values)
                  DropdownMenuItem(
                      value: p, child: Text('${p.rotulo} (1D${p.protecaoFaces}, Obstrutiva −${p.obstrutiva})')),
              ],
              onChanged: (p) => setState(() => _peso = p!),
            ),
            espaco,
          ],
          if (_tipo == TipoDeItem.elixir) ...[
            TextField(controller: _efeito, minLines: 2, maxLines: null, decoration: deco('Efeito')),
            espaco,
          ],
          if (comQualidades) ...[
            Text('Qualidades', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final q in qualidades.where((q) => q.id != 'obstrutiva'))
                  FilterChip(
                    label: Text(q.nome),
                    tooltip: q.descricao,
                    selected: _qualidades.contains(q.id),
                    onSelected: (s) => setState(() => s ? _qualidades.add(q.id) : _qualidades.remove(q.id)),
                  ),
              ],
            ),
            espaco,
          ],
          TextField(
            controller: _preco,
            keyboardType: TextInputType.number,
            decoration: deco('Preço em táleres', ajuda: 'Opcional'),
          ),
          espaco,
          TextField(controller: _descricao, minLines: 2, maxLines: null, decoration: deco('Descrição')),
          if (_erro != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(_erro!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => _salvar(qualidades),
            child: Text(widget.paraOPersonagem ? 'Criar e adicionar ao personagem' : 'Salvar no catálogo'),
          ),
        ],
      ),
    );
  }
}
