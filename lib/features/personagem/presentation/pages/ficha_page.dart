import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../controllers/ficha_controller.dart';
import 'armas_armaduras_page.dart';
import 'artefatos_page.dart';
import 'atributos_page.dart';
import 'habilidades_page.dart';
import 'itens_page.dart';
import 'resumo_page.dart';

/// A ficha: páginas deslizantes, como na versão original.
class FichaPage extends ConsumerStatefulWidget {
  final String personagemId;
  const FichaPage({required this.personagemId, super.key});

  @override
  ConsumerState<FichaPage> createState() => _FichaPageState();
}

class _FichaPageState extends ConsumerState<FichaPage> {
  final _paginas = PageController();
  int _atual = 0;

  // (ícone, rótulo curto da barra, nome completo para o leitor de tela)
  static const _abas = [
    (Icons.person_outline, 'Ficha', 'Ficha'),
    (Icons.favorite_border, 'Atributos', 'Atributos'),
    (Icons.auto_awesome_outlined, 'Habil.', 'Habilidades e Poderes'),
    (Icons.shield_outlined, 'Armas', 'Armas e Armaduras'),
    (Icons.backpack_outlined, 'Itens', 'Equipamentos'),
    (Icons.diamond_outlined, 'Artefatos', 'Artefatos'),
  ];

  @override
  void dispose() {
    _paginas.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ficha = ref.watch(fichaProvider(widget.personagemId));
    return ficha.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(
        appBar: AppBar(),
        body: Center(child: Text('Erro ao abrir a ficha: $e')),
      ),
      data: (p) {
        if (p == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Personagem não encontrado.')),
          );
        }
        return Scaffold(
          body: PageView(
            controller: _paginas,
            onPageChanged: (i) {
              FocusScope.of(context).unfocus();
              setState(() => _atual = i);
            },
            children: [
              ResumoPage(personagem: p),
              AtributosPage(personagem: p),
              HabilidadesPage(personagem: p),
              ArmasArmadurasPage(personagem: p),
              ItensPage(personagem: p),
              ArtefatosPage(personagem: p),
            ],
          ),
          bottomNavigationBar: NavigationBarTheme(
            // Seis abas em 360 dp: rótulo menor para "Habilidades" caber numa linha.
            data: NavigationBarThemeData(
              labelTextStyle: WidgetStatePropertyAll(Theme.of(context).textTheme.labelSmall),
            ),
            child: NavigationBar(
              selectedIndex: _atual,
              labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
              onDestinationSelected: (i) => _paginas.animateToPage(
                i,
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOut,
              ),
              destinations: [
                for (final (icone, rotulo, nome) in _abas)
                NavigationDestination(icon: Icon(icone), label: rotulo, tooltip: nome),
              ],
            ),
          ),
        );
      },
    );
  }
}
