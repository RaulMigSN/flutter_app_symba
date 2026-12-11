import '../../../../core/dado.dart';
import 'enums.dart';

/// Poder de um artefato. Não confundir com Poder Místico (uma `Habilidade`).
class PoderDeArtefato {
  final String nome;
  final String descricao;

  /// Habilidade exigida para usar o poder, se houver.
  final String? requisito;
  final TipoAcao acao;

  /// Corrupção temporária ao usar, se houver.
  final Dado? corrupcao;

  const PoderDeArtefato({
    required this.nome,
    required this.acao,
    this.descricao = '',
    this.requisito,
    this.corrupcao,
  });
}

/// Artefato do catálogo (ou criado pelo Mestre e cadastrado pelo jogador).
class Artefato {
  final String id;
  final String titulo;
  final String descricao;
  final List<PoderDeArtefato> poderes;

  /// Artefatos Menores (Guia Avançado) podem ser comprados.
  final bool menor;
  final bool personalizado;

  const Artefato({
    required this.id,
    required this.titulo,
    required this.poderes,
    this.descricao = '',
    this.menor = false,
    this.personalizado = false,
  });
}
