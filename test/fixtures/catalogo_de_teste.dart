import 'dart:convert';

/// Catálogo mínimo e inventado, só para os testes: nenhum nome, número ou
/// texto vem dos livros (os ids de regras, como Atirador, são os do app). O catálogo completo não fica no repositório.
final habilidadesDeTeste = jsonEncode({
  'habilidades': [
    {'id': 'teurgia', 'nome': 'Teurgia', 'tipo': 'habilidade', 'concede_tradicao': 'teurgia'},
    {
      'id': 'mao_morna',
      'nome': 'Mão Morna',
      'tipo': 'poder_mistico',
      'tradicoes': ['teurgia'],
    },
    {'id': 'atributo_excepcional', 'nome': 'Atributo Excepcional', 'tipo': 'habilidade'},
    {'id': 'atirador', 'nome': 'Atirador', 'tipo': 'habilidade'},
  ],
});

final itensDeTeste = jsonEncode({
  'qualidades': [
    {'id': 'obstrutiva', 'nome': 'Obstrutiva'},
    {'id': 'flexivel', 'nome': 'Flexível'},
    {'id': 'equilibrada', 'nome': 'Equilibrada', 'bonus_defesa': 1},
  ],
  'itens': [
    {'id': 'arma_de_uma_mao', 'tipo': 'arma', 'nome': 'Arma de uma mão', 'categoria': 'uma_mao', 'dano': '1D8'},
    {
      'id': 'escudo_de_bronze',
      'tipo': 'arma',
      'nome': 'Escudo de bronze',
      'categoria': 'escudo',
      'dano': '1D4',
      'qualidades': ['equilibrada'],
    },
    {
      'id': 'gibao_acolchoado',
      'tipo': 'armadura',
      'nome': 'Gibão acolchoado',
      'peso': 'media',
      'qualidades': ['obstrutiva', 'flexivel'],
    },
    {'id': 'cha_de_casca_amarga', 'tipo': 'elixir', 'nome': 'Chá de casca amarga'},
  ],
});

final artefatosDeTeste = jsonEncode({'artefatos': <Object>[]});

/// Raça inventada: as dos livros não ficam no repositório.
final racasDeTeste = jsonEncode({
  'racas': [
    {
      'id': 'povo_do_vale',
      'nome': 'Povo do Vale',
      'descricao': 'Raça inventada para os testes.',
    },
  ],
});

/// Leitor de assets com o catálogo de teste, como se o app tivesse sido
/// gerado com ele embutido.
Future<String> lerCatalogoDeTeste(String caminho) async => switch (caminho) {
      'assets/compendio/habilidades.json' => habilidadesDeTeste,
      'assets/compendio/itens.json' => itensDeTeste,
      'assets/compendio/artefatos.json' => artefatosDeTeste,
      'assets/compendio/racas.json' => racasDeTeste,
      _ => throw StateError('Asset não encontrado: $caminho'),
    };

/// Leitor de um app gerado sem o catálogo completo.
Future<String> lerSemCatalogo(String caminho) async => throw StateError('Asset não encontrado: $caminho');
