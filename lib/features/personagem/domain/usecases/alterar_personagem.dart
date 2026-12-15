import '../../../../core/dinheiro.dart';
import '../../../../core/relogio_e_ids.dart';
import '../../../../core/resultado.dart';
import '../../../compendio/domain/entities/artefato.dart';
import '../../../compendio/domain/entities/habilidade.dart';
import '../../../compendio/domain/entities/item.dart';
import '../entities/perfil.dart';
import '../entities/personagem.dart';
import '../entities/posses.dart';
import '../entities/raca_e_arquetipo.dart';
import '../entities/saude_e_anotacoes.dart';
import '../repositories/personagem_repository.dart';

/// Base dos use cases que mudam um personagem: carrega, aplica a regra,
/// marca `atualizadoEm` e salva. Se a regra recusar, nada é salvo.
abstract class AlterarPersonagem {
  final PersonagemRepository repositorio;
  final Relogio agora;

  const AlterarPersonagem(this.repositorio, this.agora);

  Future<Resultado<Personagem>> alterar(
    String personagemId,
    Resultado<Personagem> Function(Personagem p, DateTime agora) regra,
  ) async {
    final atual = await repositorio.obter(personagemId);
    if (atual == null) return const Falha('Personagem não encontrado.');
    final momento = agora();
    final resultado = regra(atual, momento).map((p) => p.copyWith(atualizadoEm: momento));
    if (resultado case Sucesso(:final valor)) {
      await repositorio.salvar(valor);
    }
    return resultado;
  }
}

class SofrerDano extends AlterarPersonagem {
  const SofrerDano(super.repositorio, super.agora);

  /// [dano] já descontada a Armadura.
  Future<Resultado<Personagem>> call(String personagemId, int dano, {String motivo = 'Dano'}) =>
      alterar(personagemId, (p, agora) => Sucesso(p.sofrerDano(dano, motivo: motivo, agora: agora)));
}

class Curar extends AlterarPersonagem {
  const Curar(super.repositorio, super.agora);

  Future<Resultado<Personagem>> call(String personagemId, int pontos, {String motivo = 'Cura'}) =>
      alterar(personagemId, (p, agora) => Sucesso(p.curar(pontos, motivo: motivo, agora: agora)));
}

class DefinirVitalidade extends AlterarPersonagem {
  const DefinirVitalidade(super.repositorio, super.agora);

  Future<Resultado<Personagem>> call(String personagemId, int valor, {String motivo = 'Ajuste'}) =>
      alterar(personagemId,
          (p, agora) => Sucesso(p.definirVitalidade(valor, motivo: motivo, agora: agora)));
}

class MarcarEstado extends AlterarPersonagem {
  const MarcarEstado(super.repositorio, super.agora);

  Future<Resultado<Personagem>> call(String personagemId, EstadoDeSaude estado) =>
      alterar(personagemId, (p, agora) => Sucesso(p.marcarEstado(estado, agora: agora)));
}

class SalvarAnotacao extends AlterarPersonagem {
  final GeradorDeId novoId;
  const SalvarAnotacao(super.repositorio, super.agora, this.novoId);

  /// Sem [id], cria uma anotação nova.
  Future<Resultado<Personagem>> call(String personagemId,
          {String? id, required String titulo, required String texto}) =>
      alterar(
          personagemId,
          (p, agora) => p.salvarAnotacao(
              Anotacao(id: id ?? novoId.novo(), titulo: titulo.trim(), texto: texto.trim(), atualizadaEm: agora)));
}

class RemoverAnotacao extends AlterarPersonagem {
  const RemoverAnotacao(super.repositorio, super.agora);

  Future<Resultado<Personagem>> call(String personagemId, String id) =>
      alterar(personagemId, (p, _) => Sucesso(p.removerAnotacao(id)));
}

class SofrerCorrupcao extends AlterarPersonagem {
  const SofrerCorrupcao(super.repositorio, super.agora);

  Future<Resultado<Personagem>> call(String personagemId, int pontos,
          {bool permanente = false}) =>
      alterar(
          personagemId,
          (p, _) => Sucesso(permanente
              ? p.sofrerCorrupcaoPermanente(pontos)
              : p.sofrerCorrupcaoTemporaria(pontos)));
}

class EncerrarCena extends AlterarPersonagem {
  const EncerrarCena(super.repositorio, super.agora);

  Future<Resultado<Personagem>> call(String personagemId) =>
      alterar(personagemId, (p, _) => Sucesso(p.encerrarCena()));
}

class GanharExperiencia extends AlterarPersonagem {
  const GanharExperiencia(super.repositorio, super.agora);

  Future<Resultado<Personagem>> call(String personagemId, int pontos,
          {required String motivo}) =>
      alterar(personagemId,
          (p, agora) => p.ganharExperiencia(pontos, motivo: motivo, agora: agora));
}

class AprenderHabilidade extends AlterarPersonagem {
  const AprenderHabilidade(super.repositorio, super.agora);

  Future<Resultado<Personagem>> call(
    String personagemId,
    Habilidade habilidade, {
    String? escolha,
    Set<String> tracosDeRacas = const {},
  }) =>
      alterar(
          personagemId,
          (p, agora) =>
              p.aprender(habilidade, agora: agora, escolha: escolha, tracosDeRacas: tracosDeRacas));
}

class EvoluirHabilidade extends AlterarPersonagem {
  const EvoluirHabilidade(super.repositorio, super.agora);

  Future<Resultado<Personagem>> call(String personagemId, String chave) =>
      alterar(personagemId, (p, agora) => p.evoluir(chave, agora: agora));
}

class AdicionarItem extends AlterarPersonagem {
  final GeradorDeId ids;
  const AdicionarItem(super.repositorio, super.agora, this.ids);

  /// Adiciona o item; com [pagar], desconta o preço do dinheiro.
  Future<Resultado<Personagem>> call(String personagemId, Item item,
          {int quantidade = 1, bool pagar = false}) =>
      alterar(personagemId, (p, _) {
        final pago = pagar ? p.gastar(item.preco * quantidade) : Sucesso(p);
        return pago.map((x) =>
            x.adicionarItem(item, novoId: ids.novo(), quantidade: quantidade));
      });
}

class EquiparItem extends AlterarPersonagem {
  const EquiparItem(super.repositorio, super.agora);

  Future<Resultado<Personagem>> call(String personagemId, String itemDoInventarioId,
          {bool equipar = true}) =>
      alterar(
          personagemId,
          (p, _) => equipar
              ? p.equipar(itemDoInventarioId)
              : Sucesso(p.desequipar(itemDoInventarioId)));
}

class AdicionarArtefato extends AlterarPersonagem {
  final GeradorDeId ids;
  const AdicionarArtefato(super.repositorio, super.agora, this.ids);

  Future<Resultado<Personagem>> call(String personagemId, Artefato artefato) =>
      alterar(personagemId,
          (p, _) => Sucesso(p.adicionarArtefato(artefato, novoId: ids.novo())));
}

class VincularArtefato extends AlterarPersonagem {
  const VincularArtefato(super.repositorio, super.agora);

  Future<Resultado<Personagem>> call(String personagemId,
          String artefatoDoPersonagemId, FormaVinculo forma) =>
      alterar(
          personagemId,
          (p, agora) =>
              p.vincularArtefato(artefatoDoPersonagemId, forma: forma, agora: agora));
}

class MovimentarDinheiro extends AlterarPersonagem {
  const MovimentarDinheiro(super.repositorio, super.agora);

  Future<Resultado<Personagem>> receber(String personagemId, Dinheiro valor) =>
      alterar(personagemId, (p, _) => Sucesso(p.receber(valor)));

  Future<Resultado<Personagem>> gastar(String personagemId, Dinheiro valor) =>
      alterar(personagemId, (p, _) => p.gastar(valor));
}

class EditarDados extends AlterarPersonagem {
  const EditarDados(super.repositorio, super.agora);

  Future<Resultado<Personagem>> call(
    String personagemId, {
    String? nome,
    String? ocupacao,
    Arquetipo? arquetipo,
    bool removerArquetipo = false,
    Perfil? perfil,
  }) =>
      alterar(
          personagemId,
          (p, _) => p.editarDados(
                nome: nome,
                ocupacao: ocupacao,
                arquetipo: arquetipo,
                removerArquetipo: removerArquetipo,
                perfil: perfil,
              ));
}

class RemoverItem extends AlterarPersonagem {
  const RemoverItem(super.repositorio, super.agora);

  Future<Resultado<Personagem>> call(String personagemId, String itemDoInventarioId,
          {int? quantidade}) =>
      alterar(personagemId,
          (p, _) => Sucesso(p.removerItem(itemDoInventarioId, quantidade: quantidade)));
}

class GerenciarEstigmas extends AlterarPersonagem {
  const GerenciarEstigmas(super.repositorio, super.agora);

  Future<Resultado<Personagem>> adicionar(String personagemId, String estigma) =>
      estigma.trim().isEmpty
          ? Future.value(const Falha('Descreva o estigma.'))
          : alterar(personagemId, (p, _) => Sucesso(p.adicionarEstigma(estigma.trim())));

  Future<Resultado<Personagem>> remover(String personagemId, String estigma) =>
      alterar(personagemId, (p, _) => Sucesso(p.removerEstigma(estigma)));
}
