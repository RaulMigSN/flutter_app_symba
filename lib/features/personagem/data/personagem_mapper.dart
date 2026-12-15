import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/dinheiro.dart';
import '../../../core/json_enum.dart';
import '../../compendio/domain/entities/artefato.dart';
import '../../compendio/domain/entities/enums.dart';
import '../../compendio/domain/entities/habilidade.dart';
import '../../compendio/domain/entities/item.dart';
import '../domain/entities/atributos.dart';
import '../domain/entities/corrupcao.dart';
import '../domain/entities/experiencia.dart';
import '../domain/entities/perfil.dart';
import '../domain/entities/personagem.dart';
import '../domain/entities/posses.dart';
import '../domain/entities/raca_e_arquetipo.dart';
import '../domain/entities/saude_e_anotacoes.dart';

/// Linhas do banco que compõem um personagem.
class PersonagemLinhas {
  final PersonagemRow personagem;
  final List<HabilidadeAprendidaRow> habilidades;
  final List<ItemDoInventarioRow> itens;
  final List<ArtefatoDoPersonagemRow> artefatos;
  final List<LancamentoXpRow> lancamentos;
  final List<RegistroDeVidaRow> registrosDeVida;
  final List<AnotacaoRow> anotacoes;

  const PersonagemLinhas({
    required this.personagem,
    required this.habilidades,
    required this.itens,
    required this.artefatos,
    required this.lancamentos,
    this.registrosDeVida = const [],
    this.anotacoes = const [],
  });
}

/// Resolve ids do catálogo. Quando algo sumiu do catálogo, o mapper cria
/// um marcador com o mesmo id, para o personagem não perder o dado ao salvar.
class CatalogoResolvido {
  final Map<String, Habilidade> habilidades;
  final Map<String, Item> itens;
  final Map<String, Artefato> artefatos;
  final Map<String, Raca> racas;

  const CatalogoResolvido({
    required this.habilidades,
    required this.itens,
    required this.artefatos,
    this.racas = const {},
  });
}

abstract final class PersonagemMapper {
  // ===== Domínio → banco =====

  static PersonagensCompanion paraLinha(Personagem p) => PersonagensCompanion.insert(
        id: p.id,
        jogadorId: p.jogadorId,
        nome: p.nome,
        ocupacao: Value(p.ocupacao),
        raca: p.raca.id,
        arquetipo: Value(p.arquetipo == null ? null : enumParaJson(p.arquetipo!)),
        astuto: p.atributos.astuto,
        discreto: p.atributos.discreto,
        persuasivo: p.atributos.persuasivo,
        preciso: p.atributos.preciso,
        rapido: p.atributos.rapido,
        resoluto: p.atributos.resoluto,
        vigilante: p.atributos.vigilante,
        vigoroso: p.atributos.vigoroso,
        vitalidadeAtual: p.vitalidadeAtual,
        corrupcaoPermanente: p.corrupcao.permanente,
        corrupcaoTemporaria: p.corrupcao.temporaria,
        dinheiroOrtegas: p.dinheiro.ortegas,
        perfilJson: jsonEncode(perfilParaJson(p.perfil)),
        imagem: Value(p.perfil.imagem),
        estigmasJson: jsonEncode(p.estigmas),
        regrasJson: jsonEncode(regrasParaJson(p.regras)),
        estado: Value(enumParaJson(p.estado)),
        atualizadoEm: p.atualizadoEm,
        excluidoEm: const Value(null),
      );

  static List<HabilidadesAprendidasCompanion> habilidadesParaLinhas(Personagem p) => [
        for (final h in p.habilidades)
          HabilidadesAprendidasCompanion.insert(
            personagemId: p.id,
            habilidadeId: h.habilidadeId,
            nivel: enumParaJson(h.nivel),
            daRaca: Value(h.daRaca),
            escolha: Value(h.escolha ?? ''),
          ),
      ];

  static List<ItensDoInventarioCompanion> itensParaLinhas(Personagem p) => [
        for (final i in p.inventario)
          ItensDoInventarioCompanion.insert(
            id: i.id,
            personagemId: p.id,
            itemId: i.item.id,
            quantidade: i.quantidade,
            equipado: i.equipado,
          ),
      ];

  static List<ArtefatosDoPersonagemCompanion> artefatosParaLinhas(Personagem p) => [
        for (final a in p.artefatos)
          ArtefatosDoPersonagemCompanion.insert(
            id: a.id,
            personagemId: p.id,
            artefatoId: a.artefato.id,
            vinculo: enumParaJson(a.vinculo),
          ),
      ];

  static List<LancamentosXpCompanion> lancamentosParaLinhas(Personagem p) => [
        for (final (i, l) in p.experiencia.lancamentos.indexed)
          LancamentosXpCompanion.insert(
            personagemId: p.id,
            ordem: i,
            descricao: l.descricao,
            valor: l.valor,
            data: l.data,
          ),
      ];

  static List<RegistrosDeVidaCompanion> registrosParaLinhas(Personagem p) => [
        for (final (i, r) in p.registrosDeVida.indexed)
          RegistrosDeVidaCompanion.insert(
            personagemId: p.id,
            ordem: i,
            data: r.data,
            variacao: r.variacao,
            vitalidade: r.vitalidade,
            motivo: r.motivo,
          ),
      ];

  static List<AnotacoesCompanion> anotacoesParaLinhas(Personagem p) => [
        for (final a in p.anotacoes)
          AnotacoesCompanion.insert(
            id: a.id,
            personagemId: p.id,
            titulo: a.titulo,
            texto: a.texto,
            atualizadaEm: a.atualizadaEm,
          ),
      ];

  // ===== Banco → domínio =====

  static Personagem paraDominio(PersonagemLinhas l, CatalogoResolvido c) {
    final r = l.personagem;
    final lancamentos = [...l.lancamentos]..sort((a, b) => a.ordem.compareTo(b.ordem));
    final registros = [...l.registrosDeVida]..sort((a, b) => a.ordem.compareTo(b.ordem));
    return Personagem(
      id: r.id,
      jogadorId: r.jogadorId,
      nome: r.nome,
      ocupacao: r.ocupacao,
      raca: c.racas[r.raca] ?? Raca.foraDoCatalogo(r.raca),
      arquetipo: enumDeJsonOuNulo(Arquetipo.values, r.arquetipo),
      perfil: perfilDeJson(jsonDecode(r.perfilJson) as Map<String, dynamic>, imagem: r.imagem),
      atributos: Atributos(
        astuto: r.astuto,
        discreto: r.discreto,
        persuasivo: r.persuasivo,
        preciso: r.preciso,
        rapido: r.rapido,
        resoluto: r.resoluto,
        vigilante: r.vigilante,
        vigoroso: r.vigoroso,
      ),
      vitalidadeAtual: r.vitalidadeAtual,
      corrupcao: Corrupcao(permanente: r.corrupcaoPermanente, temporaria: r.corrupcaoTemporaria),
      experiencia: Experiencia(List.unmodifiable([
        for (final x in lancamentos)
          LancamentoXp(descricao: x.descricao, valor: x.valor, data: x.data),
      ])),
      dinheiro: Dinheiro(r.dinheiroOrtegas),
      estigmas: List.unmodifiable((jsonDecode(r.estigmasJson) as List).cast<String>()),
      regras: regrasDeJson(jsonDecode(r.regrasJson) as Map<String, dynamic>),
      habilidades: List.unmodifiable([
        for (final h in l.habilidades)
          HabilidadeAprendida(
            c.habilidades[h.habilidadeId] ??
                Habilidade(
                    id: h.habilidadeId,
                    nome: '${h.habilidadeId} (fora do catálogo)',
                    tipo: TipoHabilidade.habilidade),
            enumDeJson(NivelHabilidade.values, h.nivel),
            daRaca: h.daRaca,
            escolha: h.escolha.isEmpty ? null : h.escolha,
          ),
      ]),
      inventario: List.unmodifiable([
        for (final i in l.itens)
          ItemDoInventario(
            id: i.id,
            item: c.itens[i.itemId] ??
                ItemComum(id: i.itemId, nome: '${i.itemId} (fora do catálogo)'),
            quantidade: i.quantidade,
            equipado: i.equipado,
          ),
      ]),
      artefatos: List.unmodifiable([
        for (final a in l.artefatos)
          ArtefatoDoPersonagem(
            id: a.id,
            artefato: c.artefatos[a.artefatoId] ??
                Artefato(id: a.artefatoId, titulo: '${a.artefatoId} (fora do catálogo)', poderes: const []),
            vinculo: enumDeJson(FormaVinculo.values, a.vinculo),
          ),
      ]),
      estado: enumDeJson(EstadoDeSaude.values, r.estado),
      registrosDeVida: List.unmodifiable([
        for (final x in registros)
          RegistroDeVida(data: x.data, variacao: x.variacao, vitalidade: x.vitalidade, motivo: x.motivo),
      ]),
      anotacoes: List.unmodifiable([
        for (final a in [...l.anotacoes]..sort((a, b) => b.atualizadaEm.compareTo(a.atualizadaEm)))
          Anotacao(id: a.id, titulo: a.titulo, texto: a.texto, atualizadaEm: a.atualizadaEm),
      ]),
      atualizadoEm: r.atualizadoEm,
    );
  }

  // ===== Partes em JSON =====

  static Map<String, dynamic> perfilParaJson(Perfil p) => {
        'idade': p.idade,
        'altura': p.altura,
        'peso': p.peso,
        'aparencia': p.aparencia,
        'historico': p.historico,
        'sombra': p.sombra,
        'citacao': p.citacao,
        'objetivo_pessoal': p.objetivoPessoal,
        'amigos_e_companheiros': p.amigosECompanheiros,
        'outras_riquezas': p.outrasRiquezas,
      };

  static Perfil perfilDeJson(Map<String, dynamic> j, {Uint8List? imagem}) => Perfil(
        idade: j['idade'] as int?,
        altura: (j['altura'] as num?)?.toDouble(),
        peso: (j['peso'] as num?)?.toDouble(),
        aparencia: (j['aparencia'] as String?) ?? '',
        historico: (j['historico'] as String?) ?? '',
        sombra: (j['sombra'] as String?) ?? '',
        citacao: (j['citacao'] as String?) ?? '',
        objetivoPessoal: (j['objetivo_pessoal'] as String?) ?? '',
        amigosECompanheiros: (j['amigos_e_companheiros'] as String?) ?? '',
        outrasRiquezas: (j['outras_riquezas'] as String?) ?? '',
        imagem: imagem,
      );

  static Map<String, dynamic> regrasParaJson(RegrasDaCampanha r) => {
        'dadivas_e_fardos': r.dadivasEFardos,
      };

  static RegrasDaCampanha regrasDeJson(Map<String, dynamic> j) => RegrasDaCampanha(
        dadivasEFardos: (j['dadivas_e_fardos'] as bool?) ?? (j['beneficios_e_fardos'] as bool?) ?? true,
      );
}
