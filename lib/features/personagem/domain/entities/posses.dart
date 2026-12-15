import '../../../../core/id_do_nome.dart';
import '../../../compendio/domain/entities/artefato.dart';
import '../../../compendio/domain/entities/enums.dart';
import '../../../compendio/domain/entities/habilidade.dart';
import '../../../compendio/domain/entities/item.dart';

/// Uma habilidade do catálogo que o personagem aprendeu, e em que nível.
///
/// No banco fica só o `habilidadeId`; a camada de dados resolve o catálogo.
class HabilidadeAprendida {
  final Habilidade habilidade;

  /// Para dádivas acumuláveis, o nível conta as compras:
  /// Novato = +1, Adepto = +2, Mestre = +3.
  final NivelHabilidade nivel;

  /// Veio de graça com a raça (ex.: um fardo da raça).
  final bool daRaca;

  /// Escolha feita ao aprender, quando a habilidade pede uma (ex.: qual
  /// atributo o Atributo Excepcional aumenta).
  final String? escolha;

  const HabilidadeAprendida(this.habilidade, this.nivel, {this.daRaca = false, this.escolha});

  String get habilidadeId => habilidade.id;

  /// É a habilidade que a regra [id] procura: pelo id ou, se o id veio
  /// diferente (um arquivo importado com outro id), pelo nome. Assim
  /// "Atirador" com id `atirador_novato` ainda conta como `atirador`.
  bool eh(String id) => habilidadeId == id || idDoNome(habilidade.nome) == id;

  /// Identifica esta compra na ficha. Igual ao id, exceto quando há
  /// [escolha]: o Atributo Excepcional pode ser comprado uma vez por
  /// atributo (LB p. 116), e cada compra tem seu próprio nível.
  String get chave => escolha == null ? habilidadeId : '$habilidadeId:$escolha';

  /// Bônus de uma dádiva acumulável (+1 a +3).
  int get bonus => nivel.index + 1;

  HabilidadeAprendida comNivel(NivelHabilidade nivel) =>
      HabilidadeAprendida(habilidade, nivel, daRaca: daRaca, escolha: escolha);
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
