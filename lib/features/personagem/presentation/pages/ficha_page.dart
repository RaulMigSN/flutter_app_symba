import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/movimento.dart';
import '../controllers/ficha_controller.dart';
import 'armas_armaduras_page.dart';
import 'anotacoes_page.dart';
import 'artefatos_page.dart';
import 'atributos_page.dart';
import 'habilidades_page.dart';
import 'itens_page.dart';
import 'resumo_page.dart';
import '../widgets/componentes.dart';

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

  // Um nome só por aba: o mesmo na barra, no título da página e no leitor de tela.
  static const _abas = [
    (Icons.person_outline, AbasDaFicha.ficha),
    (Icons.favorite_border, AbasDaFicha.atributos),
    (Icons.auto_awesome_outlined, AbasDaFicha.habilidades),
    (Icons.shield_outlined, AbasDaFicha.armas),
    (Icons.backpack_outlined, AbasDaFicha.itens),
    (Icons.diamond_outlined, AbasDaFicha.artefatos),
    (Icons.sticky_note_2_outlined, AbasDaFicha.notas),
  ];

  @override
  void dispose() {
    _paginas.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ficha = ref.watch(fichaProvider(widget.personagemId));
    return TrocaSuave(
      child: ficha.when(
      loading: () => const Scaffold(key: ValueKey('carregando'), body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(
        key: const ValueKey('erro'),
        appBar: AppBar(),
        body: Center(child: Text('Erro ao abrir a ficha: $e')),
      ),
      data: (p) {
        if (p == null) {
          return Scaffold(
            key: const ValueKey('sumiu'),
            appBar: AppBar(),
            body: const Center(child: Text('Personagem não encontrado.')),
          );
        }
        return Scaffold(
          key: const ValueKey('ficha'),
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
              AnotacoesPage(personagem: p),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _atual,
            // Só ícones: sete nomes não cabem num celular, e o título da página
            // já diz em que aba se está. Segurar o ícone mostra o nome.
            labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,
            onDestinationSelected: (i) =>
                _paginas.animateToPage(i, duration: Movimento.medio, curve: Movimento.curva),
            destinations: [
              for (final (icone, nome) in _abas) NavigationDestination(icon: Icon(icone), label: nome),
            ],
          ),
        );
      },
      ),
    );
  }
}
