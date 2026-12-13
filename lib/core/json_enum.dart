/// Enums em JSON usam snake_case (`poder_mistico`), como nos arquivos do catálogo.
String enumParaJson(Enum valor) => valor.name.replaceAllMapped(
    RegExp(r'[A-Z]'), (m) => '_${m[0]!.toLowerCase()}');

T enumDeJson<T extends Enum>(List<T> valores, String texto) {
  for (final v in valores) {
    if (enumParaJson(v) == texto) return v;
  }
  throw FormatException('Valor desconhecido para ${T.toString()}', texto);
}

T? enumDeJsonOuNulo<T extends Enum>(List<T> valores, Object? texto) =>
    texto == null ? null : enumDeJson(valores, texto as String);
