/// Os oito atributos de um personagem.
class Atributos {
  final int astuto;
  final int discreto;
  final int persuasivo;
  final int preciso;
  final int rapido;
  final int resoluto;
  final int vigilante;
  final int vigoroso;

  const Atributos({
    required this.astuto,
    required this.discreto,
    required this.persuasivo,
    required this.preciso,
    required this.rapido,
    required this.resoluto,
    required this.vigilante,
    required this.vigoroso,
  });

  /// Distribuição típica do Livro Básico: 5, 7, 9, 10, 10, 11, 13 e 15.
  static const distribuicaoTipica = [5, 7, 9, 10, 10, 11, 13, 15];
  static const minimoNaCriacao = 5;
  static const maximoNaCriacao = 15;
  static const somaNaCriacao = 80;

  /// Chaves usadas para guardar a escolha do Atributo Excepcional.
  static const nomes = ['astuto', 'discreto', 'persuasivo', 'preciso', 'rapido', 'resoluto', 'vigilante', 'vigoroso'];
  static const rotulos = {
    'astuto': 'Astuto',
    'discreto': 'Discreto',
    'persuasivo': 'Persuasivo',
    'preciso': 'Preciso',
    'rapido': 'Rápido',
    'resoluto': 'Resoluto',
    'vigilante': 'Vigilante',
    'vigoroso': 'Vigoroso',
  };

  int valor(String nome) => valores[nomes.indexOf(nome)];

  /// Soma [n] a um atributo pelo nome (ex.: Atributo Excepcional).
  Atributos somar(String nome, int n) => switch (nome) {
        'astuto' => copyWith(astuto: astuto + n),
        'discreto' => copyWith(discreto: discreto + n),
        'persuasivo' => copyWith(persuasivo: persuasivo + n),
        'preciso' => copyWith(preciso: preciso + n),
        'rapido' => copyWith(rapido: rapido + n),
        'resoluto' => copyWith(resoluto: resoluto + n),
        'vigilante' => copyWith(vigilante: vigilante + n),
        'vigoroso' => copyWith(vigoroso: vigoroso + n),
        _ => this,
      };

  List<int> get valores =>
      [astuto, discreto, persuasivo, preciso, rapido, resoluto, vigilante, vigoroso];

  int get soma => valores.fold(0, (a, b) => a + b);

  /// Regras de criação do Livro Básico. Lista vazia = válido.
  ///
  /// Depois da criação, habilidades e traços podem mudar os atributos
  /// livremente; esta validação só vale para o personagem novo.
  List<String> validarCriacao() => [
        if (valores.any((v) => v < minimoNaCriacao || v > maximoNaCriacao))
          'Cada atributo deve ficar entre $minimoNaCriacao e $maximoNaCriacao.',
        if (valores.where((v) => v == maximoNaCriacao).length > 1)
          'Só um atributo pode ser $maximoNaCriacao.',
        if (soma != somaNaCriacao)
          'A soma dos atributos deve ser $somaNaCriacao (agora é $soma).',
      ];

  Atributos copyWith({
    int? astuto,
    int? discreto,
    int? persuasivo,
    int? preciso,
    int? rapido,
    int? resoluto,
    int? vigilante,
    int? vigoroso,
  }) =>
      Atributos(
        astuto: astuto ?? this.astuto,
        discreto: discreto ?? this.discreto,
        persuasivo: persuasivo ?? this.persuasivo,
        preciso: preciso ?? this.preciso,
        rapido: rapido ?? this.rapido,
        resoluto: resoluto ?? this.resoluto,
        vigilante: vigilante ?? this.vigilante,
        vigoroso: vigoroso ?? this.vigoroso,
      );

  @override
  bool operator ==(Object other) =>
      other is Atributos && _listaIgual(other.valores, valores);

  @override
  int get hashCode => Object.hashAll(valores);
}

bool _listaIgual(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
