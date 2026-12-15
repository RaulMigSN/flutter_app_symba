import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../controllers/ficha_controller.dart';
import '../widgets/componentes.dart';
import '../widgets/dialogos.dart';
import 'editar_dados_page.dart';

/// Detalhes do personagem (antiga CharacterDetail): perfil, estigmas e grupo.
class PerfilPage extends ConsumerWidget {
  final String personagemId;
  const PerfilPage({required this.personagemId, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(fichaProvider(personagemId)).valueOrNull;
    if (p == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final perfil = p.perfil;
    final acoes = ref.read(fichaAcoesProvider(p.id));
    String numero(num? n, String unidade) => n == null ? '—' : '$n $unidade';

    return Scaffold(
      appBar: AppBar(
        title: Text(p.nome),
        actions: [
          IconButton(
            tooltip: 'Editar dados',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => EditarDadosPage(personagem: p))),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CampoRotulado('Idade', perfil.idade == null ? '' : '${perfil.idade} anos'),
                      CampoRotulado('Altura', numero(perfil.altura, 'm')),
                      CampoRotulado('Peso', numero(perfil.peso, 'kg')),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Container(
                  width: 140,
                  height: 170,
                  clipBehavior: Clip.antiAlias,
                  decoration: ShapeDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerLowest,
                    shape: BeveledRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: BorderSide(color: Theme.of(context).colorScheme.outline),
                    ),
                  ),
                  child: perfil.imagem != null
                      ? Image.memory(perfil.imagem!, fit: BoxFit.cover)
                      : const Center(child: Text('Sem imagem')),
                ),
              ],
            ),
            CampoRotulado('Aparência', perfil.aparencia),
            CampoRotulado('Histórico', perfil.historico),
            CampoRotulado('Objetivo pessoal', perfil.objetivoPessoal),
            CampoRotulado('Amigos & companheiros', perfil.amigosECompanheiros),
            PainelDeSecao(
              titulo: 'Estigmas (${p.estigmas.length})',
              icone: Icons.blur_on,
              margem: const EdgeInsets.only(top: 8),
              vazio: p.marcado
                  ? 'A corrupção permanente atingiu o limiar: escolha um estigma.'
                  : 'Nenhum estigma. Eles surgem quando a corrupção permanente chega ao limiar.',
              acao: IconButton(
                tooltip: 'Adicionar estigma',
                icon: const Icon(Icons.add),
                onPressed: () async {
                  final t = await pedirTexto(context, 'Novo estigma', rotulo: 'Descrição');
                  if (t != null && context.mounted) {
                    await mostrarResultado(context, acoes.adicionarEstigma(t));
                  }
                },
              ),
              children: [
                ...comDivisores([
                  for (final e in p.estigmas)
                    ListTile(
                      title: Text(e),
                      trailing: IconButton(
                        tooltip: 'Remover estigma',
                        icon: const Icon(Icons.close),
                        onPressed: () => mostrarResultado(context, acoes.removerEstigma(e)),
                      ),
                    ),
                ]),
              ],
            ),
            const SizedBox(height: 32),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
              icon: const Icon(Icons.delete_outline),
              label: const Text('Excluir personagem'),
              onPressed: () async {
                if (await confirmar(
                      context,
                      'Excluir ${p.nome}?',
                      'O personagem some da lista. Esta ação não pode ser desfeita pelo app.',
                      acao: 'Excluir',
                    ) &&
                    context.mounted) {
                  await acoes.excluir();
                  if (context.mounted) Navigator.of(context).popUntil((r) => r.isFirst);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
