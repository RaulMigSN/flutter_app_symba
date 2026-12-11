/// Um ganho ou gasto de Experiência.
class LancamentoXp {
  final String descricao;

  /// Positivo para ganho, negativo para gasto.
  final int valor;
  final DateTime data;

  const LancamentoXp({
    required this.descricao,
    required this.valor,
    required this.data,
  });
}

/// Experiência como histórico: o saldo é sempre a soma dos lançamentos.
class Experiencia {
  final List<LancamentoXp> lancamentos;

  const Experiencia([this.lancamentos = const []]);

  /// Toda a Experiência recebida (aventuras, XP inicial, fardos).
  int get totalGanho =>
      lancamentos.where((l) => l.valor > 0).fold(0, (s, l) => s + l.valor);

  /// Experiência ainda não gasta.
  int get disponivel => lancamentos.fold(0, (s, l) => s + l.valor);

  int get totalGasto => totalGanho - disponivel;

  Experiencia lancar(LancamentoXp lancamento) =>
      Experiencia(List.unmodifiable([...lancamentos, lancamento]));
}
