import '../../../../core/dado.dart';

/// Habilidades e traços cujo efeito é permanente e muda números da ficha.
///
/// Só entram aqui efeitos que não dependem de rolagem nem da situação do
/// combate; o resto fica no texto da habilidade (veja
/// docs/regras-dominio.md, "Efeitos das habilidades").
abstract final class EfeitosDeHabilidades {
  // Atributos e Vitalidade
  static const atributoExcepcional = 'atributo_excepcional'; // LB p. 116
  static const facanhaDeForca = 'facanha_de_forca'; // GAJ p. 66
  static const herancaNatural = 'heranca_natural'; // GAJ p. 48
  static const mortoVivo = 'morto_vivo'; // LB p. 200

  // Defesa
  static const sextoSentido = 'sexto_sentido'; // LB p. 124, Adepto: Vigilante
  static const tatico = 'tatico'; // LB p. 124, Adepto: Astuto
  static const robusto = 'robusto'; // LB p. 111
  static const homemDeArmas = 'homem_de_armas'; // LB p. 120
  static const combatenteDeEscudo = 'combatente_de_escudo'; // LB p. 116
  static const dancaDoManto = 'danca_do_manto'; // GAJ p. 64
  static const lutaDeCajado = 'luta_de_cajado'; // GAJ p. 67

  // Dano: o dado da arma sobe um passo (D6 → D8 → D10 → D12)
  static const atirador = 'atirador'; // LB p. 116, arcos e bestas
  static const arremessarAco = 'arremessar_aco'; // LB p. 114, armas de arremesso
  static const forcaDaEmpunhaduraDupla = 'forca_da_empunhadura_dupla'; // LB p. 119, armas pesadas
  static const maestriaEmArmasDeHaste = 'maestria_em_armas_de_haste'; // LB p. 121, armas longas
  static const guerreiroNatural = 'guerreiro_natural'; // LB p. 119, desarmado
  static const armaNatural = 'arma_natural'; // LB p. 198, traço monstruoso: um passo por nível

  // Proteção
  static const armadurado = 'armadurado'; // LB p. 198
  static const instintoDeSobrevivencia = 'instinto_de_sobrevivencia'; // LB p. 108

  /// Armas que contam como cajado para Luta de Cajado (+2 em vez de +1).
  static const cajados = {'bordao', 'cajado'};

  /// Armas À distância que não são arco nem besta: Atirador não vale.
  static const projeteisSemAtirador = {'funda', 'tubo_de_fogo_alquimico_portatil'};

  /// Armas de Arremesso que não são lâminas nem lanças: Arremessar Aço não vale.
  static const arremessosSemArremessarAco = {'granada_alquimica'};

  /// Robusto: Defesa com [Rápido −2/−3/−4], dado extra de proteção e de dano.
  static const penalidadeRobusto = [2, 3, 4];
  static const dadoRobusto = [Dado.d4(), Dado(1, 6), Dado(1, 8)];

  /// Armadurado: proteção natural 2/3/4 (não usa armadura).
  static const protecaoArmadurado = [2, 3, 4];
}

/// Proteção total: dados somados mais um valor fixo. Ex.: "1D6+1D4", "3".
class Protecao {
  final List<Dado> dados;
  final int fixa;

  /// De onde vem cada parte, para mostrar ao jogador.
  final List<String> fontes;

  const Protecao({this.dados = const [], this.fixa = 0, this.fontes = const []});

  bool get nenhuma => dados.isEmpty && fixa == 0;

  @override
  String toString() {
    if (nenhuma) return '—';
    return [for (final d in dados) '$d', if (fixa != 0) '$fixa'].join('+');
  }
}
