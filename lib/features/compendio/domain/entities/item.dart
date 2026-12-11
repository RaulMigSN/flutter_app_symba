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
  /// do catálogo oficial (nem serão sobrescritos por ele no Django).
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
}

class Arma extends Item {
  final CategoriaArma categoria;
  final Dado dano;

  /// Substitui o número de mãos da categoria (ex.: broquel, que deixa
  /// as duas mãos livres).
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
  int get maos => maosEspecificas ?? categoria.maos;

  /// Qualquer escudo dá +1 na Defesa (Livro Básico).
  @override
  int get bonusDefesa =>
      super.bonusDefesa + (categoria == CategoriaArma.escudo ? 1 : 0);
}

class Armadura extends Item {
  final PesoArmadura peso;
  final Dado protecao;

  /// Penalidade em Defesa (e em Discreto e poderes místicos), já
  /// considerando qualidades como Flexível. Ex.: leve 2, leve Flexível 0.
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
        obstrutiva = obstrutiva ?? peso.obstrutiva;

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
