import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/providers.dart';
import '../../../core/id_do_nome.dart';
import '../../personagem/presentation/widgets/componentes.dart';
import '../domain/entities/enums.dart';
import '../domain/entities/habilidade.dart';
import '../domain/entities/raca.dart';
import 'compendio_providers.dart';
import 'escolher_do_catalogo_page.dart';

/// Aviso do conteúdo caseiro: o app aplica o que foi cadastrado, mas só
/// garante as regras do conteúdo oficial.
const avisoDeConteudoCaseiro = 'Conteúdo caseiro: o app aplica o que foi cadastrado, mas só garante '
    'que as regras funcionem com o conteúdo oficial.';

/// Cadastra uma raça criada pela mesa. Ela fica marcada como caseira.
class CriarRacaPage extends ConsumerStatefulWidget {
  const CriarRacaPage({super.key});

  @override
  ConsumerState<CriarRacaPage> createState() => _CriarRacaPageState();
}

/// Uma das listas da raça: o que pode entrar nela e o que já entrou.
class _Lista {
  final String titulo;
  final String ajuda;
  final Set<TipoHabilidade> tipos;
  final ids = <String>[];

  _Lista(this.titulo, this.ajuda, this.tipos);
}

class _CriarRacaPageState extends ConsumerState<CriarRacaPage> {
  final _nome = TextEditingController();
  final _descricao = TextEditingController();
  String? _erro;

  final _fixas = _Lista(
    'Dá de graça',
    'Traços, dádivas e fardos que todo personagem da raça recebe. Fardos dão +5 de Experiência.',
    {TipoHabilidade.traco, TipoHabilidade.tracoMonstruoso, TipoHabilidade.dadiva, TipoHabilidade.fardo},
  );
  final _escolha = _Lista(
    'Uma à escolha',
    'Dádivas entre as quais o jogador escolhe uma, de graça.',
    {TipoHabilidade.dadiva},
  );
  final _opcionais = _Lista(
    'Pode comprar (10 XP cada)',
    'Traços ou habilidades ligados à raça. Cada um custa o mesmo que uma habilidade: '
        '10 de Experiência, tirados da Experiência inicial.',
    {TipoHabilidade.traco, TipoHabilidade.tracoMonstruoso, TipoHabilidade.habilidade},
  );

  @override
  void dispose() {
    _nome.dispose();
    _descricao.dispose();
    super.dispose();
  }

  Future<void> _adicionar(_Lista lista) async {
    final catalogo = await ref.read(habilidadesDoCatalogoProvider.future);
    if (!mounted) return;
    final usados = {..._fixas.ids, ..._escolha.ids, ..._opcionais.ids};
    final h = await Navigator.push<Habilidade>(
      context,
      MaterialPageRoute(
        builder: (_) => EscolherDoCatalogoPage<Habilidade>(
          titulo: lista.titulo,
          opcoes: [for (final h in catalogo) if (lista.tipos.contains(h.tipo)) h],
          nome: (h) => h.nome,
          grupo: (h) => h.tipo.rotulo,
          detalhe: (h) => h.referencia,
          indisponivel: (h) => usados.contains(h.id) ? 'Já está na raça' : null,
        ),
      ),
    );
    if (h != null) setState(() => lista.ids.add(h.id));
  }

  Future<void> _salvar() async {
    final nome = _nome.text.trim();
    if (nome.isEmpty) return setState(() => _erro = 'Dê um nome à raça.');
    if (_escolha.ids.length == 1) {
      return setState(() => _erro = 'Na escolha, ponha ao menos duas dádivas (ou nenhuma).');
    }
    final existentes = await ref.read(racasDoCatalogoProvider.future);
    if (existentes.any((r) => idDoNome(r.nome) == idDoNome(nome))) {
      return setState(() => _erro = 'Já existe uma raça chamada $nome no catálogo.');
    }
    final raca = Raca(
      id: 'caseira_${idDoNome(nome)}',
      nome: nome,
      descricao: _descricao.text.trim(),
      fixas: List.of(_fixas.ids),
      escolhaEntre: List.of(_escolha.ids),
      opcionais: List.of(_opcionais.ids),
      caseira: true,
    );
    await ref.read(compendioRepositoryProvider).salvarRaca(raca);
    ref.invalidate(racasDoCatalogoProvider);
    ref.invalidate(resumoDoCatalogoProvider);
    if (mounted) Navigator.pop(context, raca);
  }

  @override
  Widget build(BuildContext context) {
    final catalogo = {
      for (final h in ref.watch(habilidadesDoCatalogoProvider).valueOrNull ?? const <Habilidade>[]) h.id: h,
    };
    final tema = Theme.of(context);
    const espaco = SizedBox(height: 12);

    Widget secao(_Lista lista) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TituloSecao(
              lista.titulo,
              acao: IconButton(
                tooltip: 'Adicionar',
                icon: const Icon(Icons.add),
                onPressed: () => _adicionar(lista),
              ),
            ),
            Text(lista.ajuda, style: tema.textTheme.bodySmall),
            const SizedBox(height: 4),
            if (lista.ids.isEmpty)
              Text('Nada por enquanto.', style: tema.textTheme.bodySmall)
            else
              Wrap(
                spacing: 8,
                children: [
                  for (final id in lista.ids)
                    InputChip(
                      label: Text(catalogo[id]?.nome ?? id),
                      onDeleted: () => setState(() => lista.ids.remove(id)),
                    ),
                ],
              ),
            espaco,
          ],
        );

    return Scaffold(
      appBar: AppBar(title: const Text('Nova raça')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          CaixaChanfrada(
            child: Row(
              children: [
                Icon(Icons.info_outline, color: tema.colorScheme.secondary),
                const SizedBox(width: 12),
                const Expanded(child: Text(avisoDeConteudoCaseiro)),
              ],
            ),
          ),
          espaco,
          TextField(
            controller: _nome,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Nome'),
          ),
          espaco,
          TextField(
            controller: _descricao,
            minLines: 2,
            maxLines: null,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Descrição', helperText: 'Aparece na criação de personagem.'),
          ),
          espaco,
          secao(_fixas),
          secao(_escolha),
          secao(_opcionais),
          if (catalogo.isEmpty)
            Text(
              'O catálogo não tem habilidades ainda. Cadastre ou importe os traços e habilidades '
              'antes de ligá-los à raça.',
              style: tema.textTheme.bodySmall,
            ),
          if (_erro != null) Text(_erro!, style: TextStyle(color: tema.colorScheme.error)),
          const SizedBox(height: 16),
          FilledButton(onPressed: _salvar, child: const Text('Salvar no catálogo')),
        ],
      ),
    );
  }
}
