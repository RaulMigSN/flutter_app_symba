import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../compendio/domain/entities/artefato.dart';
import '../../../compendio/presentation/compendio_providers.dart';
import '../../../compendio/presentation/criar_artefato_page.dart';
import '../../../compendio/presentation/escolher_do_catalogo_page.dart';
import '../../domain/entities/personagem.dart';
import '../../domain/entities/posses.dart';
import '../controllers/ficha_controller.dart';
import '../widgets/componentes.dart';
import '../widgets/dialogos.dart';

/// Artefatos do personagem (antiga CharacterArtifacts).
class ArtefatosPage extends ConsumerWidget {
  final Personagem personagem;
  const ArtefatosPage({required this.personagem, super.key});

  Future<void> _adicionar(BuildContext context, WidgetRef ref) async {
    final catalogo = await ref.read(artefatosDoCatalogoProvider.future);
    if (!context.mounted) return;
    final escolhido = await Navigator.push<Artefato>(
      context,
      MaterialPageRoute(
        builder: (context) => EscolherDoCatalogoPage<Artefato>(
          titulo: 'Adicionar artefato',
          opcoes: catalogo,
          nome: (a) => a.titulo,
          grupo: (a) => a.personalizado ? 'Criados por você' : (a.menor ? 'Artefatos menores' : 'Artefatos'),
          detalhe: (a) => a.poderes.map((p) => p.nome).join(', '),
          acaoExtra: OutlinedButton.icon(
            icon: const Icon(Icons.edit_note),
            label: const Text('Cadastrar artefato'),
            onPressed: () async {
              final criado = await Navigator.push<Artefato>(
                context,
                MaterialPageRoute(builder: (_) => const CriarArtefatoPage()),
              );
              if (criado != null && context.mounted) Navigator.pop(context, criado);
            },
          ),
        ),
      ),
    );
    if (escolhido != null && context.mounted) {
      await mostrarResultado(
        context,
        ref.read(fichaAcoesProvider(personagem.id)).adicionarArtefato(escolhido),
        sucesso: '${escolhido.titulo} adicionado.',
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = personagem;
    return Scaffold(
      appBar: AppBar(
        title: TituloDaFicha(nome: p.nome, aba: AbasDaFicha.artefatos),
      ),
      floatingActionButton: BotaoAdicionar(dica: 'Adicionar artefato', onPressed: () => _adicionar(context, ref)),
      body: ListView(
        padding: const EdgeInsets.only(top: 8, bottom: 96),
        children: [
          PainelDeSecao(
            titulo: 'Artefatos (${p.artefatos.length})',
            icone: Icons.diamond_outlined,
            vazio: 'Nenhum artefato. Toque em + para incluir um.',
            children: [
              for (final a in p.artefatos)
                BotaoDeLista(
                  titulo: a.artefato.titulo,
                  subtitulo: a.vinculado ? 'Vinculado com ${a.vinculo.rotulo}' : 'Não vinculado',
                  fim: a.vinculado ? const Icon(Icons.link, size: 20) : null,
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ArtefatoDetalhesPage(personagemId: p.id, artefatoId: a.id),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Um cartão por poder, deslizando (antiga CharacterArtifactDetails).
class ArtefatoDetalhesPage extends ConsumerWidget {
  final String personagemId;
  final String artefatoId;
  const ArtefatoDetalhesPage({required this.personagemId, required this.artefatoId, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(fichaProvider(personagemId)).valueOrNull;
    final ArtefatoDoPersonagem? a = p?.artefatos.where((x) => x.id == artefatoId).firstOrNull;
    if (p == null || a == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final art = a.artefato;

    return Scaffold(
      appBar: AppBar(title: Text(art.titulo)),
      body: PageView(
        children: [
          if (art.descricao.isNotEmpty) CartaoDeTexto(titulo: 'Descrição', texto: art.descricao),
          for (final poder in art.poderes)
            CartaoDeTexto(
              esquerda: poder.acao.rotulo,
              direita: poder.corrupcao == null ? null : 'Corrupção ${poder.corrupcao}',
              titulo: poder.nome,
              texto: [if (poder.requisito != null) 'Requer: ${poder.requisito}', poder.descricao].join('\n\n'),
            ),
          if (art.descricao.isEmpty && art.poderes.isEmpty) const CartaoDeTexto(titulo: 'Sem poderes', texto: ''),
        ],
      ),
      bottomNavigationBar: a.vinculado
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: FilledButton.icon(
                  icon: const Icon(Icons.link),
                  label: const Text('Vincular'),
                  onPressed: () => _vincular(context, ref, p, a),
                ),
              ),
            ),
    );
  }

  Future<void> _vincular(BuildContext context, WidgetRef ref, Personagem p, ArtefatoDoPersonagem a) async {
    final forma = await escolherOpcao<FormaVinculo>(
      context,
      'Vincular ${a.artefato.titulo}',
      ajuda: 'Para usar os poderes, o personagem paga uma vez:',
      [
        (
          valor: FormaVinculo.experiencia,
          titulo: FormaVinculo.experiencia.rotulo,
          detalhe: 'Disponível: ${p.experiencia.disponivel}',
          icone: Icons.star_outline,
        ),
        (
          valor: FormaVinculo.corrupcao,
          titulo: FormaVinculo.corrupcao.rotulo,
          detalhe: null,
          icone: Icons.water_drop_outlined,
        ),
      ],
    );
    if (forma != null && context.mounted) {
      await mostrarResultado(
        context,
        ref.read(fichaAcoesProvider(p.id)).vincularArtefato(a.id, forma),
        sucesso: '${a.artefato.titulo} vinculado.',
      );
    }
  }
}
