import 'package:drift/native.dart';
import 'package:flutter_app_symba/core/dado.dart';
import 'package:flutter_app_symba/core/database/app_database.dart';
import 'package:flutter_app_symba/features/compendio/data/compendio_repository_impl.dart';
import 'package:flutter_app_symba/features/compendio/domain/entities/artefato.dart';
import 'package:flutter_app_symba/features/compendio/domain/entities/enums.dart';
import 'package:flutter_app_symba/features/personagem/data/personagem_repository_drift.dart';
import 'package:flutter_app_symba/features/personagem/domain/entities/perfil.dart';
import 'package:flutter_app_symba/features/personagem/domain/entities/personagem.dart';
import 'package:flutter_app_symba/features/personagem/domain/entities/posses.dart';
import 'package:flutter_app_symba/features/personagem/domain/entities/saude_e_anotacoes.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../fixtures/catalogo_de_teste.dart';
import '../domain/fixtures.dart';

void main() {
  late AppDatabase db;
  late CompendioRepositoryImpl compendio;
  late PersonagemRepositoryDrift repo;
  final momento = DateTime(2026, 12, 11, 21);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    compendio = CompendioRepositoryImpl(
      lerAsset: lerCatalogoDeTeste,
      db: db,
      agora: () => momento,
    );
    repo = PersonagemRepositoryDrift(db: db, compendio: compendio, agora: () => momento);
  });

  tearDown(() => db.close());

  const artefatoDoMestre = Artefato(
    id: 'agua',
    titulo: 'Amuleto da Lua Velha',
    personalizado: true,
    poderes: [PoderDeArtefato(nome: 'Luar', acao: TipoAcao.livre, corrupcao: Dado.d4())],
  );

  /// Um personagem com um pouco de tudo, montado com o catálogo de teste.
  Future<Personagem> fichaCompleta() async {
    final h = {for (final x in await compendio.habilidades()) x.id: x};
    final i = {for (final x in await compendio.itens()) x.id: x};
    await compendio.salvarArtefatoPersonalizado(artefatoDoMestre);
    return novoPersonagem()
        .copyWith(
          perfil: const Perfil(idade: 40, altura: 2.3, citacao: 'Você me ajudou, irei ajudar você'),
          estigmas: ['Olhos que brilham no escuro'],
        )
        .aprender(h['teurgia']!, agora: agora)
        .then((p) => p.aprender(h['mao_morna']!, agora: agora))
        .then((p) => p.evoluir('teurgia', agora: agora))
        .valor
        .adicionarItem(i['arma_de_uma_mao']!, novoId: 'inv1')
        .adicionarItem(i['escudo_de_bronze']!, novoId: 'inv2')
        .adicionarItem(i['gibao_acolchoado']!, novoId: 'inv3')
        .adicionarItem(i['cha_de_casca_amarga']!, novoId: 'inv4', quantidade: 3)
        .equipar('inv1')
        .then((p) => p.equipar('inv2'))
        .then((p) => p.equipar('inv3'))
        .valor
        .adicionarArtefato(artefatoDoMestre, novoId: 'art1')
        .vincularArtefato('art1', forma: FormaVinculo.corrupcao, agora: agora)
        .valor
        .sofrerDano(3, motivo: 'Garras do linnorme', agora: agora)
        .sofrerCorrupcaoTemporaria(2)
        .salvarAnotacao(Anotacao(id: 'n1', titulo: 'Dívida', texto: 'Devo 3 táleres ao Godrik', atualizadaEm: agora))
        .valor;
  }

  test('salva e lê de volta a ficha inteira', () async {
    final original = await fichaCompleta();
    await repo.salvar(original);
    final lido = (await repo.obter(original.id))!;

    expect(lido.nome, 'Tilda');
    expect(lido.atributos, original.atributos);
    expect(lido.vitalidadeAtual, 7);
    expect(lido.corrupcao, original.corrupcao);
    expect(lido.dinheiro, original.dinheiro);
    expect(lido.perfil.citacao, 'Você me ajudou, irei ajudar você');
    expect(lido.perfil.altura, 2.3);
    expect(lido.estigmas, ['Olhos que brilham no escuro']);
    expect(lido.experiencia.disponivel, original.experiencia.disponivel);
    expect(lido.experiencia.lancamentos.map((l) => l.descricao),
        original.experiencia.lancamentos.map((l) => l.descricao));
    expect(lido.habilidade('teurgia')!.nivel, NivelHabilidade.adepto);
    expect(lido.habilidade('mao_morna')!.habilidade.tradicoes, contains(Tradicao.teurgia));
    expect(lido.inventario, hasLength(4));
    expect(lido.inventario.firstWhere((i) => i.id == 'inv4').quantidade, 3);
    expect(lido.artefatos.single.vinculo, FormaVinculo.corrupcao);
    expect(lido.artefatos.single.artefato.poderes.single.corrupcao, const Dado.d4());
    // Regras recalculadas a partir do que foi lido:
    expect(lido.defesa, original.defesa);
    expect(lido.defesa, 11 - 1 + 2); // média Flexível; escudo de aço
    expect(lido.registrosDeVida.single.motivo, 'Garras do linnorme');
    expect(lido.registrosDeVida.single.variacao, -3);
    expect(lido.anotacoes.single.texto, 'Devo 3 táleres ao Godrik');
    expect(lido.estado, EstadoDeSaude.consciente);
  });

  test('guarda o estado de saúde', () async {
    final p = (await fichaCompleta()).marcarEstado(EstadoDeSaude.morto, agora: agora);
    await repo.salvar(p);
    final lido = (await repo.obter(p.id))!;
    expect(lido.morto, isTrue);
    expect(lido.registrosDeVida.last.motivo, 'Morreu');
  });

  test('salvar de novo substitui os filhos em vez de duplicar', () async {
    final p = await fichaCompleta();
    await repo.salvar(p);
    await repo.salvar(p.removerItem('inv4').copyWith(atualizadoEm: momento));
    final lido = (await repo.obter(p.id))!;
    expect(lido.inventario, hasLength(3));
    expect(lido.experiencia.lancamentos, hasLength(p.experiencia.lancamentos.length));
  });

  test('listar e observar trazem só os do jogador, em ordem de nome', () async {
    await repo.salvar(novoPersonagem());
    await repo.salvar(novoPersonagem().copyWith(nome: 'Aeli').copyWithId('p2'));
    await repo.salvar(novoPersonagem().copyWithId('p3', jogadorId: 'outro'));

    expect((await repo.listar(jogadorId: 'j1')).map((p) => p.nome), ['Aeli', 'Tilda']);
    expect((await repo.observar(jogadorId: 'j1').first), hasLength(2));
  });

  test('excluir é lógico: some das consultas mas fica marcado no banco', () async {
    await repo.salvar(novoPersonagem());
    await repo.excluir('p1');
    expect(await repo.obter('p1'), isNull);
    expect(await repo.listar(jogadorId: 'j1'), isEmpty);
    final row = await (db.select(db.personagens)..where((t) => t.id.equals('p1'))).getSingle();
    expect(row.excluidoEm, momento);
  });

  test('guarda o Atributo Excepcional em mais de um atributo', () async {
    final h = {for (final x in await compendio.habilidades()) x.id: x};
    final ae = h['atributo_excepcional']!;
    final p = novoPersonagem()
        .aprender(ae, agora: agora, escolha: 'vigoroso')
        .then((p) => p.aprender(ae, agora: agora, escolha: 'astuto'))
        .then((p) => p.evoluir('atributo_excepcional:astuto', agora: agora))
        .valor;
    await repo.salvar(p);
    final lido = (await repo.obter(p.id))!;
    expect({for (final x in lido.atributosExcepcionais) x.escolha: x.nivel},
        {'vigoroso': NivelHabilidade.novato, 'astuto': NivelHabilidade.adepto});
    expect(lido.atributosEfetivos.astuto, p.atributos.astuto + 2);
  });

  test('id que saiu do catálogo vira marcador e não se perde', () async {
    await repo.salvar(novoPersonagem());
    await db.into(db.habilidadesAprendidas).insert(HabilidadesAprendidasCompanion.insert(
          personagemId: 'p1',
          habilidadeId: 'habilidade_antiga',
          nivel: 'mestre',
        ));
    final lido = (await repo.obter('p1'))!;
    expect(lido.habilidade('habilidade_antiga')!.nivel, NivelHabilidade.mestre);
    await repo.salvar(lido);
    final denovo = await (db.select(db.habilidadesAprendidas)).get();
    expect(denovo.single.habilidadeId, 'habilidade_antiga');
  });
}

extension on Personagem {
  /// Só para os testes: cópia com outro id ou jogador.
  Personagem copyWithId(String id, {String? jogadorId}) => Personagem(
        id: id,
        jogadorId: jogadorId ?? this.jogadorId,
        nome: nome,
        raca: raca,
        atributos: atributos,
        vitalidadeAtual: vitalidadeAtual,
        atualizadoEm: atualizadoEm,
        experiencia: experiencia,
      );
}
