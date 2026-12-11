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
        TipoHabilidade.beneficio => 5,
        TipoHabilidade.fardo => -5,
        _ => 10,
      };

  /// Cada compra extra de um benefício acumulável custa o mesmo que a
  /// primeira (GAJ p. 50).
  static const custoParaAcumularBeneficio = 5;

  /// O GAJ recomenda no máximo dois ou três benefícios e um ou dois fardos.
  static const beneficiosRecomendados = 3;
  static const fardosRecomendados = 2;

  /// O que cada raça recebe de graça quando o GAJ é usado: alguns traços
  /// do Livro Básico viram benefícios ou fardos (GAJ p. 7, 50 e capítulo 1).
  static ConcessaoRacial concessoesDaRaca(Raca raca) => switch (raca) {
        Raca.ambriano => const ConcessaoRacial(),
        Raca.barbaro => const ConcessaoRacial(),
        Raca.humanoSequestrado => const ConcessaoRacial(),
        Raca.anao => const ConcessaoRacial(),
        Raca.elfo || Raca.goblin || Raca.ogro || Raca.troll => const ConcessaoRacial(),
        Raca.cambiante || Raca.mortoVivo => const ConcessaoRacial(),
      };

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

  /// Sobrecarga (GAJ): cada item acima do Vigoroso dá −1 na Defesa.
  static int penalidadeDeSobrecarga({required int itens, required int vigoroso}) =>
      itens > vigoroso ? itens - vigoroso : 0;

  static int _metadeParaCima(int valor) => (valor + 1) ~/ 2;
}

/// Benefícios e fardos que vêm com a raça: [fixas] sempre, e um entre
/// [escolhaEntre] (escolhe uma).
class ConcessaoRacial {
  final List<String> fixas;
  final List<String> escolhaEntre;

  const ConcessaoRacial({this.fixas = const [], this.escolhaEntre = const []});

  bool get vazia => fixas.isEmpty && escolhaEntre.isEmpty;
}
