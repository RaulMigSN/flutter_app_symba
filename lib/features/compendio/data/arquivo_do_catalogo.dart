import 'dart:convert';

import 'package:xml/xml.dart';

import 'compendio_json.dart';

/// Tipos de entrada do catálogo, como ficam na coluna `tipo` do banco.
enum TipoDeEntrada {
  habilidade('habilidades'),
  qualidade('qualidades'),
  item('itens'),
  artefato('artefatos'),
  raca('racas');

  /// Chave da lista no arquivo JSON.
  final String chave;
  const TipoDeEntrada(this.chave);
}

/// Conteúdo de um arquivo de catálogo, já conferido: cada entrada está no
/// formato JSON do catálogo (snake_case), pronta para ir ao banco.
class ArquivoDoCatalogo {
  final Map<TipoDeEntrada, List<Map<String, dynamic>>> entradas;

  const ArquivoDoCatalogo(this.entradas);

  List<Map<String, dynamic>> de(TipoDeEntrada tipo) => entradas[tipo] ?? const [];

  int get total => entradas.values.fold(0, (soma, l) => soma + l.length);

  /// Lê pelo nome do arquivo: `.xml` é XML, o resto é JSON.
  static ArquivoDoCatalogo ler(String nomeDoArquivo, String conteudo) =>
      nomeDoArquivo.toLowerCase().endsWith('.xml') ? deXml(conteudo) : deJson(conteudo);

  /// O mesmo formato dos arquivos do catálogo: um objeto com qualquer uma
  /// das listas `habilidades`, `qualidades`, `itens`, `artefatos` e `racas`.
  /// [aceitaVazio] vale para o catálogo embutido, que pode ter uma lista vazia.
  static ArquivoDoCatalogo deJson(String conteudo, {bool aceitaVazio = false}) {
    final Object? raiz;
    try {
      raiz = jsonDecode(conteudo);
    } on FormatException catch (e) {
      throw FormatException('O arquivo não é um JSON válido: ${e.message}');
    }
    if (raiz is! Map<String, dynamic>) {
      throw const FormatException('O JSON precisa ser um objeto com as listas do catálogo.');
    }
    return _conferir(aceitaVazio: aceitaVazio, {
      for (final tipo in TipoDeEntrada.values)
        if (raiz[tipo.chave] case final List lista)
          tipo: [
            for (final e in lista)
              if (e is Map<String, dynamic>)
                e
              else
                throw FormatException('Em "${tipo.chave}", toda entrada precisa ser um objeto.'),
          ],
    });
  }

  /// XML equivalente ao JSON (veja docs/formato-do-catalogo.md):
  ///
  /// ```xml
  /// <catalogo>
  ///   <habilidade id="atirador" nome="Atirador" tipo="habilidade" fonte="LB" pagina="116">
  ///     <descricao_geral>Especialista em arco e besta.</descricao_geral>
  ///     <nivel nivel="novato" acao="passiva">O dado de dano sobe um passo.</nivel>
  ///   </habilidade>
  ///   <item id="arco" tipo="arma" nome="Arco" categoria="projetil" dano="1D8" preco_ortegas="500"/>
  /// </catalogo>
  /// ```
  static ArquivoDoCatalogo deXml(String conteudo) {
    final XmlDocument doc;
    try {
      doc = XmlDocument.parse(conteudo);
    } on XmlException catch (e) {
      throw FormatException('O arquivo não é um XML válido: ${e.message}');
    }
    final raiz = doc.rootElement;
    if (raiz.name.local != 'catalogo') {
      throw const FormatException('O XML precisa começar com <catalogo>.');
    }
    // Aceita as entradas soltas em <catalogo> ou dentro de <habilidades>, <itens>...
    Iterable<XmlElement> elementos(TipoDeEntrada tipo) => [
          ...raiz.childElements.where((e) => e.name.local == tipo.name),
          for (final grupo in raiz.childElements.where((e) => e.name.local == tipo.chave))
            ...grupo.childElements.where((e) => e.name.local == tipo.name),
        ];
    return _conferir({
      for (final tipo in TipoDeEntrada.values)
        if (elementos(tipo) case final l when l.isNotEmpty) tipo: [for (final e in l) _xmlParaJson(e)],
    });
  }

  static const _inteiros = {'pagina', 'preco_ortegas', 'maos', 'obstrutiva', 'bonus_defesa'};
  static const _logicos = {'acumulavel', 'mistica', 'menor', 'personalizado', 'caseira'};
  static const _listas = {'tradicoes', 'qualidades', 'fixas', 'escolha_entre', 'opcionais', 'sem_corrupcao'};

  static Object _valor(String chave, String texto) {
    if (_inteiros.contains(chave)) {
      return int.tryParse(texto.trim()) ??
          (throw FormatException('"$chave" precisa ser um número inteiro, veio "$texto".'));
    }
    if (_logicos.contains(chave)) return texto.trim() == 'true' || texto.trim() == 'sim';
    if (_listas.contains(chave)) {
      return [for (final p in texto.split(RegExp(r'[\s,]+'))) if (p.isNotEmpty) p];
    }
    return texto;
  }

  /// Atributos e elementos de texto viram campos; `<nivel>` vira
  /// `descricoes` e `<poder>` vira `poderes`.
  static Map<String, dynamic> _xmlParaJson(XmlElement e) {
    final j = <String, dynamic>{
      for (final a in e.attributes) a.name.local: _valor(a.name.local, a.value),
    };
    for (final filho in e.childElements) {
      final nome = filho.name.local;
      switch (nome) {
        case 'nivel':
          (j['descricoes'] ??= <Map<String, dynamic>>[]).add({
            for (final a in filho.attributes) a.name.local: a.value,
            'texto': filho.innerText.trim(),
          });
        case 'poder':
          (j['poderes'] ??= <Map<String, dynamic>>[]).add({
            for (final a in filho.attributes) a.name.local: a.value,
            if (filho.innerText.trim().isNotEmpty) 'descricao': filho.innerText.trim(),
          });
        default:
          j[nome] = _valor(nome, filho.innerText.trim());
      }
    }
    return j;
  }

  /// Converte cada entrada para conferir o formato; o erro diz qual entrada
  /// falhou, para o jogador achar no arquivo.
  static ArquivoDoCatalogo _conferir(
    Map<TipoDeEntrada, List<Map<String, dynamic>>> entradas, {
    bool aceitaVazio = false,
  }) {
    if (!aceitaVazio && entradas.values.every((l) => l.isEmpty)) {
      throw const FormatException(
          'Nenhuma entrada encontrada. O arquivo precisa ter habilidades, qualidades, itens, artefatos ou raças.');
    }
    for (final MapEntry(key: tipo, value: lista) in entradas.entries) {
      for (final (i, j) in lista.indexed) {
        final nome = j['id'] ?? j['nome'] ?? j['titulo'] ?? '${tipo.name} ${i + 1}';
        try {
          switch (tipo) {
            case TipoDeEntrada.habilidade:
              CompendioJson.habilidadeDeJson(j);
            case TipoDeEntrada.qualidade:
              CompendioJson.qualidadeDeJson(j);
            case TipoDeEntrada.item:
              CompendioJson.itemDeJson(j, const {});
            case TipoDeEntrada.artefato:
              CompendioJson.artefatoDeJson(j);
            case TipoDeEntrada.raca:
              CompendioJson.racaDeJson(j);
          }
        } catch (e) {
          final motivo = switch (e) {
            FormatException(:final message, :final source?) => '$message: $source',
            FormatException(:final message) => message,
            ArgumentError(:final message) => '$message',
            _ => 'campo faltando ou com o tipo errado',
          };
          throw FormatException('Entrada inválida em ${tipo.chave} ("$nome"): $motivo.');
        }
      }
    }
    return ArquivoDoCatalogo(entradas);
  }
}
