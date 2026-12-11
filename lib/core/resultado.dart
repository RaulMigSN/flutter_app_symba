/// Resultado de uma operação que pode ser recusada por uma regra do jogo.
///
/// Regras violadas (XP insuficiente, mãos ocupadas...) não são exceções:
/// a tela decide como mostrar a [Falha].
sealed class Resultado<T> {
  const Resultado();

  bool get ok => this is Sucesso<T>;

  /// Valor em caso de sucesso; lança [StateError] em caso de falha.
  T get valor => switch (this) {
        Sucesso(:final valor) => valor,
        Falha(:final mensagem) => throw StateError(mensagem),
      };

  Resultado<R> map<R>(R Function(T valor) f) => switch (this) {
        Sucesso(:final valor) => Sucesso(f(valor)),
        Falha(:final mensagem) => Falha(mensagem),
      };

  Resultado<R> then<R>(Resultado<R> Function(T valor) f) => switch (this) {
        Sucesso(:final valor) => f(valor),
        Falha(:final mensagem) => Falha(mensagem),
      };
}

final class Sucesso<T> extends Resultado<T> {
  @override
  final T valor;
  const Sucesso(this.valor);
}

final class Falha<T> extends Resultado<T> {
  final String mensagem;
  const Falha(this.mensagem);

  @override
  String toString() => 'Falha($mensagem)';
}
