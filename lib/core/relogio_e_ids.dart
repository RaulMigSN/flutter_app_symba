/// Fonte de data e hora, injetada para que os testes controlem o tempo.
typedef Relogio = DateTime Function();

/// Gera identificadores. Na camada de dados é um UUID v4, que não se repete
/// nem entre aparelhos (útil para exportar e importar fichas).
abstract interface class GeradorDeId {
  String novo();
}
