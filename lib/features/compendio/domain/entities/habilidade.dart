import 'enums.dart';

/// Efeito de uma habilidade num nível.
class DescricaoNivel {
  final NivelHabilidade nivel;
  final TipoAcao acao;
  final String texto;

  const DescricaoNivel({
    required this.nivel,
    required this.acao,
    required this.texto,
  });
}

/// Entrada do catálogo: habilidade, poder, ritual, traço, dádiva ou fardo.
///
/// Não pertence a nenhum personagem; o que o personagem possui é uma
/// `HabilidadeAprendida` que aponta para cá.
class Habilidade {
  final String id;
  final String nome;
  final TipoHabilidade tipo;
  final String descricaoGeral;

  /// Tradições às quais o poder ou ritual pertence (alguns são de várias).
  final List<Tradicao> tradicoes;

  /// Para a habilidade que *define* uma tradição (ex.: "Bruxaria"),
  /// qual tradição ela concede. Ter essa habilidade protege da corrupção.
  final Tradicao? concedeTradicao;

  final List<DescricaoNivel> descricoes;

  /// Dádivas marcadas com * no GAJ podem ser compradas até três vezes,
  /// somando +1 por compra (máximo +3).
  final bool acumulavel;

  /// Só para esta ocupação ou arquétipo (ex.: "Templário", "Guerreiro").
  final String? restritoA;

  /// Arquétipos para os quais a habilidade é comum (só informativo).
  final String? comumPara;

  /// Livro ("LB" ou "GAJ") e página, para o jogador conferir a regra.
  final String? fonte;
  final int? pagina;

  const Habilidade({
    required this.id,
    required this.nome,
    required this.tipo,
    this.descricaoGeral = '',
    this.tradicoes = const [],
    this.acumulavel = false,
    this.restritoA,
    this.comumPara,
    this.fonte,
    this.pagina,
    this.concedeTradicao,
    this.descricoes = const [],
  });

  /// Se pertence a alguma das tradições dadas.
  bool daTradicao(Iterable<Tradicao> deQuem) => tradicoes.any(deQuem.contains);

  /// "LB p. 114", "GAJ p. 62"...
  String? get referencia => fonte == null ? null : pagina == null ? fonte : '$fonte p. $pagina';

  DescricaoNivel? descricaoDo(NivelHabilidade nivel) {
    for (final d in descricoes) {
      if (d.nivel == nivel) return d;
    }
    return null;
  }

  /// Descrições disponíveis até o nível dado, em ordem.
  List<DescricaoNivel> descricoesAte(NivelHabilidade nivel) => [
        for (final n in NivelHabilidade.values)
          if (nivel >= n) ?descricaoDo(n),
      ];
}
