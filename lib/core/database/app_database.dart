import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

/// Colunas de controle: toda tabela "de primeira classe" sabe quando mudou
/// e se foi excluída (exclusão lógica, para nada se perder por engano).
mixin ComControle on Table {
  DateTimeColumn get atualizadoEm => dateTime()();
  DateTimeColumn get excluidoEm => dateTime().nullable()();
}

@DataClassName('JogadorRow')
class Jogadores extends Table with ComControle {
  TextColumn get id => text()();
  TextColumn get nome => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('PersonagemRow')
class Personagens extends Table with ComControle {
  TextColumn get id => text()();
  TextColumn get jogadorId => text()();
  TextColumn get nome => text()();
  TextColumn get ocupacao => text().withDefault(const Constant(''))();
  TextColumn get raca => text()();
  TextColumn get arquetipo => text().nullable()();

  IntColumn get astuto => integer()();
  IntColumn get discreto => integer()();
  IntColumn get persuasivo => integer()();
  IntColumn get preciso => integer()();
  IntColumn get rapido => integer()();
  IntColumn get resoluto => integer()();
  IntColumn get vigilante => integer()();
  IntColumn get vigoroso => integer()();

  IntColumn get vitalidadeAtual => integer()();
  IntColumn get corrupcaoPermanente => integer()();
  IntColumn get corrupcaoTemporaria => integer()();
  IntColumn get dinheiroOrtegas => integer()();

  /// Perfil (textos), estigmas e regras opcionais em JSON: são lidos e
  /// gravados sempre inteiros, nunca consultados por partes.
  TextColumn get perfilJson => text()();
  BlobColumn get imagem => blob().nullable()();
  TextColumn get estigmasJson => text()();
  TextColumn get regrasJson => text()();

  /// Consciente, desmaiado ou morto (schema 3).
  TextColumn get estado => text().withDefault(const Constant('consciente'))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('HabilidadeAprendidaRow')
class HabilidadesAprendidas extends Table {
  TextColumn get personagemId => text().references(Personagens, #id)();
  TextColumn get habilidadeId => text()();
  TextColumn get nivel => text()();

  /// Veio de graça com a raça (schema 2).
  BoolColumn get daRaca => boolean().withDefault(const Constant(false))();

  /// Escolha feita ao aprender, ex.: o atributo do Atributo Excepcional
  /// (schema 3). Vazio quando não há escolha. Faz parte da chave desde o
  /// schema 4, para o Atributo Excepcional ser comprado uma vez por atributo.
  TextColumn get escolha => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {personagemId, habilidadeId, escolha};
}

@DataClassName('ItemDoInventarioRow')
class ItensDoInventario extends Table {
  TextColumn get id => text()();
  TextColumn get personagemId => text().references(Personagens, #id)();
  TextColumn get itemId => text()();
  IntColumn get quantidade => integer()();
  BoolColumn get equipado => boolean()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('ArtefatoDoPersonagemRow')
class ArtefatosDoPersonagem extends Table {
  TextColumn get id => text()();
  TextColumn get personagemId => text().references(Personagens, #id)();
  TextColumn get artefatoId => text()();
  TextColumn get vinculo => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('LancamentoXpRow')
class LancamentosXp extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get personagemId => text().references(Personagens, #id)();
  IntColumn get ordem => integer()();
  TextColumn get descricao => text()();
  IntColumn get valor => integer()();
  DateTimeColumn get data => dateTime()();
}

/// Histórico de Vitalidade e de estado (schema 3).
@DataClassName('RegistroDeVidaRow')
class RegistrosDeVida extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get personagemId => text().references(Personagens, #id)();
  IntColumn get ordem => integer()();
  DateTimeColumn get data => dateTime()();
  IntColumn get variacao => integer()();
  IntColumn get vitalidade => integer()();
  TextColumn get motivo => text()();
}

/// Anotações do jogador (schema 3).
@DataClassName('AnotacaoRow')
class Anotacoes extends Table {
  TextColumn get id => text()();
  TextColumn get personagemId => text().references(Personagens, #id)();
  TextColumn get titulo => text()();
  TextColumn get texto => text()();
  DateTimeColumn get atualizadaEm => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Itens criados pelo jogador, guardados no mesmo JSON do catálogo.
@DataClassName('ItemPersonalizadoRow')
class ItensPersonalizados extends Table with ComControle {
  TextColumn get id => text()();
  TextColumn get json => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('ArtefatoPersonalizadoRow')
class ArtefatosPersonalizados extends Table with ComControle {
  TextColumn get id => text()();
  TextColumn get json => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Catálogo guardado no aparelho (schema 5): habilidades, qualidades, itens e
/// artefatos, cada entrada no mesmo JSON dos arquivos do catálogo. Vem do
/// catálogo embutido no app, de um arquivo importado ou do cadastro manual.
@DataClassName('EntradaDoCatalogoRow')
class EntradasDoCatalogo extends Table with ComControle {
  /// habilidade, qualidade, item ou artefato.
  TextColumn get tipo => text()();
  TextColumn get id => text()();
  TextColumn get json => text()();

  /// app (veio embutido), importado ou manual.
  TextColumn get origem => text()();

  @override
  Set<Column> get primaryKey => {tipo, id};
}

/// Assinatura de cada arquivo do catálogo embutido já copiado para o banco
/// (schema 5). Só copia de novo quando o arquivo muda numa versão do app.
@DataClassName('FonteDoCatalogoRow')
class FontesDoCatalogo extends Table {
  TextColumn get arquivo => text()();
  TextColumn get assinatura => text()();

  @override
  Set<Column> get primaryKey => {arquivo};
}

@DriftDatabase(tables: [
  Jogadores,
  Personagens,
  HabilidadesAprendidas,
  ItensDoInventario,
  ArtefatosDoPersonagem,
  LancamentosXp,
  RegistrosDeVida,
  Anotacoes,
  ItensPersonalizados,
  ArtefatosPersonalizados,
  EntradasDoCatalogo,
  FontesDoCatalogo,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// Banco em arquivo no dispositivo.
  factory AppDatabase.local() => AppDatabase(driftDatabase(name: 'symba'));

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onUpgrade: (m, de, para) async {
          // 1 → 2: dádivas e fardos dados pela raça.
          if (de < 2) await m.addColumn(habilidadesAprendidas, habilidadesAprendidas.daRaca);
          // 2 → 3: estado de saúde, histórico de vida, anotações e escolhas.
          if (de < 3) {
            await m.addColumn(personagens, personagens.estado);
            await m.addColumn(habilidadesAprendidas, habilidadesAprendidas.escolha);
            await m.createTable(registrosDeVida);
            await m.createTable(anotacoes);
          }
          // 3 → 4: a escolha entra na chave (Atributo Excepcional por atributo).
          if (de < 4) {
            await m.alterTable(TableMigration(habilidadesAprendidas, columnTransformer: {
              habilidadesAprendidas.escolha: coalesce([habilidadesAprendidas.escolha, const Constant('')]),
            }));
          }
          // 4 → 5: catálogo no banco do aparelho.
          if (de < 5) {
            await m.createTable(entradasDoCatalogo);
            await m.createTable(fontesDoCatalogo);
          }
        },
        beforeOpen: (_) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}
