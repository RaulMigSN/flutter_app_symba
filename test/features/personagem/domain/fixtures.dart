import 'package:flutter_app_symba/core/dado.dart';
import 'package:flutter_app_symba/core/dinheiro.dart';
import 'package:flutter_app_symba/features/compendio/domain/entities/artefato.dart';
import 'package:flutter_app_symba/features/compendio/domain/entities/enums.dart';
import 'package:flutter_app_symba/features/compendio/domain/entities/habilidade.dart';
import 'package:flutter_app_symba/features/compendio/domain/entities/item.dart';
import 'package:flutter_app_symba/features/personagem/domain/entities/atributos.dart';
import 'package:flutter_app_symba/features/personagem/domain/entities/personagem.dart';
import 'package:flutter_app_symba/features/personagem/domain/entities/raca_e_arquetipo.dart';

final agora = DateTime(2026, 12, 11, 20);

/// Raças inventadas para os testes (as dos livros vêm só do catálogo).
const povoDoVale = Raca(id: 'povo_do_vale', nome: 'Povo do Vale');
const filhosDaBruma = Raca(
  id: 'filhos_da_bruma',
  nome: 'Filhos da Bruma',
  opcionais: ['pele_de_casca', 'olho_de_rastreador'],
);
const gentesDaPedra = Raca(
  id: 'gentes_da_pedra',
  nome: 'Gentes da Pedra',
  fixas: ['memoria_de_pedra', 'paria'],
  opcionais: ['eco_da_pedra'],
  semCorrupcao: ['eco_da_pedra'],
);

/// Uma distribuição válida (soma 80, um único 15).
const atributosTilda = Atributos(
  astuto: 13,
  discreto: 5,
  persuasivo: 7,
  preciso: 10,
  rapido: 11,
  resoluto: 15,
  vigilante: 9,
  vigoroso: 10,
);

Personagem novoPersonagem({
  Atributos atributos = atributosTilda,
  RegrasDaCampanha regras = const RegrasDaCampanha(),
}) =>
    Personagem.criar(
      id: 'p1',
      jogadorId: 'j1',
      nome: 'Tilda',
      raca: povoDoVale,
      atributos: atributos,
      agora: agora,
      regras: regras,
    ).valor;

const acrobacias = Habilidade(id: 'acrobacias', nome: 'Acrobacias', tipo: TipoHabilidade.habilidade);
const bruxaria = Habilidade(
  id: 'bruxaria',
  nome: 'Bruxaria',
  tipo: TipoHabilidade.habilidade,
  concedeTradicao: Tradicao.bruxaria,
);
const metamorfose = Habilidade(
  id: 'metamorfose',
  nome: 'Metamorfose',
  tipo: TipoHabilidade.poderMistico,
  tradicoes: [Tradicao.bruxaria],
);
const raioDeFogo = Habilidade(
  id: 'chama_palida',
  nome: 'Chama Pálida',
  tipo: TipoHabilidade.poderMistico,
  tradicoes: [Tradicao.magismo],
);
const contatos = Habilidade(id: 'contatos', nome: 'Contatos', tipo: TipoHabilidade.dadiva);
const paria = Habilidade(id: 'paria', nome: 'Pária', tipo: TipoHabilidade.fardo);

const espada = Arma(
  id: 'espada',
  nome: 'Espada',
  categoria: CategoriaArma.umaMao,
  dano: Dado.d8(),
  preco: Dinheiro.de(taleres: 5),
);
const adaga = Arma(id: 'adaga', nome: 'Adaga', categoria: CategoriaArma.curta, dano: Dado.d6());
const machadoDuplo = Arma(
  id: 'machado',
  nome: 'Machado de lenhador',
  categoria: CategoriaArma.pesada,
  dano: Dado.d12(),
);
const escudo = Arma(id: 'escudo', nome: 'Escudo', categoria: CategoriaArma.escudo, dano: Dado.d4());
final armaduraLeve = Armadura(id: 'couro', nome: 'Couro curtido', peso: PesoArmadura.leve);
final cotaDeMalha = Armadura(id: 'cota', nome: 'Cota de Malha', peso: PesoArmadura.media);
const corda = ItemComum(id: 'corda', nome: 'Corda');

const aguaDoCrepusculo = Artefato(
  id: 'agua',
  titulo: 'Amuleto da Lua Velha',
  poderes: [PoderDeArtefato(nome: 'Luar', acao: TipoAcao.livre, corrupcao: Dado.d4())],
);
