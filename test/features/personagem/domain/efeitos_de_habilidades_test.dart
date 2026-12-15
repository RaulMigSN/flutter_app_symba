import 'package:flutter_app_symba/core/dado.dart';
import 'package:flutter_app_symba/core/resultado.dart';
import 'package:flutter_app_symba/features/compendio/domain/entities/enums.dart';
import 'package:flutter_app_symba/features/compendio/domain/entities/habilidade.dart';
import 'package:flutter_app_symba/features/compendio/domain/entities/item.dart';
import 'package:flutter_app_symba/features/personagem/domain/entities/personagem.dart';
import 'package:flutter_app_symba/features/personagem/domain/entities/posses.dart';
import 'package:flutter_app_symba/features/personagem/domain/entities/saude_e_anotacoes.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixtures.dart';

Habilidade _h(String id, [TipoHabilidade tipo = TipoHabilidade.habilidade]) =>
    Habilidade(id: id, nome: id, tipo: tipo);

/// Tilda (Astuto 13, Rápido 11, Vigilante 9, Vigoroso 10) com as
/// habilidades dadas, sem gastar Experiência.
Personagem com(Map<String, NivelHabilidade> hs, {String? escolha}) => novoPersonagem().copyWith(
      habilidades: [
        for (final MapEntry(:key, :value) in hs.entries)
          HabilidadeAprendida(_h(key), value, escolha: key == 'atributo_excepcional' ? escolha : null),
      ],
    );

const _n = NivelHabilidade.novato, _a = NivelHabilidade.adepto;

final armaduraLeve = Armadura(id: 'leve', nome: 'Armadura leve', peso: PesoArmadura.leve);
final armaduraMedia = Armadura(id: 'media', nome: 'Armadura média', peso: PesoArmadura.media);
const espada = Arma(id: 'espada', nome: 'Espada', categoria: CategoriaArma.umaMao, dano: Dado(1, 8));
const escudo = Arma(id: 'escudo', nome: 'Escudo', categoria: CategoriaArma.escudo, dano: Dado.d4());
const bordao = Arma(id: 'bordao', nome: 'Bordão', categoria: CategoriaArma.longa, dano: Dado(1, 6));

Personagem equipado(Personagem p, List<Item> itens) {
  var r = p;
  for (final (i, item) in itens.indexed) {
    r = r.adicionarItem(item, novoId: 'i$i').equipar('i$i').valor;
  }
  return r;
}

void main() {
  test('Atributo Excepcional pede o atributo e soma em tudo o que depende dele', () {
    const ae = Habilidade(id: 'atributo_excepcional', nome: 'Atributo Excepcional', tipo: TipoHabilidade.habilidade);
    expect(novoPersonagem().aprender(ae, agora: agora), isA<Falha<Personagem>>());
    final p = novoPersonagem().aprender(ae, agora: agora, escolha: 'vigoroso').valor;
    expect(p.atributosEfetivos.vigoroso, 11);
    expect(p.atributos.vigoroso, 10);
    expect(p.vitalidadeMaxima, 11);
    expect(com({'atributo_excepcional': _a}, escolha: 'vigoroso').vitalidadeMaxima, 12);
  });

  test('Atributo Excepcional: uma compra por atributo, cada uma com seu nível', () {
    const ae = Habilidade(id: 'atributo_excepcional', nome: 'Atributo Excepcional', tipo: TipoHabilidade.habilidade);
    final p = novoPersonagem()
        .aprender(ae, agora: agora, escolha: 'vigoroso')
        .then((p) => p.aprender(ae, agora: agora, escolha: 'rapido'))
        .then((p) => p.evoluir('atributo_excepcional:rapido', agora: agora))
        .valor;
    expect(p.atributosExcepcionais.map((h) => h.chave),
        ['atributo_excepcional:vigoroso', 'atributo_excepcional:rapido']);
    expect(p.atributosEfetivos.vigoroso, 11);
    expect(p.atributosEfetivos.rapido, 13);
    expect(p.habilidade('atributo_excepcional:vigoroso')!.nivel, _n);
    expect(p.aprender(ae, agora: agora, escolha: 'vigoroso'), isA<Falha<Personagem>>());
  });

  test('Façanha de Força: Vitalidade [Vigoroso +5], Limiar de Dor igual', () {
    final p = com({'facanha_de_forca': _n});
    expect(p.vitalidadeMaxima, 15);
    expect(p.limiarDeDor, novoPersonagem().limiarDeDor);
  });

  test('Herança Natural: Limiar de Dor −1 a cada 2 de corrupção; em 0, morre', () {
    var p = com({'heranca_natural': _n});
    expect(p.limiarDeDor, 5);
    p = p.sofrerCorrupcaoPermanente(4);
    expect(p.limiarDeDor, 3);
    p = p.sofrerCorrupcaoPermanente(6);
    expect(p.limiarDeDor, 0);
    expect(p.estado, EstadoDeSaude.morto);
  });

  test('Morto-Vivo não usa Limiar de Dor', () {
    expect(com({'morto_vivo': _n}).usaLimiarDeDor, isFalse);
    expect(novoPersonagem().usaLimiarDeDor, isTrue);
  });

  test('Tático e Sexto Sentido Adepto trocam o atributo da Defesa pelo maior', () {
    expect(com({'tatico': _n}).defesa, 11);
    final tatico = com({'tatico': _a});
    expect(tatico.atributoDeDefesa.nome, 'Astuto');
    expect(tatico.defesa, 13);
    // Vigilante 9 é menor que Rápido 11: continua Rápido.
    expect(com({'sexto_sentido': _a}).atributoDeDefesa.nome, 'Rápido');
  });

  test('Robusto: Defesa [Rápido −3] no Adepto, dado extra e só armadura leve', () {
    final p = com({'robusto': _a});
    expect(p.defesa, 11 - 3);
    expect(p.protecao.toString(), '1D6');
    expect(p.danoExtraDeRobusto.toString(), '1D6');
    expect(p.adicionarItem(armaduraMedia, novoId: 'm').equipar('m'), isA<Falha<Personagem>>());
    expect(equipado(p, [armaduraLeve]).protecao.toString(), '1D4+1D6');
  });

  test('Homem-de-Armas: Novato sobe a armadura um passo; Adepto ignora a Obstrutiva', () {
    final novato = equipado(com({'homem_de_armas': _n}), [armaduraMedia]);
    expect(novato.protecao.toString(), '1D8');
    expect(novato.defesa, 11 - 3);
    expect(equipado(com({'homem_de_armas': _a}), [armaduraMedia]).defesa, 11);
  });

  test('Combatente de Escudo: +2 de Defesa e dano um passo acima, mas não com broquel', () {
    final p = equipado(com({'combatente_de_escudo': _n}), [espada, escudo]);
    expect(p.defesa, 11 + 2);
    expect(p.danoDe(espada).toString(), '1D10');
    const broquel = Arma(
      id: 'broquel',
      nome: 'Broquel',
      categoria: CategoriaArma.escudo,
      dano: Dado.d4(),
      qualidades: [Qualidade(id: Qualidade.flexivel, nome: 'Flexível')],
    );
    final comBroquel = equipado(com({'combatente_de_escudo': _n}), [espada, broquel]);
    expect(comBroquel.defesa, 11 + 1);
    expect(comBroquel.danoDe(espada).toString(), '1D8');
  });

  test('Atirador, Arremessar Aço, Empunhadura Dupla e Haste sobem o dado um passo', () {
    const projetil = Arma(id: 'projetil_leve', nome: 'Projétil leve', categoria: CategoriaArma.projetil, dano: Dado(1, 8));
    const arbalesta =
        Arma(id: 'projetil_pesado', nome: 'Projétil pesado', categoria: CategoriaArma.projetil, dano: Dado(1, 10, bonus: 1));
    const funda = Arma(id: 'funda', nome: 'Funda', categoria: CategoriaArma.projetil, dano: Dado(1, 6));
    const faca = Arma(id: 'faca', nome: 'Faca', categoria: CategoriaArma.arremesso, dano: Dado(1, 6));
    const acha = Arma(id: 'arma_pesada', nome: 'Arma pesada', categoria: CategoriaArma.pesada, dano: Dado(1, 10));
    final atirador = com({'atirador': _n});
    expect(atirador.danoDe(projetil).toString(), '1D10');
    expect(atirador.danoDe(arbalesta).toString(), '1D12+1');
    expect(atirador.danoDe(funda).toString(), '1D6');
    expect(atirador.passosDeDano(projetil), [('atirador', 1)]);
    expect(atirador.danoDe(faca).toString(), '1D6');
    expect(com({'arremessar_aco': _n}).danoDe(faca).toString(), '1D8');
    expect(com({'forca_da_empunhadura_dupla': _n}).danoDe(acha).toString(), '1D12');
    expect(com({'maestria_em_armas_de_haste': _n}).danoDe(bordao).toString(), '1D8');
    expect(novoPersonagem().passosDeDano(projetil), isEmpty);
  });

  test('habilidade importada com outro id, mas com o nome certo, ainda sobe o passo', () {
    const projetil = Arma(id: 'projetil_leve', nome: 'Projétil leve', categoria: CategoriaArma.projetil, dano: Dado(1, 8));
    const punhos = Arma(id: 'punhos', nome: 'Desarmado', categoria: CategoriaArma.desarmado, dano: Dado(1, 4));
    Personagem comNome(String id, String nome, NivelHabilidade nivel, [TipoHabilidade tipo = TipoHabilidade.habilidade]) =>
        novoPersonagem().copyWith(habilidades: [HabilidadeAprendida(Habilidade(id: id, nome: nome, tipo: tipo), nivel)]);

    final atirador = comNome('atirador_novato', 'Atirador', _n);
    expect(atirador.danoDe(projetil).toString(), '1D10');
    expect(atirador.passosDeDano(projetil), [('Atirador', 1)]);
    // Os passos do traço Arma Natural seguem o nível, também pelo nome.
    final garras = comNome('garras_e_presas', 'Arma Natural', _a, TipoHabilidade.traco);
    expect(garras.danoDe(punhos).toString(), '1D8');
    // Um nome diferente não é confundido com a regra.
    expect(comNome('atirador_de_elite', 'Atirador de Elite', _n).danoDe(projetil).toString(), '1D8');
    // A lista de habilidades continua comparando só o id.
    expect(atirador.habilidade('atirador'), isNull);
  });

  test('Lança de Cavalaria com escudo: sem Combatente de Escudo, ainda vale a Haste', () {
    const lanca = Arma(
      id: 'lanca',
      nome: 'Lança de Cavalaria',
      categoria: CategoriaArma.umaMao,
      dano: Dado(1, 8),
      qualidades: [Qualidade(id: Qualidade.longa, nome: 'Longa')],
    );
    final p = equipado(com({'maestria_em_armas_de_haste': _n}), [lanca, escudo]);
    expect(p.danoDe(lanca).toString(), '1D10');
    expect(p.passosDeDano(lanca), [('maestria_em_armas_de_haste', 1)]);
  });

  test('Desarmado: Arma Natural sobe um passo por nível e soma com Guerreiro Natural', () {
    const soco = Arma(id: 'soco', nome: 'Ataque desarmado', categoria: CategoriaArma.desarmado, dano: Dado.d4());
    expect(com({'arma_natural': _n}).danoDe(soco).toString(), '1D6');
    expect(com({'arma_natural': NivelHabilidade.mestre}).danoDe(soco).toString(), '1D10');
    expect(com({'guerreiro_natural': _n}).danoDe(soco).toString(), '1D6');
    final ambos = com({'arma_natural': _a, 'guerreiro_natural': _n});
    expect(ambos.danoDe(soco).toString(), '1D10');
    expect(ambos.passosDeDano(soco), [('arma_natural', 2), ('guerreiro_natural', 1)]);
  });

  test('Luta de Cajado: +2 com cajado; Dança do Manto: +1 com a mão livre', () {
    expect(equipado(com({'luta_de_cajado': _n}), [bordao]).defesa, 13);
    expect(equipado(com({'danca_do_manto': _n}), [espada]).defesa, 12);
    expect(equipado(com({'danca_do_manto': _n}), [espada, escudo]).defesa, 12); // escudo +1, sem mão livre
  });

  test('Armadurado: proteção natural fixa e nenhuma armadura por cima', () {
    final p = com({'armadurado': _a});
    expect(p.protecao.toString(), '3');
    expect(p.adicionarItem(armaduraLeve, novoId: 'l').equipar('l'), isA<Falha<Personagem>>());
  });

  test('Instinto de Sobrevivência Adepto: +1D4 permanente na Armadura', () {
    expect(com({'instinto_de_sobrevivencia': _n}).protecao.nenhuma, isTrue);
    expect(com({'instinto_de_sobrevivencia': _a}).protecao.toString(), '1D4');
  });
}
