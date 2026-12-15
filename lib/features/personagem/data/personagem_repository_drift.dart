import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/relogio_e_ids.dart';
import '../../compendio/domain/repositories/compendio_repository.dart';
import '../domain/entities/personagem.dart';
import '../domain/repositories/personagem_repository.dart';
import 'personagem_mapper.dart';

/// Guarda personagens no SQLite local via Drift.
///
/// O personagem é o agregado: salvar regrava as tabelas filhas dele numa
/// transação. Simples e suficiente para fichas de poucas dezenas de linhas.
class PersonagemRepositoryDrift implements PersonagemRepository {
  final AppDatabase db;
  final CompendioRepository compendio;
  final Relogio agora;

  PersonagemRepositoryDrift({required this.db, required this.compendio, required this.agora});

  @override
  Future<void> salvar(Personagem p) => db.transaction(() async {
        await db.into(db.personagens).insertOnConflictUpdate(PersonagemMapper.paraLinha(p));

        await (db.delete(db.habilidadesAprendidas)..where((t) => t.personagemId.equals(p.id))).go();
        await (db.delete(db.itensDoInventario)..where((t) => t.personagemId.equals(p.id))).go();
        await (db.delete(db.artefatosDoPersonagem)..where((t) => t.personagemId.equals(p.id))).go();
        await (db.delete(db.lancamentosXp)..where((t) => t.personagemId.equals(p.id))).go();
        await (db.delete(db.registrosDeVida)..where((t) => t.personagemId.equals(p.id))).go();
        await (db.delete(db.anotacoes)..where((t) => t.personagemId.equals(p.id))).go();

        await db.batch((b) {
          b.insertAll(db.habilidadesAprendidas, PersonagemMapper.habilidadesParaLinhas(p));
          b.insertAll(db.itensDoInventario, PersonagemMapper.itensParaLinhas(p));
          b.insertAll(db.artefatosDoPersonagem, PersonagemMapper.artefatosParaLinhas(p));
          b.insertAll(db.lancamentosXp, PersonagemMapper.lancamentosParaLinhas(p));
          b.insertAll(db.registrosDeVida, PersonagemMapper.registrosParaLinhas(p));
          b.insertAll(db.anotacoes, PersonagemMapper.anotacoesParaLinhas(p));
        });
      });

  @override
  Future<Personagem?> obter(String id) async {
    final row = await (db.select(db.personagens)
          ..where((t) => t.id.equals(id) & t.excluidoEm.isNull()))
        .getSingleOrNull();
    return row == null ? null : _montar(row);
  }

  @override
  Future<List<Personagem>> listar({required String jogadorId}) async =>
      _montarTodos(await _consultaDoJogador(jogadorId).get());

  @override
  Stream<List<Personagem>> observar({required String jogadorId}) =>
      _consultaDoJogador(jogadorId).watch().asyncMap(_montarTodos);

  @override
  Stream<Personagem?> observarPorId(String id) => (db.select(db.personagens)
        ..where((t) => t.id.equals(id) & t.excluidoEm.isNull()))
      .watchSingleOrNull()
      .asyncMap((row) => row == null ? null : _montar(row));

  @override
  Future<void> excluir(String id) async {
    final momento = agora();
    await (db.update(db.personagens)..where((t) => t.id.equals(id))).write(
      PersonagensCompanion(excluidoEm: Value(momento), atualizadoEm: Value(momento)),
    );
  }

  SimpleSelectStatement<$PersonagensTable, PersonagemRow> _consultaDoJogador(String jogadorId) =>
      db.select(db.personagens)
        ..where((t) => t.jogadorId.equals(jogadorId) & t.excluidoEm.isNull())
        ..orderBy([(t) => OrderingTerm.asc(t.nome)]);

  Future<List<Personagem>> _montarTodos(List<PersonagemRow> rows) async => [
        for (final r in rows) await _montar(r),
      ];

  Future<Personagem> _montar(PersonagemRow row) async {
    final id = row.id;
    final linhas = PersonagemLinhas(
      personagem: row,
      habilidades: await (db.select(db.habilidadesAprendidas)
            ..where((t) => t.personagemId.equals(id)))
          .get(),
      itens: await (db.select(db.itensDoInventario)..where((t) => t.personagemId.equals(id))).get(),
      artefatos:
          await (db.select(db.artefatosDoPersonagem)..where((t) => t.personagemId.equals(id))).get(),
      lancamentos: await (db.select(db.lancamentosXp)..where((t) => t.personagemId.equals(id))).get(),
      registrosDeVida:
          await (db.select(db.registrosDeVida)..where((t) => t.personagemId.equals(id))).get(),
      anotacoes: await (db.select(db.anotacoes)..where((t) => t.personagemId.equals(id))).get(),
    );
    final catalogo = CatalogoResolvido(
      habilidades: {for (final h in await compendio.habilidades()) h.id: h},
      itens: {for (final i in await compendio.itens()) i.id: i},
      artefatos: {for (final a in await compendio.artefatos()) a.id: a},
      racas: {for (final r in await compendio.racas()) r.id: r},
    );
    return PersonagemMapper.paraDominio(linhas, catalogo);
  }
}
