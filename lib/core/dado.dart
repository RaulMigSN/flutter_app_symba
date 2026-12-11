/// Uma expressão de dados como `1D8`, `2D6` ou `1D4+1`.
class Dado {
  final int quantidade;
  final int faces;
  final int bonus;

  const Dado(this.quantidade, this.faces, {this.bonus = 0})
      : assert(quantidade > 0),
        assert(faces > 1);

  const Dado.d4() : this(1, 4);
  const Dado.d6() : this(1, 6);
  const Dado.d8() : this(1, 8);
  const Dado.d10() : this(1, 10);
  const Dado.d12() : this(1, 12);

  static final _padrao = RegExp(r'^\s*(\d*)\s*[dD]\s*(\d+)\s*(?:([+-])\s*(\d+))?\s*$');

  /// Lê textos como "1D8", "d6" ou "1D4+1". Retorna `null` se não reconhecer.
  static Dado? tentarLer(String texto) {
    final m = _padrao.firstMatch(texto);
    if (m == null) return null;
    final qtd = m.group(1)!.isEmpty ? 1 : int.parse(m.group(1)!);
    final faces = int.parse(m.group(2)!);
    if (qtd < 1 || faces < 2) return null;
    var bonus = m.group(4) == null ? 0 : int.parse(m.group(4)!);
    if (m.group(3) == '-') bonus = -bonus;
    return Dado(qtd, faces, bonus: bonus);
  }

  static Dado ler(String texto) =>
      tentarLer(texto) ?? (throw FormatException('Dado inválido', texto));

  static const _passos = [4, 6, 8, 10, 12];

  /// Sobe um passo na escada D4 → D6 → D8 → D10 → D12, como em
  /// Homem-de-Armas ou Combatente de Escudo. Acima de D12 o valor não muda.
  Dado subirUmPasso() {
    final i = _passos.indexOf(faces);
    if (i == -1 || i == _passos.length - 1) return this;
    return Dado(quantidade, _passos[i + 1], bonus: bonus);
  }

  int get minimo => quantidade + bonus;
  int get maximo => quantidade * faces + bonus;

  @override
  String toString() {
    final b = bonus == 0 ? '' : (bonus > 0 ? '+$bonus' : '$bonus');
    return '${quantidade}D$faces$b';
  }

  @override
  bool operator ==(Object other) =>
      other is Dado &&
      other.quantidade == quantidade &&
      other.faces == faces &&
      other.bonus == bonus;

  @override
  int get hashCode => Object.hash(quantidade, faces, bonus);
}
