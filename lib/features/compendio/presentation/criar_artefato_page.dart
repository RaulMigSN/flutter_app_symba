import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/dado.dart';
import '../../../core/di/providers.dart';
import '../../personagem/presentation/widgets/componentes.dart';
import '../domain/entities/artefato.dart';
import '../domain/entities/enums.dart';
import 'compendio_providers.dart';

/// Cadastra um artefato com seus poderes (o Mestre costuma inventá-los).
class CriarArtefatoPage extends ConsumerStatefulWidget {
  /// Aberto pela ficha: o artefato criado também entra no personagem. Pela
  /// tela Catálogo, ele só vai para o catálogo.
  final bool paraOPersonagem;

  const CriarArtefatoPage({this.paraOPersonagem = true, super.key});

  @override
  ConsumerState<CriarArtefatoPage> createState() => _CriarArtefatoPageState();
}

class _PoderEmEdicao {
  final nome = TextEditingController();
  final descricao = TextEditingController();
  final corrupcao = TextEditingController();
  TipoAcao acao = TipoAcao.ativa;

  void dispose() {
    nome.dispose();
    descricao.dispose();
    corrupcao.dispose();
  }
}

class _CriarArtefatoPageState extends ConsumerState<CriarArtefatoPage> {
  final _titulo = TextEditingController();
  final _descricao = TextEditingController();
  final _poderes = [_PoderEmEdicao()];
  bool _menor = false;
  String? _erro;

  @override
  void dispose() {
    _titulo.dispose();
    _descricao.dispose();
    for (final p in _poderes) {
      p.dispose();
    }
    super.dispose();
  }

  Future<void> _salvar() async {
    if (_titulo.text.trim().isEmpty) return setState(() => _erro = 'Dê um nome ao artefato.');
    final poderes = <PoderDeArtefato>[];
    for (final p in _poderes.where((p) => p.nome.text.trim().isNotEmpty)) {
      final texto = p.corrupcao.text.trim();
      final dado = texto.isEmpty ? null : Dado.tentarLer(texto);
      if (texto.isNotEmpty && dado == null) {
        return setState(() => _erro = 'Corrupção de "${p.nome.text}" inválida. Use algo como 1D4.');
      }
      poderes.add(
        PoderDeArtefato(nome: p.nome.text.trim(), acao: p.acao, descricao: p.descricao.text.trim(), corrupcao: dado),
      );
    }
    final artefato = Artefato(
      id: 'pers_${ref.read(geradorDeIdProvider).novo()}',
      titulo: _titulo.text.trim(),
      descricao: _descricao.text.trim(),
      poderes: poderes,
      menor: _menor,
      personalizado: true,
    );
    await ref.read(compendioRepositoryProvider).salvarArtefatoPersonalizado(artefato);
    ref.invalidate(artefatosDoCatalogoProvider);
    if (mounted) Navigator.pop(context, artefato);
  }

  @override
  Widget build(BuildContext context) {
    InputDecoration deco(String r, {String? ajuda}) => InputDecoration(labelText: r, helperText: ajuda);
    const espaco = SizedBox(height: 12);
    return Scaffold(
      appBar: AppBar(title: const Text('Novo artefato')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(controller: _titulo, autofocus: true, decoration: deco('Nome')),
          espaco,
          TextField(controller: _descricao, minLines: 2, maxLines: null, decoration: deco('Descrição')),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Artefato menor'),
            value: _menor,
            onChanged: (v) => setState(() => _menor = v),
          ),
          for (final (i, p) in _poderes.indexed) ...[
            TituloSecao(
              'Poder ${i + 1}',
              acao: _poderes.length == 1
                  ? null
                  : IconButton(
                      tooltip: 'Remover poder',
                      icon: const Icon(Icons.close),
                      onPressed: () => setState(() => _poderes.removeAt(i).dispose()),
                    ),
            ),
            TextField(controller: p.nome, decoration: deco('Nome do poder')),
            espaco,
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<TipoAcao>(
                    isExpanded: true,
                    initialValue: p.acao,
                    decoration: deco('Ação'),
                    items: [for (final a in TipoAcao.values) DropdownMenuItem(value: a, child: Text(a.rotulo))],
                    onChanged: (a) => setState(() => p.acao = a!),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: p.corrupcao,
                    decoration: deco('Corrupção', ajuda: 'Ex.: 1D4'),
                  ),
                ),
              ],
            ),
            espaco,
            TextField(controller: p.descricao, minLines: 2, maxLines: null, decoration: deco('Efeito')),
          ],
          TextButton.icon(
            icon: const Icon(Icons.add),
            label: const Text('Outro poder'),
            onPressed: () => setState(() => _poderes.add(_PoderEmEdicao())),
          ),
          if (_erro != null) Text(_erro!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _salvar,
            child: Text(widget.paraOPersonagem ? 'Cadastrar e adicionar ao personagem' : 'Salvar no catálogo'),
          ),
        ],
      ),
    );
  }
}
