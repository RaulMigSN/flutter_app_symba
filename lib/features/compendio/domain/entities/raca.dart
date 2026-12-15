/// Uma raça jogável, vinda do catálogo (como habilidades e itens).
///
/// O app não traz raças no código: elas chegam pelo catálogo embutido, por
/// um arquivo importado ou pelo cadastro manual. O que a raça dá ao
/// personagem são ids de habilidades do catálogo.
class Raca {
  final String id;
  final String nome;
  final String descricao;
  final String? fonte;
  final int? pagina;

  /// Vêm de graça na criação (traços, dádivas e fardos). Fardos assim também
  /// dão Experiência, como os outros fardos.
  final List<String> fixas;

  /// Uma destas vem de graça, à escolha do jogador.
  final List<String> escolhaEntre;

  /// Traços que a raça pode comprar como habilidade, por Experiência.
  final List<String> opcionais;

  /// Habilidades que esta raça aprende sem ganhar corrupção, mesmo fora de
  /// uma tradição.
  final List<String> semCorrupcao;

  /// Criada pelo jogador ou pela mesa (conteúdo caseiro). O app aplica o
  /// que ela diz, mas não garante que as regras dela funcionem juntas como
  /// as do conteúdo oficial.
  final bool caseira;

  const Raca({
    required this.id,
    required this.nome,
    this.descricao = '',
    this.fonte,
    this.pagina,
    this.fixas = const [],
    this.escolhaEntre = const [],
    this.opcionais = const [],
    this.semCorrupcao = const [],
    this.caseira = false,
  });

  /// Raça de uma ficha que não está no catálogo do aparelho (ainda não foi
  /// importada, ou foi escrita à mão na criação). A ficha continua abrindo.
  factory Raca.foraDoCatalogo(String id) {
    final nome = id.replaceAll('_', ' ').trim();
    return Raca(id: id, nome: nome.isEmpty ? 'Sem raça' : '${nome[0].toUpperCase()}${nome.substring(1)}');
  }

  /// Fonte e página, para mostrar junto da descrição.
  String? get referencia => switch ((fonte, pagina)) {
        (final f?, final p?) => '$f p. $p',
        (final f?, null) => f,
        (null, final p?) => 'p. $p',
        _ => null,
      };

  @override
  bool operator ==(Object other) => other is Raca && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Raca($id)';
}
