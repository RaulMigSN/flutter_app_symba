import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/movimento.dart';
import '../../../../core/preferencias.dart';
import '../../../compendio/presentation/catalogo_page.dart';
import '../../domain/entities/personagem.dart';
import '../../domain/entities/saude_e_anotacoes.dart';
import '../controllers/ficha_controller.dart';
import '../widgets/componentes.dart';
import '../widgets/dialogos.dart';
import 'criar_personagem_page.dart';
import 'ficha_page.dart';

/// Tela inicial: escolher um personagem para abrir a ficha, ou criar um
/// novo pelo passo a passo.
class PersonagensPage extends ConsumerWidget {
  const PersonagensPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lista = ref.watch(personagensProvider);

    void abrir(Personagem p) =>
        Navigator.push(context, MaterialPageRoute(builder: (_) => FichaPage(personagemId: p.id)));

    // Segurar o cartão: as opções do personagem, sem precisar abrir a ficha.
    Future<void> opcoes(Personagem p) async {
      final escolha = await escolherOpcao<String>(context, p.nome, [
        (valor: 'abrir', titulo: 'Abrir a ficha', detalhe: null, icone: Icons.menu_book_outlined),
        (valor: 'excluir', titulo: 'Excluir personagem', detalhe: 'Some da lista', icone: Icons.delete_outline),
      ]);
      if (!context.mounted) return;
      switch (escolha) {
        case 'abrir':
          abrir(p);
        case 'excluir':
          if (await confirmar(context, 'Excluir ${p.nome}?',
                  'O personagem some da lista. Esta ação não pode ser desfeita pelo app.',
                  acao: 'Excluir') &&
              context.mounted) {
            await ref.read(fichaAcoesProvider(p.id)).excluir();
            if (context.mounted) avisar(context, '${p.nome} foi excluído.');
          }
      }
    }

    Widget cartao(Personagem p) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _CartaoDePersonagem(personagem: p, onAbrir: () => abrir(p), onOpcoes: () => opcoes(p)),
        );

    Future<void> criar() async {
      final id = await Navigator.push<String>(
          context, MaterialPageRoute(builder: (_) => const CriarPersonagemPage()));
      if (id != null && context.mounted) {
        await Navigator.push(context, MaterialPageRoute(builder: (_) => FichaPage(personagemId: id)));
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Seus personagens'),
        actions: [
          IconButton(
            tooltip: 'Catálogo',
            icon: const Icon(Icons.menu_book_outlined),
            onPressed: () async {
              await Navigator.push(context, MaterialPageRoute(builder: (_) => const CatalogoPage()));
              // As fichas resolvem as habilidades pelo catálogo: leem de novo.
              ref.invalidate(personagensProvider);
              ref.invalidate(fichaProvider);
            },
          ),
          IconButton(
            tooltip: 'Tema: ${ref.watch(modoDoTemaProvider).rotulo}',
            icon: Icon(ref.watch(modoDoTemaProvider).icone),
            onPressed: () async {
              final modo = await escolherOpcao<ThemeMode>(context, 'Tema', [
                for (final m in ThemeMode.values) (valor: m, titulo: m.rotulo, detalhe: null, icone: m.icone),
              ]);
              if (modo != null) await ref.read(modoDoTemaProvider.notifier).definir(modo);
            },
          ),
        ],
      ),
      body: TrocaSuave(
        child: lista.when(
          loading: () => const Center(key: ValueKey('carregando'), child: CircularProgressIndicator()),
          error: (e, _) => Center(key: const ValueKey('erro'), child: Text('Erro ao carregar: $e')),
          data: (personagens) => personagens.isEmpty
              ? _BoasVindas(key: const ValueKey('vazio'), onCriar: criar)
              : ListView(
                  key: const ValueKey('lista'),
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                  children: [
                    _CartaoCriar(onCriar: criar),
                    const SizedBox(height: 20),
                    Text('Escolha um para abrir a ficha', style: Theme.of(context).textTheme.titleSmall),
                    Text('Segure um personagem para mais opções.', style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 8),
                    for (final p in personagens.where((p) => !p.morto)) cartao(p),
                    // Os mortos não somem: ficam guardados, recolhidos no fim.
                    if (personagens.any((p) => p.morto))
                      Theme(
                        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                        child: ExpansionTile(
                          tilePadding: EdgeInsets.zero,
                          childrenPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.heart_broken_outlined),
                          title: Text('Caídos (${personagens.where((p) => p.morto).length})'),
                          subtitle: const Text('Personagens mortos, guardados para lembrar'),
                          children: [for (final p in personagens.where((p) => p.morto)) cartao(p)],
                        ),
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}

/// Primeira vez no app: explica o que ele faz e leva ao passo a passo.
class _BoasVindas extends StatelessWidget {
  final VoidCallback onCriar;
  const _BoasVindas({required this.onCriar, super.key});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.forest_outlined, size: 64, color: tema.colorScheme.primary),
            const SizedBox(height: 16),
            Text('Nenhum personagem ainda', style: tema.textTheme.headlineSmall, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            const Text(
              'Aqui ficam as fichas dos seus personagens de Symbaroum: vida, '
              'habilidades, equipamento e anotações. O passo a passo explica cada '
              'regra da criação.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onCriar,
              icon: const Icon(Icons.add),
              label: const Text('Criar meu primeiro personagem'),
            ),
          ],
        ),
      ),
    );
  }
}

class _CartaoCriar extends StatelessWidget {
  final VoidCallback onCriar;
  const _CartaoCriar({required this.onCriar});

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onCriar,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: CircleAvatar(
          backgroundColor: cores.primary,
          foregroundColor: cores.onPrimary,
          child: const Icon(Icons.add),
        ),
        title: const Text('Novo personagem', style: TextStyle(fontWeight: FontWeight.w600)),
        subtitle: const Text('Passo a passo, com as regras explicadas'),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}

/// Retrato, nome, raça e ocupação, e como o personagem está agora.
class _CartaoDePersonagem extends StatelessWidget {
  final Personagem personagem;
  final VoidCallback onAbrir;
  final VoidCallback onOpcoes;
  const _CartaoDePersonagem({required this.personagem, required this.onAbrir, required this.onOpcoes});

  @override
  Widget build(BuildContext context) {
    final p = personagem;
    final tema = Theme.of(context);
    final cores = tema.colorScheme;
    final imagem = p.perfil.imagem;
    final (corEstado, iconeEstado) = switch (p.estado) {
      EstadoDeSaude.consciente => (cores.primary, Icons.favorite),
      EstadoDeSaude.desmaiado => (Colors.orange.shade800, Icons.bedtime),
      EstadoDeSaude.morto => (cores.error, Icons.heart_broken),
    };

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onAbrir,
        onLongPress: onOpcoes,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundImage: imagem == null ? null : MemoryImage(imagem),
                child: imagem == null
                    ? Text(p.nome.characters.first.toUpperCase(), style: const TextStyle(fontSize: 22))
                    : null,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.nome, style: tema.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                    Text(
                      [
                        p.raca.rotulo,
                        if (p.arquetipo != null) p.arquetipo!.rotulo,
                        if (p.ocupacao.isNotEmpty) p.ocupacao,
                      ].join(' · '),
                      style: tema.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${p.experiencia.disponivel} XP para gastar · ${p.dinheiro.formatar()}',
                      style: tema.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Semantics(
                label: '${p.estado.rotulo}, Vitalidade ${p.vitalidadeAtual} de ${p.vitalidadeMaxima}',
                excludeSemantics: true,
                child: Column(
                  children: [
                    Icon(iconeEstado, color: corEstado),
                    Text(
                      '${p.vitalidadeAtual}/${p.vitalidadeMaxima}',
                      style: TextStyle(fontWeight: FontWeight.bold, color: corEstado),
                    ),
                    if (p.estado != EstadoDeSaude.consciente)
                      Text(p.estado.rotulo, style: tema.textTheme.labelSmall?.copyWith(color: corEstado)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
