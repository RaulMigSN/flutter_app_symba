import '../entities/personagem.dart';

/// O que o domínio precisa para guardar personagens.
///
/// Implementações previstas: Drift/SQLite (local, agora) e uma combinação
/// local + Django REST (depois), sincronizando por `id` e `atualizadoEm`.
abstract interface class PersonagemRepository {
  Future<List<Personagem>> listar({required String jogadorId});
  Future<Personagem?> obter(String id);

  /// Insere ou atualiza.
  Future<void> salvar(Personagem personagem);

  /// Exclusão lógica: a implementação marca `excluidoEm` para que a
  /// exclusão também chegue ao servidor.
  Future<void> excluir(String id);

  Stream<List<Personagem>> observar({required String jogadorId});

  /// Emite o personagem a cada alteração; `null` se não existir ou for excluído.
  Stream<Personagem?> observarPorId(String id);
}
