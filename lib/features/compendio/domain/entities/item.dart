import '../../../../core/dado.dart';
import '../../../../core/dinheiro.dart';
import 'enums.dart';

/// Qualidade de arma ou armadura (Equilibrada, Flexível, Precisa...).
class Qualidade {
  final String id;
  final String nome;
  final String descricao;

  /// Qualidades místicas do Guia Avançado (Flamejante, Santificada...).
  final bool mistica;

  /// Bônus que a qualidade dá na Defesa enquanto o item está equipado
  /// (ex.: Equilibrada, +1).
  final int bonusDefesa;

  /// Ids das qualidades que o domínio interpreta (Livro Básico).
  static const flexivel = 'flexivel';
  static const desajeitada = 'desajeitada';
  static const longa = 'longa';

  const Qualidade({
    required this.id,
    required this.nome,
    this.descricao = '',
    this.mistica = false,
    this.bonusDefesa = 0,
  });
}

/// Entrada do catálogo de itens. O personagem possui `ItemDoInventario`.
sealed class Item {
  final String id;
  final String nome;
  final String descricao;
  final Dinheiro preco;
  final List<Qualidade> qualidades;

  /// Itens criados pelo jogador ficam no catálogo local, mas não vêm
  /// do catálogo oficial (e uma atualização dele não os apaga).
  final bool personalizado;

  const Item({
    required this.id,
    required this.nome,
    this.descricao = '',
    this.preco = const Dinheiro.zero(),
    this.qualidades = const [],
    this.personalizado = false,
  });

  /// Pode ser equipado (ocupa mãos ou o corpo)?
  bool get equipavel => false;

  /// Mãos ocupadas quando equipado.
  int get maos => 0;

  /// Bônus na Defesa quando equipado.
  int get bonusDefesa =>
      qualidades.fold(0, (soma, q) => soma + q.bonusDefesa);

  bool temQualidade(String qualidadeId) =>
      qualidades.any((q) => q.id == qualidadeId);
}

class Arma extends Item {
  final CategoriaArma categoria;
  final Dado dano;

  /// Substitui o número de mãos calculado pela categoria.
  final int? maosEspecificas;

  const Arma({
    required super.id,
    required super.nome,
    required this.categoria,
    required this.dano,
    this.maosEspecificas,
    super.descricao,
    super.preco,
    super.qualidades,
    super.personalizado,
  });

  @override
  bool get equipavel => true;

  @override
  int get maos {
    if (maosEspecificas case final m?) return m;
    // Escudo Flexível (broquel) fica amarrado ao braço e libera as duas mãos.
    if (categoria == CategoriaArma.escudo && temQualidade(Qualidade.flexivel)) {
      return 0;
    }
    return categoria.maos;
  }

  /// Qualquer escudo dá +1 na Defesa (Livro Básico).
  @override
  int get bonusDefesa =>
      super.bonusDefesa + (categoria == CategoriaArma.escudo ? 1 : 0);
}

class Armadura extends Item {
  final PesoArmadura peso;
  final Dado protecao;

  /// Penalidade em Defesa (e em Discreto e poderes místicos). Se não for
  /// informada, sai do peso e das qualidades: Flexível tira 2 (mínimo 0) e
  /// Desajeitada soma 1. Ex.: leve 2, leve Flexível 0, leve Desajeitada 3.
  final int obstrutiva;

  Armadura({
    required super.id,
    required super.nome,
    required this.peso,
    Dado? protecao,
    int? obstrutiva,
    super.descricao,
    super.preco,
    super.qualidades,
    super.personalizado,
  })  : protecao = protecao ?? Dado(1, peso.protecaoFaces),
        obstrutiva = obstrutiva ?? _obstrutivaPadrao(peso, qualidades);

  static int _obstrutivaPadrao(PesoArmadura peso, List<Qualidade> qualidades) {
    bool tem(String id) => qualidades.any((q) => q.id == id);
    var valor = peso.obstrutiva;
    if (tem(Qualidade.flexivel)) valor = valor - 2 < 0 ? 0 : valor - 2;
    if (tem(Qualidade.desajeitada)) valor += 1;
    return valor;
  }

  @override
  bool get equipavel => true;
}

class Elixir extends Item {
  final String efeito;

  const Elixir({
    required super.id,
    required super.nome,
    required this.efeito,
    super.descricao,
    super.preco,
    super.personalizado,
  });
}

class ItemComum extends Item {
  const ItemComum({
    required super.id,
    required super.nome,
    super.descricao,
    super.preco,
    super.personalizado,
  });
}
