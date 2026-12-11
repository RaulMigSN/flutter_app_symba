import 'package:flutter_app_symba/core/relogio_e_ids.dart';
import 'package:flutter_app_symba/features/personagem/domain/entities/personagem.dart';
import 'package:flutter_app_symba/features/personagem/domain/entities/raca_e_arquetipo.dart';
import 'package:flutter_app_symba/features/personagem/domain/repositories/personagem_repository.dart';
import 'package:flutter_app_symba/features/personagem/domain/usecases/alterar_personagem.dart';
import 'package:flutter_app_symba/features/personagem/domain/usecases/criar_personagem.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixtures.dart';

class RepositorioEmMemoria implements PersonagemRepository {
  final dados = <String, Personagem>{};
  int salvamentos = 0;

  @override
  Future<void> salvar(Personagem p) async {
    dados[p.id] = p;
    salvamentos++;
  }

  @override
  Future<Personagem?> obter(String id) async => dados[id];

  @override
  Future<List<Personagem>> listar({required String jogadorId}) async =>
      dados.values.where((p) => p.jogadorId == jogadorId).toList();

  @override
  Future<void> excluir(String id) async => dados.remove(id);

  @override
  Stream<List<Personagem>> observar({required String jogadorId}) =>
      Stream.fromFuture(listar(jogadorId: jogadorId));

  @override
  Stream<Personagem?> observarPorId(String id) => Stream.value(dados[id]);
}

class IdsSequenciais implements GeradorDeId {
  int n = 0;
  @override
  String novo() => 'id-${++n}';
}

void main() {
  late RepositorioEmMemoria repo;
  late IdsSequenciais ids;
  var relogio = agora;
  DateTime tempo() => relogio;

  setUp(() {
    repo = RepositorioEmMemoria();
    ids = IdsSequenciais();
    relogio = agora;
  });

  Future<Personagem> criar() async => (await CriarPersonagem(repo, ids, tempo)(
        jogadorId: 'j1',
        nome: 'Tilda',
        raca: Raca.ogro,
        atributos: atributosTilda,
      ))
          .valor;

  test('criar gera id e salva', () async {
    final p = await criar();
    expect(p.id, 'id-1');
    expect(await repo.obter('id-1'), isNotNull);
  });

  test('criar com atributos inválidos não salva', () async {
    final r = await CriarPersonagem(repo, ids, tempo)(
      jogadorId: 'j1',
      nome: 'Tilda',
      raca: Raca.ogro,
      atributos: atributosTilda.copyWith(astuto: 3),
    );
    expect(r.ok, isFalse);
    expect(repo.dados, isEmpty);
  });

  test('alteração salva e marca atualizadoEm', () async {
    final p = await criar();
    relogio = agora.add(const Duration(hours: 1));
    final r = await SofrerDano(repo, tempo)(p.id, 3);
    expect(r.valor.vitalidadeAtual, 7);
    expect((await repo.obter(p.id))!.atualizadoEm, relogio);
  });

  test('regra recusada não salva nada', () async {
    final p = await criar();
    final antes = repo.salvamentos;
    final r = await EvoluirHabilidade(repo, tempo)(p.id, 'inexistente');
    expect(r.ok, isFalse);
    expect(repo.salvamentos, antes);
  });

  test('comprar item desconta o preço', () async {
    final p = await criar();
    final r = await AdicionarItem(repo, tempo, ids)(p.id, espada, pagar: true);
    expect(r.valor.dinheiro.ortegas, 0);
    expect(r.valor.inventario.single.item.nome, 'Espada');
    final semDinheiro = await AdicionarItem(repo, tempo, ids)(p.id, espada, pagar: true);
    expect(semDinheiro.ok, isFalse);
  });

  test('personagem inexistente', () async {
    final r = await Curar(repo, tempo)('nao-existe', 2);
    expect(r.ok, isFalse);
  });
}
