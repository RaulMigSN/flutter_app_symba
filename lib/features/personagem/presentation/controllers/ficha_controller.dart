import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../../../core/dinheiro.dart';
import '../../../../core/relogio_e_ids.dart';
import '../../../../core/resultado.dart';
import '../../../compendio/domain/entities/artefato.dart';
import '../../../compendio/domain/entities/habilidade.dart';
import '../../../compendio/domain/entities/item.dart';
import '../../domain/entities/atributos.dart';
import '../../domain/entities/perfil.dart';
import '../../domain/entities/personagem.dart';
import '../../domain/entities/posses.dart';
import '../../domain/entities/raca_e_arquetipo.dart';
import '../../domain/entities/saude_e_anotacoes.dart';
import '../../domain/repositories/personagem_repository.dart';
import '../../domain/usecases/alterar_personagem.dart';
import '../../domain/usecases/criar_personagem.dart';

/// Personagens do jogador atual, atualizados a cada mudança no banco.
final personagensProvider = StreamProvider<List<Personagem>>((ref) => ref
    .watch(personagemRepositoryProvider)
    .observar(jogadorId: ref.watch(jogadorAtualProvider)));

/// Um personagem, atualizado a cada mudança no banco.
final fichaProvider = StreamProvider.family<Personagem?, String>(
    (ref, id) => ref.watch(personagemRepositoryProvider).observarPorId(id));

final criarPersonagemProvider = Provider<CriarPersonagem>((ref) => CriarPersonagem(
      ref.watch(personagemRepositoryProvider),
      ref.watch(geradorDeIdProvider),
      ref.watch(relogioProvider),
    ));

/// Cria um personagem para o jogador atual.
final novoPersonagemProvider = Provider((ref) => ({
      required String nome,
      required Raca raca,
      required Atributos atributos,
      String ocupacao = '',
      Arquetipo? arquetipo,
      RegrasDaCampanha regras = const RegrasDaCampanha(),
      List<Habilidade> concessoesRaciais = const [],
      List<Habilidade> opcionaisRaciais = const [],
    }) =>
        ref.read(criarPersonagemProvider)(
          jogadorId: ref.read(jogadorAtualProvider),
          nome: nome,
          raca: raca,
          atributos: atributos,
          ocupacao: ocupacao,
          arquetipo: arquetipo,
          regras: regras,
          concessoesRaciais: concessoesRaciais,
          opcionaisRaciais: opcionaisRaciais,
        ));

/// Ações sobre a ficha de um personagem. Cada uma chama um use case; a tela
/// só mostra a falha, se houver. A ficha se redesenha sozinha porque
/// [fichaProvider] observa o banco.
class FichaAcoes {
  final String id;
  final Ref _ref;

  FichaAcoes(this._ref, this.id);

  PersonagemRepository get _repo => _ref.read(personagemRepositoryProvider);
  Relogio get _agora => _ref.read(relogioProvider);
  GeradorDeId get _ids => _ref.read(geradorDeIdProvider);

  Future<Resultado<Personagem>> sofrerDano(int dano, {String motivo = 'Dano'}) =>
      SofrerDano(_repo, _agora)(id, dano, motivo: motivo);
  Future<Resultado<Personagem>> curar(int pontos, {String motivo = 'Cura'}) =>
      Curar(_repo, _agora)(id, pontos, motivo: motivo);
  Future<Resultado<Personagem>> definirVitalidade(int valor, {String motivo = 'Ajuste'}) =>
      DefinirVitalidade(_repo, _agora)(id, valor, motivo: motivo);
  Future<Resultado<Personagem>> marcarEstado(EstadoDeSaude estado) => MarcarEstado(_repo, _agora)(id, estado);

  Future<Resultado<Personagem>> salvarAnotacao({String? anotacaoId, required String titulo, required String texto}) =>
      SalvarAnotacao(_repo, _agora, _ids)(id, id: anotacaoId, titulo: titulo, texto: texto);
  Future<Resultado<Personagem>> removerAnotacao(String anotacaoId) =>
      RemoverAnotacao(_repo, _agora)(id, anotacaoId);

  Future<Resultado<Personagem>> sofrerCorrupcao(int pontos, {bool permanente = false}) =>
      SofrerCorrupcao(_repo, _agora)(id, pontos, permanente: permanente);

  Future<Resultado<Personagem>> encerrarCena() => EncerrarCena(_repo, _agora)(id);

  Future<Resultado<Personagem>> ganharExperiencia(int pontos, String motivo) =>
      GanharExperiencia(_repo, _agora)(id, pontos, motivo: motivo);

  Future<Resultado<Personagem>> aprender(Habilidade h, {String? escolha, Set<String> tracosDeRacas = const {}}) =>
      AprenderHabilidade(_repo, _agora)(id, h, escolha: escolha, tracosDeRacas: tracosDeRacas);

  Future<Resultado<Personagem>> evoluir(String chave) =>
      EvoluirHabilidade(_repo, _agora)(id, chave);

  Future<Resultado<Personagem>> adicionarItem(Item item, {int quantidade = 1, bool pagar = false}) =>
      AdicionarItem(_repo, _agora, _ids)(id, item,
          quantidade: quantidade, pagar: pagar);

  Future<Resultado<Personagem>> removerItem(String itemId, {int? quantidade}) =>
      RemoverItem(_repo, _agora)(id, itemId, quantidade: quantidade);

  Future<Resultado<Personagem>> equipar(String itemId, {required bool equipar}) =>
      EquiparItem(_repo, _agora)(id, itemId, equipar: equipar);

  Future<Resultado<Personagem>> adicionarArtefato(Artefato artefato) =>
      AdicionarArtefato(_repo, _agora, _ids)(id, artefato);

  Future<Resultado<Personagem>> vincularArtefato(String artefatoId, FormaVinculo forma) =>
      VincularArtefato(_repo, _agora)(id, artefatoId, forma);

  Future<Resultado<Personagem>> receber(Dinheiro valor) =>
      MovimentarDinheiro(_repo, _agora).receber(id, valor);

  Future<Resultado<Personagem>> gastar(Dinheiro valor) =>
      MovimentarDinheiro(_repo, _agora).gastar(id, valor);

  Future<Resultado<Personagem>> editarDados({
    String? nome,
    String? ocupacao,
    Arquetipo? arquetipo,
    bool removerArquetipo = false,
    Perfil? perfil,
  }) =>
      EditarDados(_repo, _agora)(id,
          nome: nome,
          ocupacao: ocupacao,
          arquetipo: arquetipo,
          removerArquetipo: removerArquetipo,
          perfil: perfil);

  Future<Resultado<Personagem>> adicionarEstigma(String texto) =>
      GerenciarEstigmas(_repo, _agora).adicionar(id, texto);

  Future<Resultado<Personagem>> removerEstigma(String texto) =>
      GerenciarEstigmas(_repo, _agora).remover(id, texto);

  Future<void> excluir() => _ref.read(personagemRepositoryProvider).excluir(id);
}

final fichaAcoesProvider = Provider.family<FichaAcoes, String>((ref, id) => FichaAcoes(ref, id));
