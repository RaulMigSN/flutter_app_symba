import 'package:flutter_app_symba/core/dado.dart';
import 'package:flutter_app_symba/core/id_do_nome.dart';
import 'package:flutter_app_symba/features/compendio/data/arquivo_do_catalogo.dart';
import 'package:flutter_app_symba/features/compendio/data/compendio_json.dart';
import 'package:flutter_app_symba/features/compendio/domain/entities/enums.dart';
import 'package:flutter_app_symba/features/compendio/domain/entities/item.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../fixtures/catalogo_de_teste.dart';

void main() {
  test('JSON no formato do catálogo, com qualquer uma das listas', () {
    final a = ArquivoDoCatalogo.ler('itens.json', itensDeTeste);
    expect(a.de(TipoDeEntrada.qualidade), hasLength(3));
    expect(a.de(TipoDeEntrada.item), hasLength(4));
    expect(a.de(TipoDeEntrada.habilidade), isEmpty);
    expect(a.total, 7);
  });

  test('XML equivalente: atributos, textos, níveis, listas e poderes', () {
    const xml = '''
<catalogo>
  <habilidade id="olho_de_rastreador" nome="Olho de Rastreador" tipo="habilidade" fonte="Mesa" pagina="3">
    <descricao_geral>Rastros na lama.</descricao_geral>
    <nivel nivel="novato" acao="passiva">Segue pegadas frescas.</nivel>
    <nivel nivel="adepto" acao="ativa">Sabe quantos passaram.</nivel>
  </habilidade>
  <habilidades>
    <habilidade id="cura" nome="Cura" tipo="poder_mistico" tradicoes="teurgia, bruxaria"/>
  </habilidades>
  <qualidade id="equilibrada" nome="Equilibrada" bonus_defesa="1"/>
  <item id="machadinha_de_osso" tipo="arma" nome="Machadinha de Osso" categoria="uma_mao" dano="1D8" preco_ortegas="300" qualidades="equilibrada"/>
  <artefato id="anel" titulo="Anel" menor="true">
    <poder nome="Brilho" acao="livre" corrupcao="1D4">Ilumina.</poder>
  </artefato>
</catalogo>''';
    final a = ArquivoDoCatalogo.ler('meu-catalogo.XML', xml);
    final hs = [for (final j in a.de(TipoDeEntrada.habilidade)) CompendioJson.habilidadeDeJson(j)];
    expect(hs.map((h) => h.id), ['olho_de_rastreador', 'cura']);
    expect(hs.first.pagina, 3);
    expect(hs.first.descricaoGeral, 'Rastros na lama.');
    expect(hs.first.descricoes.map((d) => d.acao), [TipoAcao.passiva, TipoAcao.ativa]);
    expect(hs.last.tradicoes, [Tradicao.teurgia, Tradicao.bruxaria]);
    final quals = {for (final j in a.de(TipoDeEntrada.qualidade)) j['id'] as String: CompendioJson.qualidadeDeJson(j)};
    final machadinha = CompendioJson.itemDeJson(a.de(TipoDeEntrada.item).single, quals) as Arma;
    expect(machadinha.dano, const Dado.d8());
    expect(machadinha.preco.ortegas, 300);
    expect(machadinha.bonusDefesa, 1);
    final anel = CompendioJson.artefatoDeJson(a.de(TipoDeEntrada.artefato).single);
    expect(anel.menor, isTrue);
    expect(anel.poderes.single.descricao, 'Ilumina.');
    expect(anel.poderes.single.corrupcao, const Dado.d4());
  });

  test('erros explicam o que está errado e em qual entrada', () {
    Matcher erro(String trecho) =>
        throwsA(isA<FormatException>().having((e) => e.message, 'mensagem', contains(trecho)));
    expect(() => ArquivoDoCatalogo.deJson('{'), erro('JSON válido'));
    expect(() => ArquivoDoCatalogo.deJson('[]'), erro('objeto'));
    expect(() => ArquivoDoCatalogo.deJson('{"outra": []}'), erro('Nenhuma entrada'));
    expect(() => ArquivoDoCatalogo.deJson('{"habilidades": [{"id": "x", "nome": "X", "tipo": "magia"}]}'),
        erro('"x"'));
    expect(() => ArquivoDoCatalogo.deJson('{"itens": [{"id": "y", "nome": "Y", "tipo": "arma", "categoria": "longa", '
        '"dano": "muito"}]}'), erro('"y"'));
    expect(() => ArquivoDoCatalogo.deXml('<catalogo>'), erro('XML válido'));
    expect(() => ArquivoDoCatalogo.deXml('<livro/>'), erro('<catalogo>'));
    expect(() => ArquivoDoCatalogo.deXml('<catalogo><habilidade id="z" nome="Z" tipo="habilidade" pagina="dez"/></catalogo>'),
        erro('número inteiro'));
  });

  test('id a partir do nome, igual ao do catálogo', () {
    expect(idDoNome('Força da Empunhadura Dupla'), 'forca_da_empunhadura_dupla');
    expect(idDoNome('  Homem-de-Armas '), 'homem_de_armas');
    expect(idDoNome('Pés Leves!'), 'pes_leves');
    expect(idDoNome('???'), '');
  });
}
