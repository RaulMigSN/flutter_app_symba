import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../compendio/domain/entities/enums.dart';
import '../../../compendio/domain/entities/habilidade.dart';
import '../../../compendio/presentation/compendio_providers.dart';
import '../../../compendio/presentation/escolher_do_catalogo_page.dart';
import '../../domain/entities/personagem.dart';
import '../../domain/entities/posses.dart';
import '../../domain/rules/regras_symbaroum.dart';
import '../controllers/ficha_controller.dart';
import '../widgets/componentes.dart';
import '../widgets/dialogos.dart';
import '../widgets/ficha_visual.dart';

/// Habilidades, poderes, traços, benefícios e fardos, com a Experiência.
class HabilidadesPage extends ConsumerWidget {
  final Personagem personagem;
  const HabilidadesPage({required this.personagem, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = personagem;
    final acoes = ref.read(fichaAcoesProvider(p.id));
    final xp = p.experiencia;

    Future<void> aprender() async {
      final catalogo = await ref.read(habilidadesDoCatalogoProvider.future);
      if (!context.mounted) return;
      final escolhida = await Navigator.push<Habilidade>(
        context,
        MaterialPageRoute(
          builder: (_) => EscolherDoCatalogoPage<Habilidade>(
            titulo: 'Aprender',
            opcoes: catalogo,
            nome: (h) => h.nome,
            grupo: (h) => h.tipo.rotulo,
            detalhe: (h) {
              final custo = RegrasSymbaroum.custoParaAprender(h.tipo);
              final corrompe = h.tipo.corrompeAoAprender &&
                  !(h.tradicao != null && p.tradicoes.contains(h.tradicao));
              return [
                custo < 0 ? '+${-custo} XP' : '$custo XP',
                if (corrompe) '+1 Corrupção permanente',
              ].join(' · ');
            },
            indisponivel: (h) => p.habilidade(h.id) != null ? 'Já aprendida' : null,
          ),
        ),
      );
      if (escolhida != null && context.mounted) {
        await mostrarResultado(context, acoes.aprender(escolhida),
            sucesso: '${p.nome} aprendeu ${escolhida.nome}.');
      }
    }

    Future<void> ganharXp() async {
      final n = await pedirNumero(context, 'Experiência ganha');
      if (n == null || !context.mounted) return;
      final motivo = await pedirTexto(context, 'Motivo', inicial: 'Aventura', rotulo: 'Ex.: nome da aventura');
      if (motivo != null && context.mounted) {
        await mostrarResultado(context, acoes.ganharExperiencia(n, motivo.isEmpty ? 'Aventura' : motivo));
      }
    }

    final ordenadas = [...p.habilidades]
      ..sort((a, b) => a.habilidade.tipo.index != b.habilidade.tipo.index
          ? a.habilidade.tipo.index.compareTo(b.habilidade.tipo.index)
          : a.habilidade.nome.compareTo(b.habilidade.nome));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Habilidades e Poderes'),
        actions: [
          TextButton.icon(
            onPressed: () => _historico(context, p),
            icon: const Icon(Icons.history),
            label: Text('${xp.disponivel} XP'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: aprender,
        icon: const Icon(Icons.add),
        label: const Text('Aprender'),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 96),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text('Experiência: ${xp.totalGanho} ganha, ${xp.disponivel} para gastar',
                      style: Theme.of(context).textTheme.bodyMedium),
                ),
                OutlinedButton(onPressed: ganharXp, child: const Text('+ XP')),
              ],
            ),
          ),
          if (ordenadas.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Text('Nenhuma habilidade ainda. Use "Aprender" para gastar a Experiência inicial.'),
            ),
          for (final h in ordenadas)
            BotaoDeLista(
              titulo: h.habilidade.nome,
              subtitulo: h.habilidade.tipo.rotulo,
              fim: h.habilidade.tipo.niveis ? NiveisNAM(h.nivel) : null,
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => HabilidadeDetalhesPage(personagemId: p.id, habilidadeId: h.habilidadeId),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _historico(BuildContext context, Personagem p) {
    final lancamentos = p.experiencia.lancamentos.reversed.toList();
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (_) => ListView(
        shrinkWrap: true,
        children: [
          const ListTile(title: Text('Histórico de Experiência')),
          for (final l in lancamentos)
            ListTile(
              dense: true,
              title: Text(l.descricao),
              subtitle: Text('${l.data.day}/${l.data.month}/${l.data.year}'),
              trailing: Text(l.valor > 0 ? '+${l.valor}' : '${l.valor}',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
        ],
      ),
    );
  }
}

/// Detalhes da habilidade (antiga CharacterSkillDetails): descrição e um
/// cartão por nível alcançado, deslizando.
class HabilidadeDetalhesPage extends ConsumerWidget {
  final String personagemId;
  final String habilidadeId;
  const HabilidadeDetalhesPage({required this.personagemId, required this.habilidadeId, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(fichaProvider(personagemId)).valueOrNull;
    final aprendida = p?.habilidade(habilidadeId);
    if (p == null || aprendida == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final h = aprendida.habilidade;
    final niveis = h.descricoesAte(aprendida.nivel);
    final proximo = h.tipo.niveis ? aprendida.nivel.proximo : null;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(h.nome),
            Text(
              [h.tipo.rotulo, if (h.tipo.niveis) aprendida.nivel.rotulo, if (h.tradicao != null) h.tradicao!.rotulo]
                  .join(' · '),
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ],
        ),
      ),
      body: PageView(
        children: [
          CartaoDeTexto(titulo: 'Descrição', texto: h.descricaoGeral),
          for (final d in niveis)
            CartaoDeTexto(esquerda: d.acao.rotulo, direita: d.nivel.rotulo, titulo: d.nivel.rotulo, texto: d.texto),
        ],
      ),
      bottomNavigationBar: proximo == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: FilledButton(
                  onPressed: () => _evoluir(context, ref, p, aprendida, proximo),
                  child: Text('Evoluir para ${proximo.rotulo} '
                      '(${RegrasSymbaroum.custoParaEvoluir(proximo)} XP)'),
                ),
              ),
            ),
    );
  }

  Future<void> _evoluir(BuildContext context, WidgetRef ref, Personagem p, HabilidadeAprendida h,
      NivelHabilidade proximo) async {
    final custo = RegrasSymbaroum.custoParaEvoluir(proximo);
    if (!await confirmar(context, 'Evoluir ${h.habilidade.nome}?',
        'Custa $custo de Experiência. Disponível: ${p.experiencia.disponivel}.',
        acao: 'Evoluir')) {
      return;
    }
    if (context.mounted) {
      await mostrarResultado(context, ref.read(fichaAcoesProvider(p.id)).evoluir(habilidadeId),
          sucesso: '${h.habilidade.nome} agora é ${proximo.rotulo}.');
    }
  }
}
