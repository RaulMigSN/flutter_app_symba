import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../compendio/domain/entities/enums.dart';
import '../../../compendio/domain/entities/habilidade.dart';
import '../../../compendio/presentation/compendio_providers.dart';
import '../../../compendio/presentation/escolher_do_catalogo_page.dart';
import '../../domain/entities/atributos.dart';
import '../../domain/entities/personagem.dart';
import '../../domain/entities/posses.dart';
import '../../domain/rules/regras_symbaroum.dart';
import '../controllers/ficha_controller.dart';
import '../widgets/componentes.dart';
import '../widgets/dialogos.dart';
import '../widgets/ficha_visual.dart';

/// Habilidades, poderes, traços, dádivas e fardos, com a Experiência.
class HabilidadesPage extends ConsumerWidget {
  final Personagem personagem;
  const HabilidadesPage({required this.personagem, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = personagem;
    final acoes = ref.read(fichaAcoesProvider(p.id));
    final xp = p.experiencia;

    bool ehDadivaOuFardo(Habilidade h) =>
        h.tipo == TipoHabilidade.dadiva || h.tipo == TipoHabilidade.fardo;

    Future<void> aprender({required String titulo, required bool Function(Habilidade) filtro}) async {
      final catalogo = (await ref.read(habilidadesDoCatalogoProvider.future)).where(filtro).toList();
      if (!context.mounted) return;
      final escolhida = await Navigator.push<Habilidade>(
        context,
        MaterialPageRoute(
          builder: (_) => EscolherDoCatalogoPage<Habilidade>(
            titulo: titulo,
            opcoes: catalogo,
            nome: (h) => h.acumulavel ? '${h.nome} (até +3)' : h.nome,
            grupo: (h) => h.tipo.rotulo,
            detalhe: (h) {
              final custo = RegrasSymbaroum.custoParaAprender(h.tipo);
              final corrompe =
                  h.tipo.corrompeAoAprender && !h.daTradicao(p.tradicoes);
              return [
                custo < 0 ? 'Dá +${-custo} XP' : 'Custa $custo XP',
                if (corrompe) '+1 Corrupção permanente',
                if (h.tradicoes.isNotEmpty) h.tradicoes.map((t) => t.rotulo).join('/'),
                ?h.referencia,
              ].join(' · ');
            },
            indisponivel: (h) => h.id != 'atributo_excepcional' && p.habilidade(h.id) != null
                ? 'Já tem'
                : h.id == 'atributo_excepcional' && p.atributosExcepcionais.length == Atributos.nomes.length
                ? 'Já tem em todos os atributos'
                : RegrasSymbaroum.impedimento(h,
                    raca: p.raca, possui: p.idsDasHabilidades, arquetipo: p.arquetipo, ocupacao: p.ocupacao),
          ),
        ),
      );
      if (escolhida != null && context.mounted) {
        String? escolha;
        if (escolhida.id == 'atributo_excepcional') {
          escolha = await showDialog<String>(
            context: context,
            builder: (context) => SimpleDialog(
              title: const Text('Qual atributo aumenta?'),
              children: [
                for (final MapEntry(:key, :value) in Atributos.rotulos.entries)
                  if (!p.atributosExcepcionais.any((h) => h.escolha == key))
                    SimpleDialogOption(onPressed: () => Navigator.pop(context, key), child: Text(value)),
              ],
            ),
          );
          if (escolha == null || !context.mounted) return;
        }
        await mostrarResultado(
          context,
          acoes.aprender(escolhida, escolha: escolha),
          sucesso: escolhida.tipo == TipoHabilidade.fardo
              ? '${p.nome} recebeu o fardo ${escolhida.nome} (+5 XP).'
              : '${p.nome} aprendeu ${escolhida.nome}.',
        );
      }
    }

    Future<void> ganharXp() async {
      final n = await pedirNumero(context, 'Experiência ganha');
      if (n == null || !context.mounted) return;
      final motivo = await pedirTexto(
        context,
        'Motivo',
        inicial: 'Aventura',
        rotulo: 'Ex.: nome da aventura',
      );
      if (motivo != null && context.mounted) {
        await mostrarResultado(context, acoes.ganharExperiencia(n, motivo.isEmpty ? 'Aventura' : motivo));
      }
    }

    List<HabilidadeAprendida> doTipo(Set<TipoHabilidade> tipos) =>
        p.habilidades.where((h) => tipos.contains(h.habilidade.tipo)).toList()
          ..sort((a, b) => a.habilidade.nome.compareTo(b.habilidade.nome) != 0
              ? a.habilidade.nome.compareTo(b.habilidade.nome)
              : a.chave.compareTo(b.chave));

    Widget linha(HabilidadeAprendida h) {
      final hab = h.habilidade;
      final Widget? fim = switch (hab.tipo) {
        _ when hab.tipo.niveis => NiveisNAM(h.nivel),
        TipoHabilidade.dadiva when hab.acumulavel => Text('+${h.bonus}', style: EstiloFicha.valor),
        _ => null,
      };
      return BotaoDeLista(
        titulo: switch (Atributos.rotulos[h.escolha]) {
          final atributo? => '${hab.nome} ($atributo)',
          null => hab.nome,
        },
        subtitulo: [hab.tipo.rotulo, if (h.daRaca) 'da raça'].join(' · '),
        fim: fim,
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => HabilidadeDetalhesPage(personagemId: p.id, chave: h.chave),
          ),
        ),
      );
    }

    Widget secao(String titulo, List<HabilidadeAprendida> itens, {String? vazio, Widget? acao}) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TituloSecao('$titulo (${itens.length})', acao: acao),
        ),
        if (itens.isEmpty && vazio != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(vazio, style: Theme.of(context).textTheme.bodySmall),
          ),
        ...itens.map(linha),
      ],
    );

    final usaGaj = p.regras.dadivasEFardos;
    final avisos = p.avisosDeDadivasEFardos;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Habilidades'),
        actions: [
          TextButton.icon(
            style: TextButton.styleFrom(foregroundColor: Theme.of(context).appBarTheme.foregroundColor),
            onPressed: () => _historico(context, p),
            icon: const Icon(Icons.history),
            label: Text('${xp.disponivel} XP'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => aprender(titulo: 'Aprender', filtro: (h) => !ehDadivaOuFardo(h)),
        icon: const Icon(Icons.add),
        label: const Text('Aprender'),
      ),
      body: ListView(
        padding: const EdgeInsets.only(top: 8, bottom: 96),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: CaixaChanfrada(
              child: Row(
                children: [
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        children: [
                          const TextSpan(text: 'Experiência  '),
                          TextSpan(
                            text: '${xp.totalGanho}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const TextSpan(text: '   Não gasta  '),
                          TextSpan(
                            text: '${xp.disponivel}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                  OutlinedButton(onPressed: ganharXp, child: const Text('+ XP')),
                ],
              ),
            ),
          ),
          secao(
            'Habilidades e Poderes',
            doTipo({
              TipoHabilidade.habilidade,
              TipoHabilidade.poderMistico,
              TipoHabilidade.ritual,
              TipoHabilidade.arquetipica,
            }),
            vazio: 'Use "Aprender" para gastar a Experiência.',
          ),
          if (doTipo({TipoHabilidade.traco, TipoHabilidade.tracoMonstruoso}).isNotEmpty)
            secao('Traços', doTipo({TipoHabilidade.traco, TipoHabilidade.tracoMonstruoso})),
          if (usaGaj) ...[
            secao(
              'Dádivas',
              doTipo({TipoHabilidade.dadiva}),
              vazio: '5 XP cada. Algumas podem ser compradas até três vezes.',
              acao: IconButton(
                tooltip: 'Adquirir dádiva',
                icon: const Icon(Icons.add),
                onPressed: () =>
                    aprender(titulo: 'Adquirir dádiva', filtro: (h) => h.tipo == TipoHabilidade.dadiva),
              ),
            ),
            secao(
              'Fardos',
              doTipo({TipoHabilidade.fardo}),
              vazio: 'Cada fardo dá 5 XP, mas complica a vida do personagem.',
              acao: IconButton(
                tooltip: 'Assumir fardo',
                icon: const Icon(Icons.add),
                onPressed: () =>
                    aprender(titulo: 'Assumir fardo', filtro: (h) => h.tipo == TipoHabilidade.fardo),
              ),
            ),
            for (final aviso in avisos)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                child: Text(aviso, style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ),
          ],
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
              trailing: Text(
                l.valor > 0 ? '+${l.valor}' : '${l.valor}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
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
  /// [HabilidadeAprendida.chave] da compra mostrada.
  final String chave;
  const HabilidadeDetalhesPage({required this.personagemId, required this.chave, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(fichaProvider(personagemId)).valueOrNull;
    final aprendida = p?.habilidade(chave);
    if (p == null || aprendida == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final h = aprendida.habilidade;
    final niveis = h.descricoesAte(aprendida.nivel);
    final acumula = h.tipo == TipoHabilidade.dadiva && h.acumulavel;
    final proximo = h.tipo.niveis || acumula ? aprendida.nivel.proximo : null;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            Text(h.nome),
            Text(
              [
                h.tipo.rotulo,
                if (h.tipo.niveis) aprendida.nivel.rotulo,
                if (acumula) '+${aprendida.bonus}',
                if (aprendida.daRaca) 'da raça',
                if (Atributos.rotulos[aprendida.escolha] case final atributo?) atributo,
                ...h.tradicoes.map((t) => t.rotulo),
              ].join(' · '),
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).appBarTheme.foregroundColor?.withValues(alpha: .8),
              ),
            ),
          ],
        ),
      ),
      body: PageView(
        children: [
          CartaoDeTexto(
            titulo: 'Descrição',
            texto: [
              h.descricaoGeral,
              if (h.restritoA != null) 'Só para: ${h.restritoA}.',
              if (h.comumPara != null) 'Comum para: ${h.comumPara}.',
              if (h.referencia != null && !h.descricaoGeral.contains('p. ${h.pagina}'))
                'Regra completa: ${h.referencia}.',
            ].where((t) => t.isNotEmpty).join('\n\n'),
          ),
          for (final d in niveis)
            CartaoDeTexto(
              esquerda: d.acao.rotulo,
              direita: d.nivel.rotulo,
              titulo: d.nivel.rotulo,
              texto: d.texto,
            ),
        ],
      ),
      bottomNavigationBar: proximo == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: FilledButton(
                  onPressed: () => _evoluir(context, ref, p, aprendida, proximo, acumula),
                  child: Text(
                    acumula
                        ? 'Comprar mais +1 (${RegrasSymbaroum.custoParaAcumularDadiva} XP)'
                        : 'Evoluir para ${proximo.rotulo} (${RegrasSymbaroum.custoParaEvoluir(proximo)} XP)',
                  ),
                ),
              ),
            ),
    );
  }

  Future<void> _evoluir(
    BuildContext context,
    WidgetRef ref,
    Personagem p,
    HabilidadeAprendida h,
    NivelHabilidade proximo,
    bool acumula,
  ) async {
    final custo = acumula
        ? RegrasSymbaroum.custoParaAcumularDadiva
        : RegrasSymbaroum.custoParaEvoluir(proximo);
    if (!await confirmar(
      context,
      acumula ? 'Comprar mais ${h.habilidade.nome}?' : 'Evoluir ${h.habilidade.nome}?',
      'Custa $custo de Experiência. Disponível: ${p.experiencia.disponivel}.',
      acao: acumula ? 'Comprar' : 'Evoluir',
    )) {
      return;
    }
    if (context.mounted) {
      await mostrarResultado(
        context,
        ref.read(fichaAcoesProvider(p.id)).evoluir(chave),
        sucesso: acumula
            ? '${h.habilidade.nome} agora dá +${proximo.index + 1}.'
            : '${h.habilidade.nome} agora é ${proximo.rotulo}.',
      );
    }
  }
}
