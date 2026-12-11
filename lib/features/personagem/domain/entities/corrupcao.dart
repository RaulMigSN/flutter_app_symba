/// Corrupção do personagem.
///
/// A temporária some ao fim da cena; a permanente só sai com rituais.
class Corrupcao {
  final int permanente;
  final int temporaria;

  const Corrupcao({this.permanente = 0, this.temporaria = 0})
      : assert(permanente >= 0),
        assert(temporaria >= 0);

  const Corrupcao.nenhuma() : this();

  int get total => permanente + temporaria;

  Corrupcao sofrerPermanente(int pontos) =>
      Corrupcao(permanente: permanente + pontos, temporaria: temporaria);

  Corrupcao sofrerTemporaria(int pontos) =>
      Corrupcao(permanente: permanente, temporaria: temporaria + pontos);

  /// Remove corrupção permanente (ritual de purificação, pedra da alma...).
  Corrupcao purificar(int pontos) => Corrupcao(
        permanente: (permanente - pontos).clamp(0, permanente),
        temporaria: temporaria,
      );

  Corrupcao limparTemporaria() => Corrupcao(permanente: permanente);

  @override
  bool operator ==(Object other) =>
      other is Corrupcao &&
      other.permanente == permanente &&
      other.temporaria == temporaria;

  @override
  int get hashCode => Object.hash(permanente, temporaria);

  @override
  String toString() => 'Corrupcao(permanente: $permanente, temporaria: $temporaria)';
}
