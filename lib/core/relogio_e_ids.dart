/// Fonte de data e hora, injetada para que os testes controlem o tempo.
typedef Relogio = DateTime Function();

/// Gera identificadores. Na camada de dados será um UUID v4, para que
/// registros criados offline não colidam quando forem enviados ao Django.
abstract interface class GeradorDeId {
  String novo();
}
