import '../../../../core/relogio_e_ids.dart';
import '../../../../core/resultado.dart';
import '../../../compendio/domain/entities/habilidade.dart';
import '../entities/atributos.dart';
import '../entities/perfil.dart';
import '../entities/personagem.dart';
import '../entities/raca_e_arquetipo.dart';
import '../repositories/personagem_repository.dart';

class CriarPersonagem {
  final PersonagemRepository repositorio;
  final GeradorDeId ids;
  final Relogio agora;

  const CriarPersonagem(this.repositorio, this.ids, this.agora);

  Future<Resultado<Personagem>> call({
    required String jogadorId,
    required String nome,
    required Raca raca,
    required Atributos atributos,
    String ocupacao = '',
    Arquetipo? arquetipo,
    Perfil perfil = const Perfil(),
    RegrasDaCampanha regras = const RegrasDaCampanha(),
    List<Habilidade> concessoesRaciais = const [],
    List<Habilidade> opcionaisRaciais = const [],
  }) async {
    final resultado = Personagem.criar(
      id: ids.novo(),
      jogadorId: jogadorId,
      nome: nome,
      raca: raca,
      atributos: atributos,
      agora: agora(),
      ocupacao: ocupacao,
      arquetipo: arquetipo,
      perfil: perfil,
      regras: regras,
      concessoesRaciais: concessoesRaciais,
      opcionaisRaciais: opcionaisRaciais,
    );
    if (resultado case Sucesso(:final valor)) {
      await repositorio.salvar(valor);
    }
    return resultado;
  }
}
