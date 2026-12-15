import 'dart:convert';

import '../../../core/database/app_database.dart';
import '../../../core/relogio_e_ids.dart';
import '../domain/entities/artefato.dart';
import '../domain/entities/habilidade.dart';
import '../domain/entities/item.dart';
import '../domain/repositories/compendio_repository.dart';
import 'compendio_json.dart';

/// Lê um arquivo de assets. No app: `rootBundle.loadString`; nos testes,
/// leitura direta do disco.
typedef LeitorDeAsset = Future<String> Function(String caminho);

/// Catálogo oficial vindo de `assets/compendio` + itens e artefatos
/// personalizados do banco local.
///
/// O catálogo completo não fica no repositório público. Sem ele (um clone
/// novo, por exemplo), o app usa o catálogo de exemplo de
/// `assets/compendio_exemplo`, só com nomes e números.
class CompendioRepositoryImpl implements CompendioRepository {
  final LeitorDeAsset lerAsset;
  final AppDatabase db;
  final Relogio agora;

  CompendioRepositoryImpl({required this.lerAsset, required this.db, required this.agora});

  static const pastaDoCatalogo = 'assets/compendio';
  static const pastaDeExemplo = 'assets/compendio_exemplo';

  /// Lê um arquivo do catálogo completo ou, se ele não existir, do exemplo.
  Future<String> _ler(String arquivo) async {
    try {
      return await lerAsset('$pastaDoCatalogo/$arquivo');
    } catch (_) {
      return lerAsset('$pastaDeExemplo/$arquivo');
    }
  }

  List<Habilidade>? _habilidades;
  List<Item>? _itensOficiais;
  List<Qualidade>? _qualidades;
  List<Artefato>? _artefatosOficiais;

  @override
  Future<List<Habilidade>> habilidades() async =>
      _habilidades ??= CompendioJson.lerHabilidades(await _ler('habilidades.json'));

  @override
  Future<Habilidade?> habilidade(String id) async =>
      (await habilidades()).where((h) => h.id == id).firstOrNull;

  @override
  Future<List<Qualidade>> qualidades() async =>
      _qualidades ??= CompendioJson.lerQualidades(await _ler('itens.json'));

  Future<List<Item>> _oficiais() async => _itensOficiais ??=
      CompendioJson.lerItens(await _ler('itens.json'), qualidades: await qualidades());

  Future<List<Item>> _personalizados() async {
    final porId = {for (final q in await qualidades()) q.id: q};
    final rows = await (db.select(db.itensPersonalizados)
          ..where((t) => t.excluidoEm.isNull()))
        .get();
    return [
      for (final r in rows)
        CompendioJson.itemDeJson(jsonDecode(r.json) as Map<String, dynamic>, porId),
    ];
  }

  @override
  Future<List<Item>> itens() async => [...await _oficiais(), ...await _personalizados()];

  @override
  Future<Item?> item(String id) async => (await itens()).where((i) => i.id == id).firstOrNull;

  @override
  Future<List<Artefato>> artefatos() async {
    final oficiais = _artefatosOficiais ??= [
      for (final a in (jsonDecode(await _ler('artefatos.json')) as Map<String, dynamic>)['artefatos'] as List)
        CompendioJson.artefatoDeJson(a as Map<String, dynamic>),
    ];
    final rows = await (db.select(db.artefatosPersonalizados)
          ..where((t) => t.excluidoEm.isNull()))
        .get();
    return [
      ...oficiais,
      for (final r in rows)
        CompendioJson.artefatoDeJson(jsonDecode(r.json) as Map<String, dynamic>),
    ];
  }

  @override
  Future<Artefato?> artefato(String id) async =>
      (await artefatos()).where((a) => a.id == id).firstOrNull;

  @override
  Future<void> salvarItemPersonalizado(Item item) =>
      db.into(db.itensPersonalizados).insertOnConflictUpdate(ItensPersonalizadosCompanion.insert(
            id: item.id,
            json: jsonEncode(CompendioJson.itemParaJson(item)),
            atualizadoEm: agora(),
          ));

  @override
  Future<void> salvarArtefatoPersonalizado(Artefato artefato) => db
      .into(db.artefatosPersonalizados)
      .insertOnConflictUpdate(ArtefatosPersonalizadosCompanion.insert(
        id: artefato.id,
        json: jsonEncode(CompendioJson.artefatoParaJson(artefato)),
        atualizadoEm: agora(),
      ));
}
