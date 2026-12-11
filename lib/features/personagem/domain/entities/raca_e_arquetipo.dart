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

/// Regras opcionais em uso.
///
/// Por enquanto só Dádivas e Fardos, sempre ligada. As outras regras
/// opcionais do GAJ (Sobrecarga, Talentos...) ficam fora do app. Quando
/// existir Campanha (com o Django), a configuração passa para ela.
class RegrasDaCampanha {
  /// Dádivas (5 XP) e Fardos (+5 XP), do Guia Avançado.
  final bool dadivasEFardos;

  const RegrasDaCampanha({
    this.dadivasEFardos = true,
  });

  /// Experiência para criar o personagem. Equivale às duas formas do Livro
  /// Básico (duas Novato e uma Adepto, ou cinco Novato) e à regra de XP livre
  /// do Guia Avançado.
  static const xpInicial = 50;
}
