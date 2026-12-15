import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/relogio_e_ids.dart';
import '../domain/entities/artefato.dart';
import '../domain/entities/habilidade.dart';
import '../domain/entities/item.dart';
import '../domain/repositories/compendio_repository.dart';
import 'arquivo_do_catalogo.dart';
import 'compendio_json.dart';

/// Lê um arquivo de assets. No app: `rootBundle.loadString`; nos testes,
/// leitura direta do disco.
typedef LeitorDeAsset = Future<String> Function(String caminho);

/// De onde veio cada entrada do catálogo no banco.
abstract final class OrigemDoCatalogo {
  /// Veio embutido no app, em `assets/compendio`.
  static const app = 'app';
  static const importado = 'importado';
  static const manual = 'manual';
}

/// Catálogo guardado no banco do aparelho, mais os itens e artefatos
/// personalizados.
///
/// O catálogo completo não fica no repositório público. Quando o app é gerado
/// com ele em `assets/compendio`, as entradas são copiadas para o banco na
/// primeira leitura (e de novo só quando o arquivo muda), sem apagar o que o
/// jogador importou ou cadastrou. Sem ele, o catálogo começa vazio e o
/// jogador importa um arquivo ou cadastra à mão.
class CompendioRepositoryImpl implements CompendioRepository {
  final LeitorDeAsset lerAsset;
  final AppDatabase db;
  final Relogio agora;

  CompendioRepositoryImpl({required this.lerAsset, required this.db, required this.agora});

  static const pastaDoCatalogo = 'assets/compendio';
  static const arquivosDoApp = ['habilidades.json', 'itens.json', 'artefatos.json'];

  Future<void>? _copiaDoApp;

  /// Copia o catálogo embutido no app para o banco, uma vez por abertura.
  Future<void> _garantirCatalogoDoApp() => _copiaDoApp ??= _copiarCatalogoDoApp();

  Future<void> _copiarCatalogoDoApp() async {
    for (final arquivo in arquivosDoApp) {
      final String conteudo;
      try {
        conteudo = await lerAsset('$pastaDoCatalogo/$arquivo');
      } catch (_) {
        continue; // app gerado sem o catálogo completo
      }
      final assinatura = assinaturaDe(conteudo);
      final copiada = await (db.select(db.fontesDoCatalogo)..where((t) => t.arquivo.equals(arquivo)))
          .getSingleOrNull();
      if (copiada?.assinatura == assinatura) continue;
      final ArquivoDoCatalogo lido;
      try {
        lido = ArquivoDoCatalogo.deJson(conteudo, aceitaVazio: true);
      } on FormatException {
        continue; // arquivo embutido com defeito: o resto do catálogo segue valendo
      }
      await db.transaction(() async {
        await _gravar(lido, OrigemDoCatalogo.app);
        await db.into(db.fontesDoCatalogo).insertOnConflictUpdate(
            FontesDoCatalogoCompanion.insert(arquivo: arquivo, assinatura: assinatura));
      });
    }
  }

  /// Assinatura estável do conteúdo (FNV-1a de 32 bits mais o tamanho).
  static String assinaturaDe(String conteudo) {
    var h = 0x811c9dc5;
    for (final c in conteudo.codeUnits) {
      h = ((h ^ c) * 0x01000193) & 0xffffffff;
    }
    return '${conteudo.length}-${h.toRadixString(16)}';
  }

  /// Grava as entradas. O catálogo do app não sobrescreve o que o jogador
  /// importou ou cadastrou; importar e cadastrar sobrescrevem tudo.
  Future<int> _gravar(ArquivoDoCatalogo arquivo, String origem) async {
    final protegidos = origem == OrigemDoCatalogo.app
        ? {
            for (final r in await (db.select(db.entradasDoCatalogo)
                  ..where((t) => t.origem.isNotValue(OrigemDoCatalogo.app)))
                .get())
              (r.tipo, r.id),
          }
        : const <(String, String)>{};
    var gravadas = 0;
    await db.batch((b) {
      for (final tipo in TipoDeEntrada.values) {
        for (final j in arquivo.de(tipo)) {
          final id = j['id'] as String;
          if (protegidos.contains((tipo.name, id))) continue;
          b.insert(
            db.entradasDoCatalogo,
            EntradasDoCatalogoCompanion.insert(
              tipo: tipo.name,
              id: id,
              json: jsonEncode(j),
              origem: origem,
              atualizadoEm: agora(),
            ),
            mode: InsertMode.insertOrReplace,
          );
          gravadas++;
        }
      }
    });
    return gravadas;
  }

  Future<List<Map<String, dynamic>>> _entradas(TipoDeEntrada tipo) async {
    await _garantirCatalogoDoApp();
    final rows = await (db.select(db.entradasDoCatalogo)
          ..where((t) => t.tipo.equals(tipo.name) & t.excluidoEm.isNull())
          ..orderBy([(t) => OrderingTerm(expression: t.rowId)]))
        .get();
    return [for (final r in rows) jsonDecode(r.json) as Map<String, dynamic>];
  }

  @override
  Future<List<Habilidade>> habilidades() async =>
      [for (final j in await _entradas(TipoDeEntrada.habilidade)) CompendioJson.habilidadeDeJson(j)];

  @override
  Future<Habilidade?> habilidade(String id) async =>
      (await habilidades()).where((h) => h.id == id).firstOrNull;

  @override
  Future<List<Qualidade>> qualidades() async =>
      [for (final j in await _entradas(TipoDeEntrada.qualidade)) CompendioJson.qualidadeDeJson(j)];

  @override
  Future<List<Item>> itens() async {
    final porId = {for (final q in await qualidades()) q.id: q};
    final personalizados = await (db.select(db.itensPersonalizados)..where((t) => t.excluidoEm.isNull())).get();
    return [
      for (final j in await _entradas(TipoDeEntrada.item)) CompendioJson.itemDeJson(j, porId),
      for (final r in personalizados)
        CompendioJson.itemDeJson(jsonDecode(r.json) as Map<String, dynamic>, porId),
    ];
  }

  @override
  Future<Item?> item(String id) async => (await itens()).where((i) => i.id == id).firstOrNull;

  @override
  Future<List<Artefato>> artefatos() async {
    final personalizados =
        await (db.select(db.artefatosPersonalizados)..where((t) => t.excluidoEm.isNull())).get();
    return [
      for (final j in await _entradas(TipoDeEntrada.artefato)) CompendioJson.artefatoDeJson(j),
      for (final r in personalizados) CompendioJson.artefatoDeJson(jsonDecode(r.json) as Map<String, dynamic>),
    ];
  }

  @override
  Future<Artefato?> artefato(String id) async =>
      (await artefatos()).where((a) => a.id == id).firstOrNull;

  @override
  Future<ResumoDoCatalogo> resumo() async => ResumoDoCatalogo(
        habilidades: (await _entradas(TipoDeEntrada.habilidade)).length,
        qualidades: (await _entradas(TipoDeEntrada.qualidade)).length,
        itens: (await itens()).length,
        artefatos: (await artefatos()).length,
      );

  @override
  Future<int> importar(String nomeDoArquivo, String conteudo) async {
    final arquivo = ArquivoDoCatalogo.ler(nomeDoArquivo, conteudo);
    await _garantirCatalogoDoApp();
    return db.transaction(() => _gravar(arquivo, OrigemDoCatalogo.importado));
  }

  @override
  Future<void> salvarHabilidade(Habilidade habilidade) async {
    await _garantirCatalogoDoApp();
    await _gravar(
      ArquivoDoCatalogo({TipoDeEntrada.habilidade: [CompendioJson.habilidadeParaJson(habilidade)]}),
      OrigemDoCatalogo.manual,
    );
  }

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
