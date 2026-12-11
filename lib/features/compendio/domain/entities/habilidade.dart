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

/// Entrada do catálogo: habilidade, poder, ritual, traço, benefício ou fardo.
///
/// Não pertence a nenhum personagem; o que o personagem possui é uma
/// `HabilidadeAprendida` que aponta para cá.
class Habilidade {
  final String id;
  final String nome;
  final TipoHabilidade tipo;
  final String descricaoGeral;

  /// Tradição à qual o poder ou ritual pertence, se houver.
  final Tradicao? tradicao;

  /// Para a habilidade que *define* uma tradição (ex.: "Bruxaria"),
  /// qual tradição ela concede. Ter essa habilidade protege da corrupção.
  final Tradicao? concedeTradicao;

  final List<DescricaoNivel> descricoes;

  const Habilidade({
    required this.id,
    required this.nome,
    required this.tipo,
    this.descricaoGeral = '',
    this.tradicao,
    this.concedeTradicao,
    this.descricoes = const [],
  });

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
