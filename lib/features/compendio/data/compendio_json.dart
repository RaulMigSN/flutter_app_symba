import 'dart:convert';

import '../../../core/dado.dart';
import '../../../core/dinheiro.dart';
import '../../../core/json_enum.dart';
import '../domain/entities/artefato.dart';
import '../domain/entities/enums.dart';
import '../domain/entities/habilidade.dart';
import '../domain/entities/item.dart';
import '../domain/entities/raca.dart';

/// Conversão entre o catálogo e JSON (snake_case).
///
/// Usado para os arquivos em `assets/compendio` e para os itens
/// personalizados salvos no banco local.
abstract final class CompendioJson {
  // ===== Habilidades =====

  static List<Habilidade> lerHabilidades(String json) {
    final raiz = jsonDecode(json) as Map<String, dynamic>;
    return [
      for (final h in raiz['habilidades'] as List) habilidadeDeJson(h as Map<String, dynamic>),
    ];
  }

  static Habilidade habilidadeDeJson(Map<String, dynamic> j) => Habilidade(
        id: j['id'] as String,
        nome: j['nome'] as String,
        tipo: enumDeJson(TipoHabilidade.values, j['tipo'] as String),
        descricaoGeral: (j['descricao_geral'] as String?) ?? '',
        tradicoes: [
          for (final t in (j['tradicoes'] as List?) ?? [?j['tradicao']]) enumDeJson(Tradicao.values, t as String),
        ],
        restritoA: j['restrito_a'] as String?,
        comumPara: j['comum_para'] as String?,
        fonte: j['fonte'] as String?,
        pagina: j['pagina'] as int?,
        concedeTradicao: enumDeJsonOuNulo(Tradicao.values, j['concede_tradicao']),
        acumulavel: (j['acumulavel'] as bool?) ?? false,
        descricoes: [
          for (final d in (j['descricoes'] as List?) ?? const [])
            DescricaoNivel(
              nivel: enumDeJson(NivelHabilidade.values, d['nivel'] as String),
              acao: enumDeJson(TipoAcao.values, d['acao'] as String),
              texto: d['texto'] as String,
            ),
        ],
      );

  static Map<String, dynamic> habilidadeParaJson(Habilidade h) => {
        'id': h.id,
        'nome': h.nome,
        'tipo': enumParaJson(h.tipo),
        'descricao_geral': h.descricaoGeral,
        if (h.tradicoes.isNotEmpty) 'tradicoes': [for (final t in h.tradicoes) enumParaJson(t)],
        if (h.restritoA != null) 'restrito_a': h.restritoA,
        if (h.comumPara != null) 'comum_para': h.comumPara,
        if (h.fonte != null) 'fonte': h.fonte,
        if (h.pagina != null) 'pagina': h.pagina,
        if (h.concedeTradicao != null) 'concede_tradicao': enumParaJson(h.concedeTradicao!),
        if (h.acumulavel) 'acumulavel': true,
        'descricoes': [
          for (final d in h.descricoes)
            {'nivel': enumParaJson(d.nivel), 'acao': enumParaJson(d.acao), 'texto': d.texto},
        ],
      };

  // ===== Qualidades e itens =====

  static List<Qualidade> lerQualidades(String json) {
    final raiz = jsonDecode(json) as Map<String, dynamic>;
    return [
      for (final q in raiz['qualidades'] as List) qualidadeDeJson(q as Map<String, dynamic>),
    ];
  }

  static List<Item> lerItens(String json, {List<Qualidade>? qualidades}) {
    final raiz = jsonDecode(json) as Map<String, dynamic>;
    final porId = {for (final q in qualidades ?? lerQualidades(json)) q.id: q};
    return [
      for (final i in raiz['itens'] as List) itemDeJson(i as Map<String, dynamic>, porId),
    ];
  }

  static Qualidade qualidadeDeJson(Map<String, dynamic> j) => Qualidade(
        id: j['id'] as String,
        nome: j['nome'] as String,
        descricao: (j['descricao'] as String?) ?? '',
        mistica: (j['mistica'] as bool?) ?? false,
        bonusDefesa: (j['bonus_defesa'] as int?) ?? 0,
      );

  /// [qualidades] resolve os ids; um id desconhecido vira uma qualidade só
  /// com nome, para não perder o dado.
  static Item itemDeJson(Map<String, dynamic> j, Map<String, Qualidade> qualidades) {
    final id = j['id'] as String;
    final nome = j['nome'] as String;
    final descricao = (j['descricao'] as String?) ?? '';
    final preco = Dinheiro((j['preco_ortegas'] as int?) ?? 0);
    final personalizado = (j['personalizado'] as bool?) ?? false;
    final quals = [
      for (final q in (j['qualidades'] as List?) ?? const [])
        qualidades[q] ?? Qualidade(id: q as String, nome: q),
    ];
    return switch (j['tipo'] as String) {
      'arma' => Arma(
          id: id,
          nome: nome,
          descricao: descricao,
          preco: preco,
          qualidades: quals,
          personalizado: personalizado,
          categoria: enumDeJson(CategoriaArma.values, j['categoria'] as String),
          dano: Dado.ler(j['dano'] as String),
          maosEspecificas: j['maos'] as int?,
        ),
      'armadura' => Armadura(
          id: id,
          nome: nome,
          descricao: descricao,
          preco: preco,
          qualidades: quals,
          personalizado: personalizado,
          peso: enumDeJson(PesoArmadura.values, j['peso'] as String),
          protecao: j['protecao'] == null ? null : Dado.ler(j['protecao'] as String),
          obstrutiva: j['obstrutiva'] as int?,
        ),
      'elixir' => Elixir(
          id: id,
          nome: nome,
          descricao: descricao,
          preco: preco,
          personalizado: personalizado,
          efeito: (j['efeito'] as String?) ?? '',
        ),
      'comum' => ItemComum(
          id: id, nome: nome, descricao: descricao, preco: preco, personalizado: personalizado),
      final outro => throw FormatException('Tipo de item desconhecido', outro),
    };
  }

  static Map<String, dynamic> itemParaJson(Item i) => {
        'id': i.id,
        'nome': i.nome,
        'descricao': i.descricao,
        'preco_ortegas': i.preco.ortegas,
        'personalizado': i.personalizado,
        'qualidades': [for (final q in i.qualidades) q.id],
        ...switch (i) {
          Arma a => {
              'tipo': 'arma',
              'categoria': enumParaJson(a.categoria),
              'dano': a.dano.toString(),
              if (a.maosEspecificas != null) 'maos': a.maosEspecificas,
            },
          Armadura a => {
              'tipo': 'armadura',
              'peso': enumParaJson(a.peso),
              'protecao': a.protecao.toString(),
              'obstrutiva': a.obstrutiva,
            },
          Elixir e => {'tipo': 'elixir', 'efeito': e.efeito},
          ItemComum _ => {'tipo': 'comum'},
        },
      };

  // ===== Raças =====

  static List<String> _lista(Object? v) => [for (final x in (v as List?) ?? const []) x as String];

  static Raca racaDeJson(Map<String, dynamic> j) => Raca(
        id: j['id'] as String,
        nome: j['nome'] as String,
        descricao: (j['descricao'] as String?) ?? '',
        fonte: j['fonte'] as String?,
        pagina: j['pagina'] as int?,
        fixas: _lista(j['fixas']),
        escolhaEntre: _lista(j['escolha_entre']),
        opcionais: _lista(j['opcionais']),
        semCorrupcao: _lista(j['sem_corrupcao']),
        caseira: (j['caseira'] as bool?) ?? false,
      );

  static Map<String, dynamic> racaParaJson(Raca r) => {
        'id': r.id,
        'nome': r.nome,
        if (r.descricao.isNotEmpty) 'descricao': r.descricao,
        if (r.fonte != null) 'fonte': r.fonte,
        if (r.pagina != null) 'pagina': r.pagina,
        if (r.fixas.isNotEmpty) 'fixas': r.fixas,
        if (r.escolhaEntre.isNotEmpty) 'escolha_entre': r.escolhaEntre,
        if (r.opcionais.isNotEmpty) 'opcionais': r.opcionais,
        if (r.semCorrupcao.isNotEmpty) 'sem_corrupcao': r.semCorrupcao,
        if (r.caseira) 'caseira': true,
      };

  // ===== Artefatos =====

  static Artefato artefatoDeJson(Map<String, dynamic> j) => Artefato(
        id: j['id'] as String,
        titulo: j['titulo'] as String,
        descricao: (j['descricao'] as String?) ?? '',
        menor: (j['menor'] as bool?) ?? false,
        personalizado: (j['personalizado'] as bool?) ?? false,
        poderes: [
          for (final p in (j['poderes'] as List?) ?? const [])
            PoderDeArtefato(
              nome: p['nome'] as String,
              descricao: (p['descricao'] as String?) ?? '',
              requisito: p['requisito'] as String?,
              acao: enumDeJson(TipoAcao.values, p['acao'] as String),
              corrupcao: p['corrupcao'] == null ? null : Dado.ler(p['corrupcao'] as String),
            ),
        ],
      );

  static Map<String, dynamic> artefatoParaJson(Artefato a) => {
        'id': a.id,
        'titulo': a.titulo,
        'descricao': a.descricao,
        'menor': a.menor,
        'personalizado': a.personalizado,
        'poderes': [
          for (final p in a.poderes)
            {
              'nome': p.nome,
              'descricao': p.descricao,
              if (p.requisito != null) 'requisito': p.requisito,
              'acao': enumParaJson(p.acao),
              if (p.corrupcao != null) 'corrupcao': p.corrupcao.toString(),
            },
        ],
      };
}
