import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_app_symba/core/database/app_database.dart';
import 'package:flutter_app_symba/features/compendio/data/compendio_repository_impl.dart';
import 'package:flutter_app_symba/features/compendio/domain/entities/enums.dart';
import 'package:flutter_app_symba/features/compendio/domain/entities/habilidade.dart';
import 'package:flutter_app_symba/features/compendio/domain/entities/raca.dart';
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
    expect((await r.importar('habilidades.json', habilidadesDeTeste)).novas, 4);
    final segunda = await r.importar(
        'novo.xml',
        '<catalogo><habilidade id="teurgia" nome="Teurgia (revisada)" tipo="habilidade"/>'
            '<habilidade id="golpe_torto" nome="Golpe Torto" tipo="habilidade"/></catalogo>');
    expect((segunda.novas, segunda.atualizadas, segunda.repetidas), (1, 1, 0));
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

  test('importar não duplica: mesmo nome e tipo atualiza a entrada e mantém o id', () async {
    final r = repo(lerCatalogoDeTeste);
    await r.habilidades();
    // Outro id, mesmo nome e tipo: é o Atirador que já existe.
    final res = await r.importar('outro.json', jsonEncode({
      'habilidades': [
        {'id': 'atirador_da_mesa', 'nome': 'ATIRADOR', 'tipo': 'habilidade', 'pagina': 9},
        // Mesmo nome, tipo diferente: são entradas distintas, como Laço de Sangue.
        {'id': 'atirador_ritual', 'nome': 'Atirador', 'tipo': 'ritual'},
      ],
    }));
    expect((res.novas, res.atualizadas), (1, 1));
    final hs = await r.habilidades();
    expect(hs.where((h) => h.nome.toLowerCase() == 'atirador'), hasLength(2));
    final atirador = hs.firstWhere((h) => h.id == 'atirador');
    expect((atirador.nome, atirador.pagina), ('ATIRADOR', 9));
    expect(hs.any((h) => h.id == 'atirador_da_mesa'), isFalse);
  });

  test('importar não duplica: repetidas no mesmo arquivo viram uma só, vale a última', () async {
    final r = repo(lerSemCatalogo);
    final res = await r.importar('repetido.xml', '''
<catalogo>
  <habilidade id="golpe_torto" nome="Golpe Torto" tipo="habilidade" pagina="1"/>
  <habilidade id="golpe_torto" nome="Golpe Torto" tipo="habilidade" pagina="2"/>
  <habilidade id="golpe_torto_2" nome="Golpe Torto" tipo="habilidade" pagina="3"/>
  <item id="machadinha" tipo="arma" nome="Machadinha" categoria="uma_mao" dano="1D8"/>
  <item id="machadinha_leve" tipo="arma" nome="machadinha" categoria="uma_mao" dano="1D6"/>
</catalogo>''');
    expect((res.novas, res.atualizadas, res.repetidas), (2, 0, 3));
    final golpe = (await r.habilidades()).single;
    expect((golpe.id, golpe.pagina), ('golpe_torto', 3));
    expect((await r.itens()).single.id, 'machadinha');
    // Importar o mesmo arquivo de novo só atualiza.
    final denovo = await r.importar('repetido.json', jsonEncode({
      'habilidades': [
        {'id': 'golpe_torto', 'nome': 'Golpe Torto', 'tipo': 'habilidade'},
      ],
    }));
    expect((denovo.novas, denovo.atualizadas), (0, 1));
    expect(await r.habilidades(), hasLength(1));
  });

  test('os exemplos de docs/exemplos importam, em JSON e em XML, com o mesmo conteúdo', () async {
    final r = repo(lerSemCatalogo);
    final json = await r.importar('catalogo-da-mesa.json', File('docs/exemplos/catalogo-da-mesa.json').readAsStringSync());
    expect((json.novas, json.atualizadas), (11, 0));
    final resumo = await r.resumo();
    expect((resumo.habilidades, resumo.qualidades, resumo.itens, resumo.artefatos, resumo.racas), (4, 1, 4, 1, 1));
    // O XML traz as mesmas entradas: só atualiza.
    final xml = await r.importar('catalogo-da-mesa.xml', File('docs/exemplos/catalogo-da-mesa.xml').readAsStringSync());
    expect((xml.novas, xml.atualizadas), (0, 11));
    expect((await r.artefatos()).single.poderes.single.nome, 'Luar');
    final raca = (await r.racas()).single;
    expect(raca.fixas, ['amigo_dos_corvos', 'divida_com_o_bando']);
    expect(raca.opcionais, ['olho_de_rastreador']);
    expect(raca.caseira, isTrue);
  });

  test('sem catálogo não há raças; a raça cadastrada à mão fica no catálogo como caseira', () async {
    final r = repo(lerSemCatalogo);
    expect(await r.racas(), isEmpty);
    await r.salvarRaca(const Raca(id: 'caseira_povo_do_vale', nome: 'Povo do Vale', opcionais: ['x'], caseira: true));
    final lida = (await r.raca('caseira_povo_do_vale'))!;
    expect(lida.opcionais, ['x']);
    expect(lida.caseira, isTrue);
    expect((await r.resumo()).racas, 1);
  });

  test('cadastro manual com o nome de uma entrada existente atualiza essa entrada', () async {
    final r = repo(lerCatalogoDeTeste);
    await r.importar('x.json', jsonEncode({
      'habilidades': [
        {'id': 'saber_antigo_da_mesa', 'nome': 'Saber Antigo', 'tipo': 'habilidade'},
      ],
    }));
    await r.salvarHabilidade(const Habilidade(id: 'saber_antigo', nome: 'Saber Antigo', tipo: TipoHabilidade.habilidade, pagina: 9));
    final hs = (await r.habilidades()).where((h) => h.nome == 'Saber Antigo').toList();
    expect(hs.single.id, 'saber_antigo_da_mesa');
    expect(hs.single.pagina, 9);
  });
}
