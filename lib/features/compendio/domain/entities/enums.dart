/// Tipo de ação de uma habilidade, poder ou artefato.
enum TipoAcao {
  ativa('Ativa'),
  livre('Livre'),
  passiva('Passiva'),
  reacao('Reação'),
  especial('Especial');

  final String rotulo;
  const TipoAcao(this.rotulo);
}

/// Níveis de uma habilidade, em ordem.
enum NivelHabilidade {
  novato('Novato'),
  adepto('Adepto'),
  mestre('Mestre');

  final String rotulo;
  const NivelHabilidade(this.rotulo);

  NivelHabilidade? get proximo =>
      index + 1 < values.length ? values[index + 1] : null;

  bool operator >=(NivelHabilidade outro) => index >= outro.index;
}

/// O que a entrada do catálogo representa. Define custo e regras de corrupção.
enum TipoHabilidade {
  habilidade('Habilidade', niveis: true),
  poderMistico('Poder místico', niveis: true),
  ritual('Ritual', niveis: false),
  traco('Traço', niveis: true),
  tracoMonstruoso('Traço monstruoso', niveis: true),
  beneficio('Benefício', niveis: false),
  fardo('Fardo', niveis: false),
  arquetipica('Habilidade arquetípica', niveis: true);

  final String rotulo;

  /// Se tem Novato, Adepto e Mestre. Rituais, benefícios e fardos têm um só.
  final bool niveis;

  const TipoHabilidade(this.rotulo, {required this.niveis});

  /// Aprender um novo poder ou ritual fora da própria tradição
  /// dá 1 de Corrupção permanente (Livro Básico).
  bool get corrompeAoAprender => this == poderMistico || this == ritual;
}

/// Tradições místicas do Livro Básico e do Guia Avançado do Jogador.
enum Tradicao {
  bruxaria('Bruxaria'),
  feiticaria('Feitiçaria'),
  magismo('Magismo'),
  teurgia('Teurgia'),
  cantoDoTroll('Canto do Troll'),
  magiaDoCajado('Magia do Cajado'),
  simbolismo('Simbolismo');

  final String rotulo;
  const Tradicao(this.rotulo);
}

/// Categoria de arma. Define quantas mãos ela ocupa.
enum CategoriaArma {
  desarmado('Desarmado', 0),
  curta('Curta', 1),
  umaMao('Uma mão', 1),
  longa('Longa', 2),
  pesada('Pesada', 2),
  arremesso('Arremesso', 1),
  projetil('À distância', 2),
  escudo('Escudo', 1);

  final String rotulo;
  final int maos;
  const CategoriaArma(this.rotulo, this.maos);
}

/// Peso da armadura, com a proteção e o valor Obstrutivo padrão do Livro Básico.
enum PesoArmadura {
  leve('Leve', protecaoFaces: 4, obstrutiva: 2),
  media('Média', protecaoFaces: 6, obstrutiva: 3),
  pesada('Pesada', protecaoFaces: 8, obstrutiva: 4);

  final String rotulo;
  final int protecaoFaces;
  final int obstrutiva;
  const PesoArmadura(this.rotulo,
      {required this.protecaoFaces, required this.obstrutiva});
}
