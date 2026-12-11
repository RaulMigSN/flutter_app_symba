import '../entities/artefato.dart';
import '../entities/habilidade.dart';
import '../entities/item.dart';

/// Acesso ao catálogo. Hoje virá de JSON nos assets; depois, de um
/// endpoint só de leitura no Django, com cache local.
abstract interface class CompendioRepository {
  Future<List<Habilidade>> habilidades();
  Future<Habilidade?> habilidade(String id);

  Future<List<Qualidade>> qualidades();

  Future<List<Item>> itens();
  Future<Item?> item(String id);

  Future<List<Artefato>> artefatos();
  Future<Artefato?> artefato(String id);

  /// Itens e artefatos criados pelo jogador.
  Future<void> salvarItemPersonalizado(Item item);
  Future<void> salvarArtefatoPersonalizado(Artefato artefato);
}
