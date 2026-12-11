import '../../../../core/dinheiro.dart';
import '../../../compendio/domain/entities/habilidade.dart';
import '../entities/raca_e_arquetipo.dart';
import '../../../compendio/domain/entities/enums.dart';

/// Fórmulas e custos do Livro Básico (LB) e do Guia Avançado (GAJ).
///
/// Funções puras: a mesma lista serve de especificação para a validação
/// que o Django fará no servidor.
abstract final class RegrasSymbaroum {
  /// Vitalidade = Vigoroso, nunca abaixo de 10 (LB).
  static int vitalidadeMaxima(int vigoroso) => vigoroso < 10 ? 10 : vigoroso;

  /// Limiar de Dor = Vigoroso / 2, arredondado para cima. Usa o Vigoroso
  /// real, mesmo abaixo de 10 (LB).
  static int limiarDeDor(int vigoroso) => _metadeParaCima(vigoroso);

  /// Limiar de Corrupção = Resoluto / 2, arredondado para cima (LB).
  static int limiarDeCorrupcao(int resoluto) => _metadeParaCima(resoluto);

  /// Marcado pela mácula: recebe um Estigma (LB).
  static bool marcado({required int corrupcaoPermanente, required int resoluto}) =>
      corrupcaoPermanente >= limiarDeCorrupcao(resoluto);

  /// Vira abominação quando a corrupção total excede o Resoluto (LB).
  static bool abominacao({required int corrupcaoTotal, required int resoluto}) =>
      corrupcaoTotal > resoluto;

  /// XP para aprender algo novo. Fardos *dão* Experiência (valor negativo).
  static int custoParaAprender(TipoHabilidade tipo) => switch (tipo) {
        TipoHabilidade.dadiva => 5,
        TipoHabilidade.fardo => -5,
        _ => 10,
      };

  /// Cada compra extra de uma dádiva acumulável custa o mesmo que a
  /// primeira (GAJ p. 50).
  static const custoParaAcumularDadiva = 5;

  /// O GAJ recomenda no máximo duas ou três dádivas e um ou dois fardos.
  static const dadivasRecomendadas = 3;
  static const fardosRecomendados = 2;

  /// O que cada raça recebe e o que pode comprar na criação.
  ///
  /// [ConcessaoRacial.fixas] vêm de graça: traços como Vida Longa e, com o
  /// GAJ, as dádivas e fardos que antes eram traços (GAJ p. 48 e 50).
  /// [ConcessaoRacial.opcionais] são traços que "custam uma habilidade" no
  /// Livro Básico: o jogador decide se compra com a Experiência inicial.
  static ConcessaoRacial concessoesDaRaca(Raca raca) => switch (raca) {
        Raca.ambriano => const ConcessaoRacial(),
        Raca.barbaro => const ConcessaoRacial(),
        Raca.cambiante => const ConcessaoRacial(),
        Raca.goblin => const ConcessaoRacial(),
        Raca.ogro => const ConcessaoRacial(),
        Raca.elfo => const ConcessaoRacial(),
        Raca.anao => const ConcessaoRacial(),
        Raca.humanoSequestrado => const ConcessaoRacial(),
        Raca.troll => const ConcessaoRacial(),
        Raca.mortoVivo => const ConcessaoRacial(),
      };

  /// Pares que não podem ficar juntos. O GAJ não traz uma lista; são os
  /// pares cujas regras se contradizem: movimento rápido e lento, Testes de
  /// Morte com o melhor e com o pior de dois dados, a classe mais alta e
  /// a discriminada.
  static const incompativeis = [
    ('pes_leves', 'lento'),
    ('duravel', 'enfermo'),
    ('privilegiado', 'paria'),
  ];

  /// Exigências: Sangue Negro sempre vem com o fardo Bestial (GAJ p. 55).
  static const exigencias = {'sangue_negro': 'bestial'};

  /// Traços monstruosos que Sangue Negro deixa comprar (GAJ p. 55).
  static const tracosDoSangueNegro = ['arma_natural', 'armadurado', 'asas', 'regeneracao', 'robusto'];

  /// Por que o personagem não pode adquirir [nova], ou `null` se pode.
  ///
  /// Traços de raça e traços monstruosos só vêm da própria raça, de
  /// Sangue Negro ou de Laço de Sangue (traço de outra raça).
  static String? impedimento(
    Habilidade nova, {
    required Raca raca,
    required Set<String> possui,
    Arquetipo? arquetipo,
    String ocupacao = '',
  }) {
    if (nova.restritoA case final restrito?) {
      final porArquetipo = Arquetipo.values.where((a) => a.rotulo == restrito).firstOrNull;
      if (porArquetipo != null) {
        if (arquetipo != porArquetipo) return 'Só para o arquétipo $restrito.';
      } else if (!restrito.split(' e ').any((o) => ocupacaoConfere(ocupacao, o))) {
        return 'Só para a ocupação $restrito.';
      }
    }
    for (final (a, b) in incompativeis) {
      final outro = nova.id == a ? b : nova.id == b ? a : null;
      if (outro != null && possui.contains(outro)) return 'Não combina com ${_nomeDe(outro)}.';
    }
    final exige = exigencias[nova.id];
    if (exige != null && !possui.contains(exige)) return 'Exige o fardo ${_nomeDe(exige)}.';
    if (nova.tipo == TipoHabilidade.traco || nova.tipo == TipoHabilidade.tracoMonstruoso) {
      final daRaca = concessoesDaRaca(raca);
      final permitido = daRaca.opcionais.contains(nova.id) ||
          (possui.contains('sangue_negro') && tracosDoSangueNegro.contains(nova.id)) ||
          (possui.contains('laco_de_sangue') && _tracosCompraveis.contains(nova.id));
      if (!permitido) return 'Só pela raça, Sangue Negro ou Laço de Sangue.';
    }
    return null;
  }

  /// A ocupação é texto livre: aceita variações de gênero e acento
  /// ("Templária" confere com "Templário", "Tecelão Verde" com "Tecelã Verde").
  static bool ocupacaoConfere(String ocupacao, String exigida) {
    final texto = _normalizar(ocupacao);
    final palavras = _normalizar(exigida).split(' ').where((p) => p.length > 2);
    return palavras.isNotEmpty && palavras.every((p) => texto.contains(p.substring(0, p.length - 1)));
  }

  static String _normalizar(String s) {
    const de = 'áàâãäéèêëíìîïóòôõöúùûüç';
    const para = 'aaaaaeeeeiiiiooooouuuuc';
    final b = StringBuffer();
    for (final c in s.toLowerCase().split('')) {
      final i = de.indexOf(c);
      b.write(i < 0 ? c : para[i]);
    }
    return b.toString();
  }

  static final _tracosCompraveis = {for (final r in Raca.values) ...concessoesDaRaca(r).opcionais};

  static String _nomeDe(String id) => const {
        'pes_leves': 'Pés Leves',
        'lento': 'Lento',
        'duravel': 'Durável',
        'enfermo': 'Enfermo',
        'privilegiado': 'Privilegiado',
        'paria': 'Pária',
        'bestial': 'Bestial',
      }[id] ??
      id;

  /// Dinheiro inicial: 5 táleres; Pária começa com 5 xelins e Privilegiado
  /// com 50 táleres (LB, traços Pária e Privilegiado).
  static Dinheiro dinheiroInicial(Iterable<String> concessoes) {
    if (concessoes.contains('privilegiado')) return const Dinheiro.de(taleres: 50);
    if (concessoes.contains('paria')) return const Dinheiro.de(xelins: 5);
    return Dinheiro.inicial;
  }

  /// Habilidades que a raça aprende sem corrupção.
  static bool aprendeSemCorrupcao(Raca raca, String habilidadeId) =>
      false;

  /// XP para subir ao [destino]: Adepto 20, Mestre 30 (LB).
  static int custoParaEvoluir(NivelHabilidade destino) => switch (destino) {
        NivelHabilidade.novato => 10,
        NivelHabilidade.adepto => 20,
        NivelHabilidade.mestre => 30,
      };

  /// XP total investido para ter a habilidade no [nivel]: 10, 30 ou 60.
  static int custoAcumulado(NivelHabilidade nivel) => NivelHabilidade.values
      .where((n) => nivel >= n)
      .fold(0, (s, n) => s + custoParaEvoluir(n));

  /// Corrupção permanente ao aprender um novo poder místico ou ritual
  /// que não pertence a uma tradição do personagem (LB).
  static const corrupcaoAoAprenderForaDaTradicao = 1;

  /// Vincular um artefato custa 1 de Experiência ou 1 de Corrupção
  /// permanente (LB).
  static const custoDeVinculo = 1;

  /// Duas mãos: duas armas de uma mão, arma e escudo, ou uma arma pesada.
  static const maosDisponiveis = 2;

  static int _metadeParaCima(int valor) => (valor + 1) ~/ 2;
}

/// O que vem com a raça (ids do catálogo): [fixas] sempre, uma entre
/// [escolhaEntre] (quando a raça dá uma à escolha) e, se o jogador quiser,
/// [opcionais] comprados por 10 de Experiência cada na criação.
class ConcessaoRacial {
  final List<String> fixas;
  final List<String> escolhaEntre;
  final List<String> opcionais;

  const ConcessaoRacial({this.fixas = const [], this.escolhaEntre = const [], this.opcionais = const []});

  bool get vazia => fixas.isEmpty && escolhaEntre.isEmpty && opcionais.isEmpty;
}
