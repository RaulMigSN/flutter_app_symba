import '../../../../core/dado.dart';
import '../../../../core/dinheiro.dart';
import '../../../../core/id_do_nome.dart';
import '../../../../core/resultado.dart';
import '../../../compendio/domain/entities/artefato.dart';
import '../../../compendio/domain/entities/enums.dart';
import '../../../compendio/domain/entities/habilidade.dart';
import '../../../compendio/domain/entities/item.dart';
import '../rules/efeitos_de_habilidades.dart';
import '../rules/regras_symbaroum.dart';
import 'atributos.dart';
import 'corrupcao.dart';
import 'experiencia.dart';
import 'perfil.dart';
import 'posses.dart';
import 'raca_e_arquetipo.dart';
import 'saude_e_anotacoes.dart';

/// O personagem jogador. Imutável: toda operação devolve uma cópia.
///
/// Operações que uma regra pode recusar devolvem [Resultado]; as demais
/// devolvem o próprio [Personagem]. `atualizadoEm` é responsabilidade do
/// use case que salva.
class Personagem {
  final String id;
  final String jogadorId;
  final String nome;
  final String ocupacao;
  final Raca raca;
  final Arquetipo? arquetipo;
  final Perfil perfil;
  final Atributos atributos;
  final int vitalidadeAtual;
  final Corrupcao corrupcao;
  final Experiencia experiencia;
  final Dinheiro dinheiro;
  final List<String> estigmas;
  final List<HabilidadeAprendida> habilidades;
  final List<ItemDoInventario> inventario;
  final List<ArtefatoDoPersonagem> artefatos;
  final RegrasDaCampanha regras;
  final EstadoDeSaude estado;
  final List<RegistroDeVida> registrosDeVida;
  final List<Anotacao> anotacoes;
  final DateTime atualizadoEm;

  const Personagem({
    required this.id,
    required this.jogadorId,
    required this.nome,
    required this.raca,
    required this.atributos,
    required this.vitalidadeAtual,
    required this.atualizadoEm,
    this.ocupacao = '',
    this.arquetipo,
    this.perfil = const Perfil(),
    this.corrupcao = const Corrupcao.nenhuma(),
    this.experiencia = const Experiencia(),
    this.dinheiro = Dinheiro.inicial,
    this.estigmas = const [],
    this.habilidades = const [],
    this.inventario = const [],
    this.artefatos = const [],
    this.regras = const RegrasDaCampanha(),
    this.estado = EstadoDeSaude.consciente,
    this.registrosDeVida = const [],
    this.anotacoes = const [],
  });

  /// Cria um personagem novo: valida os atributos de criação, começa com
  /// vitalidade cheia, 5 táleres e a Experiência inicial para escolher
  /// habilidades.
  static Resultado<Personagem> criar({
    required String id,
    required String jogadorId,
    required String nome,
    required Raca raca,
    required Atributos atributos,
    required DateTime agora,
    String ocupacao = '',
    Arquetipo? arquetipo,
    Perfil perfil = const Perfil(),
    RegrasDaCampanha regras = const RegrasDaCampanha(),

    /// Dádivas e fardos que a raça dá de graça ([Raca.fixas] e a escolhida
    /// em [Raca.escolhaEntre]). Fardos da raça também dão
    /// 5 de Experiência, como diz o GAJ sobre o Pária (p. 56).
    List<Habilidade> concessoesRaciais = const [],

    /// Traços que a raça permite comprar na criação, se o jogador quiser
    /// (os opcionais da raça). Cada um custa
    /// 10 de Experiência, como uma habilidade.
    List<Habilidade> opcionaisRaciais = const [],
  }) {
    if (nome.trim().isEmpty) return const Falha('O personagem precisa de um nome.');
    final erros = atributos.validarCriacao();
    if (erros.isNotEmpty) return Falha(erros.join(' '));
    for (final h in opcionaisRaciais) {
      if (!raca.opcionais.contains(h.id)) {
        return Falha('${raca.nome} não pode comprar ${h.nome} como traço da raça.');
      }
    }
    final lancamentos = [
      LancamentoXp(descricao: 'Experiência inicial', valor: RegrasDaCampanha.xpInicial, data: agora),
      if (regras.dadivasEFardos)
        for (final f in concessoesRaciais.where((h) => h.tipo == TipoHabilidade.fardo))
          LancamentoXp(
            descricao: 'Fardo da raça: ${f.nome}',
            valor: -RegrasSymbaroum.custoParaAprender(TipoHabilidade.fardo),
            data: agora,
          ),
    ];
    Resultado<Personagem> criado = Sucesso(Personagem(
      id: id,
      jogadorId: jogadorId,
      nome: nome.trim(),
      ocupacao: ocupacao,
      raca: raca,
      arquetipo: arquetipo,
      perfil: perfil,
      atributos: atributos,
      vitalidadeAtual: RegrasSymbaroum.vitalidadeMaxima(atributos.vigoroso),
      experiencia: Experiencia(lancamentos),
      habilidades: List.unmodifiable([
        for (final h in {for (final h in concessoesRaciais) h.id: h}.values)
          HabilidadeAprendida(h, NivelHabilidade.novato, daRaca: true),
      ]),
      regras: regras,
      dinheiro: RegrasSymbaroum.dinheiroInicial(concessoesRaciais.map((h) => h.id)),
      atualizadoEm: agora,
    ));
    for (final h in {for (final h in opcionaisRaciais) h.id: h}.values) {
      criado = criado.then((p) => p.aprender(h, agora: agora)).map((p) => p.copyWith(
            habilidades: List.unmodifiable([
              for (final x in p.habilidades)
                x.habilidadeId == h.id ? HabilidadeAprendida(x.habilidade, x.nivel, daRaca: true) : x,
            ]),
          ));
    }
    return criado;
  }

  // ===== Valores calculados =====

  List<HabilidadeAprendida> get dadivas =>
      habilidades.where((h) => h.habilidade.tipo == TipoHabilidade.dadiva).toList();
  List<HabilidadeAprendida> get fardos =>
      habilidades.where((h) => h.habilidade.tipo == TipoHabilidade.fardo).toList();

  /// Recomendações do GAJ (p. 50): não são regras rígidas, só avisos.
  List<String> get avisosDeDadivasEFardos => [
        if (dadivas.length > RegrasSymbaroum.dadivasRecomendadas)
          'O GAJ recomenda no máximo ${RegrasSymbaroum.dadivasRecomendadas} dádivas; '
              'mais do que isso deixa o personagem difícil de jogar.',
        if (fardos.length > RegrasSymbaroum.fardosRecomendados)
          'O GAJ recomenda no máximo ${RegrasSymbaroum.fardosRecomendados} fardos.',
      ];

  // ===== Efeitos permanentes das habilidades =====

  NivelHabilidade? nivelDe(String habilidadeId) => _daRegra(habilidadeId)?.nivel;

  bool _tem(String id, [NivelHabilidade minimo = NivelHabilidade.novato]) {
    final n = nivelDe(id);
    return n != null && n >= minimo;
  }

  /// Cada compra do Atributo Excepcional, uma por atributo.
  List<HabilidadeAprendida> get atributosExcepcionais => [
        for (final h in habilidades)
          if (h.habilidadeId == EfeitosDeHabilidades.atributoExcepcional &&
              Atributos.nomes.contains(h.escolha))
            h,
      ];

  /// Atributos com o bônus do Atributo Excepcional (+1/+2/+3 em cada
  /// atributo escolhido). Todos os valores calculados usam estes.
  Atributos get atributosEfetivos {
    var r = atributos;
    for (final ae in atributosExcepcionais) {
      r = r.somar(ae.escolha!, ae.bonus);
    }
    return r;
  }

  /// Vigoroso (mínimo 10); Façanha de Força conta como [Vigoroso +5].
  int get vitalidadeMaxima {
    final vigoroso = atributosEfetivos.vigoroso;
    final base = RegrasSymbaroum.vitalidadeMaxima(vigoroso);
    return _tem(EfeitosDeHabilidades.facanhaDeForca) && vigoroso + 5 > base ? vigoroso + 5 : base;
  }

  /// Morto-vivo não usa Limiar de Dor (dor e choque não afetam o cadáver).
  bool get usaLimiarDeDor => !_tem(EfeitosDeHabilidades.mortoVivo);

  /// Vigoroso/2; com Herança Natural cai 1 a cada 2 de corrupção permanente.
  int get limiarDeDor {
    final base = RegrasSymbaroum.limiarDeDor(atributosEfetivos.vigoroso);
    if (!_tem(EfeitosDeHabilidades.herancaNatural)) return base;
    final r = base - corrupcao.permanente ~/ 2;
    return r < 0 ? 0 : r;
  }

  int get limiarDeCorrupcao => RegrasSymbaroum.limiarDeCorrupcao(atributosEfetivos.resoluto);

  /// Desmaiado com Vitalidade 0: faz Testes de Morte a cada turno (LB).
  bool get morrendo => estado == EstadoDeSaude.desmaiado && vitalidadeAtual == 0;

  bool get morto => estado == EstadoDeSaude.morto;

  bool get marcado => RegrasSymbaroum.marcado(
      corrupcaoPermanente: corrupcao.permanente, resoluto: atributosEfetivos.resoluto);

  bool get abominacao => RegrasSymbaroum.abominacao(
      corrupcaoTotal: corrupcao.total, resoluto: atributosEfetivos.resoluto);

  Iterable<ItemDoInventario> get equipados => inventario.where((i) => i.equipado);

  Armadura? get armaduraEquipada {
    for (final i in equipados) {
      if (i.item case final Armadura a) return a;
    }
    return null;
  }

  int get maosOcupadas => equipados.fold(0, (s, i) => s + i.item.maos);

  /// Atributo usado na Defesa: Rápido, ou o maior entre os que as
  /// habilidades permitem (Sexto Sentido Adepto: Vigilante; Tático Adepto:
  /// Astuto).
  ({String nome, int valor}) get atributoDeDefesa {
    final a = atributosEfetivos;
    var melhor = (nome: 'Rápido', valor: a.rapido);
    if (_tem(EfeitosDeHabilidades.sextoSentido, NivelHabilidade.adepto) && a.vigilante > melhor.valor) {
      melhor = (nome: 'Vigilante', valor: a.vigilante);
    }
    if (_tem(EfeitosDeHabilidades.tatico, NivelHabilidade.adepto) && a.astuto > melhor.valor) {
      melhor = (nome: 'Astuto', valor: a.astuto);
    }
    return melhor;
  }

  /// Defesa = atributo de Defesa − Robusto − Obstrutiva + escudo,
  /// qualidades e habilidades. Homem-de-Armas Adepto ignora a Obstrutiva.
  int get defesa {
    final robusto = nivelDe(EfeitosDeHabilidades.robusto);
    final penalidade = robusto == null ? 0 : EfeitosDeHabilidades.penalidadeRobusto[robusto.index];
    final obstrutiva = _tem(EfeitosDeHabilidades.homemDeArmas, NivelHabilidade.adepto)
        ? 0
        : armaduraEquipada?.obstrutiva ?? 0;
    final itens = equipados.fold(0, (s, i) => s + i.item.bonusDefesa);
    return atributoDeDefesa.valor - penalidade - obstrutiva + itens + bonusDeDefesaPorHabilidades;
  }

  Iterable<Arma> get _armasEquipadas => equipados.map((i) => i.item).whereType<Arma>();

  /// Escudo de verdade (o broquel é leve demais para Combatente de Escudo).
  bool get _escudoRobusto => _armasEquipadas
      .any((a) => a.categoria == CategoriaArma.escudo && !a.temQualidade(Qualidade.flexivel));

  /// Combatente de Escudo (+1 a mais com escudo), Dança do Manto (+1 com
  /// a mão livre) e Luta de Cajado (+1 com arma Longa, +2 com cajado).
  int get bonusDeDefesaPorHabilidades {
    var b = 0;
    if (_tem(EfeitosDeHabilidades.combatenteDeEscudo) && _escudoRobusto) b += 1;
    if (_tem(EfeitosDeHabilidades.dancaDoManto) && maosOcupadas < RegrasSymbaroum.maosDisponiveis) b += 1;
    if (_tem(EfeitosDeHabilidades.lutaDeCajado)) {
      if (_armasEquipadas.any((a) => EfeitosDeHabilidades.cajados.contains(a.id))) {
        b += 2;
      } else if (_armasEquipadas.any((a) => a.categoria == CategoriaArma.longa)) {
        b += 1;
      }
    }
    return b;
  }

  /// Armadura vestida (um passo acima com Homem-de-Armas), proteção natural
  /// do Armadurado e os dados extras de Robusto e Instinto de Sobrevivência.
  Protecao get protecao {
    final dados = <Dado>[];
    final fontes = <String>[];
    var fixa = 0;
    final armadurado = nivelDe(EfeitosDeHabilidades.armadurado);
    if (armadurado != null) {
      fixa = EfeitosDeHabilidades.protecaoArmadurado[armadurado.index];
      fontes.add('Armadurado: $fixa');
    }
    if (armaduraEquipada case final a?) {
      final homem = _tem(EfeitosDeHabilidades.homemDeArmas);
      final d = homem ? a.protecao.subirUmPasso() : a.protecao;
      dados.add(d);
      fontes.add('${a.nome}: $d${homem ? ' (Homem-de-Armas)' : ''}');
    }
    final robusto = nivelDe(EfeitosDeHabilidades.robusto);
    if (robusto != null) {
      final d = EfeitosDeHabilidades.dadoRobusto[robusto.index];
      dados.add(d);
      fontes.add('Robusto: $d');
    }
    if (_tem(EfeitosDeHabilidades.instintoDeSobrevivencia, NivelHabilidade.adepto)) {
      dados.add(const Dado.d4());
      fontes.add('Instinto de Sobrevivência: 1D4');
    }
    return Protecao(dados: dados, fixa: fixa, fontes: fontes);
  }

  /// Dano da arma na ficha, já com os passos de [passosDeDano].
  Dado danoDe(Arma arma) {
    var d = arma.dano;
    for (final (_, passos) in passosDeDano(arma)) {
      for (var i = 0; i < passos; i++) {
        d = d.subirUmPasso();
      }
    }
    return d;
  }

  /// Habilidades e traços que sobem o dado de dano da arma, com quantos
  /// passos cada um sobe. Vazio se nenhum vale.
  ///
  /// - Combatente de Escudo, com escudo robusto: uma mão (1D10) e Curtas (1D8).
  /// - Atirador: arcos (1D10) e bestas (1D12).
  /// - Arremessar Aço: armas de arremesso (1D8).
  /// - Força da Empunhadura Dupla: armas pesadas (1D12).
  /// - Maestria em Armas de Haste: armas longas (lanças 1D10, cajados 1D8).
  /// - Desarmado: o traço monstruoso Arma Natural sobe um passo por nível
  ///   (1D6, 1D8, 1D10) e Guerreiro Natural soma mais um (LB p. 119).
  List<(String, int)> passosDeDano(Arma arma) {
    String nome(String id) => _daRegra(id)!.habilidade.nome;
    final c = arma.categoria;
    // Valem uma só; a Lança de Cavalaria (uma mão, qualidade Longa) tem duas candidatas.
    final umPasso = [
      if ((c == CategoriaArma.umaMao || c == CategoriaArma.curta) && _escudoRobusto)
        EfeitosDeHabilidades.combatenteDeEscudo,
      if (c == CategoriaArma.projetil && !EfeitosDeHabilidades.projeteisSemAtirador.contains(arma.id))
        EfeitosDeHabilidades.atirador,
      if (c == CategoriaArma.arremesso && !EfeitosDeHabilidades.arremessosSemArremessarAco.contains(arma.id))
        EfeitosDeHabilidades.arremessarAco,
      if (c == CategoriaArma.pesada) EfeitosDeHabilidades.forcaDaEmpunhaduraDupla,
      if (c == CategoriaArma.longa || arma.temQualidade(Qualidade.longa))
        EfeitosDeHabilidades.maestriaEmArmasDeHaste,
    ].where(_tem);
    if (umPasso.isNotEmpty) return [(nome(umPasso.first), 1)];
    if (c != CategoriaArma.desarmado) return const [];
    return [
      if (nivelDe(EfeitosDeHabilidades.armaNatural) case final n?)
        (nome(EfeitosDeHabilidades.armaNatural), n.index + 1),
      if (_tem(EfeitosDeHabilidades.guerreiroNatural)) (nome(EfeitosDeHabilidades.guerreiroNatural), 1),
    ];
  }

  /// Robusto: dano extra em um ataque corpo a corpo por turno.
  Dado? get danoExtraDeRobusto {
    final n = nivelDe(EfeitosDeHabilidades.robusto);
    return n == null ? null : EfeitosDeHabilidades.dadoRobusto[n.index];
  }

  /// Ids de tudo o que o personagem aprendeu ou recebeu.
  Set<String> get idsDasHabilidades => {for (final h in habilidades) h.habilidadeId};

  /// Tradições místicas que o personagem domina.
  Set<Tradicao> get tradicoes => {
        for (final h in habilidades)
          if (h.habilidade.concedeTradicao case final t?) t,
      };

  /// Busca pela [HabilidadeAprendida.chave] ou, se não achar, pelo id
  /// (a primeira compra).
  HabilidadeAprendida? habilidade(String chaveOuId) {
    for (final h in habilidades) {
      if (h.chave == chaveOuId) return h;
    }
    for (final h in habilidades) {
      if (h.habilidadeId == chaveOuId) return h;
    }
    return null;
  }

  /// A habilidade que uma regra automática procura: pelo id e, se não
  /// achar, pelo nome. Uma habilidade importada com outro id, mas com o nome
  /// certo (ex.: "Atirador" com id `atirador_novato`), ainda ativa a regra.
  /// Só para as regras: a lista de habilidades continua comparando ids, para
  /// entradas de mesmo nome e tipos diferentes (Laço de Sangue, dádiva e
  /// ritual) não se confundirem.
  HabilidadeAprendida? _daRegra(String id) {
    if (habilidade(id) case final h?) return h;
    for (final h in habilidades) {
      if (h.eh(id)) return h;
    }
    return null;
  }

  // ===== Vitalidade =====

  /// Dano já descontada a Armadura. Chegar a 0 faz o personagem desmaiar.
  Personagem sofrerDano(int dano, {String motivo = 'Dano', DateTime? agora}) =>
      dano <= 0 ? this : _mudarVitalidade(vitalidadeAtual - dano, motivo, agora);

  /// Cura; um personagem desmaiado que recupera Vitalidade acorda.
  Personagem curar(int pontos, {String motivo = 'Cura', DateTime? agora}) =>
      pontos <= 0 ? this : _mudarVitalidade(vitalidadeAtual + pontos, motivo, agora);

  /// Ajusta a Vitalidade atual para um valor exato.
  Personagem definirVitalidade(int valor, {String motivo = 'Ajuste', DateTime? agora}) =>
      _mudarVitalidade(valor, motivo, agora);

  /// Morto não sofre dano nem cura: é preciso trazê-lo de volta antes.
  Personagem _mudarVitalidade(int valor, String motivo, DateTime? agora) {
    if (morto) return this;
    final nova = valor.clamp(0, vitalidadeMaxima);
    if (nova == vitalidadeAtual) return this;
    final novoEstado = nova == 0
        ? EstadoDeSaude.desmaiado
        : estado == EstadoDeSaude.desmaiado
            ? EstadoDeSaude.consciente
            : estado;
    return copyWith(
      vitalidadeAtual: nova,
      estado: novoEstado,
      registrosDeVida: _comRegistro(nova - vitalidadeAtual, nova, motivo, agora),
    );
  }

  /// Marca o estado à mão: desmaiou por outro motivo, morreu, acordou
  /// (com pelo menos 1 de Vitalidade, como quem tira 1 no Teste de Morte)
  /// ou voltou à vida.
  Personagem marcarEstado(EstadoDeSaude novo, {String? motivo, DateTime? agora}) {
    if (novo == estado) return this;
    final vitalidade = novo == EstadoDeSaude.consciente && vitalidadeAtual == 0 ? 1 : vitalidadeAtual;
    final texto = motivo ??
        switch (novo) {
          EstadoDeSaude.desmaiado => 'Desmaiou',
          EstadoDeSaude.morto => 'Morreu',
          EstadoDeSaude.consciente => morto ? 'Voltou à vida' : 'Acordou',
        };
    return copyWith(
      estado: novo,
      vitalidadeAtual: vitalidade,
      registrosDeVida: _comRegistro(vitalidade - vitalidadeAtual, vitalidade, texto, agora),
    );
  }

  List<RegistroDeVida> _comRegistro(int variacao, int vitalidade, String motivo, DateTime? agora) =>
      List.unmodifiable([
        ...registrosDeVida,
        RegistroDeVida(
          data: agora ?? atualizadoEm,
          variacao: variacao,
          vitalidade: vitalidade,
          motivo: motivo.trim().isEmpty ? (variacao < 0 ? 'Dano' : 'Cura') : motivo.trim(),
        ),
      ]);

  // ===== Anotações =====

  /// Cria ou atualiza a anotação com o mesmo id.
  Resultado<Personagem> salvarAnotacao(Anotacao a) {
    if (a.titulo.trim().isEmpty && a.texto.trim().isEmpty) {
      return const Falha('A anotação está vazia.');
    }
    final existe = anotacoes.any((x) => x.id == a.id);
    return Sucesso(copyWith(
      anotacoes: List.unmodifiable([
        if (existe) for (final x in anotacoes) x.id == a.id ? a : x else ...[...anotacoes, a],
      ]),
    ));
  }

  Personagem removerAnotacao(String id) =>
      copyWith(anotacoes: List.unmodifiable(anotacoes.where((a) => a.id != id)));

  /// Muda os atributos (evolução, efeitos). A vitalidade atual nunca passa
  /// do novo máximo.
  Personagem alterarAtributos(Atributos novos) {
    final maximo = RegrasSymbaroum.vitalidadeMaxima(novos.vigoroso);
    return copyWith(
      atributos: novos,
      vitalidadeAtual: vitalidadeAtual > maximo ? maximo : vitalidadeAtual,
    );
  }

  // ===== Corrupção =====

  Personagem sofrerCorrupcaoTemporaria(int pontos) =>
      pontos <= 0 ? this : copyWith(corrupcao: corrupcao.sofrerTemporaria(pontos));

  /// Com Herança Natural, se o Limiar de Dor chegar a 0 o personagem morre.
  Personagem sofrerCorrupcaoPermanente(int pontos) {
    if (pontos <= 0) return this;
    final r = copyWith(corrupcao: corrupcao.sofrerPermanente(pontos));
    if (r._tem(EfeitosDeHabilidades.herancaNatural) && r.limiarDeDor == 0 && !r.morto) {
      return r.marcarEstado(EstadoDeSaude.morto, motivo: 'Herança Natural: o Limiar de Dor chegou a 0');
    }
    return r;
  }

  /// Fim de cena: a corrupção temporária desaparece.
  Personagem encerrarCena() => copyWith(corrupcao: corrupcao.limparTemporaria());

  Personagem adicionarEstigma(String estigma) =>
      copyWith(estigmas: List.unmodifiable([...estigmas, estigma]));

  // ===== Experiência =====

  Resultado<Personagem> ganharExperiencia(int pontos,
      {required String motivo, required DateTime agora}) {
    if (pontos <= 0) return const Falha('A Experiência ganha deve ser positiva.');
    return Sucesso(_lancarXp(motivo, pontos, agora));
  }

  Personagem _lancarXp(String descricao, int valor, DateTime agora) => copyWith(
        experiencia: experiencia.lancar(
            LancamentoXp(descricao: descricao, valor: valor, data: agora)),
      );

  Resultado<Personagem> _gastarXp(int custo, String descricao, DateTime agora) {
    if (custo > experiencia.disponivel) {
      return Falha('Experiência insuficiente: custa $custo, '
          'disponível ${experiencia.disponivel}.');
    }
    return Sucesso(_lancarXp(descricao, -custo, agora));
  }

  // ===== Habilidades =====

  /// Aprende [nova] no nível Novato (ou nível único), pagando a Experiência.
  ///
  /// Fardos dão 5 de Experiência. Poderes e rituais fora das tradições do
  /// personagem dão 1 de Corrupção permanente.
  /// [escolha]: o atributo do Atributo Excepcional (uma das
  /// `Atributos.nomes`). Ele pode ser comprado de novo para outro atributo.
  /// [tracosDeRacas]: os traços opcionais de todas as raças do catálogo,
  /// que Laço de Sangue deixa comprar.
  Resultado<Personagem> aprender(
    Habilidade nova, {
    required DateTime agora,
    String? escolha,
    Set<String> tracosDeRacas = const {},
  }) {
    final excepcional = nova.id == EfeitosDeHabilidades.atributoExcepcional;
    if (excepcional && !Atributos.nomes.contains(escolha)) {
      return const Falha('Escolha qual atributo o Atributo Excepcional aumenta.');
    }
    if (excepcional) {
      if (atributosExcepcionais.any((h) => h.escolha == escolha)) {
        return Falha('$nome já tem Atributo Excepcional em ${Atributos.rotulos[escolha]}.');
      }
    } else if (habilidade(nova.id) != null) {
      return Falha('$nome já tem ${nova.nome}.');
    }
    if (!excepcional) escolha = null;
    final opcional = nova.tipo == TipoHabilidade.dadiva ||
        nova.tipo == TipoHabilidade.fardo;
    if (opcional && !regras.dadivasEFardos) {
      return const Falha('Dádivas e Fardos estão desligados nesta campanha.');
    }
    final impedimento = RegrasSymbaroum.impedimento(nova,
        raca: raca,
        possui: idsDasHabilidades,
        tracosDeRacas: tracosDeRacas,
        arquetipo: arquetipo,
        ocupacao: ocupacao);
    if (impedimento != null) return Falha('${nova.nome}: $impedimento');

    final custo = RegrasSymbaroum.custoParaAprender(nova.tipo);
    final descricao = custo < 0
        ? 'Fardo: ${nova.nome}'
        : 'Aprendeu ${nova.nome}${escolha == null ? '' : ' (${Atributos.rotulos[escolha]})'}';
    final pago = custo < 0
        ? Sucesso(_lancarXp(descricao, -custo, agora))
        : _gastarXp(custo, descricao, agora);

    return pago.map((p) {
      var r = p.copyWith(habilidades: List.unmodifiable([
        ...p.habilidades,
        HabilidadeAprendida(nova, NivelHabilidade.novato, escolha: escolha),
      ]));
      final daTradicao = nova.daTradicao(tradicoes);
      if (nova.tipo.corrompeAoAprender &&
          !daTradicao &&
          !RegrasSymbaroum.aprendeSemCorrupcao(raca, nova.id) &&
          !RegrasSymbaroum.aprendeSemCorrupcao(raca, idDoNome(nova.nome))) {
        r = r.sofrerCorrupcaoPermanente(
            RegrasSymbaroum.corrupcaoAoAprenderForaDaTradicao);
      }
      return r;
    });
  }

  /// Sobe uma habilidade já aprendida para o próximo nível. Para um
  /// dádiva acumulável, compra mais +1 (até +3) por 5 de Experiência.
  /// [chave]: a [HabilidadeAprendida.chave] (o id, ou id:atributo no
  /// Atributo Excepcional).
  Resultado<Personagem> evoluir(String chave, {required DateTime agora}) {
    final atual = habilidade(chave);
    if (atual == null) return const Falha('Habilidade não aprendida.');
    final h = atual.habilidade;
    final acumula = h.tipo == TipoHabilidade.dadiva && h.acumulavel;
    if (!h.tipo.niveis && !acumula) {
      return Falha('${h.nome} não tem níveis.');
    }
    final destino = atual.nivel.proximo;
    if (destino == null) {
      return Falha(acumula ? '${h.nome} já está em +3.' : '${h.nome} já está no nível Mestre.');
    }
    final custo = acumula
        ? RegrasSymbaroum.custoParaAcumularDadiva
        : RegrasSymbaroum.custoParaEvoluir(destino);
    final qual = Atributos.rotulos[atual.escolha];
    final nomeCompleto = qual == null ? h.nome : '${h.nome} ($qual)';
    final descricao = acumula ? '$nomeCompleto: +${destino.index + 1}' : '$nomeCompleto: ${destino.rotulo}';
    return _gastarXp(custo, descricao, agora)
        .map((p) => p.copyWith(habilidades: List.unmodifiable([
              for (final h in p.habilidades)
                h.chave == atual.chave ? h.comNivel(destino) : h,
            ])));
  }

  // ===== Inventário =====

  /// Adiciona ao inventário. Se o item já existe, soma a quantidade.
  Personagem adicionarItem(Item item, {required String novoId, int quantidade = 1}) {
    for (final i in inventario) {
      if (i.item.id == item.id && !item.equipavel) {
        return _trocarItem(i.copyWith(quantidade: i.quantidade + quantidade));
      }
    }
    return copyWith(inventario: List.unmodifiable([
      ...inventario,
      ItemDoInventario(id: novoId, item: item, quantidade: quantidade),
    ]));
  }

  /// Remove [quantidade] unidades (ou o item inteiro).
  Personagem removerItem(String itemDoInventarioId, {int? quantidade}) {
    final i = _itemDoInventario(itemDoInventarioId);
    if (i == null) return this;
    if (quantidade != null && quantidade < i.quantidade) {
      return _trocarItem(i.copyWith(quantidade: i.quantidade - quantidade));
    }
    return copyWith(inventario: List.unmodifiable(
        inventario.where((x) => x.id != itemDoInventarioId)));
  }

  /// Equipa arma, escudo ou armadura respeitando mãos e armadura única.
  Resultado<Personagem> equipar(String itemDoInventarioId) {
    final i = _itemDoInventario(itemDoInventarioId);
    if (i == null) return const Falha('Item não está no inventário.');
    if (i.equipado) return Sucesso(this);
    if (!i.item.equipavel) return Falha('${i.item.nome} não pode ser equipado.');

    if (i.item case Armadura a) {
      if (nivelDe(EfeitosDeHabilidades.armadurado) != null) {
        return const Falha('Armadurado: não dá para vestir armadura sobre a natural.');
      }
      if (nivelDe(EfeitosDeHabilidades.robusto) != null && a.peso != PesoArmadura.leve) {
        return const Falha('Robusto: só serve armadura leve feita sob medida.');
      }
      final vestida = armaduraEquipada;
      if (vestida != null) {
        return Falha('Já veste ${vestida.nome}. Tire-a antes.');
      }
    } else if (maosOcupadas + i.item.maos > RegrasSymbaroum.maosDisponiveis) {
      return Falha('Mãos ocupadas: ${i.item.nome} precisa de '
          '${i.item.maos} e só há '
          '${RegrasSymbaroum.maosDisponiveis - maosOcupadas} livre(s).');
    }
    return Sucesso(_trocarItem(i.copyWith(equipado: true)));
  }

  Personagem desequipar(String itemDoInventarioId) {
    final i = _itemDoInventario(itemDoInventarioId);
    return i == null ? this : _trocarItem(i.copyWith(equipado: false));
  }

  ItemDoInventario? _itemDoInventario(String id) {
    for (final i in inventario) {
      if (i.id == id) return i;
    }
    return null;
  }

  Personagem _trocarItem(ItemDoInventario novo) => copyWith(
      inventario: List.unmodifiable(
          [for (final i in inventario) i.id == novo.id ? novo : i]));

  // ===== Artefatos =====

  Personagem adicionarArtefato(Artefato artefato, {required String novoId}) =>
      copyWith(artefatos: List.unmodifiable([
        ...artefatos,
        ArtefatoDoPersonagem(id: novoId, artefato: artefato),
      ]));

  /// Vincula o artefato pagando 1 de Experiência ou 1 de Corrupção permanente.
  Resultado<Personagem> vincularArtefato(String artefatoDoPersonagemId,
      {required FormaVinculo forma, required DateTime agora}) {
    if (forma == FormaVinculo.nenhum) {
      return const Falha('Escolha pagar com Experiência ou Corrupção.');
    }
    final a = artefatos.where((x) => x.id == artefatoDoPersonagemId).firstOrNull;
    if (a == null) return const Falha('Artefato não encontrado.');
    if (a.vinculado) return Falha('${a.artefato.titulo} já está vinculado.');

    final pago = forma == FormaVinculo.experiencia
        ? _gastarXp(RegrasSymbaroum.custoDeVinculo,
            'Vínculo: ${a.artefato.titulo}', agora)
        : Sucesso(sofrerCorrupcaoPermanente(RegrasSymbaroum.custoDeVinculo));

    return pago.map((p) => p.copyWith(artefatos: List.unmodifiable([
          for (final x in p.artefatos) x.id == a.id ? x.vincular(forma) : x,
        ])));
  }

  // ===== Dinheiro =====

  Personagem receber(Dinheiro valor) => copyWith(dinheiro: dinheiro + valor);

  Resultado<Personagem> gastar(Dinheiro valor) {
    if (dinheiro < valor) {
      return Falha('Dinheiro insuficiente: tem ${dinheiro.formatar()}, '
          'precisa de ${valor.formatar()}.');
    }
    return Sucesso(copyWith(dinheiro: dinheiro - valor));
  }

  // ===== Dados descritivos =====

  /// Edita nome, ocupação, arquétipo e perfil. Não mexe em regras.
  Resultado<Personagem> editarDados({
    String? nome,
    String? ocupacao,
    Arquetipo? arquetipo,
    bool removerArquetipo = false,
    Perfil? perfil,
  }) {
    if (nome != null && nome.trim().isEmpty) {
      return const Falha('O personagem precisa de um nome.');
    }
    final copia = copyWith(nome: nome?.trim(), ocupacao: ocupacao, perfil: perfil);
    if (!removerArquetipo) return Sucesso(arquetipo == null ? copia : copia.copyWith(arquetipo: arquetipo));
    return Sucesso(Personagem(
      id: id,
      jogadorId: jogadorId,
      nome: copia.nome,
      ocupacao: copia.ocupacao,
      raca: raca,
      perfil: copia.perfil,
      atributos: atributos,
      vitalidadeAtual: vitalidadeAtual,
      corrupcao: corrupcao,
      experiencia: experiencia,
      dinheiro: dinheiro,
      estigmas: estigmas,
      habilidades: habilidades,
      inventario: inventario,
      artefatos: artefatos,
      regras: regras,
      estado: estado,
      registrosDeVida: registrosDeVida,
      anotacoes: anotacoes,
      atualizadoEm: atualizadoEm,
    ));
  }

  Personagem removerEstigma(String estigma) =>
      copyWith(estigmas: List.unmodifiable(estigmas.where((e) => e != estigma)));

  // ===== Cópia =====

  Personagem copyWith({
    String? nome,
    String? ocupacao,
    Raca? raca,
    Arquetipo? arquetipo,
    Perfil? perfil,
    Atributos? atributos,
    int? vitalidadeAtual,
    Corrupcao? corrupcao,
    Experiencia? experiencia,
    Dinheiro? dinheiro,
    List<String>? estigmas,
    List<HabilidadeAprendida>? habilidades,
    List<ItemDoInventario>? inventario,
    List<ArtefatoDoPersonagem>? artefatos,
    RegrasDaCampanha? regras,
    EstadoDeSaude? estado,
    List<RegistroDeVida>? registrosDeVida,
    List<Anotacao>? anotacoes,
    DateTime? atualizadoEm,
  }) =>
      Personagem(
        id: id,
        jogadorId: jogadorId,
        nome: nome ?? this.nome,
        ocupacao: ocupacao ?? this.ocupacao,
        raca: raca ?? this.raca,
        arquetipo: arquetipo ?? this.arquetipo,
        perfil: perfil ?? this.perfil,
        atributos: atributos ?? this.atributos,
        vitalidadeAtual: vitalidadeAtual ?? this.vitalidadeAtual,
        corrupcao: corrupcao ?? this.corrupcao,
        experiencia: experiencia ?? this.experiencia,
        dinheiro: dinheiro ?? this.dinheiro,
        estigmas: estigmas ?? this.estigmas,
        habilidades: habilidades ?? this.habilidades,
        inventario: inventario ?? this.inventario,
        artefatos: artefatos ?? this.artefatos,
        regras: regras ?? this.regras,
        estado: estado ?? this.estado,
        registrosDeVida: registrosDeVida ?? this.registrosDeVida,
        anotacoes: anotacoes ?? this.anotacoes,
        atualizadoEm: atualizadoEm ?? this.atualizadoEm,
      );
}
