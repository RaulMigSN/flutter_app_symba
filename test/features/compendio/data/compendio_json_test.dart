import 'dart:convert';
import 'dart:io';

import 'package:flutter_app_symba/core/dado.dart';
import 'package:flutter_app_symba/core/json_enum.dart';
import 'package:flutter_app_symba/features/compendio/data/arquivo_do_catalogo.dart';
import 'package:flutter_app_symba/features/compendio/data/compendio_json.dart';
import 'package:flutter_app_symba/features/compendio/domain/entities/enums.dart';
import 'package:flutter_app_symba/features/compendio/domain/entities/item.dart';
import 'package:flutter_app_symba/features/personagem/domain/entities/raca_e_arquetipo.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../fixtures/catalogo_de_teste.dart';

/// O catálogo completo fica fora do repositório. Sem ele, os testes que
/// conferem o conteúdo dos livros são pulados e o resto usa o catálogo de
/// teste.
final temCatalogoCompleto = File('assets/compendio/habilidades.json').existsSync();
final semCatalogo = temCatalogoCompleto ? false : 'catálogo completo ausente (assets/compendio)';

void main() {
  final itensJson = temCatalogoCompleto ? File('assets/compendio/itens.json').readAsStringSync() : itensDeTeste;
  final habilidadesJson =
      temCatalogoCompleto ? File('assets/compendio/habilidades.json').readAsStringSync() : habilidadesDeTeste;
  final itens = {for (final i in CompendioJson.lerItens(itensJson)) i.id: i};

  test('enums viram snake_case e voltam', () {
    expect(enumParaJson(TipoHabilidade.poderMistico), 'poder_mistico');
    expect(enumParaJson(CategoriaArma.umaMao), 'uma_mao');
    expect(enumDeJson(Tradicao.values, 'canto_do_troll'), Tradicao.cantoDoTroll);
    expect(() => enumDeJson(Tradicao.values, 'xamanismo'), throwsFormatException);
  });

  test('raça vai e volta do JSON, com a marca de caseira', () {
    const r = Raca(
      id: 'povo_do_vale',
      nome: 'Povo do Vale',
      descricao: 'Inventada.',
      fixas: ['a'],
      escolhaEntre: ['b', 'c'],
      opcionais: ['d'],
      semCorrupcao: ['d'],
      caseira: true,
    );
    final volta = CompendioJson.racaDeJson(CompendioJson.racaParaJson(r));
    expect(volta.fixas, ['a']);
    expect(volta.escolhaEntre, ['b', 'c']);
    expect(volta.opcionais, ['d']);
    expect(volta.semCorrupcao, ['d']);
    expect(volta.caseira, isTrue);
    expect(CompendioJson.racaDeJson({'id': 'x', 'nome': 'X'}).caseira, isFalse);
  });

  test('item personalizado faz ida e volta pelo JSON', () {
    final quals = {for (final q in CompendioJson.lerQualidades(itensJson)) q.id: q};
    final original = Armadura(
      id: 'colete',
      nome: 'Colete encantado',
      peso: PesoArmadura.leve,
      qualidades: [quals['flexivel']!],
      personalizado: true,
    );
    final volta = CompendioJson.itemDeJson(CompendioJson.itemParaJson(original), quals) as Armadura;
    expect(volta.nome, original.nome);
    expect(volta.obstrutiva, 0);
    expect(volta.personalizado, isTrue);
    expect(volta.qualidades.single.nome, 'Flexível');
  });
}
