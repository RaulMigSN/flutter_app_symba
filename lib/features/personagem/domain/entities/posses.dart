import '../../../compendio/domain/entities/artefato.dart';
import '../../../compendio/domain/entities/enums.dart';
import '../../../compendio/domain/entities/habilidade.dart';
import '../../../compendio/domain/entities/item.dart';

/// Uma habilidade do catálogo que o personagem aprendeu, e em que nível.
///
/// No banco fica só o `habilidadeId`; a camada de dados resolve o catálogo.
class HabilidadeAprendida {
  final Habilidade habilidade;

  /// Para benefícios acumuláveis, o nível conta as compras:
  /// Novato = +1, Adepto = +2, Mestre = +3.
  final NivelHabilidade nivel;

  /// Veio de graça com a raça (ex.: um fardo da raça).
  final bool daRaca;

  const HabilidadeAprendida(this.habilidade, this.nivel, {this.daRaca = false});

  String get habilidadeId => habilidade.id;

  /// Bônus de um benefício acumulável (+1 a +3).
  int get bonus => nivel.index + 1;

  HabilidadeAprendida comNivel(NivelHabilidade nivel) =>
      HabilidadeAprendida(habilidade, nivel, daRaca: daRaca);
}

/// Um item que o personagem carrega.
class ItemDoInventario {
  final String id;
  final Item item;
  final int quantidade;
  final bool equipado;

  const ItemDoInventario({
    required this.id,
    required this.item,
    this.quantidade = 1,
    this.equipado = false,
  }) : assert(quantidade > 0);

  ItemDoInventario copyWith({int? quantidade, bool? equipado}) =>
      ItemDoInventario(
        id: id,
        item: item,
        quantidade: quantidade ?? this.quantidade,
        equipado: equipado ?? this.equipado,
      );
}

/// Como o personagem pagou o vínculo com o artefato (Livro Básico).
enum FormaVinculo {
  nenhum('Não vinculado'),
  experiencia('1 de Experiência'),
  corrupcao('1 de Corrupção permanente');

  final String rotulo;
  const FormaVinculo(this.rotulo);
}

/// Um artefato em posse do personagem.
class ArtefatoDoPersonagem {
  final String id;
  final Artefato artefato;
  final FormaVinculo vinculo;

  const ArtefatoDoPersonagem({
    required this.id,
    required this.artefato,
    this.vinculo = FormaVinculo.nenhum,
  });

  bool get vinculado => vinculo != FormaVinculo.nenhum;

  ArtefatoDoPersonagem vincular(FormaVinculo forma) =>
      ArtefatoDoPersonagem(id: id, artefato: artefato, vinculo: forma);
}
