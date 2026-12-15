import '../entities/artefato.dart';
import '../entities/habilidade.dart';
import '../entities/item.dart';
import '../entities/raca.dart';

/// Quantas entradas o catálogo do aparelho tem, por tipo.
class ResumoDoCatalogo {
  final int habilidades;
  final int qualidades;
  final int itens;
  final int artefatos;
  final int racas;

  const ResumoDoCatalogo({
    this.habilidades = 0,
    this.qualidades = 0,
    this.itens = 0,
    this.artefatos = 0,
    this.racas = 0,
  });

  bool get vazio => habilidades + qualidades + itens + artefatos + racas == 0;
}

/// O que uma importação fez. Cada habilidade, traço, item ou artefato
/// existe uma vez só: o que já existia (pelo id, ou pelo mesmo nome e tipo)
/// é atualizado em vez de duplicado.
class ResultadoDaImportacao {
  final int novas;
  final int atualizadas;

  /// Entradas repetidas dentro do próprio arquivo, juntadas numa só.
  final int repetidas;

  const ResultadoDaImportacao({this.novas = 0, this.atualizadas = 0, this.repetidas = 0});

  int get total => novas + atualizadas;
}

/// Acesso ao catálogo guardado no aparelho. Ele vem do catálogo embutido no
/// app (quando o app foi gerado com ele), de arquivos importados pelo
/// jogador e do cadastro manual.
abstract interface class CompendioRepository {
  Future<List<Habilidade>> habilidades();
  Future<Habilidade?> habilidade(String id);

  Future<List<Qualidade>> qualidades();

  Future<List<Item>> itens();
  Future<Item?> item(String id);

  Future<List<Artefato>> artefatos();
  Future<Artefato?> artefato(String id);

  /// Raças jogáveis. O app não traz raças no código: sem catálogo, a lista
  /// vem vazia.
  Future<List<Raca>> racas();
  Future<Raca?> raca(String id);

  Future<ResumoDoCatalogo> resumo();

  /// Importa um arquivo JSON ou XML (pelo [nomeDoArquivo]). Nada é
  /// duplicado: uma entrada com o mesmo id, ou com o mesmo nome e tipo de
  /// uma que já existe, atualiza a existente (que mantém o id, para as fichas
  /// continuarem ligadas a ela). Lança [FormatException] com a explicação se
  /// o arquivo for inválido.
  Future<ResultadoDaImportacao> importar(String nomeDoArquivo, String conteudo);

  /// Habilidade, poder, ritual, traço, dádiva ou fardo cadastrado à mão.
  Future<void> salvarHabilidade(Habilidade habilidade);

  /// Raça cadastrada à mão.
  Future<void> salvarRaca(Raca raca);

  /// Itens e artefatos criados pelo jogador.
  Future<void> salvarItemPersonalizado(Item item);
  Future<void> salvarArtefatoPersonalizado(Artefato artefato);
}
