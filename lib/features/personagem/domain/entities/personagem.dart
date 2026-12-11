import '../../../../core/dinheiro.dart';
import '../../../../core/resultado.dart';
import '../../../compendio/domain/entities/artefato.dart';
import '../../../compendio/domain/entities/enums.dart';
import '../../../compendio/domain/entities/habilidade.dart';
import '../../../compendio/domain/entities/item.dart';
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

    /// Dádivas e fardos que a raça dá de graça (veja
    /// `RegrasSymbaroum.concessoesDaRaca`). Fardos da raça também dão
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
    final permitidos = RegrasSymbaroum.concessoesDaRaca(raca).opcionais;
    for (final h in opcionaisRaciais) {
      if (!permitidos.contains(h.id)) {
        return Falha('${raca.rotulo} não pode comprar ${h.nome} como traço da raça.');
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

  int get vitalidadeMaxima => RegrasSymbaroum.vitalidadeMaxima(atributos.vigoroso);
  int get limiarDeDor => RegrasSymbaroum.limiarDeDor(atributos.vigoroso);
  int get limiarDeCorrupcao => RegrasSymbaroum.limiarDeCorrupcao(atributos.resoluto);

  /// Desmaiado com Vitalidade 0: faz Testes de Morte a cada turno (LB).
  bool get morrendo => estado == EstadoDeSaude.desmaiado && vitalidadeAtual == 0;

  bool get morto => estado == EstadoDeSaude.morto;

  bool get marcado => RegrasSymbaroum.marcado(
      corrupcaoPermanente: corrupcao.permanente, resoluto: atributos.resoluto);

  bool get abominacao => RegrasSymbaroum.abominacao(
      corrupcaoTotal: corrupcao.total, resoluto: atributos.resoluto);

  Iterable<ItemDoInventario> get equipados => inventario.where((i) => i.equipado);

  Armadura? get armaduraEquipada {
    for (final i in equipados) {
      if (i.item case final Armadura a) return a;
    }
    return null;
  }

  int get maosOcupadas => equipados.fold(0, (s, i) => s + i.item.maos);

  /// Defesa = Rápido − Obstrutiva da armadura + bônus de escudo e qualidades.
  int get defesa {
    final obstrutiva = armaduraEquipada?.obstrutiva ?? 0;
    final bonus = equipados.fold(0, (s, i) => s + i.item.bonusDefesa);
    return atributos.rapido - obstrutiva + bonus;
  }

  /// Ids de tudo o que o personagem aprendeu ou recebeu.
  Set<String> get idsDasHabilidades => {for (final h in habilidades) h.habilidadeId};

  /// Tradições místicas que o personagem domina.
  Set<Tradicao> get tradicoes => {
        for (final h in habilidades)
          if (h.habilidade.concedeTradicao case final t?) t,
      };

  HabilidadeAprendida? habilidade(String habilidadeId) {
    for (final h in habilidades) {
      if (h.habilidadeId == habilidadeId) return h;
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

  Personagem sofrerCorrupcaoPermanente(int pontos) =>
      pontos <= 0 ? this : copyWith(corrupcao: corrupcao.sofrerPermanente(pontos));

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
  Resultado<Personagem> aprender(Habilidade nova, {required DateTime agora}) {
    if (habilidade(nova.id) != null) {
      return Falha('$nome já tem ${nova.nome}.');
    }
    final opcional = nova.tipo == TipoHabilidade.dadiva ||
        nova.tipo == TipoHabilidade.fardo;
    if (opcional && !regras.dadivasEFardos) {
      return const Falha('Dádivas e Fardos estão desligados nesta campanha.');
    }
    final impedimento = RegrasSymbaroum.impedimento(nova,
        raca: raca, possui: idsDasHabilidades, arquetipo: arquetipo, ocupacao: ocupacao);
    if (impedimento != null) return Falha('${nova.nome}: $impedimento');

    final custo = RegrasSymbaroum.custoParaAprender(nova.tipo);
    final descricao = custo < 0
        ? 'Fardo: ${nova.nome}'
        : 'Aprendeu ${nova.nome}';
    final pago = custo < 0
        ? Sucesso(_lancarXp(descricao, -custo, agora))
        : _gastarXp(custo, descricao, agora);

    return pago.map((p) {
      var r = p.copyWith(habilidades: List.unmodifiable([
        ...p.habilidades,
        HabilidadeAprendida(nova, NivelHabilidade.novato),
      ]));
      final daTradicao = nova.daTradicao(tradicoes);
      if (nova.tipo.corrompeAoAprender &&
          !daTradicao &&
          !RegrasSymbaroum.aprendeSemCorrupcao(raca, nova.id)) {
        r = r.sofrerCorrupcaoPermanente(
            RegrasSymbaroum.corrupcaoAoAprenderForaDaTradicao);
      }
      return r;
    });
  }

  /// Sobe uma habilidade já aprendida para o próximo nível. Para um
  /// dádiva acumulável, compra mais +1 (até +3) por 5 de Experiência.
  Resultado<Personagem> evoluir(String habilidadeId, {required DateTime agora}) {
    final atual = habilidade(habilidadeId);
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
    final descricao = acumula ? '${h.nome}: +${destino.index + 1}' : '${h.nome}: ${destino.rotulo}';
    return _gastarXp(custo, descricao, agora)
        .map((p) => p.copyWith(habilidades: List.unmodifiable([
              for (final h in p.habilidades)
                h.habilidadeId == habilidadeId ? h.comNivel(destino) : h,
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

    if (i.item is Armadura) {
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
