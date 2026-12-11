/// Dinheiro de Ambria, guardado em ortegas.
///
/// 1 táler = 10 xelins = 100 ortegas (Livro Básico).
class Dinheiro implements Comparable<Dinheiro> {
  final int ortegas;

  const Dinheiro(this.ortegas);
  const Dinheiro.zero() : ortegas = 0;

  const Dinheiro.de({int taleres = 0, int xelins = 0, int ortegas = 0})
      : ortegas = taleres * 100 + xelins * 10 + ortegas;

  /// Dinheiro inicial de um personagem, salvo indicação de traços,
  /// benefícios ou fardos.
  static const inicial = Dinheiro.de(taleres: 5);

  int get taleres => ortegas ~/ 100;
  int get xelins => (ortegas % 100) ~/ 10;
  int get ortegasAvulsas => ortegas % 10;

  bool get negativo => ortegas < 0;

  Dinheiro operator +(Dinheiro outro) => Dinheiro(ortegas + outro.ortegas);
  Dinheiro operator -(Dinheiro outro) => Dinheiro(ortegas - outro.ortegas);
  Dinheiro operator *(int vezes) => Dinheiro(ortegas * vezes);

  bool operator >=(Dinheiro outro) => ortegas >= outro.ortegas;
  bool operator <(Dinheiro outro) => ortegas < outro.ortegas;

  /// Ex.: "5 táleres, 2 xelins, 3 ortegas"; zero vira "0 ortegas".
  String formatar() {
    if (ortegas == 0) return '0 ortegas';
    String parte(int n, String um, String varios) => '$n ${n == 1 ? um : varios}';
    final sinal = ortegas < 0 ? '−' : '';
    final d = Dinheiro(ortegas.abs());
    final partes = [
      if (d.taleres > 0) parte(d.taleres, 'táler', 'táleres'),
      if (d.xelins > 0) parte(d.xelins, 'xelim', 'xelins'),
      if (d.ortegasAvulsas > 0) parte(d.ortegasAvulsas, 'ortega', 'ortegas'),
    ];
    return sinal + partes.join(', ');
  }

  @override
  int compareTo(Dinheiro other) => ortegas.compareTo(other.ortegas);

  @override
  bool operator ==(Object other) => other is Dinheiro && other.ortegas == ortegas;

  @override
  int get hashCode => ortegas.hashCode;

  @override
  String toString() => formatar();
}
