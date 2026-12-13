import '../entities/personagem.dart';

/// O que o domínio precisa para guardar personagens.
///
/// Implementação: Drift/SQLite, no próprio celular.
abstract interface class PersonagemRepository {
  Future<List<Personagem>> listar({required String jogadorId});
  Future<Personagem?> obter(String id);

  /// Insere ou atualiza.
  Future<void> salvar(Personagem personagem);

  /// Exclusão lógica: a implementação marca `excluidoEm` e o personagem
  /// some das listas, mas continua no banco.
  Future<void> excluir(String id);

  Stream<List<Personagem>> observar({required String jogadorId});

  /// Emite o personagem a cada alteração; `null` se não existir ou for excluído.
  Stream<Personagem?> observarPorId(String id);
}
