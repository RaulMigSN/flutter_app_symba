/// Raças jogáveis do Livro Básico e do Guia Avançado do Jogador.
enum Raca {
  ambriano('Humano ambriano'),
  barbaro('Humano bárbaro'),
  cambiante('Cambiante'),
  goblin('Goblin'),
  ogro('Ogro'),
  elfo('Elfo'),
  anao('Anão'),
  humanoSequestrado('Humano sequestrado'),
  troll('Troll'),
  mortoVivo('Morto-vivo');

  final String rotulo;
  const Raca(this.rotulo);
}

/// Arquétipos. O Caçador vem do Guia Avançado do Jogador.
enum Arquetipo {
  guerreiro('Guerreiro'),
  mistico('Místico'),
  ladino('Ladino'),
  cacador('Caçador');

  final String rotulo;
  const Arquetipo(this.rotulo);
}

/// Regras opcionais que o grupo liga ou desliga.
///
/// Por enquanto ficam no personagem; quando existir Campanha (com o Django),
/// passam para ela.
class RegrasDaCampanha {
  /// Benefícios (5 XP) e Fardos (+5 XP), do Guia Avançado.
  final bool beneficiosEFardos;

  /// Itens acima do Vigoroso dão −1 na Defesa cada (Guia Avançado).
  final bool sobrecarga;

  /// Ações heroicas que custam 1 XP ou 1 de corrupção (Guia Avançado).
  final bool talentos;

  const RegrasDaCampanha({
    this.beneficiosEFardos = true,
    this.sobrecarga = false,
    this.talentos = false,
  });

  /// Experiência para criar o personagem. Equivale às duas formas do Livro
  /// Básico (duas Novato e uma Adepto, ou cinco Novato) e à regra de XP livre
  /// do Guia Avançado.
  static const xpInicial = 50;
}
