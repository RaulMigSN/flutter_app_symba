import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/movimento.dart';
import '../../../../core/resultado.dart';
import '../../../compendio/domain/entities/enums.dart';
import '../../../compendio/presentation/compendio_providers.dart';
import '../../../compendio/presentation/criar_raca_page.dart';
import '../../domain/entities/atributos.dart';
import '../../domain/entities/raca_e_arquetipo.dart';
import '../../domain/rules/regras_symbaroum.dart';
import '../controllers/ficha_controller.dart';
import '../widgets/componentes.dart';

/// Criação de personagem em passos, com a explicação de cada regra do
/// Livro Básico (e do Guia Avançado, para as raças novas) no próprio passo.
class CriarPersonagemPage extends ConsumerStatefulWidget {
  const CriarPersonagemPage({super.key});

  @override
  ConsumerState<CriarPersonagemPage> createState() => _CriarPersonagemPageState();
}

/// Um passo do tutorial: título curto para o topo e o texto que explica a regra.
typedef _Passo = ({String titulo, String explicacao});

const _passos = <_Passo>[
  (
    titulo: 'Conceito',
    explicacao: 'Comece pela ideia: quem era essa pessoa antes de partir em aventura? '
        'A ocupação é o que ela faz da vida, em texto livre (ex.: Caçadora de bruxas). '
        'Algumas habilidades do Guia Avançado são só para certas ocupações, e o app '
        'confere pelo que você escrever aqui.',
  ),
  (
    titulo: 'Raça',
    explicacao: 'A raça dá traços de graça e, em alguns casos, um fardo (que rende +5 de '
        'Experiência). Alguns traços da raça são opcionais e custam 10 de Experiência, '
        'tirados dos 50 iniciais.',
  ),
  (
    titulo: 'Arquétipo',
    explicacao: 'O arquétipo é o papel do personagem no grupo e libera as habilidades '
        'arquetípicas. Não é obrigatório: dá para deixar em branco e escolher depois, '
        'na edição dos dados.',
  ),
  (
    titulo: 'Atributos',
    explicacao: 'Distribua 80 pontos entre os oito atributos. Cada um fica entre 5 e 15, '
        'e só um pode chegar a 15. Todos começam em 10, que já soma 80: tire de um '
        'para pôr em outro.',
  ),
  (
    titulo: 'Revisão',
    explicacao: 'Confira tudo antes de criar. Depois, a ficha abre direto e você continua '
        'por lá: habilidades, equipamento e retrato.',
  ),
];

const _sobreOArquetipo = <Arquetipo, String>{
  Arquetipo.guerreiro: 'Luta na linha de frente e protege o grupo.',
  Arquetipo.mistico: 'Poderes e rituais, ao preço da corrupção.',
  Arquetipo.ladino: 'Astúcia, furtividade e golpes precisos.',
  Arquetipo.cacador: 'Rastreia e caça monstros, muitas vezes à distância. Guia Avançado.',
};

/// Para que serve cada atributo, em poucas palavras.
const _paraQueServe = <String, String>{
  'Astuto': 'conhecimento e raciocínio',
  'Discreto': 'furtividade e trapaça',
  'Persuasivo': 'convencer e liderar',
  'Preciso': 'acertar ataques',
  'Rápido': 'Defesa e iniciativa',
  'Resoluto': 'força de vontade; Limiar de Corrupção',
  'Vigilante': 'perceber e reagir',
  'Vigoroso': 'força; Vitalidade e Limiar de Dor',
};

class _CriarPersonagemPageState extends ConsumerState<CriarPersonagemPage> {
  final _nome = TextEditingController();
  final _ocupacao = TextEditingController();
  final _paginas = PageController();
  int _passo = 0;
  /// As raças vêm do catálogo; sem nenhuma escolhida, não avança.
  Raca? _raca;
  Arquetipo? _arquetipo;
  bool _salvando = false;

  /// A dádiva escolhida, quando a raça dá uma à escolha.
  String? _escolhaRacial;

  /// Traços da raça que o jogador decidiu comprar (10 XP cada).
  final _opcionaisRaciais = <String>{};

  // Todos em 10 já somam 80.
  final _valores = <String, int>{
    'Astuto': 10,
    'Discreto': 10,
    'Persuasivo': 10,
    'Preciso': 10,
    'Rápido': 10,
    'Resoluto': 10,
    'Vigilante': 10,
    'Vigoroso': 10,
  };

  Atributos get _atributos {
    final v = _valores.values.toList();
    return Atributos(
      astuto: v[0],
      discreto: v[1],
      persuasivo: v[2],
      preciso: v[3],
      rapido: v[4],
      resoluto: v[5],
      vigilante: v[6],
      vigoroso: v[7],
    );
  }

  List<String> get _concessoesEscolhidas {
    final c = _raca;
    if (c == null) return const [];
    return [...c.fixas, if (c.escolhaEntre.isNotEmpty) _escolhaRacial ?? c.escolhaEntre.first];
  }

  /// O que impede de avançar no passo atual (nulo se pode avançar).
  String? get _pendencia => switch (_passo) {
        0 when _nome.text.trim().isEmpty => 'Dê um nome ao personagem para continuar.',
        1 when _raca == null => 'Escolha uma raça para continuar.',
        3 when _atributos.validarCriacao().isNotEmpty => _atributos.validarCriacao().first,
        _ => null,
      };

  @override
  void dispose() {
    _nome.dispose();
    _ocupacao.dispose();
    _paginas.dispose();
    super.dispose();
  }

  void _irPara(int passo) {
    FocusScope.of(context).unfocus();
    setState(() => _passo = passo);
    _paginas.animateToPage(passo, duration: Movimento.medio, curve: Movimento.curva);
  }

  Future<void> _criar() async {
    setState(() => _salvando = true);
    final catalogo = {for (final h in await ref.read(habilidadesDoCatalogoProvider.future)) h.id: h};
    final r = await ref.read(novoPersonagemProvider)(
      nome: _nome.text,
      raca: _raca!,
      atributos: _atributos,
      ocupacao: _ocupacao.text.trim(),
      arquetipo: _arquetipo,
      concessoesRaciais: [for (final id in _concessoesEscolhidas) ?catalogo[id]],
      opcionaisRaciais: [for (final id in _opcionaisRaciais) ?catalogo[id]],
    );
    if (!mounted) return;
    setState(() => _salvando = false);
    switch (r) {
      case Sucesso(:final valor):
        Navigator.pop(context, valor.id);
      case Falha(:final mensagem):
        avisar(context, mensagem);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ultimo = _passo == _passos.length - 1;
    final pendencia = _pendencia;
    final tema = Theme.of(context);

    return PopScope(
      // Voltar do sistema recua um passo antes de sair da criação.
      canPop: _passo == 0,
      onPopInvokedWithResult: (saiu, _) {
        if (!saiu) _irPara(_passo - 1);
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Novo personagem'),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(4),
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: (_passo + 1) / _passos.length),
              duration: Movimento.medio,
              curve: Movimento.curva,
              builder: (_, v, _) => LinearProgressIndicator(value: v, minHeight: 4),
            ),
          ),
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Text(
                'Passo ${_passo + 1} de ${_passos.length} · ${_passos[_passo].titulo}',
                style: tema.textTheme.labelLarge?.copyWith(color: tema.colorScheme.secondary),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _paginas,
                // Só avança pelos botões, para não pular um passo inválido.
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _pagina(0, _conceito()),
                  _pagina(1, _escolhaDaRaca()),
                  _pagina(2, _escolhaDoArquetipo()),
                  _pagina(3, _distribuicao()),
                  _pagina(4, _revisao()),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TrocaSuave(
                  child: pendencia == null
                      ? const SizedBox.shrink()
                      : Padding(
                          key: ValueKey(pendencia),
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(pendencia, style: TextStyle(color: tema.colorScheme.error)),
                        ),
                ),
                Row(
                  children: [
                    if (_passo > 0)
                      Expanded(
                        child: OutlinedButton(onPressed: () => _irPara(_passo - 1), child: const Text('Voltar')),
                      ),
                    if (_passo > 0) const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: FilledButton(
                        onPressed: pendencia != null || _salvando
                            ? null
                            : ultimo
                            ? _criar
                            : () => _irPara(_passo + 1),
                        child: Text(ultimo ? 'Criar personagem' : 'Próximo: ${_passos[_passo + 1].titulo}'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Página de um passo: a explicação da regra no topo e os campos abaixo.
  Widget _pagina(int passo, List<Widget> campos) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          CaixaChanfrada(
            cor: Theme.of(context).colorScheme.secondaryContainer.withValues(alpha: .35),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.menu_book_outlined, size: 20, color: Theme.of(context).colorScheme.secondary),
                const SizedBox(width: 10),
                Expanded(child: Text(_passos[passo].explicacao)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ...campos,
        ],
      );

  List<Widget> _conceito() => [
        TextField(
          controller: _nome,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(labelText: 'Nome'),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _ocupacao,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Ocupação (opcional)',
            hintText: 'Ex.: Caçador de bruxas',
          ),
        ),
      ];

  void _escolherRaca(Raca? r) => setState(() {
        _raca = r;
        _escolhaRacial = null;
        _opcionaisRaciais.clear();
      });

  Future<void> _cadastrarRaca() async {
    final nova = await Navigator.push<Raca>(context, MaterialPageRoute(builder: (_) => const CriarRacaPage()));
    if (nova != null) _escolherRaca(nova);
  }

  List<Widget> _escolhaDaRaca() {
    final racas = ref.watch(racasDoCatalogoProvider).valueOrNull;
    final raca = _raca;
    return [
      if (racas == null)
        const Center(child: CircularProgressIndicator())
      else if (racas.isEmpty)
        const Text(
          'O catálogo não tem raças. O app não traz as raças dos livros: importe um arquivo '
          'de catálogo com elas (na tela Catálogo) ou cadastre a raça aqui.',
        )
      else
        RadioGroup<Raca>(
          groupValue: raca,
          onChanged: _escolherRaca,
          child: Column(
            children: [
              ...comDivisores([
                for (final r in racas)
                  RadioListTile<Raca>(
                    value: r,
                    contentPadding: EdgeInsets.zero,
                    title: Text(r.caseira ? '${r.nome} (caseira)' : r.nome),
                    subtitle: switch ([if (r.descricao.isNotEmpty) r.descricao, ?r.referencia].join(' · ')) {
                      '' => null,
                      final t => Text(t),
                    },
                  ),
              ]),
            ],
          ),
        ),
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          icon: const Icon(Icons.add),
          label: const Text('Cadastrar raça'),
          onPressed: _cadastrarRaca,
        ),
      ),
      if (raca != null) ...[
        if (raca.caseira)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(avisoDeConteudoCaseiro, style: Theme.of(context).textTheme.bodySmall),
          ),
        _ConcessoesDaRaca(
          raca: raca,
          escolha: _escolhaRacial,
          onEscolher: (id) => setState(() => _escolhaRacial = id),
          opcionais: _opcionaisRaciais,
          onAlternarOpcional: (id) => setState(
            () => _opcionaisRaciais.contains(id) ? _opcionaisRaciais.remove(id) : _opcionaisRaciais.add(id),
          ),
        ),
      ],
    ];
  }

  List<Widget> _escolhaDoArquetipo() => [
        RadioGroup<Arquetipo?>(
          groupValue: _arquetipo,
          onChanged: (a) => setState(() => _arquetipo = a),
          child: Column(
            children: comDivisores([
              const RadioListTile<Arquetipo?>(
                value: null,
                contentPadding: EdgeInsets.zero,
                title: Text('Nenhum por enquanto'),
                subtitle: Text('Escolha depois, na edição dos dados.'),
              ),
              for (final a in Arquetipo.values)
                RadioListTile<Arquetipo?>(
                  value: a,
                  contentPadding: EdgeInsets.zero,
                  title: Text(a.rotulo),
                  subtitle: Text(_sobreOArquetipo[a]!),
                ),
            ]),
          ),
        ),
      ];

  List<Widget> _distribuicao() {
    final cores = Theme.of(context).colorScheme;
    final soma = _valores.values.fold(0, (a, b) => a + b);
    final a = _atributos;
    return [
      Row(
        children: [
          Expanded(child: Text('Pontos usados', style: Theme.of(context).textTheme.titleMedium)),
          ValorAnimado(
            '$soma / ${Atributos.somaNaCriacao}',
            estilo: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: soma == Atributos.somaNaCriacao ? cores.primary : cores.error,
            ),
          ),
        ],
      ),
      const SizedBox(height: 4),
      ...comDivisores([
        for (final nome in _valores.keys)
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(nome, style: const TextStyle(fontSize: 16)),
                    Text(_paraQueServe[nome]!, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Diminuir $nome',
                icon: const Icon(Icons.remove_circle_outline),
                onPressed: _valores[nome]! > Atributos.minimoNaCriacao
                    ? () => setState(() => _valores[nome] = _valores[nome]! - 1)
                    : null,
              ),
              SizedBox(
                width: 32,
                child: ValorAnimado(
                  '${_valores[nome]}',
                  alinhamento: TextAlign.center,
                  estilo: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              IconButton(
                tooltip: 'Aumentar $nome',
                icon: const Icon(Icons.add_circle_outline),
                onPressed: _valores[nome]! < Atributos.maximoNaCriacao
                    ? () => setState(() => _valores[nome] = _valores[nome]! + 1)
                    : null,
              ),
            ],
          ),
      ]),
      const SizedBox(height: 12),
      CaixaChanfrada(
        child: Wrap(
          spacing: 16,
          runSpacing: 4,
          children: [
            Text('Vitalidade ${RegrasSymbaroum.vitalidadeMaxima(a.vigoroso)}'),
            Text('Limiar de Dor ${RegrasSymbaroum.limiarDeDor(a.vigoroso)}'),
            Text('Limiar de Corrupção ${RegrasSymbaroum.limiarDeCorrupcao(a.resoluto)}'),
            Text('Defesa ${a.rapido}'),
          ],
        ),
      ),
    ];
  }

  List<Widget> _revisao() {
    final catalogo = {
      for (final h in ref.watch(habilidadesDoCatalogoProvider).valueOrNull ?? const []) h.id: h,
    };
    final daRaca = [
      for (final id in [..._concessoesEscolhidas, ..._opcionaisRaciais]) catalogo[id]?.nome ?? id,
    ];
    final custoOpcionais = _opcionaisRaciais.length * RegrasSymbaroum.custoParaAprender(TipoHabilidade.traco);
    final fardos = _concessoesEscolhidas.where((id) => catalogo[id]?.tipo == TipoHabilidade.fardo).length;
    final xp = RegrasDaCampanha.xpInicial -
        custoOpcionais -
        fardos * RegrasSymbaroum.custoParaAprender(TipoHabilidade.fardo);
    final a = _atributos;
    return [
      CampoRotulado('Nome', _nome.text.trim()),
      CampoRotulado('Ocupação', _ocupacao.text.trim(), ocultarVazio: true),
      CampoRotulado('Raça', _raca?.nome ?? ''),
      CampoRotulado('Arquétipo', _arquetipo?.rotulo ?? 'Nenhum por enquanto'),
      if (daRaca.isNotEmpty) CampoRotulado('Da raça', daRaca.join(', ')),
      CampoRotulado(
        'Atributos',
        [for (final n in _valores.keys) '$n ${_valores[n]}'].join(' · '),
      ),
      CampoRotulado(
        'Começa com',
        '$xp de Experiência, ${RegrasSymbaroum.dinheiroInicial(_concessoesEscolhidas).formatar()}, '
            'Vitalidade ${RegrasSymbaroum.vitalidadeMaxima(a.vigoroso)}',
      ),
      const SizedBox(height: 16),
      Text('Depois de criar', style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 4),
      const Text(
        '• Na aba Habilidades, gaste a Experiência: uma habilidade em Novato custa 10, '
        'subir para Adepto custa 20 e para Mestre, 30.\n'
        '• Dádivas custam 5 de Experiência; fardos dão +5.\n'
        '• Na aba Itens, compre o equipamento com o dinheiro inicial.\n'
        '• Toque no retrato da ficha para pôr uma imagem.',
      ),
    ];
  }
}

/// O que a raça dá de graça (traços, dádivas e fardos), a dádiva à escolha
/// e os traços que o jogador pode comprar.
class _ConcessoesDaRaca extends ConsumerWidget {
  final Raca raca;
  final String? escolha;
  final ValueChanged<String> onEscolher;
  final Set<String> opcionais;
  final ValueChanged<String> onAlternarOpcional;

  const _ConcessoesDaRaca({
    required this.raca,
    required this.escolha,
    required this.onEscolher,
    required this.opcionais,
    required this.onAlternarOpcional,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final concessao = raca;
    if (concessao.fixas.isEmpty && concessao.escolhaEntre.isEmpty && concessao.opcionais.isEmpty) {
      return const SizedBox(height: 12);
    }
    final catalogo = {
      for (final h in ref.watch(habilidadesDoCatalogoProvider).valueOrNull ?? const []) h.id: h,
    };
    String nome(String id) => catalogo[id]?.nome ?? id;
    String tipo(String id) => switch (catalogo[id]?.tipo) {
          TipoHabilidade.fardo => 'fardo, +5 XP',
          TipoHabilidade.dadiva => 'dádiva',
          null => 'fora do catálogo',
          _ => 'traço',
        };
    final rotulo = Theme.of(context).textTheme.labelSmall?.copyWith(
          letterSpacing: 1,
          fontWeight: FontWeight.w700,
          color: Theme.of(context).colorScheme.secondary,
        );
    final custoOpcionais = opcionais.length * RegrasSymbaroum.custoParaAprender(TipoHabilidade.traco);
    final selecionada = escolha ?? concessao.escolhaEntre.firstOrNull;

    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 12),
      child: CaixaChanfrada(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (concessao.fixas.isNotEmpty || concessao.escolhaEntre.isNotEmpty) ...[
              Text('A RAÇA DÁ DE GRAÇA', style: rotulo),
              const SizedBox(height: 6),
            ],
            for (final id in concessao.fixas) Text('• ${nome(id)} (${tipo(id)})'),
            if (concessao.escolhaEntre.isNotEmpty) ...[
              const Text('Escolha uma dádiva:'),
              Wrap(
                spacing: 8,
                children: [
                  for (final id in concessao.escolhaEntre)
                    ChoiceChip(
                      label: Text(nome(id)),
                      selected: selecionada == id,
                      onSelected: (_) => onEscolher(id),
                    ),
                ],
              ),
            ],
            if (concessao.opcionais.isNotEmpty) ...[
              if (concessao.fixas.isNotEmpty || concessao.escolhaEntre.isNotEmpty) const SizedBox(height: 12),
              Text('PODE COMPRAR COMO HABILIDADE (10 XP)', style: rotulo),
              const SizedBox(height: 4),
              Wrap(
                spacing: 8,
                children: [
                  for (final id in concessao.opcionais)
                    FilterChip(
                      label: Text(nome(id)),
                      tooltip: catalogo[id]?.descricaoGeral,
                      selected: opcionais.contains(id),
                      onSelected: (_) => onAlternarOpcional(id),
                    ),
                ],
              ),
              Text(
                'Experiência inicial: ${RegrasDaCampanha.xpInicial - custoOpcionais} de '
                '${RegrasDaCampanha.xpInicial} sobram para as habilidades.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
