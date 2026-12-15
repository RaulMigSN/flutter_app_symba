import '../entities/artefato.dart';
import '../entities/habilidade.dart';
import '../entities/item.dart';

/// Quantas entradas o catálogo do aparelho tem, por tipo.
class ResumoDoCatalogo {
  final int habilidades;
  final int qualidades;
  final int itens;
  final int artefatos;

  const ResumoDoCatalogo({this.habilidades = 0, this.qualidades = 0, this.itens = 0, this.artefatos = 0});

  bool get vazio => habilidades + qualidades + itens + artefatos == 0;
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

  Future<ResumoDoCatalogo> resumo();

  /// Importa um arquivo JSON ou XML (pelo [nomeDoArquivo]). Entradas com o
  /// mesmo id são atualizadas. Devolve quantas entradas entraram; lança
  /// [FormatException] com a explicação se o arquivo for inválido.
  Future<int> importar(String nomeDoArquivo, String conteudo);

  /// Habilidade, poder, ritual, traço, dádiva ou fardo cadastrado à mão.
  Future<void> salvarHabilidade(Habilidade habilidade);

  /// Itens e artefatos criados pelo jogador.
  Future<void> salvarItemPersonalizado(Item item);
  Future<void> salvarArtefatoPersonalizado(Artefato artefato);
}
