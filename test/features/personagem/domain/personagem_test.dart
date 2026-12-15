import 'package:flutter_app_symba/core/dinheiro.dart';
import 'package:flutter_app_symba/core/resultado.dart';
import 'package:flutter_app_symba/features/compendio/domain/entities/enums.dart';
import 'package:flutter_app_symba/features/compendio/domain/entities/habilidade.dart';
import 'package:flutter_app_symba/features/personagem/domain/entities/personagem.dart';
import 'package:flutter_app_symba/features/personagem/domain/entities/posses.dart';
import 'package:flutter_app_symba/features/personagem/domain/entities/raca_e_arquetipo.dart';
import 'package:flutter_app_symba/features/personagem/domain/entities/saude_e_anotacoes.dart';
import 'package:flutter_app_symba/features/personagem/domain/rules/regras_symbaroum.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixtures.dart';

String erro(Resultado r) => (r as Falha).mensagem;

void main() {
  group('Regras básicas', () {
    test('vitalidade nunca abaixo de 10; limiares arredondam para cima', () {
      expect(RegrasSymbaroum.vitalidadeMaxima(7), 10);
      expect(RegrasSymbaroum.vitalidadeMaxima(13), 13);
      expect(RegrasSymbaroum.limiarDeDor(7), 4); // usa o Vigoroso real
      expect(RegrasSymbaroum.limiarDeDor(11), 6); // Vigoroso 11 → 6
      expect(RegrasSymbaroum.limiarDeCorrupcao(15), 8);
    });

    test('custos de XP: 10, +20, +30; dádiva 5; fardo dá 5', () {
      expect(RegrasSymbaroum.custoParaAprender(TipoHabilidade.habilidade), 10);
      expect(RegrasSymbaroum.custoParaEvoluir(NivelHabilidade.adepto), 20);
      expect(RegrasSymbaroum.custoParaEvoluir(NivelHabilidade.mestre), 30);
      expect(RegrasSymbaroum.custoAcumulado(NivelHabilidade.mestre), 60);
      expect(RegrasSymbaroum.custoParaAprender(TipoHabilidade.dadiva), 5);
      expect(RegrasSymbaroum.custoParaAprender(TipoHabilidade.fardo), -5);
    });
  });

  group('Criação', () {
    test('começa com vitalidade cheia, 5 táleres e 50 de Experiência', () {
      final p = novoPersonagem();
      expect(p.vitalidadeAtual, 10);
      expect(p.vitalidadeMaxima, 10);
      expect(p.limiarDeDor, 5);
      expect(p.limiarDeCorrupcao, 8);
      expect(p.dinheiro, Dinheiro.inicial);
      expect(p.experiencia.disponivel, 50);
    });

    test('recusa atributos fora das regras de criação', () {
      final r = Personagem.criar(
        id: 'x',
        jogadorId: 'j',
        nome: 'Teste',
        raca: povoDoVale,
        atributos: atributosTilda.copyWith(discreto: 4, rapido: 15),
        agora: agora,
      );
      expect(r.ok, isFalse);
      expect(erro(r), contains('entre 5 e 15'));
      expect(erro(r), contains('Só um atributo'));
      expect(erro(r), contains('soma'));
    });

    test('recusa nome vazio', () {
      final r = Personagem.criar(
          id: 'x', jogadorId: 'j', nome: '  ', raca: povoDoVale, atributos: atributosTilda, agora: agora);
      expect(erro(r), contains('nome'));
    });
  });

  group('Vitalidade', () {
    test('dano e cura ficam entre 0 e o máximo', () {
      final p = novoPersonagem().sofrerDano(7);
      expect(p.vitalidadeAtual, 3);
      expect(p.sofrerDano(20).vitalidadeAtual, 0);
      expect(p.sofrerDano(20).morrendo, isTrue);
      expect(p.curar(50).vitalidadeAtual, 10);
    });

    test('mudar atributos não devolve a vitalidade perdida', () {
      final ferido = novoPersonagem().sofrerDano(4); // 6/10
      final maisForte = ferido.alterarAtributos(atributosTilda.copyWith(vigoroso: 13));
      expect(maisForte.vitalidadeMaxima, 13);
      expect(maisForte.vitalidadeAtual, 6);
    });
  });

  group('Corrupção', () {
    test('marcado ao atingir o limiar com corrupção permanente', () {
      final p = novoPersonagem().sofrerCorrupcaoPermanente(7);
      expect(p.marcado, isFalse);
      expect(p.sofrerCorrupcaoPermanente(1).marcado, isTrue);
    });

    test('abominação quando a corrupção total passa do Resoluto', () {
      final p = novoPersonagem().sofrerCorrupcaoPermanente(10).sofrerCorrupcaoTemporaria(5);
      expect(p.corrupcao.total, 15);
      expect(p.abominacao, isFalse);
      expect(p.sofrerCorrupcaoTemporaria(1).abominacao, isTrue);
    });

    test('fim de cena limpa só a temporária', () {
      final p = novoPersonagem().sofrerCorrupcaoPermanente(2).sofrerCorrupcaoTemporaria(3).encerrarCena();
      expect(p.corrupcao.permanente, 2);
      expect(p.corrupcao.temporaria, 0);
    });
  });

  group('Habilidades', () {
    test('aprender custa 10 e evoluir custa 20 e 30', () {
      var p = novoPersonagem().aprender(acrobacias, agora: agora).valor;
      expect(p.experiencia.disponivel, 40);
      p = p.evoluir('acrobacias', agora: agora).valor;
      expect(p.habilidade('acrobacias')!.nivel, NivelHabilidade.adepto);
      expect(p.experiencia.disponivel, 20);
      p = p.ganharExperiencia(10, motivo: 'Aventura', agora: agora).valor;
      p = p.evoluir('acrobacias', agora: agora).valor;
      expect(p.habilidade('acrobacias')!.nivel, NivelHabilidade.mestre);
      expect(p.experiencia.disponivel, 0);
      expect(erro(p.evoluir('acrobacias', agora: agora)), contains('Mestre'));
    });

    test('duas Novato e uma Adepto gastam exatamente os 50 iniciais', () {
      final p = novoPersonagem()
          .aprender(acrobacias, agora: agora)
          .then((p) => p.aprender(bruxaria, agora: agora))
          .then((p) => p.aprender(metamorfose, agora: agora))
          .then((p) => p.evoluir('bruxaria', agora: agora))
          .valor;
      expect(p.experiencia.disponivel, 0);
      expect(p.experiencia.totalGasto, 50);
    });

    test('recusa sem Experiência suficiente e não repete habilidade', () {
      final p = novoPersonagem().aprender(acrobacias, agora: agora).valor;
      expect(erro(p.aprender(acrobacias, agora: agora)), contains('já tem'));
      final pobre = p.evoluir('acrobacias', agora: agora).then((x) => x.evoluir('acrobacias', agora: agora));
      expect(erro(pobre), contains('Experiência insuficiente'));
    });

    test('poder fora da tradição dá 1 de corrupção permanente', () {
      final p = novoPersonagem().aprender(raioDeFogo, agora: agora).valor;
      expect(p.corrupcao.permanente, 1);
    });

    test('poder da própria tradição não corrompe', () {
      final p = novoPersonagem()
          .aprender(bruxaria, agora: agora)
          .then((p) => p.aprender(metamorfose, agora: agora))
          .valor;
      expect(p.tradicoes, {Tradicao.bruxaria});
      expect(p.corrupcao.permanente, 0);
    });

    test('dádiva custa 5, fardo dá 5, e o fardo não tem níveis', () {
      var p = novoPersonagem().aprender(contatos, agora: agora).valor;
      expect(p.experiencia.disponivel, 45);
      p = p.aprender(paria, agora: agora).valor;
      expect(p.experiencia.disponivel, 50);
      expect(p.experiencia.totalGanho, 55);
      expect(erro(p.evoluir('paria', agora: agora)), contains('não tem níveis'));
    });

    test('dádivas e fardos podem ser desligados', () {
      final p = novoPersonagem(regras: const RegrasDaCampanha(dadivasEFardos: false));
      expect(erro(p.aprender(contatos, agora: agora)), contains('desligados'));
    });
  });

  group('Equipamento e Defesa', () {
    Personagem comItens() => novoPersonagem()
        .adicionarItem(espada, novoId: 'i1')
        .adicionarItem(adaga, novoId: 'i2')
        .adicionarItem(machadoDuplo, novoId: 'i3')
        .adicionarItem(escudo, novoId: 'i4')
        .adicionarItem(armaduraLeve, novoId: 'i5')
        .adicionarItem(cotaDeMalha, novoId: 'i6');

    test('Defesa = Rápido − Obstrutiva + escudo', () {
      var p = comItens();
      expect(p.defesa, 11);
      p = p.equipar('i6').valor; // média, obstrutiva 3
      expect(p.defesa, 8);
      p = p.equipar('i4').valor; // escudo +1
      expect(p.defesa, 9);
    });

    test('só uma armadura vestida', () {
      final p = comItens().equipar('i5').valor;
      expect(erro(p.equipar('i6')), contains('Já veste'));
    });

    test('mãos: duas de uma mão cabem, pesada com escudo não', () {
      final duas = comItens().equipar('i1').then((p) => p.equipar('i2'));
      expect(duas.ok, isTrue);
      expect(erro(duas.valor.equipar('i4')), contains('Mãos ocupadas'));
      final escudoEPesada = comItens().equipar('i4').then((p) => p.equipar('i3'));
      expect(erro(escudoEPesada), contains('Mãos ocupadas'));
    });

    test('itens comuns acumulam quantidade e não são equipáveis', () {
      final p = novoPersonagem()
          .adicionarItem(corda, novoId: 'c1')
          .adicionarItem(corda, novoId: 'c2', quantidade: 2);
      expect(p.inventario, hasLength(1));
      expect(p.inventario.single.quantidade, 3);
      expect(erro(p.equipar('c1')), contains('não pode ser equipado'));
      expect(p.removerItem('c1', quantidade: 1).inventario.single.quantidade, 2);
    });

  });

  group('Artefatos e dinheiro', () {
    test('vínculo com Experiência gasta 1 XP', () {
      final p = novoPersonagem()
          .adicionarArtefato(aguaDoCrepusculo, novoId: 'a1')
          .vincularArtefato('a1', forma: FormaVinculo.experiencia, agora: agora)
          .valor;
      expect(p.artefatos.single.vinculado, isTrue);
      expect(p.experiencia.disponivel, 49);
      expect(p.corrupcao.permanente, 0);
    });

    test('vínculo com Corrupção dá 1 permanente e não repete', () {
      final p = novoPersonagem()
          .adicionarArtefato(aguaDoCrepusculo, novoId: 'a1')
          .vincularArtefato('a1', forma: FormaVinculo.corrupcao, agora: agora)
          .valor;
      expect(p.corrupcao.permanente, 1);
      expect(p.experiencia.disponivel, 50);
      expect(erro(p.vincularArtefato('a1', forma: FormaVinculo.experiencia, agora: agora)),
          contains('já está vinculado'));
    });

    test('não gasta mais do que tem', () {
      final p = novoPersonagem();
      expect(p.gastar(const Dinheiro.de(taleres: 3)).valor.dinheiro, const Dinheiro.de(taleres: 2));
      expect(erro(p.gastar(const Dinheiro.de(taleres: 6))), contains('insuficiente'));
    });
  });

  group('Vida e anotações', () {
    test('Vitalidade 0 desmaia; cura acorda; tudo fica no histórico', () {
      var p = novoPersonagem().sofrerDano(20, motivo: 'Queda', agora: agora);
      expect(p.estado, EstadoDeSaude.desmaiado);
      expect(p.morrendo, isTrue);
      p = p.curar(2, agora: agora);
      expect(p.estado, EstadoDeSaude.consciente);
      expect(p.registrosDeVida.map((r) => (r.variacao, r.vitalidade, r.motivo)),
          [(-10, 0, 'Queda'), (2, 2, 'Cura')]);
    });

    test('morto não sofre dano nem cura até voltar', () {
      final morto = novoPersonagem().sofrerDano(20).marcarEstado(EstadoDeSaude.morto, agora: agora);
      expect(morto.curar(5).vitalidadeAtual, 0);
      final vivo = morto.marcarEstado(EstadoDeSaude.consciente, agora: agora);
      expect(vivo.vitalidadeAtual, 1);
      expect(vivo.registrosDeVida.last.motivo, 'Voltou à vida');
    });

    test('ajuste vai a um valor exato dentro do máximo', () {
      final p = novoPersonagem().definirVitalidade(4, agora: agora);
      expect(p.vitalidadeAtual, 4);
      expect(p.definirVitalidade(99).vitalidadeAtual, p.vitalidadeMaxima);
    });

    test('anotações: cria, edita, remove; vazia é recusada', () {
      final a = Anotacao(id: 'n1', titulo: 'Pista', texto: 'A chave está no poço', atualizadaEm: agora);
      var p = novoPersonagem().salvarAnotacao(a).valor;
      p = p.salvarAnotacao(Anotacao(id: 'n1', titulo: 'Pista', texto: 'Era no moinho', atualizadaEm: agora)).valor;
      expect(p.anotacoes.single.texto, 'Era no moinho');
      expect(p.removerAnotacao('n1').anotacoes, isEmpty);
      expect(p.salvarAnotacao(Anotacao(id: 'n2', titulo: ' ', texto: '', atualizadaEm: agora)),
          isA<Falha<Personagem>>());
    });
  });

  group('Dádivas e Fardos', () {
    const apostador = Habilidade(
        id: 'sortudo', nome: 'Sortudo', tipo: TipoHabilidade.dadiva, acumulavel: true);
    const memoria = Habilidade(id: 'memoria_de_pedra', nome: 'Memória de Pedra', tipo: TipoHabilidade.dadiva);

    Personagem anao({RegrasDaCampanha regras = const RegrasDaCampanha()}) => Personagem.criar(
          id: 'a1',
          jogadorId: 'j1',
          nome: 'Torvi',
          raca: gentesDaPedra,
          atributos: atributosTilda,
          agora: agora,
          regras: regras,
          concessoesRaciais: [memoria, paria],
        ).valor;

    test('raça concede dádiva e fardo de graça; Pária dá 5 de Experiência', () {
      final p = anao();
      expect(p.dadivas.single.daRaca, isTrue);
      expect(p.fardos.single.habilidade.id, 'paria');
      expect(p.experiencia.disponivel, 55);
    });

    test('sem a regra opcional, o fardo da raça não dá Experiência', () {
      final p = anao(regras: const RegrasDaCampanha(dadivasEFardos: false));
      expect(p.fardos, hasLength(1));
      expect(p.experiencia.disponivel, 50);
    });

    Resultado<Personagem> cambiante(List<Habilidade> opcionais) => Personagem.criar(
          id: 'c1',
          jogadorId: 'j1',
          nome: 'Miro',
          raca: filhosDaBruma,
          atributos: atributosTilda,
          agora: agora,
          opcionaisRaciais: opcionais,
        );

    test('traço da raça é opcional e custa uma habilidade na criação', () {
      const pele = Habilidade(id: 'pele_de_casca', nome: 'Pele de Casca', tipo: TipoHabilidade.traco);
      expect(cambiante([]).valor.habilidades, isEmpty);
      final p = cambiante([pele]).valor;
      expect(p.habilidade('pele_de_casca')!.daRaca, isTrue);
      expect(p.experiencia.disponivel, 40);
    });

    test('a raça pode ligar uma habilidade comum, que custa 10 XP na criação', () {
      const olho = Habilidade(id: 'olho_de_rastreador', nome: 'Olho de Rastreador', tipo: TipoHabilidade.habilidade);
      final p = cambiante([olho]).valor;
      expect(p.habilidade('olho_de_rastreador')!.daRaca, isTrue);
      expect(p.experiencia.disponivel, 40);
    });

    test('não compra traço opcional de outra raça', () {
      const casco = Habilidade(id: 'casco_duro', nome: 'Casco Duro', tipo: TipoHabilidade.traco);
      expect(erro(cambiante([casco])), contains('não pode comprar Casco Duro'));
    });

    test('poder que a raça aprende sem corrupção não corrompe ela, mas corrompe os outros', () {
      const eco = Habilidade(
          id: 'eco_da_pedra', nome: 'Eco da Pedra', tipo: TipoHabilidade.poderMistico, tradicoes: [Tradicao.feiticaria]);
      final a = Personagem.criar(
        id: 'a2',
        jogadorId: 'j1',
        nome: 'Torvi',
        raca: gentesDaPedra,
        atributos: atributosTilda,
        agora: agora,
        opcionaisRaciais: [eco],
      ).valor;
      expect(a.corrupcao.permanente, 0);
      expect(novoPersonagem().aprender(eco, agora: agora).valor.corrupcao.permanente, 1);
    });

    test('Laço de Sangue compra traços das raças do catálogo', () {
      const laco = Habilidade(id: 'laco_de_sangue', nome: 'Laço de Sangue', tipo: TipoHabilidade.dadiva);
      const pele = Habilidade(id: 'pele_de_casca', nome: 'Pele de Casca', tipo: TipoHabilidade.traco);
      final p = novoPersonagem().aprender(laco, agora: agora).valor;
      expect(erro(p.aprender(pele, agora: agora)), contains('Só pela raça'));
      expect(p.aprender(pele, agora: agora, tracosDeRacas: {...filhosDaBruma.opcionais}), isA<Sucesso<Personagem>>());
    });

    test('dádiva acumulável sobe de +1 a +3 por 5 de Experiência', () {
      var p = novoPersonagem().aprender(apostador, agora: agora).valor;
      expect(p.experiencia.disponivel, 45);
      p = p.evoluir('sortudo', agora: agora).valor;
      p = p.evoluir('sortudo', agora: agora).valor;
      expect(p.habilidade('sortudo')!.bonus, 3);
      expect(p.experiencia.disponivel, 35);
      expect(erro(p.evoluir('sortudo', agora: agora)), contains('+3'));
    });

    test('dádiva comum não acumula', () {
      final p = novoPersonagem().aprender(contatos, agora: agora).valor;
      expect(erro(p.evoluir('contatos', agora: agora)), contains('não tem níveis'));
    });

    test('não deixa combinar dádivas e fardos que se contradizem', () {
      const pesLeves = Habilidade(id: 'pes_leves', nome: 'Pés Leves', tipo: TipoHabilidade.dadiva);
      const lento = Habilidade(id: 'lento', nome: 'Lento', tipo: TipoHabilidade.fardo);
      final p = novoPersonagem().aprender(pesLeves, agora: agora).valor;
      expect(erro(p.aprender(lento, agora: agora)), contains('Não combina com Pés Leves'));
      const privilegiado = Habilidade(id: 'privilegiado', nome: 'Privilegiado', tipo: TipoHabilidade.dadiva);
      expect(erro(anao().aprender(privilegiado, agora: agora)), contains('Pária'));
    });

    test('Sangue Negro exige Bestial e libera traços monstruosos', () {
      const sangue = Habilidade(id: 'sangue_negro', nome: 'Sangue Negro', tipo: TipoHabilidade.dadiva);
      const bestial = Habilidade(id: 'bestial', nome: 'Bestial', tipo: TipoHabilidade.fardo);
      const asas = Habilidade(id: 'asas', nome: 'Asas', tipo: TipoHabilidade.tracoMonstruoso);
      var p = novoPersonagem();
      expect(erro(p.aprender(sangue, agora: agora)), contains('Exige o fardo Bestial'));
      expect(erro(p.aprender(asas, agora: agora)), contains('Só pela raça'));
      p = p.aprender(bestial, agora: agora).valor.aprender(sangue, agora: agora).valor;
      expect(p.aprender(asas, agora: agora), isA<Sucesso<Personagem>>());
    });

    test('habilidade exclusiva exige o arquétipo ou a ocupação', () {
      const blindado = Habilidade(
          id: 'escudo_de_fe', nome: 'Escudo de Fé', tipo: TipoHabilidade.habilidade, restritoA: 'Guardião');
      const facanha = Habilidade(
          id: 'facanha_de_forca', nome: 'Façanha de Força', tipo: TipoHabilidade.arquetipica, restritoA: 'Guerreiro');
      final p = novoPersonagem();
      expect(erro(p.aprender(blindado, agora: agora)), contains('Só para a ocupação Guardião'));
      final templaria = p.editarDados(ocupacao: 'Guardiã do Templo').valor;
      expect(templaria.aprender(blindado, agora: agora), isA<Sucesso<Personagem>>());
      expect(erro(p.aprender(facanha, agora: agora)), contains('arquétipo Guerreiro'));
      final guerreiro = p.editarDados(arquetipo: Arquetipo.guerreiro).valor;
      expect(guerreiro.aprender(facanha, agora: agora), isA<Sucesso<Personagem>>());
      expect(RegrasSymbaroum.ocupacaoConfere('Ferreiro Velho', 'Ferreira Velha'), isTrue);
      expect(RegrasSymbaroum.ocupacaoConfere('Caçador de bruxas', 'Guardião'), isFalse);
    });

    test('Pária começa com 5 xelins e Privilegiado com 50 táleres', () {
      expect(anao().dinheiro, const Dinheiro.de(xelins: 5));
      const privilegiado = Habilidade(id: 'privilegiado', nome: 'Privilegiado', tipo: TipoHabilidade.dadiva);
      final rico = Personagem.criar(
        id: 'r1',
        jogadorId: 'j1',
        nome: 'Odila',
        raca: povoDoVale,
        atributos: atributosTilda,
        agora: agora,
        concessoesRaciais: [privilegiado],
      ).valor;
      expect(rico.dinheiro, const Dinheiro.de(taleres: 50));
    });

    test('avisa acima do recomendado', () {
      var p = novoPersonagem();
      for (final (i, n) in ['a', 'b', 'c', 'd'].indexed) {
        p = p.aprender(Habilidade(id: n, nome: n, tipo: TipoHabilidade.dadiva), agora: agora).valor;
        expect(p.avisosDeDadivasEFardos, i < 3 ? isEmpty : hasLength(1));
      }
    });
  });
}
