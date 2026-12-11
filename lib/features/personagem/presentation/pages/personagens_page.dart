import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../controllers/ficha_controller.dart';
import 'criar_personagem_page.dart';
import 'ficha_page.dart';

/// Tela inicial: os personagens do jogador.
class PersonagensPage extends ConsumerWidget {
  const PersonagensPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lista = ref.watch(personagensProvider);

    Future<void> criar() async {
      final id = await Navigator.push<String>(
          context, MaterialPageRoute(builder: (_) => const CriarPersonagemPage()));
      if (id != null && context.mounted) {
        await Navigator.push(context, MaterialPageRoute(builder: (_) => FichaPage(personagemId: id)));
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Personagens')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: criar,
        icon: const Icon(Icons.add),
        label: const Text('Novo personagem'),
      ),
      body: lista.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erro ao carregar: $e')),
        data: (personagens) => personagens.isEmpty
            ? const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Text('Nenhum personagem ainda.\nCrie o primeiro para abrir a ficha.',
                      textAlign: TextAlign.center),
                ),
              )
            : ListView.separated(
                padding: const EdgeInsets.only(bottom: 96),
                itemCount: personagens.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, i) {
                  final p = personagens[i];
                  final imagem = p.perfil.imagem;
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundImage: imagem == null ? null : MemoryImage(imagem),
                      child: imagem == null ? Text(p.nome.characters.first.toUpperCase()) : null,
                    ),
                    title: Text(p.nome),
                    subtitle: Text([
                      p.raca.rotulo,
                      if (p.ocupacao.isNotEmpty) p.ocupacao,
                      '${p.experiencia.totalGanho} XP',
                    ].join(' · ')),
                    trailing: Text('${p.vitalidadeAtual}/${p.vitalidadeMaxima}'),
                    onTap: () => Navigator.push(
                        context, MaterialPageRoute(builder: (_) => FichaPage(personagemId: p.id))),
                  );
                },
              ),
      ),
    );
  }
}
