/// Como o personagem está. Com Vitalidade 0 ele desmaia e começa a fazer
/// Testes de Morte (LB); o jogador marca a morte quando ela acontece.
enum EstadoDeSaude {
  consciente('Consciente'),
  desmaiado('Desmaiado'),
  morto('Morto');

  final String rotulo;
  const EstadoDeSaude(this.rotulo);
}

/// Uma mudança na Vitalidade ou no estado, para o histórico da ficha.
class RegistroDeVida {
  final DateTime data;

  /// Quanto a Vitalidade mudou: negativo é dano, positivo é cura, zero é
  /// só uma mudança de estado.
  final int variacao;

  /// Vitalidade depois da mudança.
  final int vitalidade;
  final String motivo;

  const RegistroDeVida({
    required this.data,
    required this.variacao,
    required this.vitalidade,
    required this.motivo,
  });
}

/// Nota livre do jogador sobre o personagem (pistas, nomes, dívidas...).
class Anotacao {
  final String id;
  final String titulo;
  final String texto;
  final DateTime atualizadaEm;

  const Anotacao({
    required this.id,
    required this.titulo,
    required this.texto,
    required this.atualizadaEm,
  });
}
