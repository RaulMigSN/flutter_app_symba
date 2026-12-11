import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/personagem.dart';
import '../../domain/entities/saude_e_anotacoes.dart';
import '../controllers/ficha_controller.dart';
import '../widgets/componentes.dart';
import '../widgets/dialogos.dart';

/// Notas livres do jogador: nomes, pistas, dívidas, o que o mestre contou.
class AnotacoesPage extends ConsumerWidget {
  final Personagem personagem;
  const AnotacoesPage({required this.personagem, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = personagem;
    String data(DateTime d) =>
        '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

    return Scaffold(
      appBar: AppBar(title: const Text('Anotações')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _editar(context, p.id),
        icon: const Icon(Icons.edit_note),
        label: const Text('Nova'),
      ),
      body: p.anotacoes.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  'Anote aqui nomes, pistas, promessas e tudo o que o personagem não pode esquecer.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              children: [
                for (final a in p.anotacoes)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: InkWell(
                      onTap: () => _editar(context, p.id, a),
                      child: CaixaChanfrada(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    a.titulo.isEmpty ? 'Sem título' : a.titulo,
                                    style: Theme.of(context).textTheme.titleMedium,
                                  ),
                                ),
                                Text(data(a.atualizadaEm), style: Theme.of(context).textTheme.bodySmall),
                              ],
                            ),
                            if (a.texto.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(a.texto, maxLines: 6, overflow: TextOverflow.ellipsis),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }

  void _editar(BuildContext context, String personagemId, [Anotacao? anotacao]) => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => EditarAnotacaoPage(personagemId: personagemId, anotacao: anotacao),
    ),
  );
}

class EditarAnotacaoPage extends ConsumerStatefulWidget {
  final String personagemId;
  final Anotacao? anotacao;
  const EditarAnotacaoPage({required this.personagemId, this.anotacao, super.key});

  @override
  ConsumerState<EditarAnotacaoPage> createState() => _EditarAnotacaoPageState();
}

class _EditarAnotacaoPageState extends ConsumerState<EditarAnotacaoPage> {
  late final _titulo = TextEditingController(text: widget.anotacao?.titulo ?? '');
  late final _texto = TextEditingController(text: widget.anotacao?.texto ?? '');

  @override
  void dispose() {
    _titulo.dispose();
    _texto.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    final ok = await mostrarResultado(
      context,
      ref
          .read(fichaAcoesProvider(widget.personagemId))
          .salvarAnotacao(anotacaoId: widget.anotacao?.id, titulo: _titulo.text, texto: _texto.text),
    );
    if (ok && mounted) Navigator.pop(context);
  }

  Future<void> _excluir() async {
    final a = widget.anotacao!;
    if (!await confirmar(context, 'Excluir anotação?', 'Não dá para desfazer.', acao: 'Excluir')) return;
    if (!mounted) return;
    final ok = await mostrarResultado(
      context,
      ref.read(fichaAcoesProvider(widget.personagemId)).removerAnotacao(a.id),
    );
    if (ok && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.anotacao == null ? 'Nova anotação' : 'Anotação'),
        actions: [
          if (widget.anotacao != null)
            IconButton(tooltip: 'Excluir', onPressed: _excluir, icon: const Icon(Icons.delete_outline)),
          IconButton(tooltip: 'Salvar', onPressed: _salvar, icon: const Icon(Icons.check)),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _titulo,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Título'),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: TextField(
                controller: _texto,
                textCapitalization: TextCapitalization.sentences,
                autofocus: widget.anotacao == null,
                maxLines: null,
                expands: true,
                textAlignVertical: TextAlignVertical.top,
                decoration: const InputDecoration(labelText: 'Texto', alignLabelWithHint: true),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
