import 'package:drift/native.dart';
import 'package:flutter_app_symba/core/database/app_database.dart';
import 'package:flutter_app_symba/features/compendio/data/compendio_repository_impl.dart';
import 'package:flutter_app_symba/features/compendio/domain/entities/enums.dart';
import 'package:flutter_app_symba/features/compendio/domain/entities/habilidade.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../fixtures/catalogo_de_teste.dart';

void main() {
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  CompendioRepositoryImpl repo(LeitorDeAsset ler) =>
      CompendioRepositoryImpl(lerAsset: ler, db: db, agora: () => DateTime(2026, 12, 15));

  test('app gerado com o catálogo: ele é copiado para o banco', () async {
    final r = repo(lerCatalogoDeTeste);
    expect((await r.habilidades()).map((h) => h.id), contains('teurgia'));
    final resumo = await r.resumo();
    expect((resumo.habilidades, resumo.qualidades, resumo.itens, resumo.artefatos), (4, 3, 4, 0));
    // Continua no banco mesmo se uma versão futura do app vier sem o catálogo.
    expect((await repo(lerSemCatalogo).habilidades()), hasLength(4));
  });

  test('app gerado sem o catálogo: começa vazio', () async {
    final r = repo(lerSemCatalogo);
    expect((await r.resumo()).vazio, isTrue);
    expect(await r.itens(), isEmpty);
  });

  test('importar JSON ou XML soma ao catálogo e atualiza pelo id', () async {
    final r = repo(lerSemCatalogo);
    expect(await r.importar('habilidades.json', habilidadesDeTeste), 4);
    expect(
      await r.importar('novo.xml', '<catalogo><habilidade id="teurgia" nome="Teurgia (revisada)" tipo="habilidade"/>'
          '<habilidade id="golpe_torto" nome="Golpe Torto" tipo="habilidade"/></catalogo>'),
      2,
    );
    final hs = {for (final h in await r.habilidades()) h.id: h};
    expect(hs, hasLength(5));
    expect(hs['teurgia']!.nome, 'Teurgia (revisada)');
    expect(() => r.importar('ruim.json', '{"habilidades": [{"nome": "Sem id"}]}'), throwsFormatException);
    expect(await r.habilidades(), hasLength(5));
  });

  test('o catálogo do app não apaga o que o jogador importou ou cadastrou', () async {
    await repo(lerSemCatalogo).salvarHabilidade(
        const Habilidade(id: 'teurgia', nome: 'Teurgia do meu grupo', tipo: TipoHabilidade.habilidade));
    // Uma versão nova do app chega com o catálogo embutido.
    final r = repo(lerCatalogoDeTeste);
    final hs = {for (final h in await r.habilidades()) h.id: h};
    expect(hs['teurgia']!.nome, 'Teurgia do meu grupo');
    expect(hs['atirador'], isNotNull);
  });

  test('o catálogo do app só é copiado de novo quando o arquivo muda', () async {
    await repo(lerCatalogoDeTeste).habilidades();
    final antes = await db.select(db.entradasDoCatalogo).get();
    await repo(lerCatalogoDeTeste).habilidades();
    final depois = await db.select(db.entradasDoCatalogo).get();
    expect(depois.length, antes.length);
    expect(CompendioRepositoryImpl.assinaturaDe('abc'), CompendioRepositoryImpl.assinaturaDe('abc'));
    expect(CompendioRepositoryImpl.assinaturaDe('abc'), isNot(CompendioRepositoryImpl.assinaturaDe('abd')));
  });
}
