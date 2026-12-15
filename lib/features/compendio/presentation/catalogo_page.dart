import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/providers.dart';
import '../../personagem/presentation/widgets/componentes.dart';
import 'compendio_providers.dart';
import 'criar_artefato_page.dart';
import 'criar_habilidade_page.dart';
import 'criar_item_page.dart';
import 'criar_raca_page.dart';

/// O catálogo guardado no aparelho: quanto tem e como aumentar, importando
/// um arquivo JSON ou XML ou cadastrando à mão.
class CatalogoPage extends ConsumerWidget {
  const CatalogoPage({super.key});

  Future<void> _importar(BuildContext context, WidgetRef ref) async {
    final arquivo = await FilePicker.pickFile();
    if (arquivo == null || !context.mounted) return;
    final nome = arquivo.name;
    final extensao = nome.toLowerCase();
    if (!extensao.endsWith('.json') && !extensao.endsWith('.xml')) {
      return avisar(context, 'Escolha um arquivo .json ou .xml.');
    }
    String mensagem;
    try {
      final conteudo = utf8.decode(await arquivo.readAsBytes());
      final r = await ref.read(compendioRepositoryProvider).importar(nome, conteudo);
      recarregarCatalogo(ref);
      String conta(int n, String um, String varios) => '$n ${n == 1 ? um : varios}';
      mensagem = [
        'De $nome: ${conta(r.novas, 'nova', 'novas')} e ${conta(r.atualizadas, 'atualizada', 'atualizadas')}.',
        if (r.atualizadas > 0) 'As que já existiam foram atualizadas, sem duplicar.',
        if (r.repetidas > 0)
          '${conta(r.repetidas, 'entrada aparecia', 'entradas apareciam')} mais de uma vez no arquivo e '
              'ficou só a última.',
      ].join('\n\n');
    } on FormatException catch (e) {
      mensagem = e.message;
    }
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Importar catálogo'),
        content: Text(mensagem),
        actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('OK'))],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resumo = ref.watch(resumoDoCatalogoProvider).valueOrNull;
    final tema = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Catálogo')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          PainelDeSecao(
            titulo: 'No aparelho',
            icone: Icons.menu_book_outlined,
            preenchimento: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            children: [
              if (resumo == null)
                const Center(child: CircularProgressIndicator())
              else if (resumo.vazio)
                const Text(
                  'O catálogo está vazio. Importe um arquivo ou cadastre as raças, as habilidades e os '
                  'itens que o personagem usa.',
                )
              else
                ...comDivisores([
                  for (final (rotulo, n) in [
                    ('Habilidades, poderes, traços, dádivas e fardos', resumo.habilidades),
                    ('Itens', resumo.itens),
                    ('Qualidades de itens', resumo.qualidades),
                    ('Artefatos', resumo.artefatos),
                    ('Raças', resumo.racas),
                  ])
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Expanded(child: Text(rotulo)),
                          Text('$n', style: const TextStyle(fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                ]),
            ],
          ),
          PainelDeSecao(
            titulo: 'Adicionar',
            icone: Icons.add_circle_outline,
            children: [
              BotaoDeLista(
                titulo: 'Importar arquivo',
                subtitulo: 'JSON ou XML. O que já existe (mesmo id, ou mesmo nome e tipo) é atualizado, sem duplicar.',
                fim: const Icon(Icons.file_open_outlined),
                onPressed: () => _importar(context, ref),
              ),
              BotaoDeLista(
                titulo: 'Cadastrar habilidade',
                subtitulo: 'Também poder, ritual, traço, dádiva ou fardo.',
                fim: const Icon(Icons.edit_note),
                onPressed: () =>
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const CriarHabilidadePage())),
              ),
              BotaoDeLista(
                titulo: 'Cadastrar item',
                subtitulo: 'Arma, armadura, elixir ou item comum.',
                fim: const Icon(Icons.edit_note),
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const CriarItemPage(paraOPersonagem: false)),
                  );
                  recarregarCatalogo(ref);
                },
              ),
              BotaoDeLista(
                titulo: 'Cadastrar artefato',
                subtitulo: 'Com os poderes, a ação e a corrupção de cada um.',
                fim: const Icon(Icons.edit_note),
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const CriarArtefatoPage(paraOPersonagem: false)),
                  );
                  recarregarCatalogo(ref);
                },
              ),
              BotaoDeLista(
                titulo: 'Cadastrar raça',
                subtitulo: 'O que ela dá de graça e o que pode comprar por 10 XP.',
                fim: const Icon(Icons.edit_note),
                onPressed: () async {
                  await Navigator.push(context, MaterialPageRoute(builder: (_) => const CriarRacaPage()));
                  recarregarCatalogo(ref);
                },
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 6, 16, 4),
                child: Text(avisoDeConteudoCaseiro),
              ),
            ],
          ),
          PainelDeSecao(
            titulo: 'Formato do arquivo',
            icone: Icons.help_outline,
            preenchimento: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            children: [
              const Text(
                'JSON: um objeto com as listas "habilidades", "qualidades", "itens", "artefatos" e "racas", '
                'como os arquivos do catálogo do app. Pode ter só uma delas.',
              ),
              const SizedBox(height: 8),
              const Text(
                'XML: tudo dentro de <catalogo>, uma tag por entrada (<habilidade>, <qualidade>, '
                '<item>, <artefato>, <raca>) com os mesmos campos como atributos. Os níveis vão em <nivel> '
                'e os poderes de artefato em <poder>.',
              ),
              const SizedBox(height: 8),
              Text(
                'O id liga a entrada às fichas: use o mesmo id do catálogo para atualizar uma '
                'entrada sem perder o que os personagens já aprenderam.',
                style: tema.bodySmall,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
