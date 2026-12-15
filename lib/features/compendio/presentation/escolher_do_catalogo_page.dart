import 'package:flutter/material.dart';

/// Lista pesquisável e agrupada para escolher uma entrada do catálogo.
/// Devolve o item escolhido com `Navigator.pop`.
class EscolherDoCatalogoPage<T> extends StatefulWidget {
  final String titulo;
  final List<T> opcoes;
  final String Function(T) nome;
  final String Function(T) grupo;
  final String? Function(T)? detalhe;
  final String? Function(T)? indisponivel;

  /// Botão extra no topo (ex.: "Criar item personalizado").
  final Widget? acaoExtra;

  const EscolherDoCatalogoPage({
    required this.titulo,
    required this.opcoes,
    required this.nome,
    required this.grupo,
    this.detalhe,
    this.indisponivel,
    this.acaoExtra,
    super.key,
  });

  @override
  State<EscolherDoCatalogoPage<T>> createState() => _EscolherDoCatalogoPageState<T>();
}

class _EscolherDoCatalogoPageState<T> extends State<EscolherDoCatalogoPage<T>> {
  String _busca = '';

  static String _normalizar(String s) {
    const de = 'áàâãäéèêëíìîïóòôõöúùûüç', para = 'aaaaaeeeeiiiiooooouuuuc';
    final b = StringBuffer();
    for (final ch in s.toLowerCase().split('')) {
      final i = de.indexOf(ch);
      b.write(i == -1 ? ch : para[i]);
    }
    return b.toString();
  }

  @override
  Widget build(BuildContext context) {
    final busca = _normalizar(_busca);
    final filtradas = widget.opcoes.where((o) => _normalizar(widget.nome(o)).contains(busca)).toList();
    final grupos = <String, List<T>>{};
    for (final o in filtradas) {
      grupos.putIfAbsent(widget.grupo(o), () => []).add(o);
    }

    return Scaffold(
      appBar: AppBar(title: Text(widget.titulo)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Buscar',
              ),
              onChanged: (t) => setState(() => _busca = t),
            ),
          ),
          if (widget.acaoExtra != null)
            Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: widget.acaoExtra),
          Expanded(
            child: filtradas.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        widget.opcoes.isEmpty
                            ? 'O catálogo ainda não tem nada aqui. Importe um arquivo ou cadastre à mão '
                                'em Catálogo, na tela inicial.'
                            : 'Nada encontrado.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                : ListView(
                    children: [
                      for (final g in grupos.entries) ...[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                          child: Text(g.key, style: Theme.of(context).textTheme.titleSmall),
                        ),
                        for (final (i, o) in g.value.indexed) ...[
                          // Divisor entre as opções, para separar nomes e detalhes.
                          if (i > 0) const Divider(height: 1, indent: 16, endIndent: 16),
                          Builder(builder: (context) {
                            final motivo = widget.indisponivel?.call(o);
                            return ListTile(
                              title: Text(widget.nome(o)),
                              subtitle: motivo != null
                                  ? Text(motivo)
                                  : (widget.detalhe?.call(o) == null ? null : Text(widget.detalhe!(o)!)),
                              enabled: motivo == null,
                              onTap: () => Navigator.pop(context, o),
                            );
                          }),
                        ],
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
